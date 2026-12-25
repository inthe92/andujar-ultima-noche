// Portada: vídeos, archivo de jefes, balas y pestañas. Nada de esto queda en
// memoria al jugar: portadaCargando() la desmonta entera.
(function(){
 const $=id=>document.getElementById(id)
 const main=$('status'),quieto=matchMedia('(prefers-reduced-motion: reduce)').matches,ahorro=!!navigator.connection?.saveData
 const vigias=[]
 // Sólo se descarga y se mueve el vídeo que está a la vista.
 function video(el,src){
  if(quieto||ahorro){if(el.id==='partida')el.controls=true,el.src=src;return}
  const v=new IntersectionObserver(([e])=>{
   if(e.isIntersecting){if(!el.src)el.src=src;el.play().catch(()=>{})}else el.pause()
  },{root:main,threshold:.15})
  v.observe(el);vigias.push(v)
 }
 video($('fondo'),'medios/portada.mp4')
 video($('partida'),'medios/partida.mp4')

 const cine=$('cine'),pelicula=$('cine-video')
 $('ver-cinematica').onclick=()=>{
  if(!pelicula.src)pelicula.src='medios/cinematica.mp4'
  cine.showModal();$('fondo').pause();pelicula.currentTime=0;pelicula.play().catch(()=>{})
 }
 $('cerrar-cine').onclick=()=>cine.close()
 cine.onclick=e=>{if(e.target===cine)cine.close()}
 cine.onclose=()=>{pelicula.pause();if(!quieto&&!ahorro)$('fondo').play().catch(()=>{})}
 pelicula.onended=()=>cine.close()

 // Textos del archivo del juego (noche/arcade/archivo_leyendas.gd).
 const JEFES=[
  {"id": "olivo", "nombre": "El Bandolero del Olivo", "sitio": "Olivo de La Higuera", "texto": "Bajo este olivo, junto a una fuente, se veían una joven y un bandolero. Él llegaba antes y esperaba en el hueco del tronco hasta estar seguro de que no había peligro. Un día los descubrieron. A él lo ajusticiaron, y ahí se acabó la historia de los dos.", "cierto": "El árbol existe: tiene más de 500 años y procede de un cortijo de La Higuera."},
  {"id": "bruja", "nombre": "La Bruja de Andújar", "sitio": "Camino de Sierra Morena", "texto": "«De Andújar, hombres granujas y mujeres brujas», dice el refrán. Contaban que en las noches de San Andrés se las oía volar hacia Sierra Morena cantando: «Cuatro somos de Andújar, tres de la Higuera y la que toca el pandero de Villanueva».", "cierto": "El refrán y la copla son populares. Esta bruja no tiene nombre: es invención del juego."},
  {"id": "compania", "nombre": "La Santa Compaña", "sitio": "Altozano de Santiago", "texto": "Una fila de ánimas con velas recorre la noche. Delante va quien carga con la cruz y el caldero, condenado a guiarlas. En Andújar esa procesión se cuenta junto al crucero del Altozano de Santiago. Si la ves pasar, no te quedes en medio.", "cierto": "La Santa Compaña es gallega. A este crucero la unen las visitas nocturnas de Andújar."},
  {"id": "nodriza", "nombre": "La Nodriza de la Casa Cuna", "sitio": "Antigua Casa Cuna", "texto": "En la Casa Cuna se criaba a los niños abandonados de Andújar. Las rutas nocturnas hablan de apariciones en el viejo hospital y de fantasmas de niños que nunca se fueron.", "cierto": "La casa existió y su portada lleva la fecha de 1710. La Nodriza es invención del juego; los niños sólo dejan sus huellas."},
  {"id": "serpiente", "nombre": "La Serpiente de la Judería", "sitio": "Calle Serpiente · siglo XIII", "texto": "El rico mercader Leví no quería que su hija Rebeca se casara con Juan Robledo, un caballero cristiano. Escondió una serpiente en un sótano para librarse de él. Juan mató a la bestia, se casó con Rebeca y la calle se quedó con el nombre.", "cierto": "Es una leyenda local. Carlos de Torres Laguna la recogió por escrito en 1966."},
  {"id": "atlante", "nombre": "Los Atlantes de Don Gome", "sitio": "Palacio de los Niños de Don Gome", "texto": "Don Gome perdió el favor del rey Pedro I, que mandó cerrar la puerta de su palacio. Sus hijos juraron que, si su padre no había vuelto a entrar por ella, nadie lo haría. Dos atlantes de piedra guardan la promesa.", "cierto": "El propio Ayuntamiento avisa de que no hay nada cierto. El palacio, eso sí, puedes verlo."},
  {"id": "decapitado", "nombre": "El Decapitado y Egilona", "sitio": "Antiguo alcázar musulmán", "texto": "Abdelazis, hijo de Muza, se enamoró de Egilona y renunció a su religión para casarse con ella. Los suyos no se lo perdonaron y le cortaron la cabeza. Egilona murió de pena poco después.", "cierto": "Los dos existieron. Un lienzo de azulejos junto al alcázar cuenta la leyenda; otra versión lleva la muerte de él a Sevilla."},
  {"id": "comediante", "nombre": "El Comediante Apestado", "sitio": "Casa de Comedias · 1680", "texto": "Sor Lucía Yáñez, superiora de las Trinitarias, tuvo visiones de muerte. Poco después, en 1680, la epidemia entró en Andújar. Echaron la culpa a los comediantes, cerraron su teatro y dicen que allí no volvió a representarse nada.", "cierto": "El edificio es hoy el Ayuntamiento. Aún se cumple cada año la promesa de ir en procesión a la Inmaculada."},
  {"id": "virgen_noche", "nombre": "¿?", "sitio": "San Miguel, oleada veinte", "texto": "De ella no se cuenta nada, porque nadie ha vuelto. Si llegas, ya la conocerás.", "cierto": "Es invención del juego.", "oculta": true}
 ]
 const lienzo=$('figura'),pincel=lienzo.getContext('2d'),ficha=$('ficha'),caras=$('caras')
 const hojas={}
 let jefe=null,vista=0,gesto=0
 function pintar(celda=vista){
  const h=hojas[jefe.id]
  if(!h?.complete||!h.naturalWidth)return
  const w=h.naturalWidth/12
  if(lienzo.width!==w||lienzo.height!==h.naturalHeight){lienzo.width=w;lienzo.height=h.naturalHeight}
  pincel.clearRect(0,0,w,h.naturalHeight)
  pincel.drawImage(h,celda*w,0,w,h.naturalHeight,0,0,w,h.naturalHeight)
 }
 function girar(n){clearInterval(gesto);vista=(vista+n+8)%8;pintar()}
 function elegir(id){
  jefe=JEFES.find(j=>j.id===id);vista=0;clearInterval(gesto)
  if(!hojas[id]){hojas[id]=new Image();hojas[id].onload=()=>{if(jefe.id===id)pintar()};hojas[id].src='medios/jefe-'+id+'.webp'}
  pincel.clearRect(0,0,lienzo.width,lienzo.height);pintar()
  lienzo.className=jefe.oculta?'oculta':'';lienzo.setAttribute('aria-label',jefe.nombre)
  for(const [sel,k] of [['.sitio','sitio'],['h3','nombre'],['.texto','texto'],['.cierto','cierto']]){const n=ficha.querySelector(sel);n.textContent=jefe[k]||'';n.hidden=!jefe[k]}
  for(const b of caras.children)b.setAttribute('aria-pressed',String(b.dataset.id===id))
 }
 for(const j of JEFES){
  const b=document.createElement('button');b.type='button';b.dataset.id=j.id;b.title=j.nombre;b.setAttribute('aria-label',j.nombre)
  if(j.oculta)b.className='oculta'
  const i=new Image(112,112);i.loading='lazy';i.alt='';i.src='medios/cara-'+j.id+'.webp';b.append(i)
  b.onclick=()=>elegir(j.id);caras.append(b)
 }
 $('girar-izq').onclick=()=>girar(1)
 $('atacar').onclick=()=>{
  clearInterval(gesto);let n=0;vista=0
  gesto=setInterval(()=>{if(n<4)pintar(8+n++);else{clearInterval(gesto);pintar()}},170)
 }
 let desde=null
 lienzo.onpointerdown=e=>{desde=e.clientX;lienzo.setPointerCapture(e.pointerId)}
 lienzo.onpointermove=e=>{
  if(desde===null)return
  const pasos=Math.trunc((e.clientX-desde)/34)
  if(pasos){girar(-pasos);desde+=pasos*34}
 }
 lienzo.onpointerup=lienzo.onpointercancel=()=>{desde=null}
 lienzo.onkeydown=e=>{if(e.key==='ArrowLeft'||e.key==='ArrowRight'){girar(e.key==='ArrowLeft'?1:-1);e.preventDefault()}}
 // La primera hoja se pide al acercarse a la sección.
 const cerca=new IntersectionObserver(([e])=>{if(e.isIntersecting){elegir(JEFES[Math.floor(Math.random()*8)].id);cerca.disconnect()}},{root:main,rootMargin:'600px'})
 cerca.observe($('leyendas'));vigias.push(cerca)

 // Las cuatro balas, con la silueta de cada una dentro del juego.
 const TONOS=[['#7a2a06','#ff9a1e','#fff3c0'],['#3c0a5e','#b32cf0','#f6e6ff'],['#063a66','#27a8ff','#e2f8ff'],['#5a0505','#ff3020','#ffd9c8']]
 const FORMA=[
  (x,y)=>Math.hypot(x,y)+Math.cos(Math.atan2(y,x)*8)*.55,
  (x,y)=>Math.hypot(x,y)+Math.cos(Math.atan2(y,x)*4+.8)*.8,
  (x,y)=>(Math.abs(x)+Math.abs(y))*.88,
  (x,y)=>Math.hypot(x*.92,y*1.75)
 ]
 for(const c of document.querySelectorAll('[data-bala]')){
  const k=+c.dataset.bala,p=c.getContext('2d')
  for(let y=-8;y<=8;y++)for(let x=-8;x<=8;x++){
   const r=FORMA[k](x,y)
   const tono=k===2?(r>7.2?null:r>5.6?0:r>3.9?1:r>2.2?0:2):r>7.7?null:r>6.2?0:r>3.5?1:2
   if(tono===null)continue
   p.fillStyle=TONOS[k][tono];p.fillRect(x+8,y+8,1,1)
  }
 }

 ;['Pistola','Escopeta','Escopeta doble','Fusil','Motosierra','Desbrozadora','Lanzacohetes','Ballesta','Lanzallamas','Puños berserk','Granada','Bomba infernal'].forEach((nombre,i)=>{
  const li=document.createElement('li'),f=document.createElement('i')
  f.style.backgroundPosition=(i%4)*100/3+'% '+Math.floor(i/4)*50+'%';li.append(f,nombre);$('armas').append(li)
 })

 const pestanas=[...document.querySelectorAll('[role=tab]')]
 function pestana(t,foco){
  for(const x of pestanas){const si=x===t;x.setAttribute('aria-selected',String(si));x.tabIndex=si?0:-1;$(x.getAttribute('aria-controls')).hidden=!si}
  if(foco)t.focus()
 }
 pestanas.forEach((t,i)=>{
  t.onclick=()=>pestana(t)
  t.onkeydown=e=>{const d=e.key==='ArrowRight'?1:e.key==='ArrowLeft'?-1:0;if(d)pestana(pestanas[(i+d+pestanas.length)%pestanas.length],true)}
 })
 const tactil=matchMedia('(pointer: coarse)').matches
 if(tactil)pestana($('p-movil'))

 const CONSEJOS=[
  'Las balas azules se rompen a tiros.',
  'Tumbar a un jefe borra todas sus balas.',
  'Diez balas que te pasan rozando son media caja de munición.',
  tactil?'Doble toque en la palanca y esquivas.':'Con la X esquivas hacia donde corres.',
  'Las ondas rojas van por el suelo. Salta.'
 ]
 window.portadaCargando=()=>{
  vigias.forEach(v=>v.disconnect());clearInterval(gesto)
  if(cine.open)cine.close()
  for(const v of document.querySelectorAll('#portada video')){v.pause();v.removeAttribute('src');v.load()}
  $('portada').remove();main.scrollTop=0
  for(const k in hojas)delete hojas[k]
  let n=Math.floor(Math.random()*CONSEJOS.length)
  const decir=()=>{const c=$('consejo');if(!c)return clearInterval(reloj);c.textContent=CONSEJOS[n++%CONSEJOS.length]}
  const reloj=setInterval(decir,5000);decir()
 }
})()
