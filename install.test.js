import test from 'node:test'
import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {mkdtempSync,readFileSync,writeFileSync,readdirSync,rmSync} from 'node:fs'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {tracker} from './activity.js'

test('Merge, repeat, disconnect and preserve unrelated hooks',()=>{
 const dir=mkdtempSync(join(tmpdir(),'island-check-'))
 const path=join(dir,'hooks.json')
 const before={hooks:{Stop:[{hooks:[{type:'command',command:'true'}]}]}}
 const run=op=>execFileSync(process.execPath,['macOS/hooks.mjs',op],{env:{...process.env,CODEX_HOME:dir},stdio:'pipe'})
 writeFileSync(path,JSON.stringify(before))
 run('connect');run('connect');run('status')
 assert.equal(readdirSync(dir).length,2)
 assert.equal(JSON.parse(readFileSync(path)).hooks.Stop.length,2)
 run('disconnect')
 assert.deepEqual(JSON.parse(readFileSync(path)),before)
 writeFileSync(path,'bad JSON')
 assert.throws(()=>run('connect'))
 assert.equal(readFileSync(path,'utf8'),'bad JSON')
})
test('Only known labels appear and activity expires',()=>{
 const t=tracker()
 t.accept('private prompt',0);assert.equal(t.visible(1).size,0)
 t.accept('edit',2);assert.equal(t.visible(3).get(5).kind,'edit')
 t.accept('finish',4);assert.equal(t.visible(5).size,1)
 assert.equal(t.visible(9).size,0)
})
test('A running command stays visible until a result, and completion resets progress',()=>{
 const t=tracker()
 t.accept('steps',0,'已完成 1/3')
 t.accept('run',1)
 assert.equal(t.visible(30).get(5).kind,'run')
 t.accept('verify',31)
 assert.equal(t.visible(32).has(5),false)
 assert.equal(t.visible(32).get(0).text,'已完成 1/3')
 t.accept('finish',40)
 assert.equal(t.visible(45).size,0)
})
test('Connecting refuses a null event without rewriting the hooks file',t=>{
 const dir=mkdtempSync(join(tmpdir(),'island-invalid-'))
 t.after(()=>rmSync(dir,{recursive:true,force:true}))
 const path=join(dir,'hooks.json')
 const original='{"hooks":{"Stop":null}}'
 writeFileSync(path,original)
 assert.throws(()=>execFileSync(process.execPath,['macOS/hooks.mjs','connect'],{
  env:{...process.env,CODEX_HOME:dir},stdio:'pipe'
 }),/Invalid event Stop/)
 assert.equal(readFileSync(path,'utf8'),original)
 assert.deepEqual(readdirSync(dir),['hooks.json'])
})
