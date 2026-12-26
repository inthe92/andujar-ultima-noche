import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {test} from 'node:test'
const code=readFileSync(new URL('gyro.js',import.meta.url),'utf8')
function harness({touch=true,permission='granted'}={}){
 let time=0,asked=0,active=false
 function target(props={}){
  const events=new Map()
  return Object.assign(props,{
   addEventListener(n,f){events.set(n,f)},removeEventListener(n){events.delete(n)},
   dispatch(n,e={}){return events.get(n)?.(e)},has(n){return events.has(n)}
  })
 }
 const start=target({id:'gyro-start',setAttribute(){}}),pause=target({id:'gyro-pause',setAttribute(){}})
 const document=target({hidden:false,getElementById:id=>id==='gyro-start'?start:pause})
 const window=target({isSecureContext:true,screen:{orientation:target({angle:0})},matchMedia:()=>({matches:touch}),performance:{now:()=>time},
  DeviceOrientationEvent:{async requestPermission(){assert(active,'Must call permission inside click');asked++;return permission}}})
 runInNewContext(code,{T:s=>s,window,document})
 return {window,document,start,pause,
  get asked(){return asked},click:async b=>{active=true;const p=b.dispatch('click');active=false;await p},sample(a,b,c,delta=16){
   time+=delta;window.dispatch('deviceorientation',{alpha:a,beta:b,gamma:c})
  },
  consume:()=>window.arcadeGyro.consume().split(',').map(Number),
  setState:s=>window.arcadeGyro.setState(s)
 }
}
test('PC y permiso optativo: nunca solicita sin clic',async()=>{
 const pc=harness({touch:false});assert(pc.start.hidden);assert.equal(pc.asked,0)
 const h=harness();assert(!h.start.hidden);assert.equal(h.asked,0);assert(!h.window.has('deviceorientation'))
 await h.click(h.start);assert.equal(h.asked,1);assert(h.window.has('deviceorientation'))
 h.setState('play');assert(h.start.hidden&&h.pause.hidden)
 h.setState('pause');assert(!h.pause.hidden)
 await h.click(h.pause);assert(!h.window.has('deviceorientation'))
 assert.deepEqual(h.consume(),[0,0])
})
test('Denegación limpia, no inicia sensor',async()=>{
 const h=harness({permission:'denied'});await h.click(h.start);assert.equal(h.asked,1)
 assert(!h.window.has('deviceorientation'));assert.match(h.start.textContent,/denegado/)
})
test('Portrait: rotación fina incremental, signo y delta sin doble lectura',async()=>{
 const h=harness();await h.click(h.start);h.setState('play')
 h.sample(0,0,0);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,5);const [x,y]=h.consume();assert(x<-.03&&Math.abs(y)<1e-8)
 assert.deepEqual(h.consume(),[0,0])
 h.sample(0,5,5);const [,p]=h.consume();assert(p<-.025)
})
test('Landscape ambos sentidos; giro físico de pantalla no salta',async()=>{
 const h=harness();await h.click(h.start);h.setState('play')
 h.sample(0,0,0)
 h.window.screen.orientation.angle=90
 h.sample(0,0,80);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,85);const [x,y]=h.consume();assert(Math.abs(x)<1e-8&&y<-.03)
 h.window.screen.orientation.angle=270
 h.sample(0,0,0);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,5);const [,opuesto]=h.consume();assert(opuesto>.03)
})
test('Wrap alpha, salto, ocultar, pausa y atraso no mueven cámara',async()=>{
 const h=harness();await h.click(h.start);h.setState('play')
 h.sample(359,75,0);h.sample(1,75,0)
 assert(Math.hypot(...h.consume())<.06)
 h.sample(120,0,0);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,0);h.sample(0,0,5,500);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,10)
 h.document.hidden=true;h.document.dispatch('visibilitychange');assert.deepEqual(h.consume(),[0,0])
 h.document.hidden=false;h.document.dispatch('visibilitychange');h.sample(0,0,50);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,0,52);h.setState('pause');assert.deepEqual(h.consume(),[0,0])
 h.sample(0,20,45);h.setState('play');h.sample(0,20,45);assert.deepEqual(h.consume(),[0,0])
 h.sample(0,20,50);h.window.dispatch('blur');assert.deepEqual(h.consume(),[0,0])
})
test('Cap de ráfagas y nulos; no deriva quieto',async()=>{
 const h=harness();await h.click(h.start);h.setState('play')
 h.sample(0,0,0)
 for(let i=1;i<=12;i++)h.sample(0,0,i*5)
 assert(Math.abs(h.consume()[0])<=.14)
 h.sample(0,0,60);assert.deepEqual(h.consume(),[0,0])
 h.sample(null,null,null);assert.deepEqual(h.consume(),[0,0])
})
