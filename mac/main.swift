import Cocoa
import SceneKit
import UniformTypeIdentifiers
import ImageIO

let root = Bundle.main.resourceURL!.appendingPathComponent("Fleet")
let catalog = try! String(contentsOf:root.appendingPathComponent("catalog"),encoding:.utf8).split(separator:"\n").map{$0.components(separatedBy:"|")}
func data(_ key:String)->Data? {try? Data(contentsOf:root.appendingPathComponent(key))}
func floats(_ d:Data)->[Float]{d.withUnsafeBytes{Array($0.bindMemory(to:Float.self))}}
func ramp(_ t:Double,_ a:Double,_ b:Double)->Double{let u=min(1,max(0,(t-a)/(b-a)));return u*u*(3-2*u)}
func color(_ hex:Int)->NSColor{NSColor(srgbRed:CGFloat(hex>>16)/255,green:CGFloat((hex>>8)&255)/255,blue:CGFloat(hex&255)/255,alpha:1)}
let storage = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("CloudYi/Paint33")
func paint(_ i:Int)->URL {storage.appendingPathComponent(catalog[i][1]+".png")}
func png(_ url:URL)->NSImage? {
 guard let src=CGImageSourceCreateWithURL(url as CFURL,nil),CGImageSourceGetType(src) as String? == "public.png",
 let info=CGImageSourceCopyPropertiesAtIndex(src,0,nil) as? [CFString:Any],info[kCGImagePropertyPixelWidth] as? Int == 2048,info[kCGImagePropertyPixelHeight] as? Int == 3072,let image=CGImageSourceCreateImageAtIndex(src,0,nil) else{return nil}
 let result=NSImage(size:NSSize(width:2048,height:3072))
 result.lockFocus();NSColor.white.setFill();NSRect(origin:.zero,size:result.size).fill()
 NSImage(cgImage:image,size:result.size).draw(at:.zero,from:.zero,operation:.sourceOver,fraction:1);result.unlockFocus();return result
}
func helicopter(_ t:Double)->(Double,Double,Double){
 func r(_ a:Double,_ b:Double)->Double{ramp(t,a,b)}
 return (0.12+0.76*(r(15,28)-r(32,45)),0.74*(r(4,12)-r(48,56)),r(28,32)-r(56,60))
}
let gearShift:[[Double]]=[[0.48,0.18],[0.6,0.13],[0.27,0.76],[0.61,0.34],[1.05,0.27],[1.12,0.36],[0.639,0.28],[1.37,0.39],[1.08,0.52],[1.04,0.21],[0,0],[0,0],[0.36,0.16],[0.2,0.34],[0.166,0.28],[0.54,0.36],[0,0.61],[1.02,0.32],[1.2,0.2],[0.56,0.53],[0.81,0.65],[0.5,0.43],[0.77,0.47],[0.9,0.48],[1.03,0.57],[1.19,0],[0.94,0.45],[1.04,0.26],[0.62,0.54],[0.82,0.26],[0.29,0.3],[0.82,0.47],[0.72,0.54],[0.74,0],[0.42,0],[0.72,0.2],[0.87,0.43],[0,0],[0,0],[0,0],[0.74,0.17]]
final class Jet {
 let rotor=SCNNode(),rope=SCNNode()
 func special(_ t:Double,_ flying:Bool){
  rotor.eulerAngles.y = flying ? CGFloat(-22*(t<4 ? t*t/8 : (t<56 ? t-2 : 56-pow(60-t,2)/8))) : 0
  rope.isHidden = !flying || t>=16
  rope.position.x=CGFloat(9.72+28*ramp(t,15,16))
  rope.eulerAngles.z=CGFloat(0.02+0.09*ramp(t,3,11)-0.13*ramp(t,12,15))
 }
 let scene=SCNScene(),body=SCNNode(),cam=SCNNode(),yaw=SCNNode(),pitch=SCNNode()
 var legs=[(SCNNode,[Float])](),nose=[Float](),hub=SCNVector3Zero,span=8.0
 init(_ i:Int,_ image:NSImage?=nil){
 let k=String(i)
 let top=scene.rootNode
 top.addChildNode(pitch);pitch.addChildNode(yaw);yaw.addChildNode(body)
 cam.camera=SCNCamera();cam.camera!.usesOrthographicProjection=true;cam.camera!.zFar=400;cam.position.z=120;top.addChildNode(cam)
 scene.background.contents=NSColor.clear
 for (kind,light,x,y) in [(SCNLight.LightType.ambient,620,0,0),(.directional,900,-48,28),(.directional,390,14,-146)] {
 let n=SCNNode();n.light=SCNLight();n.light!.type=kind;n.light!.intensity=CGFloat(light);n.eulerAngles=SCNVector3(CGFloat(x)*0.01745,CGFloat(y)*0.01745,0);top.addChildNode(n)}
 func attach(_ name:String,_ parent:SCNNode,_ tint:Int,_ tex:NSImage?=nil) {
 guard let d=data(name) else{return}
 let len=d.withUnsafeBytes{Int($0.load(as:UInt32.self))}
 let stride=tex == nil ? 24:32
 let buffer=d.subdata(in:8..<(8+stride*len))
 let idx=d.subdata(in:(8+stride*len)..<d.count)
 func src(_ semantic:SCNGeometrySource.Semantic,_ off:Int,_ dim:Int)->SCNGeometrySource{
 SCNGeometrySource(data:buffer,semantic:semantic,vectorCount:len,usesFloatComponents:true,componentsPerVector:dim,bytesPerComponent:4,dataOffset:off,dataStride:stride)}
 var sources=[src(.vertex,0,3),src(.normal,12,3)]
 if tex != nil {sources.append(src(.texcoord,24,2))}
 let e=SCNGeometryElement(data:idx,primitiveType:.triangles,primitiveCount:idx.count/12,bytesPerIndex:4)
 let g=SCNGeometry(sources:sources,elements:[e]);let m=SCNMaterial()
 m.isDoubleSided=true;m.lightingModel = .blinn;m.diffuse.contents=color(tint);if let img=tex{m.diffuse.contents=img;m.diffuse.mipFilter = .linear}
 m.specular.contents=color(0x273448);m.shininess=0.4;g.materials=[m];parent.addChildNode(SCNNode(geometry:g))
 }
 attach(k+(image == nil ? "_0":"uvmesh"),body,0xf3f6fb,image)
 for j in [1,2,6,7,8]{attach(k+"_"+String(j),body,j==2 ? 0x91a5b9 : (j==6 && (13...16).contains(i) ? 0x8a9eaf:0x112f48))}
 if i==37{
 rotor.position.x=2.936;body.addChildNode(rotor)
 let base=SCNNode();base.position.x = -2.936;rotor.addChildNode(base);attach("rotor37",base,0x91a5b9)
 }
 if i==11{
 body.addChildNode(rope);rope.position=SCNVector3(9.72,-0.55,0);rope.isHidden=true
 let cable=SCNCylinder(radius:0.075,height:42)
 let material=SCNMaterial();material.lightingModel = .constant;material.diffuse.contents=color(0xffbd43);cable.materials=[material]
 let part=SCNNode(geometry:cable);part.position.x=21;part.eulerAngles.z = .pi/2;rope.addChildNode(part)
 }
 nose=floats(data(k+"nose")!)
 if let d=data(k+"rig"){
 let vals=floats(d)
 for j in 0..<(vals.count/8){
 let r=Array(vals[(8*j)..<(8*j+8)])
 let hinge=SCNNode(),parts=SCNNode()
 let advance=CGFloat(gearShift[i][j==0 ? 0 : 1])
 hinge.position=SCNVector3(CGFloat(r[0])+advance,CGFloat(r[1]),CGFloat(r[2]))
 parts.position=SCNVector3(-CGFloat(r[0]),-CGFloat(r[1]),-CGFloat(r[2]))
 body.addChildNode(hinge);hinge.addChildNode(parts);legs.append((hinge,r))
 for l in 0...2{attach(k+"g"+String(j)+"_"+String(l),parts,[0x19232d,0xe2ebf3,0x68788c][l])}
 if j==([9,10,17,18].contains(i) ? 3:2){hub=SCNVector3(CGFloat(r[0])+advance,CGFloat(r[4]+0.32*(r[1]-r[4])),CGFloat(r[2]));span=Double(max(r[6]*(r[7]*2.5+6),(r[1]-r[4]+r[6])*2.75))}
 }}
 }
 func pose(_ y:Double,_ b:Double,_ p:Double,_ gear:Double,_ mode:Int,_ zoom:Double,_ ratio:Double){
 SCNTransaction.begin();SCNTransaction.animationDuration=0
 yaw.eulerAngles.y=CGFloat(y);body.eulerAngles.x=CGFloat(b);pitch.eulerAngles.z=CGFloat(p)
 for (j,leg) in legs.enumerated(){let (n,r)=leg;let offset=j==0 ? 0.0:0.105;let f=ramp(1-gear,offset,offset+0.88)
 n.isHidden=f>0.955;n.eulerAngles=SCNVector3(CGFloat(f*Double(r[3])*1.62),0,r[3]==0 ? CGFloat(-1.58*f):0)}
 let focus=mode==5 ? SCNVector3(CGFloat(nose[0]),CGFloat(nose[1]),0):(mode==4 ? hub:SCNVector3Zero)
 let center=body.convertPosition(focus,to:nil);cam.position=SCNVector3(center.x,center.y,120)
 let width=mode==5 ? Double(nose[2]):(mode==4 ? span:(mode==3 ? 46*ratio:49))
 cam.camera!.orthographicScale=width/(2*ratio*zoom)
 SCNTransaction.commit()
 }
}
final class Viewer:SCNView{
 var move:((Double,Double)->Void)?,scroll:((Double)->Void)?,press:(()->Void)?,right:((NSEvent)->Void)?
 var moved=false
 override var isOpaque:Bool{false}
 override func acceptsFirstMouse(for event:NSEvent?)->Bool{true}
 override func mouseDown(with event:NSEvent){moved=false}
 override func mouseDragged(with event:NSEvent){moved=true;move?(Double(event.deltaX),Double(event.deltaY))}
 override func mouseUp(with event:NSEvent){if !moved{press?()}}
 override func scrollWheel(with event:NSEvent){scroll?(Double(event.scrollingDeltaY))}
 override func rightMouseDown(with event:NSEvent){right?(event)}
}
final class App:NSObject,NSApplicationDelegate,NSWindowDelegate,NSTableViewDataSource,NSTableViewDelegate,NSSearchFieldDelegate {
 let win=NSWindow(contentRect:NSMakeRect(0,0,940,576),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
 let pet=NSPanel(contentRect:NSMakeRect(0,0,300,224),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
 let view=Viewer(frame:.zero),title=NSTextField(labelWithString:""),info=NSTextField(labelWithString:""),note=NSTextField(labelWithString:""),table=NSTableView(),search=NSSearchField(),filter=NSSegmentedControl(labels:["全部","波音","空客","其他"],trackingMode:.selectOne,target:nil,action:nil)
 var list=Array(catalog.indices),id=15,jet=Jet(15),mode=0,angle = -0.64,bank=0.3,zoom=1.0,gear=1.0,goal=1.0
 var talk=true,flying=false,paused=false,spin=true,clock=0.0,dx=0.0,dy=0.0,speed=1.0,scale=1.0,chat=0.0,until=0.0,last=ProcessInfo.processInfo.systemUptime
 var bounds=NSRect.zero,buttons=[Int:NSButton]()
 func applicationDidFinishLaunching(_ notification:Notification){
 let menu=NSMenu(),item=NSMenuItem(),sub=NSMenu();item.submenu=sub;menu.addItem(item)
 sub.addItem(withTitle:"返回机库",action:#selector(back),keyEquivalent:"h").target=self
 sub.addItem(withTitle:"退出云端小一",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
 let edit=NSMenuItem(),ed=NSMenu(title:"编辑");menu.addItem(edit);edit.submenu=ed
 for (s,k,a) in [("复制","c","copy:"),("粘贴","v","paste:"),("全选","a","selectAll:")]{ed.addItem(withTitle:s,action:Selector(a),keyEquivalent:k)}
 NSApp.mainMenu=menu
 win.title="云端小一   /   飞机桌宠 3.4";win.center();win.delegate=self;win.isReleasedWhenClosed=false;win.appearance=NSAppearance(named:.darkAqua);win.backgroundColor=color(0x0d2033)
 pet.backgroundColor = .clear;pet.isOpaque=false;pet.hasShadow=false;pet.level = .floating;pet.hidesOnDeactivate=false;pet.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary]
 view.antialiasingMode = .multisampling4X;view.wantsLayer=true;view.backgroundColor = .clear
 note.backgroundColor=color(0x163650);note.drawsBackground=true;note.textColor = .white;note.alignment = .center;note.font=NSFont.systemFont(ofSize:13,weight:.medium)
 note.isHidden=true;pet.contentView!.addSubview(note)
 view.move={x,y in if self.flying{self.dx+=x;self.dy-=y}else{self.spin=false;self.angle+=x*0.009;self.bank=max(-1.57,min(1.57,self.bank+y*0.009))}}
 view.scroll={y in if !self.flying{self.zoom=max(0.5,min(5,self.zoom*exp(y*0.018)))}}
 view.press={if self.flying{self.say()}}
 view.right={e in if self.flying{self.context(e)}}
 func place(_ v:NSView,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat){v.frame=NSMakeRect(x,y,w,h);win.contentView!.addSubview(v)}
 title.font=NSFont.boldSystemFont(ofSize:24);title.textColor=color(0x92f1de);place(title,24,519,580,36)
 info.textColor=color(0xb0cfe4);place(info,25,142,580,23)
 func button(_ tag:Int,_ text:String,_ x:Int,_ y:Int,_ w:Int){
 let b=NSButton(title:text,target:self,action:#selector(command(_:)));b.tag=tag;b.bezelStyle = .regularSquare;b.isBordered=false;b.wantsLayer=true;b.layer?.cornerRadius=7;b.layer?.backgroundColor=color(tag==10 ? 0x007b70:0x264761).cgColor;b.contentTintColor = .white
 place(b,CGFloat(x),CGFloat(y),CGFloat(w),34);buttons[tag]=b}
 for (i,s) in ["自动旋转","侧视","正视","俯视","轮组特写","风挡特写"].enumerated(){button(i,s,24+98*i,467,92)}
 for (i,s) in ["导出模板","导入试穿","恢复白机","收起轮组"].enumerated(){button(6+i,s,24+147*i,95,140)}
 button(10,"开始桌面飞行   →",24,24,285);button(11,"机长提醒 · 开",318,24,137);button(12,"玩家涂装 ↗",465,24,140)
 search.placeholderString="搜索机型或代码";search.delegate=self;place(search,636,520,280,32);filter.selectedSegment=0;filter.target=self;filter.action=#selector(update);place(filter,636,475,280,32)
 let scroll=NSScrollView();scroll.hasVerticalScroller=true;let col=NSTableColumn(identifier:NSUserInterfaceItemIdentifier("model"));col.width=254;table.addTableColumn(col);table.rowHeight=32;table.headerView=nil;table.delegate=self;table.dataSource=self;table.target=self;table.action=#selector(choose);scroll.documentView=table;place(scroll,636,24,280,438)
 update();back();reload()
 let timer=Timer(timeInterval:1.0/60,repeats:true){[weak self] _ in self?.frame()};RunLoop.main.add(timer,forMode:.common)
 }
 func windowShouldClose(_ sender:NSWindow)->Bool{NSApp.terminate(nil);return false}
 func numberOfRows(in tableView:NSTableView)->Int{list.count}
 func tableView(_ tableView:NSTableView,viewFor tableColumn:NSTableColumn?,row:Int)->NSView?{let a=catalog[list[row]];return NSTextField(labelWithString:a[0]+"     ·     "+a[1])}
 func controlTextDidChange(_ obj:Notification){update()}
 @objc func update(){
 func clean(_ s:String)->String{s.uppercased().replacingOccurrences(of:"-",with:"").replacingOccurrences(of:" ",with:"")}
 let q=clean(search.stringValue)
 list=catalog.indices.filter{i in let cat=(13...27).contains(i) ? 1:((i<10 || i==29) ? 2:3)
 return (filter.selectedSegment==0 || filter.selectedSegment==cat) && (q.isEmpty || clean(catalog[i].joined()).contains(q))}
 table.reloadData();if let row=list.firstIndex(of:id){table.selectRowIndexes(IndexSet(integer:row),byExtendingSelection:false);table.scrollRowToVisible(row)}
 }
 @objc func choose(){if list.indices.contains(table.clickedRow){ id=list[table.clickedRow];reload() }}
 func show(_ img:NSImage?){jet=Jet(id,img);view.scene=jet.scene;view.pointOfView=jet.cam;gear=1;goal=1;look(0)
 let a=catalog[id];title.stringValue="云端小一    /    "+a[0]+"    ·    "+a[1]
 info.stringValue="长 "+a[2]+" m    /    跨度 "+a[3]+" m     ·     "+(img==nil ? "白机":"自绘涂装")+"     ·     拖动旋转，滚轮缩放"
 buttons[9]?.title="收起轮组";buttons[9]?.isEnabled = !jet.legs.isEmpty;buttons[4]?.isEnabled = !jet.legs.isEmpty;buttons[5]?.isEnabled=id != 38}
 func reload(){show(png(paint(id)))}
 func look(_ i:Int){mode=i;spin=i==0;angle=[-0.64,0,-1.57,0,-0.4,-0.78][i];bank=[0.3,0,0,1.57,-0.17,0.1][i];zoom=1;if i==4{goal=1;buttons[9]?.title="收起轮组"}}
 func alert(_ s:String){let a=NSAlert();a.messageText=s;a.runModal()}
 @objc func command(_ b:NSButton){
 do{switch b.tag{
 case 0:if spin{spin=false}else{look(0)}
 case 1...5:look(b.tag)
 case 6:let p=NSSavePanel();p.allowedContentTypes=[.png];p.nameFieldStringValue=catalog[id][1]+"-模板.png";if p.runModal() == .OK{try data(String(id)+".png")!.write(to:p.url!,options:.atomic)}
 case 7:let p=NSOpenPanel();p.allowedContentTypes=[.png];if p.runModal() == .OK{
 let u=p.url!;guard let im=png(u) else{alert("请选择 2048 × 3072 的 PNG 涂装");return}
 let bytes=try Data(contentsOf:u);show(im);let a=NSAlert();a.messageText="保存当前机型的涂装？";a.addButton(withTitle:"保存");a.addButton(withTitle:"取消");a.beginSheetModal(for:win){result in
 if result == .alertFirstButtonReturn{do{try FileManager.default.createDirectory(at:storage,withIntermediateDirectories:true);try bytes.write(to:paint(self.id),options:.atomic)}catch{self.alert(error.localizedDescription);self.reload()}}else{self.reload()}}}
 case 8:let a=NSAlert();a.messageText="清除当前机型的涂装副本并恢复白机？";a.addButton(withTitle:"恢复");a.addButton(withTitle:"取消");if a.runModal() == .alertFirstButtonReturn{if FileManager.default.fileExists(atPath:paint(id).path){try FileManager.default.removeItem(at:paint(id))};reload()}
 case 9:if mode==4{look(1)};goal=1-goal;b.title=goal==1 ? "收起轮组":"放下轮组"
 case 10:launch()
 case 11:toggle()
 default:NSWorkspace.shared.open(URL(string:"https://chenhouquan982716-collab.github.io/cloudyi-hangar/#library")!)
 }}catch{alert(error.localizedDescription)}
 }
 func toggle(){talk.toggle();buttons[11]?.title=talk ? "机长提醒 · 开":"机长提醒 · 关";note.isHidden=true}
 func say(_ msg:String?=nil){if talk{note.stringValue=msg ?? ["机长：记得保存哦！","乘客：窗外的云真好看。","机长：喝口水，休息一下吧。","乘客：我想坐靠窗的位置。"].randomElement()!;note.isHidden=false;until=ProcessInfo.processInfo.systemUptime+5}}
 func context(_ e:NSEvent){
 let m=NSMenu()
 for (i,s) in ["返回机库 · 换飞机",paused ? "继续飞行":"暂停飞行","进入降落航段","机长和乘客说句话",talk ? "关闭提醒":"开启提醒","切换大小","切换速度","退出桌宠"].enumerated(){let item=m.addItem(withTitle:s,action:#selector(option(_:)),keyEquivalent:"");item.target=self;item.tag=i}
 NSMenu.popUpContextMenu(m,with:e,for:view)}
 @objc func option(_ item:NSMenuItem){switch item.tag{
 case 0:back()
 case 1:paused.toggle()
 case 2:clock=41;paused=false
 case 3:if !talk{toggle()};say()
 case 4:toggle()
 case 5:scale=scale==1 ? 1.35:(scale>1 ? 0.76:1);resize()
 case 6:speed=speed==1 ? 1.6:(speed>1 ? 0.65:1)
 default:NSApp.terminate(nil)}}
 func resize(){let w=300*scale,h=180*scale;pet.setContentSize(NSMakeSize(w,h+44));view.frame=NSMakeRect(0,0,w,h);note.frame=NSMakeRect(0,h,w,24)}
 @objc func back(){jet.special(0,false);pet.orderOut(nil);flying=false;view.removeFromSuperview();view.frame=NSMakeRect(24,173,581,281);view.backgroundColor=color(0x183955);win.contentView!.addSubview(view);look(0);gear=1;goal=1;buttons[9]?.title="收起轮组";win.makeKeyAndOrderFront(nil);NSApp.activate(ignoringOtherApps:true)}
 func launch(){bounds=(win.screen ?? NSScreen.main!).visibleFrame;win.orderOut(nil);view.removeFromSuperview();view.backgroundColor = .clear;pet.contentView!.addSubview(view);resize();clock=0;dx=0;dy=0;paused=false;flying=true;chat=ProcessInfo.processInfo.systemUptime+24;say(id==37 ? "机长：旋翼启动，准备垂直起飞" : (id==11 ? "机长：牵引绳已连接" : "机长：准备滑行，右键打开菜单"));frame();pet.orderFrontRegardless()}
 func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool{back();return true}
 func frame(){
 let now=ProcessInfo.processInfo.systemUptime,dt=min(0.1,now-last);last=now
 let ratio=Double(view.bounds.width/max(1,view.bounds.height))
 if !flying{if spin{angle-=dt*0.21};gear+=max(-dt*0.7,min(dt*0.7,goal-gear));jet.pose(angle,bank,0,gear,mode,zoom,ratio);return}
 if !paused{clock=(clock+dt*speed).truncatingRemainder(dividingBy:60)}
 let t=clock
 jet.special(t,true)
 func r(_ a:Double,_ b:Double)->Double{ramp(t,a,b)}
 var up=r(8,16)*(1-r(41,51)),turn=r(15,20)-r(34,39)+r(51,55)-r(57,60)
 let progress=0.29*r(0,10)+0.71*r(7,17.5)
 var px=0.045+0.835*progress-0.825*r(17.5,36.5)+0.87*r(36.5,53)-0.88*r(53,58.5)
 let pitch=0.244*(r(6,9)-r(13,17))-0.12*(r(39,42)-r(47,50))+0.08*(r(48,50)-r(50,52))
 if id==37{
 (px,up,turn)=helicopter(t)
 jet.pose(-0.26-2.62*turn,0.14,-0.08*(r(15,18)-r(25,28)+r(32,35)-r(42,45)),1,0,1,ratio)
 }else{
 jet.pose(-0.26-2.62*turn,up*(0.35+0.12*sin(t)),pitch,1-r(9,11)+r(42,45),0,1,ratio)
 }
 let w=Double(bounds.width-pet.frame.width),h=Double(bounds.height-pet.frame.height)
 let x=min(w,max(0,px*w+dx)),y=min(h,max(0,up*h*(id==37 ? 1.0 : (0.7+0.11*cos(t*0.27)))+dy))
 pet.setFrameOrigin(NSMakePoint(bounds.minX+x,bounds.minY+y))
 if now>until{note.isHidden=true};if now>chat && !paused{say();chat=now+55}
 }
}
let app=NSApplication.shared
if CommandLine.arguments.contains("--check"){
 precondition(catalog.count==41 && catalog[37].contains("EC135") && catalog[11].contains("ASK21"))
 precondition(helicopter(4).0==helicopter(12).0 && helicopter(4).1<helicopter(12).1 && helicopter(48).0==helicopter(56).0)
 let testJet=Jet(11);testJet.special(10,true);precondition(!testJet.rope.isHidden);testJet.special(16,true);precondition(testJet.rope.isHidden)
 var gearCount=0
 for i in catalog.indices{autoreleasepool {
 let a=Jet(i);a.pose(-0.4,0.15,0,1,0,1,2);if !a.legs.isEmpty{gearCount+=1}
 let img=png(root.appendingPathComponent("\(i).png"))!
 let b=Jet(i,img);b.pose(0,0,0,0,5,1,2)
 precondition(b.body.childNodes.first?.geometry?.sources(for:.texcoord).count==1)
 }}
 precondition(gearCount==37);print("41 models, 41 templates, 37 gear rigs checked")
 exit(0)
}
let controller=App()
app.setActivationPolicy(.regular);app.delegate=controller;app.run()

