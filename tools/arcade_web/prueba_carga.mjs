// Ejecutar con Node 22 o superior tras exportar el juego.
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {createHash} from 'node:crypto'
import {test} from 'node:test'

const read=name=>readFileSync(new URL('../../sitio/dist/'+name,import.meta.url))
const release=JSON.parse(read('version.json'))
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')

function run(fault,{expireFirst=false,touch=false,safe=false,dpr=3,quality="",blockCache=null,quota=false}={}){
 const requests=new Map(),progress=[]
 let concurrent=0,peak=0,started=false
 const status={},label={},retry={hidden:true}
 const canvasEvents={},storage=new Map()
 const canvas={style:{},addEventListener(name,fn){canvasEvents[name]=fn}},listeners={}
 let geometry=null,observador=null
 const elements={status,label,retry,canvas,
  progress:{set value(x){progress.push(x)}}}
 const window={release,playSolo:true,DecompressionStream,innerWidth:393,innerHeight:852,
  devicePixelRatio:dpr,localStorage:{setItem(k,v){storage.set(k,v)}},matchMedia:()=>({matches:touch}),
  addEventListener(name,fn){listeners[name]=fn}}
 if(blockCache)window.caches={async open(){
  return {
   async match(url){return blockCache.has(url)?new Response(blockCache.get(url)):undefined},
   async put(url,response){if(quota)throw Error('QuotaExceededError');blockCache.set(url,Buffer.from(await response.arrayBuffer()))},
   async keys(){return [...blockCache.keys()].map(url=>({url}))},
   async delete(key){return blockCache.delete(typeof key==='string'?key:key.url)}
  }
 }}
 if(safe)elements.surface={getBoundingClientRect:()=>geometry??({width:window.innerWidth-(window.innerWidth>window.innerHeight?90:0),height:window.innerHeight})}
 const setGeometry=(width,height,notify=true)=>{geometry={width,height};if(notify)observador?.()}
 class Engine {
  constructor({args,canvasResizePolicy}){
   assert.equal(canvasResizePolicy,touch?0:2)
   assert.deepEqual([...args],touch?['--main-pack','index.pck','--','--tactil']:['--main-pack','index.pck'])
  }
  static getMissingFeatures(){return []}
  static async load(){
   const wasm=await context.loadWasm()
   assert.equal(hash(Buffer.from(await wasm.arrayBuffer())),hash(read('../../web/index.wasm')))
  }
  async init(){}
  async preloadFile(data,name){
   assert.equal(name,'index.pck')
   assert.equal(hash(Buffer.from(data)),hash(read('../../web/index.pck')))
  }
  async start(){started=true}
 }
 const fetch=async(url,{signal})=>{
  const name=url.split('?')[0],n=1+(requests.get(name)||0)
  requests.set(name,n)
  peak=Math.max(peak,++concurrent)
  try{
   await new Promise(resolve=>setImmediate(resolve))
   return await (fault(name,n,signal)??new Response(read(name)))
  }finally{concurrent--}
 }
 const context={T:s=>s,window,Engine,fetch,crypto,URL,URLSearchParams,Response,ReadableStream,requestAnimationFrame:setImmediate,ResizeObserver:class {constructor(fn){observador=fn}observe(){}},
  DecompressionStream,AbortController,document:{getElementById:id=>elements[id]},
  location:{href:'https://arcade.test/',search:quality?'?calidad='+quality:''},clearTimeout,setTimeout(fn,ms){
   if(expireFirst&&ms===45000){
    expireFirst=false
    return setTimeout(fn,5)
   }
   return setTimeout(fn,ms>=45000?ms:0)
  }}
 return new Promise((resolve,reject)=>{
  const timer=setTimeout(()=>reject(Error('Arranque bloqueado')),25000)
  function finish(){
   clearTimeout(timer)
   resolve({requests,progress,peak,started,label:label.textContent,canvas,window,listeners,canvasEvents,storage,setGeometry})
  }
  status.remove=finish
  Object.defineProperty(retry,'hidden',{set(value){if(!value)finish()}})
  runInNewContext(read('arranque.js').toString(),context)
 })
}

test('Recupera un corte, un bloque truncado y un error de servidor sin repetir los demás',async()=>{
 const broken=['index.wasm.0.bin','index.pck.1.bin','index.pck.4.bin']
 const result=await run((name,n)=>{
  if(n!==1)return
  if(name===broken[0])throw TypeError('Load failed')
  if(name===broken[1])return new Response(read(name).subarray(0,512))
  if(name===broken[2])return new Response(null,{status:503})
 })
 assert.equal(result.started,true,result.label)
 assert.equal(result.peak,2)
 for(const [name,n] of result.requests)assert.equal(n,broken.includes(name)?2:1,name)
 assert.equal(result.progress.at(-1),1)
 assert.ok(result.progress.every((v,i,p)=>v>0&&v<=1&&(!i||v>p[i-1])))
})

test('Cancela y vuelve a pedir un bloque que se queda sin respuesta',async()=>{
 const first='index.wasm.0.bin'
 const result=await run((name,n,signal)=>{
  if(name===first&&n===1)return new Promise((_,reject)=>{
   if(signal.aborted)reject(signal.reason)
   else signal.addEventListener('abort',()=>reject(signal.reason),{once:true})
  })
 },{expireFirst:true})
 assert.equal(result.started,true,result.label)
 assert.equal(result.requests.get(first),2)
 assert.equal(result.requests.get('index.wasm.1.bin'),1)
})

test('Muestra el bloque afectado y ofrece reintentar si persiste el fallo',async()=>{
 const result=await run(name=>{if(name==='index.wasm.1.bin')throw TypeError('Load failed')})
 assert.equal(result.started,false)
 assert.equal(result.requests.get('index.wasm.1.bin'),4)
 assert.match(result.label,/Motor · bloque 2\//)
})

test('El lienzo táctil respeta la pantalla al girar y al volver desde el historial',async()=>{
 const {window,canvas,listeners,started,label}=await run(()=>null,{touch:true})
 assert.equal(started,true,label)
 assert.deepEqual([canvas.width,canvas.height],[899,1950])
 window.innerWidth=852
 window.innerHeight=393
 listeners.resize()
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[1950,899])
 assert.deepEqual(canvas.style,{width:'100%',height:'100%'})
 window.innerWidth=393
 window.innerHeight=659
 listeners.pageshow({persisted:true})
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[900,1509])
})


test('La zona segura del móvil mantiene los controles lejos de la cámara y bordes',async()=>{
 const {window,canvas,listeners,started,label}=await run(()=>null,{touch:true,safe:true})
 assert.equal(started,true,label)
 assert.equal(window.arcadeTouchMode,true)
 window.innerWidth=852
 window.innerHeight=393
 listeners.resize()
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[1745,900])
 assert.deepEqual(canvas.style,{width:'100%',height:'100%'})
})

test('La resolución alta no supera los píxeles físicos en dispositivos de menor densidad',async()=>{
 const {window,canvas,listeners,started,label}=await run(()=>null,{touch:true,dpr:1.5})
 assert.equal(started,true,label)
 window.innerWidth=852
 window.innerHeight=393
 listeners.resize()
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[1278,590])
})

test('La resolución 1080p sigue disponible y 720p reduce la carga si se repite el fallo',async()=>{
 for(const [quality,expected] of [['1080',[1079,2340]],['720',[720,1560]]]){
  const result=await run(()=>null,{touch:true,quality})
  assert.equal(result.started,true,result.label)
  assert.deepEqual([result.canvas.width,result.canvas.height],expected)
 }
})
test('Evita realocar por reajustes pequeños y registra la pérdida del contexto localmente',async()=>{
 const {window,canvas,listeners,canvasEvents,storage}=await run(()=>null,{touch:true,safe:true})
 window.innerWidth=852;window.innerHeight=393
 listeners.resize();await new Promise(resolve=>setImmediate(resolve))
 const before=[canvas.width,canvas.height]
 window.innerHeight=395
 listeners.resize();await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],before)
 assert.equal(canvas.style.height,'100%')
 canvasEvents.webglcontextlost()
 listeners.pagehide()
 const diag=JSON.parse(storage.get('andujar.arcade.ultima-ejecucion'))
 assert.equal(diag.state,'webglcontextlost')
 assert.deepEqual([diag.width,diag.height],before)
})


test('Guarda sólo bloques verificados y reutiliza todos sin descargar de nuevo',async()=>{
 const saved=new Map()
 const stale='https://arcade.test/index.pck.0.bin?v=version-antigua'
 saved.set(stale,Buffer.from('obsoleto'))
 const start=await run(()=>null,{blockCache:saved})
 assert.equal(start.started,true,start.label)
 assert.equal(saved.has(stale),false)
 assert.equal(saved.size,Object.values(release.blocks).reduce((a,b)=>a+b,0))
 const second=await run(()=>{throw Error('No debe descargar ningún bloque')},{blockCache:saved})
 assert.equal(second.started,true,second.label)
 assert.equal(second.requests.size,0)
 assert.equal(second.progress.at(-1),1)
 // A damaged persistent entry must be deleted, verified and replaced.
 const block='index.pck.0.bin'
 const key='https://arcade.test/'+block+'?v='+release.assets[block]
 saved.set(key,Buffer.from('incompleto'))
 const third=await run(()=>null,{blockCache:saved})
 assert.equal(third.started,true,third.label)
 assert.deepEqual([...third.requests],[[block,1]])
 assert.equal(hash(saved.get(key)).slice(0,16),release.assets[block])
})

test('Sin cuota disponible se juega normalmente por red',async()=>{
 const saved=new Map()
 const result=await run(()=>null,{blockCache:saved,quota:true})
 assert.equal(result.started,true,result.label)
 assert.equal(saved.size,0)
 assert.equal(result.progress.at(-1),1)
})


test('Giros repetidos con safe-area tardía de Safari, sin segundo evento resize',async()=>{
 const {window,canvas,listeners,setGeometry,started}=await run(()=>null,{touch:true,safe:true})
 assert.equal(started,true)
 const frame=()=>new Promise(resolve=>setImmediate(resolve))
 for(const [w,h] of [[762,393],[393,852],[755,376],[393,659],[852,393],[393,852]]){
  // La notificación de giro llega antes de actualizar la geometría CSS.
  listeners.orientationchange();await frame()
  setGeometry(w,h,false)
  // El navegador no repite resize, pero efectivamente cambia el contenedor.
  setGeometry(w,h,true);await frame()
  assert.ok(Math.abs((canvas.width/canvas.height)/(w/h)-1)<.003)
  assert.deepEqual(canvas.style,{width:'100%',height:'100%'})
  assert.equal(canvas.width>=canvas.height,w>=h)
 }
})

test('Un ajuste pequeño que cambia la geometría no deforma la imagen',async()=>{
 const {canvas,setGeometry}=await run(()=>null,{touch:true,safe:true})
 setGeometry(762,393);await new Promise(resolve=>setImmediate(resolve))
 const first=[canvas.width,canvas.height]
 setGeometry(777,393);await new Promise(resolve=>setImmediate(resolve))
 assert.notDeepEqual([canvas.width,canvas.height],first)
 assert.ok(Math.abs(canvas.width/canvas.height/(777/393)-1)<.003)
 // Safari puede comunicar una superficie temporal 0x0: no rehacer WebGL.
 const before=[canvas.width,canvas.height]
 setGeometry(0,0);await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],before)
})


test('Diagnóstico local conserva la última oleada y entidades tras pérdida WebGL',async()=>{
 const {window,canvasEvents,storage}=await run(()=>null,{touch:true,safe:true})
 window.arcadeRuntimeDiagnostic.update(JSON.stringify({wave:7,alive:4,pending:12,entities:9,seconds:340,fps:56,textureMB:240,memoryMB:100,private:'omitido'}))
 canvasEvents.webglcontextlost()
 const diag=JSON.parse(storage.get('andujar.arcade.ultima-ejecucion'))
 assert.equal(diag.state,'webglcontextlost')
 assert.equal(diag.runtime.wave,7)
 assert.equal(diag.runtime.entities,9)
 assert.equal(diag.runtime.alive,4)
 assert.equal(diag.runtime.pending,12)
 assert.equal(diag.runtime.private,undefined)
})
