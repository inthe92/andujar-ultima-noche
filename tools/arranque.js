const {blocks,total,assets,sizes}=window.release
const statusNode=document.getElementById('status'),label=document.getElementById('label'),bar=document.getElementById('progress')
let loaded=0,failed=false
const stage=file=>file==='index.wasm'?'Motor':'Ciudad'
async function downloadPart(file,i){
 const name=file+'.'+i+'.bin', hash=assets[name]
 const part=stage(file)+' · bloque '+(i+1)+'/'+blocks[file]
 for(let attempt=0;attempt<4;attempt++){
  if(attempt){
   if(failed)return
   label.textContent=part+' · reintentando '+attempt+'/3…'
   await new Promise(resolve=>setTimeout(resolve,800*2**(attempt-1)))
  }
  if(failed)return
  const controller=new AbortController()
  const timer=setTimeout(()=>controller.abort(),45000)
  try{
   const url=name+'?v='+hash+(attempt?'&retry='+attempt:'')
   const response=await fetch(url,{signal:controller.signal,cache:attempt?'no-store':'default'})
   if(!response.ok)throw Error('HTTP '+response.status)
   const bytes=new Uint8Array(await response.arrayBuffer())
   const digest=await crypto.subtle.digest('SHA-256',bytes)
   const actual=Array.from(new Uint8Array(digest,0,8),b=>b.toString(16).padStart(2,'0')).join('')
   if(actual!==hash)throw Error('bloque incompleto o de otra versión')
   if(failed)return
   loaded+=bytes.length
   bar.value=loaded/total
   label.textContent=stage(file)+' · '+Math.floor(loaded*100/total)+' % de '+Math.ceil(total/1e6)+' MB'
   return bytes
  }catch(err){
   if(attempt===3){
    const reason=controller.signal.aborted?'tiempo agotado':err.message
    throw Error('No se pudo descargar '+part+' ('+reason+').')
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
 if(offset!==data.length)throw Error('Datos incompletos al descomprimir '+stage(file))
 return data.buffer
}

// Called by the exported Engine.load. Fetch the pack only once Godot is ready.
async function loadWasm(){
 return new Response(await unpack('index.wasm'),{headers:{'Content-Type':'application/wasm'}})
}

async function startEngine(engine){
 label.textContent='Descargando el motor…'
 await Engine.load('index')
 label.textContent='Preparando el motor…'
 let timer
 try{
  await Promise.race([engine.init('index'),new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(Error('El motor no pudo iniciarse en este navegador.')),90000)
  })])
 }finally{clearTimeout(timer)}
 label.textContent='Descargando la ciudad…'
 await engine.preloadFile(await unpack('index.pck'),'index.pck')
 label.textContent='Encendiendo las hogueras…'
 await engine.start()
}
// En pantallas táctiles el navegador escala el lienzo. Godot recibe la relación
// de aspecto real y traduce las coordenadas del rectángulo CSS a este búfer.
function fitTouchCanvas(canvas){
 const w=window.innerWidth,h=window.innerHeight
 if(!(w>0 && h>0))return
 const ratio=Math.min(window.devicePixelRatio||1,540/Math.min(w,h),1152/Math.max(w,h))
 const width=Math.max(1,Math.round(w*ratio)),height=Math.max(1,Math.round(h*ratio))
 if(canvas.width!==width)canvas.width=width
 if(canvas.height!==height)canvas.height=height
 canvas.style.width=w+'px'
 canvas.style.height=h+'px'
}
function configureSurface(){
 if(!window.matchMedia?.('(pointer: coarse)').matches && !('ontouchstart' in window))return 2
 const canvas=document.getElementById('canvas')
 let frame=0
 const resize=()=>{
  if(frame)return
  frame=requestAnimationFrame(()=>{frame=0;fitTouchCanvas(canvas)})
 }
 fitTouchCanvas(canvas)
 window.addEventListener('resize',resize)
 window.addEventListener('pageshow',resize)
 return 0
}
async function boot(){
 if(!window.DecompressionStream||Engine.getMissingFeatures({threads:false}).length)throw Error('Abre el juego en un navegador reciente con WebGL 2.')
 const params=new URLSearchParams(location.search)
 const mode=window.duel?'dm':(window.equipo||window.playSolo)?'centro':['centro','travesia','plaza','descarga','policia'].find(name=>params.has(name))
 const args=mode?['--','--'+mode]:[]
 if(window.rescueMode)args.push("--vuelo")
 if(window.shelterMode)args.push("--refugio")
 if(window.playSolo)args.push("--solo")
 if(window.storyMode)args.push("--historia")
 if(window.developerMode)args.push("--desarrollador")
 if(window.equipo)args.push("--coop")
 if(!window.equipo && mode==="centro" && params.has("visita"))args.push("--visita")
 if(args.includes("--visita") && ["fusilero","peregrino"].includes(params.get("visita")))args.push("--solo","--visita-"+params.get("visita"))
 if(args.includes("--visita") && params.has("espana"))args.push("--espana")
 if(params.has('modelos')&&!args.length){
  window.andujarMenu=true
  args.push('--','--modelos')
  if(params.get('modelos')==='tamborilero')args.push('--tamborilero')
 }
 const engine=new Engine({args:['--main-pack','index.pck',...args],executable:'index',canvasResizePolicy:configureSurface(),focusCanvas:true,gdextensionLibs:[],ensureCrossOriginIsolationHeaders:false})
 await startEngine(engine)
 statusNode.remove()
 if(window.equipo)equipo.ready()

}
boot().catch(err=>{
 failed=true
 label.textContent=err.message||'No se pudo iniciar el juego.'
 bar.hidden=true
 document.getElementById('retry').hidden=false
})
const gameSurface=document.getElementById('canvas')
gameSurface.addEventListener('pointerdown', e=>{
 if(!window.andujarMenu && e.pointerType==='mouse' && document.pointerLockElement!==gameSurface && gameSurface.requestPointerLock)
   gameSurface.requestPointerLock()?.catch(()=>{})
})
window.addEventListener('keydown',e=>{if((e.key==='Escape'||e.key==='p') && document.pointerLockElement)document.exitPointerLock()})
