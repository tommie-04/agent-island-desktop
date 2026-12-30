import AppKit
import WebKit

let bus = DistributedNotificationCenter.default()
let channel = "io.github.tommie-04.agent-island.v1."
let kinds = ["plan","read","tool","analysis","verify","run","edit","spawn","join","wait","finish","stop","check","demo"]
func send(_ kind: String) {
    bus.postNotificationName(Notification.Name(channel+kind), object:nil, userInfo:nil, deliverImmediately:true)
}
func category(_ data:Data) -> String? {
    guard let json = try? JSONSerialization.jsonObject(with:data) as? [String:Any],
          let name=json["hook_event_name"] as? String else { return nil }
    if name == "PreToolUse" {
        let tool=(json["tool_name"] as? String ?? "").lowercased()
        if tool.contains("patch") || tool.contains("edit") || tool.contains("write"){return "edit"}
        if tool.contains("read") || tool.contains("search") || tool.contains("grep"){return "read"}
        if tool.contains("bash") || tool.contains("shell") || tool.contains("exec"){return "run"}
        return "tool"
    }
    return ["UserPromptSubmit":"plan","PostToolUse":"verify","SubagentStart":"spawn","SubagentStop":"join","Stop":"finish","PermissionRequest":"wait","Interrupt":"stop"][name]
}
let arg = CommandLine.arguments.dropFirst().first
if arg=="--hook" || arg=="--classify" {
    if let kind=category(FileHandle.standardInput.readDataToEndOfFile()){
        if arg=="--hook" {send(kind)} else {print(kind)}
    }
    exit(0)
}
if arg=="--check" || arg=="--demo" {
    let token=bus.addObserver(forName:Notification.Name(channel+"ack"),object:nil,queue:.main){_ in
        print("Agent Island · renderer received event")
        exit(0)
    }
    send(arg=="--demo" ? "demo":"check")
    RunLoop.main.run(until:Date(timeIntervalSinceNow:6))
    bus.removeObserver(token)
    print("No response from Agent Island")
    exit(1)
}

final class IslandPanel:NSPanel {
    override func sendEvent(_ event:NSEvent){
        if event.type == .leftMouseDown {
            performDrag(with:event)
            return
        }
        super.sendEvent(event)
    }
}
final class Companion:NSObject,NSApplicationDelegate,WKScriptMessageHandler,WKNavigationDelegate {
    let status=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
    let panel=IslandPanel(contentRect:NSRect(x:0,y:0,width:410,height:314),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    var view:WKWebView!
    var ready=false
    var pending:[String]=[]
    var received=false
    let info=NSMenuItem(title:"正在加载小岛…",action:nil,keyEquivalent:"")
    func applicationDidFinishLaunching(_ notification: Notification) {
        status.button?.title="🏝"
        status.button?.toolTip="Agent Island"
        let menu=NSMenu()
        menu.addItem(info)
        menu.addItem(.separator())
        func add(_ text:String,_ action:Selector){
            let item=menu.addItem(withTitle:text,action:action,keyEquivalent:"")
            item.target=self
        }
        add("演示一次协作",#selector(demo))
        add("隐藏 / 显示",#selector(toggle))
        add("鼠标穿透",#selector(passthrough(_:)))
        add("切换大小",#selector(size))
        add("回到右下角",#selector(reset))
        menu.addItem(.separator())
        add("退出 Agent Island",#selector(quit))
        status.menu=menu
        panel.backgroundColor = .clear
        panel.isOpaque=false
        panel.hasShadow=false
        panel.hidesOnDeactivate=false
        panel.level = .floating
        panel.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary,.stationary]
        let cfg=WKWebViewConfiguration()
        cfg.websiteDataStore = .nonPersistent()
        cfg.userContentController.add(self,name:"island")
        view=WKWebView(frame:panel.contentView!.bounds,configuration:cfg)
        view.setValue(false,forKey:"drawsBackground")
        view.underPageBackgroundColor = .clear
        view.navigationDelegate=self
        panel.contentView=view
        for kind in kinds {
            bus.addObserver(self,selector:#selector(event(_:)),name:Notification.Name(channel+kind),object:nil)
        }
        reset()
        load()
    }
    func load(){
        ready=false
        let page=Bundle.main.url(forResource:"index",withExtension:"html")!
        view.loadFileURL(page,allowingReadAccessTo:page)
    }
    func webViewWebContentProcessDidTerminate(_ webView:WKWebView){load()}
    func userContentController(_ controller:WKUserContentController,didReceive message:WKScriptMessage){
        guard message.body as? String=="ready" else{return}
        ready=true
        info.title="小岛就绪 · 等待 Codex"
        for k in pending {dispatch(k)}
        pending.removeAll()
    }
    @objc func event(_ note:Notification){
        let kind=String(note.name.rawValue.dropFirst(channel.count))
        if kinds.contains(kind){dispatch(kind)}
    }
    func dispatch(_ kind:String){
        guard ready else{if pending.count<32{pending.append(kind)};return}
        if kind != "check" && kind != "demo" {received=true}
        view.evaluateJavaScript("window.islandEvent('"+kind+"')"){_,error in
            if error != nil {self.info.title="页面加载异常";return}
            self.info.title=self.received ? "已收到 Codex 事件" : "小岛就绪 · 等待 Codex"
            if kind=="check" || kind=="demo"{send("ack")}
        }
    }
    @objc func demo(){panel.orderFrontRegardless();dispatch("demo")}
    @objc func toggle(){if panel.isVisible{panel.orderOut(nil)}else{panel.orderFrontRegardless()}}
    @objc func passthrough(_ item:NSMenuItem){
        panel.ignoresMouseEvents.toggle()
        item.state=panel.ignoresMouseEvents ? .on:.off
    }
    @objc func size(){
        let w:CGFloat=panel.frame.width<350 ? 410 : panel.frame.width<500 ? 540 : 300
        panel.setContentSize(NSSize(width:w,height:w*0.765))
        reset()
    }
    @objc func reset(){
        let frame=NSScreen.main!.visibleFrame
        panel.setFrameOrigin(NSPoint(x:frame.maxX-panel.frame.width-12,y:frame.minY+12))
        panel.orderFrontRegardless()
    }
    @objc func quit(){NSApp.terminate(nil)}
}
let app=NSApplication.shared
let delegate=Companion()
app.delegate=delegate
app.setActivationPolicy(.accessory)
app.run()
