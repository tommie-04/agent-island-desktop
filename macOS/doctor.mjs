import {spawn} from 'node:child_process'
import {createInterface} from 'node:readline'
import {homedir} from 'node:os'
import {join} from 'node:path'

const exe=join(homedir(),'Applications','Agent Island.app','Contents','MacOS','Island')
const command="'"+exe.replaceAll("'","'\\''")+"' --hook"
const events=['preToolUse','postToolUse','userPromptSubmit','permissionRequest','subagentStart','subagentStop','stop']
const server=spawn('codex',['app-server','--listen','stdio://'],{stdio:['pipe','pipe','ignore']})
process.exitCode=1
const timer=setTimeout(()=>stop('Timed out. Check Codex Settings → Hooks.'),12000)
function stop(message){
 clearTimeout(timer)
 if(message)console.error(message)
 server.kill()
}
server.on('error',()=>stop('Install the Codex CLI or use Settings → Hooks.'))
server.on('exit',()=>clearTimeout(timer))
server.stdin.on('error',()=>stop('Cannot reach Codex.'))
const send=o=>server.stdin.write(JSON.stringify(o)+'\n')
send({method:'initialize',id:1,params:{clientInfo:{name:'island_check',version:'1.0'},capabilities:{experimentalApi:true}}})
createInterface({input:server.stdout}).on('line',line=>{
 let v
 try{v=JSON.parse(line)}catch{return}
 if(v.error)return stop('Hooks inspection unavailable. Check Codex Settings → Hooks.')
 if(v.id===1){
  send({method:'initialized'})
  send({method:'hooks/list',id:2,params:{cwds:[process.cwd()]}})
 }
 if(v.id!==2)return
 const entry=v.result?.data?.[0]
 if(!Array.isArray(entry?.hooks))return stop('Unknown hooks/list response.')
 let count=0
 for(const event of events){
  const h=entry.hooks.find(h=>h.command===command&&(h.eventName??h.event)===event)
  if(h?.enabled&&h.trustStatus==='trusted') count++
  console.log(event,h ? h.trustStatus+(h.enabled?'':' (disabled)') : 'missing')
 }
 console.log(count+'/7 trusted and enabled')
 if(count===7&&!entry.errors?.length)process.exitCode=0
 stop(process.exitCode?'Review Settings → Hooks or /hooks.':null)
})
