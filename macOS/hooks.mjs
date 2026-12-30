import {mkdirSync,readFileSync,writeFileSync,renameSync,lstatSync,existsSync,unlinkSync} from 'node:fs'
import {homedir} from 'node:os'
import {join,resolve} from 'node:path'
import {randomUUID} from 'node:crypto'

const action=process.argv[2]
if(!['connect','disconnect','status'].includes(action))throw Error('Expected connect, disconnect or status')
const dir=resolve(process.env.CODEX_HOME||join(homedir(),'.codex'))
const path=join(dir,'hooks.json')
const exe=join(homedir(),'Applications','Agent Island.app','Contents','MacOS','Island')
const command="'"+exe.replaceAll("'","'\\''")+"' --hook"
const events=['UserPromptSubmit','PreToolUse','PostToolUse','PermissionRequest','SubagentStart','SubagentStop','Stop']
if(lstatSync(path,{throwIfNoEntry:false})?.isSymbolicLink())throw Error('Refusing to replace a symbolic link')
const original=existsSync(path)?readFileSync(path,'utf8'):null
const doc=original===null?{}:JSON.parse(original)
const dict=x=>x&&typeof x==='object'&&!Array.isArray(x)
if(!dict(doc)||('hooks' in doc&&!dict(doc.hooks)))throw Error('Unexpected hooks file structure')
const hooks=doc.hooks??={}
let found=0,changed=false
for(const name of events){
 const entries=Object.hasOwn(hooks,name)?hooks[name]:[]
 if(!Array.isArray(entries)||entries.some(e=>!Array.isArray(e?.hooks)))throw Error('Invalid event '+name)
 const ours=h=>h?.type==='command'&&h.command===command
 if(entries.some(e=>e.hooks.some(ours))){
 found++
 if(action==='disconnect'){
 changed=true
 hooks[name]=entries.flatMap(e=>{
 if(!e.hooks.some(ours))return [e]
 const kept=e.hooks.filter(h=>!ours(h))
 return kept.length?[{...e,hooks:kept}]:[]
 })
 if(!hooks[name].length)delete hooks[name]
 }
 }else if(action==='connect'){
 hooks[name]=[...entries,{hooks:[{type:'command',command,timeout:3}]}]
 changed=true
 }
}
if(action==='status'){
 console.log('Registered '+found+'/'+events.length+' · '+path)
 process.exitCode=found===events.length?0:1
}else if(changed){
 mkdirSync(dir,{recursive:true,mode:0o700})
 const id=randomUUID(),tmp=path+'.'+id
 if(original!==null){
 const backup=path+'.before-agent-island-'+id
 writeFileSync(backup,original,{flag:'wx',mode:0o600})
 console.log('Backup: '+backup)
 }
 writeFileSync(tmp,JSON.stringify(doc,null,2)+'\n',{flag:'wx',mode:0o600})
 if((existsSync(path)?readFileSync(path,'utf8'):null)!==original){
 unlinkSync(tmp);throw Error('Hooks changed during install. Re-run to merge.')
 }
 renameSync(tmp,path)
 console.log('Updated '+path)
}else console.log('No change needed')
