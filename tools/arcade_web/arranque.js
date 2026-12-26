const {blocks,total,assets,sizes}=window.release
const statusNode=document.getElementById('status'),label=document.getElementById('label'),bar=document.getElementById('progress')
let loaded=0,failed=false
const stage=file=>T(file==='index.wasm'?'Motor':'Ciudad')
// Persistent, content-addressed blocks. A damaged or evicted entry is a
// cache miss; never trust it without the same SHA-256 check as the network.
let blockCache=null
const blockURL=(name,hash)=>new URL(name+'?v='+hash,location.href).href
async function openBlockCache(){
 try{
  if(!window.caches)return
  blockCache=await window.caches.open('andujar-arcade-bloques-v1')
  // Only game blocks in this dedicated cache. Keep unchanged blocks across
  // releases, remove stale versions to avoid unbounded storage growth.
  const current=new Set(Object.entries(assets).filter(([name])=>/^index\.(wasm|pck)\.\d+\.bin$/.test(name)).map(([name,hash])=>blockURL(name,hash)))
  for(const key of await blockCache.keys())if(!current.has(key.url))await blockCache.delete(key)
 }catch(_){blockCache=null}
}
async function verifiedBytes(response,hash){
 if(!response.ok)throw Error('HTTP '+response.status)
 const bytes=new Uint8Array(await response.arrayBuffer())
 const digest=await crypto.subtle.digest('SHA-256',bytes)
 const actual=Array.from(new Uint8Array(digest,0,8),b=>b.toString(16).padStart(2,'0')).join('')
 if(actual!==hash)throw Error(T('bloque incompleto o de otra versión'))
 return bytes
}
function countPart(file,bytes,local=false){
 if(failed)return
 loaded+=bytes.length
 bar.value=loaded/total
 label.textContent=stage(file)+' · '+T(local?'desde caché':'descargando')+' · '+Math.floor(loaded*100/total)+' % '+T('de')+' '+Math.ceil(total/1e6)+' MB'
 return bytes
}
async function downloadPart(file,i){
 const name=file+'.'+i+'.bin', hash=assets[name]
 const part=stage(file)+' · '+T('bloque')+' '+(i+1)+'/'+blocks[file]
 const key=blockCache?blockURL(name,hash):null
 if(blockCache){
  try{
   const saved=await blockCache.match(key)
   if(saved){
    try{return countPart(file,await verifiedBytes(saved,hash),true)}
    catch(_){await blockCache.delete(key)}
   }
  }catch(_){/* Safari may deny Cache Storage. Network remains available. */}
 }
 for(let attempt=0;attempt<4;attempt++){
  if(attempt){
   if(failed)return
   label.textContent=part+' · '+T('reintentando')+' '+attempt+'/3…'
   await new Promise(resolve=>setTimeout(resolve,800*2**(attempt-1)))
  }
  if(failed)return
  const controller=new AbortController()
  const timer=setTimeout(()=>controller.abort(),45000)
  try{
   const url=name+'?v='+hash+(attempt?'&retry='+attempt:'')
   const response=await fetch(url,{signal:controller.signal,cache:attempt?'no-store':'default'})
   const bytes=await verifiedBytes(response,hash)
   if(failed)return
   if(blockCache){
    try{await blockCache.put(key,new Response(bytes))}
    catch(_){/* Quota/private mode: don't block the game. */}
   }
   return countPart(file,bytes)
  }catch(err){
   if(attempt===3){
    const reason=controller.signal.aborted?T('tiempo agotado'):err.message
    throw Error(T('No se pudo descargar')+' '+part+' ('+reason+').')
   }
  }finally{clearTimeout(timer)}
 }
}

// Keep gzip order and feed the decoder two small blocks at a time. Avoid
// retaining a second, compressed copy of the complete game in a Blob.
async function unpack(file){
 const data=new Uint8Array(sizes[file])
 let next=0,offset=0
 const stream=new ReadableStream({
  async pull(controller){
   const batch=[downloadPart(file,next++)]
   if(next<blocks[file])batch.push(downloadPart(file,next++))
   for(const chunk of await Promise.all(batch))controller.enqueue(chunk)
   if(next>=blocks[file])controller.close()
  }
 })
 const reader=stream.pipeThrough(new DecompressionStream('gzip')).getReader()
 while(true){
  const {value,done}=await reader.read()
  if(done)break
  data.set(value,offset)
  offset+=value.length
 }
 if(offset!==data.length)throw Error(T('Datos incompletos al descomprimir')+' '+stage(file))
 return data.buffer
}

// Called by the exported Engine.load. Fetch the pack only once Godot is ready.
async function loadWasm(){
 return new Response(await unpack('index.wasm'),{headers:{'Content-Type':'application/wasm'}})
}

async function startEngine(engine){
 label.textContent=T('Descargando el motor…')
 await Engine.load('index')
 label.textContent=T('Preparando el motor…')
 let timer
 try{
  await Promise.race([engine.init('index'),new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(Error(T('El motor no pudo iniciarse en este navegador.'))),90000)
  })])
 }finally{clearTimeout(timer)}
 label.textContent=T('Descargando la ciudad…')
 await engine.preloadFile(await unpack('index.pck'),'index.pck')
 label.textContent=T('Encendiendo las hogueras…')
 await engine.start()
}
// Presupuesto alto predeterminado y enlaces de prueba; no cambia escritorio.
const quality=new URLSearchParams(location.search).get('calidad')
const maxShort=quality==='1080'?1080:quality==='720'?720:900
const maxLong=Math.round(maxShort*13/6)
const diagnosticKey='andujar.arcade.ultima-ejecucion'
let sessionStarted=false,contextLost=false,lastRuntime=null
function noteDiagnostic(state,canvas){
 // Sólo una marca local en esta pestaña; no hay telemetría ni envío.
 try{
  window.localStorage?.setItem(diagnosticKey,JSON.stringify({state,time:Date.now(),width:canvas.width,height:canvas.height,quality:maxShort,runtime:lastRuntime}))
 }catch(_){}
}
// Un pequeño diagnóstico local cada pocos segundos: sobrevive si el
// navegador recarga. No guarda datos personales ni realiza peticiones.
window.arcadeRuntimeDiagnostic={
 update(json){
  try{
   const data=JSON.parse(json)
   const clean={}
   for(const key of ['wave','alive','pending','entities','seconds','fps','textureMB','memoryMB']){
    const n=Number(data[key])
    if(Number.isFinite(n))clean[key]=Math.max(0,Math.min(10000000,Math.round(n)))
   }
   lastRuntime=clean
   if(sessionStarted&&!contextLost)noteDiagnostic('playing',document.getElementById('canvas'))
  }catch(_){}
 }
}
// En pantallas táctiles el navegador escala el lienzo. Godot recibe la relación
// de aspecto real y traduce las coordenadas del rectángulo CSS a este búfer.
function fitTouchCanvas(canvas){
 const surface=document.getElementById("surface")
 const rect=surface?.getBoundingClientRect?.()
 const w=rect?rect.width:window.innerWidth,h=rect?rect.height:window.innerHeight
 // Mantener CSS relativo al contenedor. iOS puede actualizar su rectángulo
 // después del evento de giro y no enviar otro resize de window.
 canvas.style.width='100%'
 canvas.style.height='100%'
 if(!(w>0 && h>0))return
 // No superar la densidad real; 900p por defecto mantiene un margen de GPU.
 const ratio=Math.min(window.devicePixelRatio||1,maxShort/Math.min(w,h),maxLong/Math.max(w,h))
 const width=Math.max(1,Math.round(w*ratio)),height=Math.max(1,Math.round(h*ratio))
 const currentWidth=canvas.width||0,currentHeight=canvas.height||0
 // No recrear los buffers WebGL por unos pocos píxeles de la barra de Safari.
 const aspectError=currentWidth>0&&currentHeight>0?Math.abs((width/height)/(currentWidth/currentHeight)-1):Infinity
 const sameOrientation=(width>=height)===(currentWidth>=currentHeight)
 const smallChange=sameOrientation&&aspectError<=.006&&currentWidth>0&&currentHeight>0&&Math.abs(width-currentWidth)<=currentWidth*.03&&Math.abs(height-currentHeight)<=currentHeight*.03
 if(!smallChange){
  if(currentWidth!==width)canvas.width=width
  if(currentHeight!==height)canvas.height=height
  if(sessionStarted&&!contextLost)noteDiagnostic('playing',canvas)
 }
}
function configureSurface(){
 const isTouch=!!(window.matchMedia?.('(pointer: coarse)')?.matches||('ontouchstart' in window)||((window.navigator?.maxTouchPoints||0)>0&&window.matchMedia?.('(hover: none)')?.matches))
 window.arcadeTouchMode=isTouch
 if(!isTouch)return 2
 document.documentElement?.classList?.add('arcade-touch')
 const canvas=document.getElementById('canvas')
 canvas.addEventListener('webglcontextlost',()=>{
  contextLost=true
  noteDiagnostic('webglcontextlost',canvas)
 })
 window.addEventListener('pagehide',()=>{
  if(sessionStarted&&!contextLost)noteDiagnostic('pagehide',canvas)
 })
 let frame=0,settleTimers=[]
 const resize=()=>{
  if(frame)return
  frame=requestAnimationFrame(()=>{frame=0;fitTouchCanvas(canvas)})
 }
 // Safari puede notificar orientación antes de resolver safe-area/viewport.
 // Observar la geometría final, y revalidar de forma acotada si llega tarde.
 const settle=()=>{
  resize()
  for(const timer of settleTimers)clearTimeout(timer)
  settleTimers=[80,240,600,1000].map(delay=>setTimeout(resize,delay))
 }
 fitTouchCanvas(canvas)
 window.addEventListener('resize',settle)
 window.addEventListener('orientationchange',settle)
 window.screen?.orientation?.addEventListener?.('change',settle)
 window.addEventListener('pageshow',settle)
 window.visualViewport?.addEventListener('resize',settle)
 window.visualViewport?.addEventListener('scroll',resize)
 document.addEventListener?.('visibilitychange',()=>{if(!document.hidden)settle()})
 const surface=document.getElementById('surface')
 if(surface&&typeof ResizeObserver!=='undefined'){
  const observer=new ResizeObserver(resize)
  observer.observe(surface)
 }
 return 0
}
async function boot(){
 if(!window.DecompressionStream||Engine.getMissingFeatures({threads:false}).length)throw Error(T('Abre el juego en un navegador reciente con WebGL 2.'))
 // Sin argumentos de usuario: la escena nativa selecciona la edición Arcade y su aviso.
 const resizePolicy=configureSurface()
 await openBlockCache()
 const args=['--main-pack','index.pck']
 if(window.arcadeTouchMode)args.push('--','--tactil')
 const engine=new Engine({args,executable:'index',canvas:document.getElementById('canvas'),canvasResizePolicy:resizePolicy,focusCanvas:true,gdextensionLibs:[],ensureCrossOriginIsolationHeaders:false})
 await startEngine(engine)
 sessionStarted=true
 if(window.arcadeTouchMode)noteDiagnostic('playing',document.getElementById('canvas'))
 statusNode.remove()
 document.getElementById('canvas').focus?.()
}
boot().catch(err=>{
 failed=true
 label.textContent=err.message||T('No se pudo iniciar el juego.')
 bar.hidden=true
 document.getElementById('retry').hidden=false
})
