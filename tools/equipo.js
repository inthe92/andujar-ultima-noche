(()=>{
 const code=location.hash.replace(/^#(sala=)?/ ,"").split(":")[0],host=!code
 const panel=document.createElement('main')
 panel.id='sala'
 panel.innerHTML=`<section><h1>ANDÚJAR</h1><h2>Cooperativo · ${window.rescueMode?'Último vuelo':'Las tres campanas'}</h2><p id="aviso" role="status">Conectando…</p>
 <div id="invite" hidden><input readonly aria-label="Enlace de invitación"><button id="copy">Copiar enlace</button></div>
 <p id="equipo"></p><button id="start" hidden>Iniciar misión</button>
 <p><a href="./">Volver al menú</a> · <a href="?coop${window.rescueMode?'&vuelo':''}">Crear otra sala</a></p></section>`
 panel.hidden=true
 document.body.append(panel)
 const el=id=>panel.querySelector('#'+id),say=t=>el('aviso').textContent=t
 const members=new Map(),commands=new Map()
 let peer,server,id=host?1:0,started=false,latest='',closed=false
 const send=(c,data)=>{if(c?.open && c.dataChannel.bufferedAmount<16384)c.send(data)}
 function end(reason){
  if(closed)return
  closed=true
  peer?.destroy()
  document.exitPointerLock?.()
  panel.hidden=false
  el('invite').hidden=el('start').hidden=true
  el('equipo').textContent=''
  say(reason)
 }
 function count(n){
  el('equipo').textContent=n+' / 4 jugadores'
  if(host){
   el('start').disabled=n<2
   for(const c of members.values())send(c,{count:n})
  }
 }
 function play(){
  started=true
  panel.hidden=true
  document.querySelector('canvas').focus()
 }
 el('start').onclick=()=>{
  if(!host||!members.size)return
  play()
  for(const c of members.values())send(c,{start:true})
 }
 const input=panel.querySelector('input')
 input.onclick=()=>input.select()
 el('copy').onclick=async()=>{
  try{await navigator.clipboard.writeText(input.value);say('Enlace copiado. Envíalo a tus compañeros.')}
  catch{input.select();say('Copia el enlace seleccionado.')}
 }
 function accept(c){
  c.on('open',()=>{
   const slot=[2,3,4].find(n=>!members.has(n))
   if(!slot){send(c,{full:true});setTimeout(()=>c.close(),500);return}
   members.set(slot,c)
   send(c,{slot,start:started})
   count(members.size+1)
   c.on('data',v=>{
    if(!started||!Array.isArray(v)||v.length!==9||!v.every(Number.isFinite))return
    const prev=commands.get(slot)
    if(prev)v[5]=v[5]||prev[5]
    commands.set(slot,v)
   })
   const remove=()=>{
    if(members.get(slot)!==c)return
    members.delete(slot);commands.delete(slot);count(members.size+1)
   }
   c.on('close',remove);c.on('error',remove)
  })
 }
 function connect(){
  server=peer.connect(code,{serialization:'json',reliable:false})
  server.on('data',v=>{
   if(v?.full)return end('La sala ya tiene cuatro jugadores.')
   if([2,3,4].includes(v?.slot)){id=v.slot;say('Dentro de la sala. Esperando al anfitrión…')}
   if(v?.count)count(v.count)
   if(v?.start&&id)play()
   if(typeof v==='string'&&v.length<2048)latest=v
  })
  server.on('close',()=>end('El anfitrión ha cerrado la sala.'))
  server.on('error',()=>end('Se perdió la conexión con la sala.'))
  setTimeout(()=>{if(!id)end('No se pudo conectar. Comprueba el enlace o prueba otra red.')},20000)
 }
 window.equipo={
  ready(){
   panel.hidden=false
   if(!window.Peer)return end('No se ha podido cargar el cooperativo.')
   peer=new Peer(undefined,{config:{iceServers:[{urls:'stun:stun.l.google.com:19302'}]}})
   peer.on('error',err=>{
    if(!started&&(!host||!peer.id))end(err.type==='peer-unavailable'?'La sala ya no está disponible.':'No se pudo establecer la conexión.')
   })
   peer.on('connection',c=>host?accept(c):c.close())
   peer.on('open',key=>{
    if(!host)return connect()
    input.value=location.origin+location.pathname+'#sala='+key+(window.rescueMode?':vuelo':'')
    el('invite').hidden=el('start').hidden=false
    count(1);say('Comparte el enlace con hasta tres compañeros.')
   })
   setTimeout(()=>{if(!peer.id)end('No se pudo abrir la sala. Vuelve a intentarlo.')},20000)
  },
  slot(){return closed?-1:started?id:0},
  poll(){const v=JSON.stringify([[...members.keys()],[...commands]]);commands.clear();return v},
  push(v){for(const c of members.values())send(c,v)},
  receive(){const v=latest;latest='';return v},
  input(v){send(server,JSON.parse(v))}
 }
 window.addEventListener('pagehide',()=>peer?.destroy())
})()
