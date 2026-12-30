// Retain only coarse event categories, never prompt text or tool arguments.
export const labels={plan:[0,'收到任务'],steps:[0,'更新计划'],reply:[0,'发送回复'],read:[1,'查阅资料'],tool:[2,'调用工具'],analysis:[3,'分析中'],verify:[4,'工具返回'],run:[5,'执行命令'],edit:[5,'修改文件'],spawn:[6,'分派任务'],join:[6,'子任务结束'],wait:[0,'等待确认'],finish:[0,'本轮结束'],stop:[0,'已中断'],check:[7,'连接测试']}
export function tracker(){
 const busy=new Map()
 return {
  accept(kind,t,progress){
   if(!Object.hasOwn(labels,kind))return
   const [id,text]=labels[kind]
   if(['plan','finish','stop','check'].includes(kind))busy.clear()
   if(kind==='verify')for(const k of [1,2,3,5])busy.delete(k)
   if(kind!=='wait'&&busy.get(0)?.kind==='wait')busy.delete(0)
   busy.set(id,{kind,text:progress||text,until:t+(['finish','join','check','stop','verify'].includes(kind)?4:kind==='wait'?60:kind==='reply'?5:120)})
  },
  visible(t){
   for(const [id,e] of busy)if(e.until<=t)busy.delete(id)
   return busy
  }
 }
}
