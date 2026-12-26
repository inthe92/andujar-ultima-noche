// Portada: vídeos, archivo de jefes, arsenal y pestañas. Nada de esto queda en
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

 // Descargas: las de ordenador salen de esta misma web; la de Android, de la
 // última publicación de GitHub que la lleve. Lo que no exista no se enseña.
 // El botón grande ofrece la del aparato que visita la página.
 const APARATOS={
  windows:{archivo:'Andoomjar-Windows.zip',nombre:'Windows',pasos:'Descomprime el ZIP entero y abre Andoomjar.exe. Si Windows avisa: «Más información» y «Ejecutar de todas formas».'},
  linux:{archivo:'Andoomjar-Linux.zip',nombre:'Linux y Steam Deck',pasos:'Descomprime la carpeta y abre Andoomjar.x86_64. En Steam Deck, en modo Escritorio, ejecuta antes Instalar-en-Steam.sh.'},
  mac:{archivo:'Andoomjar-macOS.zip',nombre:'Mac',pasos:'Lleva Andoomjar a Aplicaciones y ábrelo. Si macOS lo bloquea: Ajustes del Sistema, Privacidad y seguridad, «Abrir igualmente».'},
  android:{archivo:'Andoomjar-Android.apk',nombre:'Android',pasos:'Abre el archivo descargado. Si Android lo pide, permite instalar aplicaciones desde tu navegador.'}}
 function aparato(){
  const ua=navigator.userAgent,s=navigator.userAgentData?.platform||'',dedos=navigator.maxTouchPoints>0
  if(/iPhone|iPad|iPod/.test(ua)||(/Macintosh/.test(ua)&&dedos))return 'ios' // el iPad dice que es un Mac
  if(/Android/.test(ua)||s==='Android')return 'android'
  if(/Windows/.test(ua))return 'windows'
  if(/Macintosh/.test(ua))return 'mac'
  if(/CrOS|SmartTV|SMART-TV|Tizen|Web0S/.test(ua))return ''
  // Un móvil Android en «vista de ordenador» dice que es Linux, pero sólo tiene dedos.
  if(/Linux/.test(ua))return dedos&&!matchMedia('(any-pointer: fine)').matches?'android':'linux'
  return ''
 }
 const mio=aparato(),suyo=APARATOS[mio],bajar=[...document.querySelectorAll('[data-bajar]')]
 const megas=n=>Math.round(n/1e6)+' MB'
 if(mio==='ios')$('gratis').textContent=T('En iPhone y iPad se juega aquí mismo, sin descargar nada. Gratis y sin registro.')
 const leer=(u,o)=>fetch(u,o).then(r=>r.ok?r.json():null).catch(()=>null)
 Promise.all([leer('descargas/indice.json',{cache:'no-store'}),leer('https://api.github.com/repos/inthe92/andujar-ultima-noche/releases?per_page=10',{headers:{Accept:'application/vnd.github+json'}})]).then(([web,lista])=>{
  if(!$('descargas'))return
  const subidos=(Array.isArray(lista)?lista:[]).filter(p=>!p.prerelease&&!p.draft).flatMap(p=>p.assets)
  let hay=0
  for(const a of document.querySelectorAll('[data-archivo]')){
   const n=a.dataset.archivo,w=web?.archivos?.[n],f=subidos.find(x=>x.name===n&&x.browser_download_url.startsWith('https://github.com/inthe92/andujar-ultima-noche/releases/'))
   if(!w&&!f&&!a.href){a.closest('li').remove();continue}
   const detalle=w||f?megas(w?w.bytes:f.size):T('beta 7, sin los mapas nuevos')
   hay++;if(w||f)a.href=w?'descargas/'+n:f.browser_download_url
   a.nextElementSibling.textContent+=', '+detalle
   if(suyo?.archivo!==n)continue
   a.closest('li').classList.add('tuya')
   for(const b of bajar){
    b.href=a.href;b.firstElementChild.textContent=T('Descargar para')+' '+T(suyo.nombre);b.lastElementChild.textContent=detalle;b.hidden=false
    b.onclick=()=>{$('pasos').textContent=T(suyo.pasos);$('pasos').hidden=false;$('gratis').hidden=true}
   }
  }
  if(hay){$('descargas').hidden=false;$('ir-descargas').hidden=false}
 })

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
  lienzo.className=jefe.oculta?'oculta':'';lienzo.setAttribute('aria-label',T(jefe.nombre))
  for(const [sel,k] of [['.sitio','sitio'],['h3','nombre'],['.texto','texto'],['.cierto','cierto']]){const n=ficha.querySelector(sel);n.textContent=T(jefe[k]||'');n.hidden=!jefe[k]}
  for(const b of caras.children)b.setAttribute('aria-pressed',String(b.dataset.id===id))
 }
 for(const j of JEFES){
  const b=document.createElement('button');b.type='button';b.dataset.id=j.id;b.title=T(j.nombre);b.setAttribute('aria-label',b.title)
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

 ;['Pistola','Escopeta','Escopeta doble','Fusil','Motosierra','Desbrozadora','Lanzacohetes','Ballesta','Lanzallamas','Puños berserk','Granada','Bomba infernal'].forEach((nombre,i)=>{
  const li=document.createElement('li'),f=document.createElement('i')
  f.style.backgroundPosition=(i%4)*100/3+'% '+Math.floor(i/4)*50+'%';li.append(f,T(nombre));$('armas').append(li)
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
  'Las almas de hielo se rompen a tiros.',
  'Tumbar a un jefe borra todas sus balas.',
  'Diez balas que te pasan rozando son media caja de munición.',
  tactil?'Doble toque en la palanca y esquivas.':'Con la X esquivas hacia donde corres.',
  'La lava va por el suelo. Salta.'
 ]
 window.portadaCargando=()=>{
  vigias.forEach(v=>v.disconnect());clearInterval(gesto)
  if(cine.open)cine.close()
  for(const v of document.querySelectorAll('#portada video')){v.pause();v.removeAttribute('src');v.load()}
  $('portada').remove();main.scrollTop=0
  for(const k in hojas)delete hojas[k]
  let n=Math.floor(Math.random()*CONSEJOS.length)
  const decir=()=>{const c=$('consejo');if(!c)return clearInterval(reloj);c.textContent=T(CONSEJOS[n++%CONSEJOS.length])}
  const reloj=setInterval(decir,5000);decir()
 }
})()
