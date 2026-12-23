// Ejecutar con Node 22 o superior tras exportar el juego.
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'
import {createHash} from 'node:crypto'
import {test} from 'node:test'

const read=name=>readFileSync(new URL('../../sitio/dist/'+name,import.meta.url))
const release=JSON.parse(read('version.json'))
const hash=bytes=>createHash('sha256').update(bytes).digest('hex')

function run(fault,{expireFirst=false,touch=false,safe=false,dpr=3}={}){
 const requests=new Map(),progress=[]
 let concurrent=0,peak=0,started=false
 const status={},label={},retry={hidden:true}
 const canvas={style:{},addEventListener(){}},listeners={}
 const elements={status,label,retry,canvas,
  progress:{set value(x){progress.push(x)}}}
 const window={release,playSolo:true,DecompressionStream,innerWidth:393,innerHeight:852,
  devicePixelRatio:dpr,matchMedia:()=>({matches:touch}),
  addEventListener(name,fn){listeners[name]=fn}}
 if(safe)elements.surface={getBoundingClientRect:()=>({width:window.innerWidth-(window.innerWidth>window.innerHeight?90:0),height:window.innerHeight})}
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
 const context={window,Engine,fetch,crypto,URLSearchParams,Response,ReadableStream,requestAnimationFrame:setImmediate,
  DecompressionStream,AbortController,document:{getElementById:id=>elements[id]},
  location:{search:''},clearTimeout,setTimeout(fn,ms){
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
   resolve({requests,progress,peak,started,label:label.textContent,canvas,window,listeners})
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
 assert.deepEqual([canvas.width,canvas.height],[1079,2340])
 window.innerWidth=852
 window.innerHeight=393
 listeners.resize()
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[2340,1079])
 assert.deepEqual(canvas.style,{width:'852px',height:'393px'})
 window.innerWidth=393
 window.innerHeight=659
 listeners.pageshow({persisted:true})
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[1080,1811])
})


test('La zona segura del móvil mantiene los controles lejos de la cámara y bordes',async()=>{
 const {window,canvas,listeners,started,label}=await run(()=>null,{touch:true,safe:true})
 assert.equal(started,true,label)
 assert.equal(window.arcadeTouchMode,true)
 window.innerWidth=852
 window.innerHeight=393
 listeners.resize()
 await new Promise(resolve=>setImmediate(resolve))
 assert.deepEqual([canvas.width,canvas.height],[2094,1080])
 assert.deepEqual(canvas.style,{width:'762px',height:'393px'})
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
