import Foundation

func toolKind(_ name:String)->String { "tool" }
func event(_ type:String,_ payload:[String:Any])->Update? {
    Update.parse(try! JSONSerialization.data(withJSONObject:["type":type,"payload":payload]))
}
let args = #"{"plan":[{"step":"Read","status":"completed"},{"step":"Build","status":"in_progress"},{"step":"Review","status":"pending"}]}"#
let result=event("response_item",["type":"function_call","name":"update_plan","arguments":args])
precondition(result?.progress=="已完成 1/3")
precondition(result?.steps==["✓ Read","▶ Build","○ Review"])
precondition(event("response_item",["type":"reasoning","text":"ignored"]) == nil)
precondition(event("event_msg",["type":"task_complete"])?.steps==[])
precondition(event("event_msg",["type":"turn_aborted"])?.kind=="stop")
precondition(Session.url("../private.jsonl")==nil)
print("Session event checks passed")
