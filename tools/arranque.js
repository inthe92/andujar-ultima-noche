const {blocks,total,assets}=window.release
const statusNode=document.getElementById('status'),label=document.getElementById('label'),bar=document.getElementById('progress')
let loaded=0
async function loadBlock(file){
 if(!Object.hasOwn(blocks,file))return fetch(file)
 const parts=await Promise.all(Array.from({length:blocks[file]},async(_,i)=>{
   const part=file+'.'+i+'.bin'
   const response=await fetch(part+'?v='+assets[part])
   if(!response.ok)throw Error('Conexión interrumpida')
   const blob=await response.blob()
   loaded+=blob.size
   bar.value=Math.min(1,loaded/total)
   label.textContent=loaded>=total?'Encendiendo las hogueras…':'Cargando Andújar · '+Math.floor(loaded*100/total)+' %'
   return blob
 }))
 const stream=new Blob(parts).stream().pipeThrough(new DecompressionStream('gzip'))
 return new Response(stream,{headers:{'Content-Type':file.endsWith('wasm')?'application/wasm':'application/octet-stream'}})
}
async function boot(){
 if(!window.DecompressionStream||Engine.getMissingFeatures({threads:false}).length)throw Error('Abre el juego en un navegador reciente con WebGL 2.')
 const params=new URLSearchParams(location.search)
 const mode=window.duel?'dm':(window.equipo||window.playSolo)?'centro':['centro','travesia','plaza','descarga','policia'].find(name=>params.has(name))
 const args=mode?['--','--'+mode]:[]
 if(window.rescueMode)args.push("--vuelo")
 if(window.shelterMode)args.push("--refugio")
 if(window.playSolo)args.push("--solo")
 if(window.developerMode)args.push("--desarrollador")
 if(window.equipo)args.push("--coop")
 if(!window.equipo && mode==="centro" && params.has("visita"))args.push("--visita")
 if(args.includes("--visita") && params.has("espana"))args.push("--espana")
 const engine=new Engine({args,executable:'index',canvasResizePolicy:2,focusCanvas:true,gdextensionLibs:[],ensureCrossOriginIsolationHeaders:false})
 await engine.startGame()
 statusNode.remove()
 if(window.equipo)equipo.ready()

}
boot().catch(err=>{label.textContent=err.message;bar.hidden=true;document.getElementById('retry').hidden=false})
const gameSurface=document.getElementById('canvas')
gameSurface.addEventListener('pointerdown', e=>{
 if(!window.andujarMenu && e.pointerType==='mouse' && document.pointerLockElement!==gameSurface && gameSurface.requestPointerLock)
   gameSurface.requestPointerLock()?.catch(()=>{})
})
window.addEventListener('keydown',e=>{if((e.key==='Escape'||e.key==='p') && document.pointerLockElement)document.exitPointerLock()})
