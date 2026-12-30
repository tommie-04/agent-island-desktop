import Foundation

// Keep the transcript path and plan text inside the app. Only a validated
// session identifier and date can arrive over the local notification bus.
enum Session {
    static let root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex/sessions")
    static func token(_ path:String?, _ id:String?) -> String? {
        guard let id=id, UUID(uuidString:id) != nil else{return nil}
        if let path=path, path.hasPrefix(root.path+"/"), path.hasSuffix("-"+id+".jsonl") {
            return String(path.dropFirst(root.path.count+1))
        }
        // UUIDv7 carries the session creation time.
        let hex=id.replacingOccurrences(of:"-",with:"")
        guard hex.dropFirst(12).first=="7",let ms=UInt64(hex.prefix(12),radix:16) else{return nil}
        let date=Date(timeIntervalSince1970:Double(ms)/1000)
        let format=DateFormatter()
        format.locale=Locale(identifier:"en_US_POSIX")
        format.dateFormat="yyyy/MM/dd"
        for delta in [0,-86400,86400] {
            let dir=format.string(from:date.addingTimeInterval(Double(delta)))
            if let file=(try? FileManager.default.contentsOfDirectory(atPath:root.appendingPathComponent(dir).path))?.first(where:{$0.hasSuffix("-"+id+".jsonl")}) {return dir+"/"+file}
        }
        return nil
    }
    static func url(_ token:String)->URL? {
        guard token.range(of:#"^\d{4}/\d{2}/\d{2}/rollout-\d{4}-\d\d-\d\dT\d\d-\d\d-\d\d-[a-fA-F0-9-]{36}\.jsonl$"#,options:.regularExpression) != nil else{return nil}
        let file=root.appendingPathComponent(token)
        guard file.resolvingSymlinksInPath().path==root.resolvingSymlinksInPath().appendingPathComponent(token).path else{return nil}
        return file
    }
}

struct Update {
    let kind:String
    var steps:[String]?=nil
    var progress:String?=nil
    static func parse(_ line:Data)->Update? {
        guard let row=try? JSONSerialization.jsonObject(with:line) as? [String:Any],
              let p=row["payload"] as? [String:Any],let type=p["type"] as? String else{return nil}
        if row["type"] as? String=="event_msg" {
            switch type {
            case "task_started","turn_started":return Update(kind:"plan",steps:[])
            case "turn_aborted":return Update(kind:"stop",steps:[])
            case "task_complete","turn_completed":return Update(kind:"finish",steps:[])
            case "item_completed":
                let item=p["item"] as? [String:Any]
                switch item?["type"] as? String {
                case "CommandExecution","McpToolCall","FileChange":return Update(kind:"verify")
                case "AgentMessage":return Update(kind:"reply")
                default:return nil
                }
            default:return nil
            }
        }
        guard row["type"] as? String=="response_item",["function_call","custom_tool_call"].contains(type),
              let name=p["name"] as? String else{return nil}
        if name=="update_plan",let args=p["arguments"] as? String,
           let obj=try? JSONSerialization.jsonObject(with:Data(args.utf8)) as? [String:Any],
           let plan=obj["plan"] as? [[String:String]],!plan.isEmpty {
            var steps=[String](),done=0
            for item in plan.prefix(32) {
                guard let text=item["step"],let status=item["status"],
                      let mark=["completed":"✓","in_progress":"▶","pending":"○"][status] else{return nil}
                if status=="completed"{done+=1}
                steps.append(mark+" "+String(text.prefix(60)).components(separatedBy:.newlines).joined(separator:" "))
            }
            return Update(kind:"steps",steps:steps,progress:"已完成 \(done)/\(steps.count)")
        }
        return Update(kind:toolKind(name))
    }
}

// Follow one session from EOF. Discard oversized records and partial history.
final class Tail {
    let file:FileHandle
    let token:String
    var buffer=Data(),skip=false
    init?(_ token:String) {
        guard let url=Session.url(token),let handle=try? FileHandle(forReadingFrom:url),
              (try? handle.seekToEnd()) != nil else{return nil}
        file=handle
        self.token=token
    }
    func poll(_ emit:(Update)->Void) {
        guard let data=try? file.read(upToCount:262144) else{return}
        for byte in data {
            if byte==10 {
                if !skip,let update=Update.parse(buffer){emit(update)}
                buffer.removeAll(keepingCapacity:true)
                skip=false
            } else if buffer.count>=131072 {skip=true}
            else if !skip {buffer.append(byte)}
        }
    }
}
