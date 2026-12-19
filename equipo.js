(()=>{
 const code=location.hash.replace(/^#(sala=)?/ ,"").split(":")[0],host=!code
 const panel=document.createElement('main')
 panel.id='sala'
 panel.innerHTML=`<section><h1>ANDÚJAR</h1><h2>${window.duel?'Las tres campanas · Deathmatch':'Último vuelo · Coop'}</h2><p id="aviso" role="status">Conectando…</p>
 <label>Tu nombre <input id="nickname" maxlength="16" placeholder="Jugador" autocomplete="nickname"></label>
 <div id="invite" hidden><canvas id="qr" aria-label="Escanea para entrar en la sala"></canvas><input readonly aria-label="Enlace de invitación"><button id="copy">Copiar enlace</button> <a id="whatsapp" target="_blank" rel="noopener noreferrer">WhatsApp ↗</a></div>
 <p id="equipo"></p><p id="roster"></p><button id="start" hidden>${window.duel?'Iniciar combate':'Iniciar misión'}</button>
 <p><a href="./">Volver al menú</a> · <a href="?${window.duel?'dm':'coop'}">Crear otra sala</a></p></section>`
 panel.hidden=true
 document.body.append(panel)
 const el=id=>panel.querySelector('#'+id),say=t=>el('aviso').textContent=t
 const members=new Map(),commands=new Map()
 let peer,server,id=host?1:0,started=false,latest='',closed=false
 const send=(c,data)=>{if(c?.open && c.dataChannel.bufferedAmount<16384)c.send(data)}
 const nick=el('nickname'),names={}
 const clean=s=>String(s).replace(/[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]/g,'').trim().slice(0,16)
 const nameFor=i=>names[i]||'Jugador '+i
 try{nick.value=clean(localStorage.getItem('andujar.nick')||'')}catch{}
 names[1]=host?clean(nick.value):''
 nick.oninput=()=>{
  const value=clean(nick.value)
  try{localStorage.setItem('andujar.nick',value)}catch{}
  if(host){names[1]=value;count(members.size+1)}
  else if(id)send(server,{nick:value})
 }
 function invitation(url){
  el('whatsapp').href='https://wa.me/?text='+encodeURIComponent('Entra en mi sala de Andújar · Última noche '+url)
  const qr=qrcode(0,'M')
  qr.addData(url);qr.make()
  const n=qr.getModuleCount(),canvas=el('qr')
  canvas.width=canvas.height=(n+8)*6
  const ctx=canvas.getContext('2d')
  ctx.fillStyle='#fff';ctx.fillRect(0,0,canvas.width,canvas.height)
  ctx.fillStyle='#000'
  for(let y=0;y<n;y++)for(let x=0;x<n;x++)if(qr.isDark(y,x))ctx.fillRect((x+4)*6,(y+4)*6,6,6)
 }
 function end(reason){
  if(closed)return
  closed=true
  peer?.destroy()
  document.exitPointerLock?.()
  panel.hidden=false
  el('invite').hidden=el('start').hidden=true
  el('roster').textContent=el('equipo').textContent=''
  say(reason)
 }
 function count(n){
  el('equipo').textContent=n+' / 4 jugadores'
  el('roster').textContent=Object.keys(names).map(i=>i+' · '+nameFor(i)+(i==id?' (tú)':'')).join('   /   ')
  if(host){
   el('start').disabled=n<2
   for(const c of members.values())send(c,{count:n,names})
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
 const input=el('invite').querySelector('input')
 input.onclick=()=>input.select()
 el('copy').onclick=async()=>{
  try{await navigator.clipboard.writeText(input.value);say('Enlace copiado. Envíalo a tus compañeros.')}
  catch{input.select();say('Copia el enlace seleccionado.')}
 }
 function accept(c){
  c.on('open',()=>{
   const slot=[2,3,4].find(n=>!members.has(n))
   if(!slot){send(c,{full:true});setTimeout(()=>c.close(),500);return}
   members.set(slot,c);names[slot]=''
   send(c,{slot,start:started})
   count(members.size+1)
   c.on('data',v=>{
    if(members.get(slot)!==c)return
    if(typeof v?.nick==='string'&&v.nick.length<=16){names[slot]=clean(v.nick);count(members.size+1);return}
    if(!started||!Array.isArray(v)||v.length!==9||!v.every(Number.isFinite))return
    const prev=commands.get(slot)
    if(prev)v[5]=v[5]||prev[5]
    commands.set(slot,v)
   })
   const remove=()=>{
    if(members.get(slot)!==c)return
    delete names[slot];members.delete(slot);commands.delete(slot);count(members.size+1)
   }
   c.on('close',remove);c.on('error',remove)
  })
 }
 function connect(){
  server=peer.connect(code,{serialization:'json',reliable:false})
  server.on('data',v=>{
   if(v?.full)return end('La sala ya tiene cuatro jugadores.')
   if([2,3,4].includes(v?.slot)){id=v.slot;send(server,{nick:clean(nick.value)});say('Dentro de la sala. Esperando al anfitrión…')}
   if(v?.count&&v.names){
    for(const i of [1,2,3,4]){
     if(typeof v.names[i]==='string')names[i]=clean(v.names[i])
     else delete names[i]
    }
    count(v.count)
   }
   if(v?.start&&id)play()
   if(typeof v==='string'&&v.length<2048)latest=v
  })
  server.on('close',()=>end('El anfitrión ha cerrado la sala.'))
  server.on('error',()=>end('Se perdió la conexión con la sala.'))
  setTimeout(()=>{if(!id)end('No se pudo conectar. Comprueba el enlace o prueba otra red.')},20000)
 }
 window.equipo={
  nameFor,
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
    input.value=location.origin+location.pathname+'#sala='+key+(window.duel?':dm':':vuelo')
    invitation(input.value)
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
