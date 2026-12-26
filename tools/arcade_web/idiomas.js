// La página se escribe en español. Con el navegador en otro idioma, o si se
// elige EN, se cambia cada texto por el de esta tabla antes de pintarla.
// El juego lee window.idioma al arrancar (noche/idioma/idioma.gd).
(function(){
 const CLAVE='andoomjar.idioma'
 let guardado=null
 try{guardado=localStorage.getItem(CLAVE)}catch(_){}
 const pedido=new URLSearchParams(location.search).get('lang')
 const casa=/^(es|ca|gl|eu|ast)\b/i.test(navigator.language||'es')
 const idioma=[pedido,guardado].find(x=>x==='es'||x==='en')||(casa?'es':'en')
 const EN={
  'Andoomjar · Una romería infernal':'Andoomjar · A hellish pilgrimage',
  'Roguelike de disparos gratis en el navegador. Veinte oleadas de demonios y las leyendas de Andújar convertidas en jefes.':'A free roguelike shooter in your browser. Twenty waves of demons, with the legends of Andújar as bosses.',
  'Activar giroscopio':'Turn on gyroscope','Secciones':'Sections','El juego':'The game','Leyendas':'Legends','Arsenal':'Arsenal','Controles':'Controls','Descargas':'Downloads','Jugar':'Play','Idioma':'Language',
  'Roguelike de disparos':'Roguelike shooter',
  'Veinte oleadas de demonios en las calles de Andújar.':'Twenty waves of demons in the streets of Andújar, Spain.',
  'Ver la cinemática':'Watch the cinematic','Gratis y sin registro. En el móvil, en vertical o en horizontal.':'Free, no sign-up. On your phone, play upright or sideways.',
  'El juego en marcha contra varios jefes':'Gameplay against several bosses','Grabado dentro del juego.':'Captured in the game.',
  'Es un roguelike: ninguna partida sale igual.':'It’s a roguelike: no two runs are the same.',
  'Aguanta veinte oleadas':'Survive twenty waves','Empiezas en la Plaza de España con una pistola. Vienen a por ti por Ollerías, por el Arco de Correos y por San Miguel.':'You start in Plaza de España with a pistol. They come for you from Calle Ollerías, through the post office arch and from San Miguel church.',
  'Cada oleada termina con un jefe. Si lo tumbas, eliges una mejora entre las que te toquen y se suma a las que ya llevas: balas que persiguen, que explotan, que rebotan. Al final no reconoces ni tu escopeta.':'Every wave ends with a boss. Bring it down and you pick one of the upgrades you’re dealt. They stack: bullets that hunt, explode and ricochet. By the end you won’t recognise your own shotgun.',
  '¿Te matan? Pierdes las mejoras y empiezas de cero. Pero los créditos se gastan en la taberna, y eso ya no te lo quita nadie.':'Killed? You lose your upgrades and start over. But the credits you spend at the tavern are yours to keep.',
  'Origen':'Origins','El Santuario de la Virgen de la Cabeza en el juego, rodeado de fuego':'The Sanctuary of the Virgen de la Cabeza in the game, surrounded by fire',
  'De dónde sale todo esto':'Where all this comes from',
  'Andújar existe y su romería también. El infierno lo hemos puesto nosotros.':'Andújar is real, and so is its pilgrimage. We added the hell.',
  'Una ciudad de verdad':'A real town',
  'Andújar está en Jaén, a orillas del Guadalquivir. La Plaza de España, los tejados, el puente romano y la iglesia de San Miguel del juego parten de los suyos.':'Andújar is in Jaén, in the south of Spain, on the banks of the Guadalquivir. The game’s Plaza de España, rooftops, Roman bridge and San Miguel church are based on the real ones.',
  'Una romería de siglos':'A centuries-old pilgrimage',
  'Cada último fin de semana de abril, miles de romeros suben por Sierra Morena, a pie, a caballo y en carreta, hasta el Santuario de la Virgen de la Cabeza. La tradición la hace nacer en 1227, cuando la Virgen se apareció a un pastor.':'Every last weekend of April, thousands of pilgrims climb through Sierra Morena on foot, on horseback and in wagons to the Sanctuary of the Virgen de la Cabeza. Tradition dates it to 1227, when the Virgin appeared to a shepherd.',
  'Leyendas que aún se cuentan':'Legends people still tell',
  'Los jefes salen de las historias del pueblo: una bruja, una serpiente en un sótano, dos gigantes de piedra que guardan una puerta. Cada uno lleva apuntado qué hay de cierto.':'The bosses come from local stories: a witch, a serpent in a cellar, two stone giants guarding a door. Each one comes with a note on how much of it is true.',
  'Un roguelike con alma de Doom':'A roguelike with the soul of Doom',
  'Se juega como los de antes: rápido, sin cubrirte y con la escopeta por delante. Las mejoras salen al azar y se combinan entre ellas, así que cada partida acaba siendo otra.':'It plays like the old ones: fast, no cover, shotgun first. Upgrades are random and combine with each other, so every run turns into something else.',
  'Es ficción y humor negro. Ningún demonio del juego representa a la Virgen de la Cabeza ni a quienes van a verla.':'It is fiction and dark humour. No demon in the game represents the Virgen de la Cabeza or the people who go to see her.',
  'Las leyendas de Andújar quieren matarte':'The legends of Andújar want you dead','Los jefes salen de historias que se cuentan aquí. Elige uno y arrástralo para verlo por todos lados.':'The bosses come from stories people tell here. Pick one and drag it to see it from every side.',
  'Girar a la izquierda':'Turn left','Girar':'Turn','Que ataque':'Attack','Jefes':'Bosses',
  'Aprende lo que te tiran':'Learn what they throw at you','Un aro de espinas se cierra sobre el jefe y suelta la lluvia. De cada cosa se sale de una manera.':'A ring of thorns closes in on the boss and the storm breaks. There is a way out of each attack.',
  'Calaveras':'Skulls','Cuélate entre ellas.':'Slip between them.','Ojos':'Eyes','Te siguen un momento. Esquiva tarde.':'They follow you for a moment. Dodge late.','Almas de hielo':'Ice souls','Rómpelas a tiros.':'Shoot them to pieces.','Ola de lava':'Lava wave','Va por el suelo. Salta.':'It hugs the ground. Jump.',
  'Rodar las atraviesa todas. Y si te pasan rozando, mejor: cada diez roces te dan munición.':'Rolling takes you through all of them. Near misses are even better: every ten give you ammo.',
  'Lo que había en el cobertizo':'What was in the shed','Y lo que ha subido del infierno.':'And what came up from hell.',
  'Pistola':'Pistol','Escopeta':'Shotgun','Escopeta doble':'Super shotgun','Fusil':'Rifle','Motosierra':'Chainsaw','Desbrozadora':'Brushcutter','Lanzacohetes':'Rocket launcher','Ballesta':'Crossbow','Lanzallamas':'Flamethrower','Puños berserk':'Berserk fists','Granada':'Grenade','Bomba infernal':'Hell bomb',
  'Cómo juegas':'How you play','Teclado y ratón':'Keyboard and mouse','Móvil':'Phone','Mando':'Gamepad','Moverte':'Move','Ratón':'Mouse','Apuntar y disparar':'Aim and fire','Espacio':'Space','Saltar':'Jump','Esquivar hacia donde corres':'Dodge the way you’re running','Patada y remate':'Kick and finisher','Escudo':'Shield','Recargar':'Reload','1 a 8':'1 to 8','Elegir arma':'Choose weapon','Mayús':'Shift','Correr':'Run','Pausa':'Pause',
  'Palanca':'Stick','Moverte. A fondo, corres':'Move. Push it all the way to run','Doble toque en la palanca':'Double tap the stick','Esquivar':'Dodge','Arrastrar':'Drag','Apuntar':'Aim','Fuego':'Fire','Disparar':'Shoot','Salto':'Jump button','Tarjeta del arma':'Weapon card','Cambiar de arma':'Switch weapon','Palancas':'Sticks','Moverte y apuntar':'Move and aim','Cruceta izquierda o derecha':'D-pad left or right','LB y RB':'LB and RB','Cruceta arriba':'D-pad up','Pulsar palanca derecha':'Click right stick',
  'Juégalo sin navegador':'Play it without a browser','Mejor luz, texturas más finas, trazado de rayos si tu gráfica lo tiene y cooperativo de dos a cuatro en la misma wifi. Funciona sin conexión y se actualiza solo.':'Better lighting, sharper textures, ray tracing if your graphics card supports it, and co-op for two to four on the same Wi-Fi. It works offline and updates itself.',
  'Linux y Steam Deck':'Linux and Steam Deck','64 bits':'64-bit','Con instalador para la consola':'With an installer for the console','Apple Silicon e Intel':'Apple Silicon and Intel','ARM64, Android 7 o posterior':'ARM64, Android 7 or later',
  'Windows y Mac avisan la primera vez porque el juego no lleva firma de pago. El archivo LEEME de la descarga explica cómo abrirlo.':'Windows and Mac show a warning the first time because the game has no paid signature. The LEEME file in the download explains how to open it, in English too.',
  'La romería sale ya':'The pilgrimage is leaving','La primera partida descarga el juego completo. Mejor con wifi.':'Your first game downloads everything. Wi-Fi is best.','¿Va a tirones en el móvil?':'Stuttering on your phone?','Entra en modo estable, a 720p':'Play in stable mode, at 720p',
  'Una idea de Sebastián Peinado y Alberto Peinado, hecha en Andújar.':'An idea by Sebastián Peinado and Alberto Peinado, made in Andújar.',
  'Requiere WebGL 2. Proyecto independiente inspirado en Doom, sin relación con id Software ni con los dueños de la marca. Parte de las armas y sus sonidos son de Freedoom, con licencia BSD.':'Requires WebGL 2. An independent project inspired by Doom, not affiliated with id Software or the owners of the trademark. Some weapons and their sounds come from Freedoom, under the BSD licence.',
  'Créditos':'Credits','Licencia de Freedoom':'Freedoom licence','Autores de Freedoom':'Freedoom authors',
  'Cinemática':'Cinematic','Cerrar':'Close','Cargando las calles de Andújar…':'Loading the streets of Andújar…','Reintentar':'Retry',
  // Avisos de la última sesión y de la carga
  'WebGL perdió el contexto en la sesión anterior.':'WebGL lost its context in the last session.','Última partida:':'Last game:','La sesión anterior pudo interrumpirse.':'The last session may have been interrupted.','Resolución':'Resolution','Ola':'Wave','vivos':'alive','por salir':'to come','entidades':'entities','Probar modo estable (720p)':'Try stable mode (720p)',
  'No se pudo cargar la versión actual. Comprueba tu conexión.':'The current version could not be loaded. Check your connection.',
  'Motor':'Engine','Ciudad':'City','desde caché':'from cache','descargando':'downloading','de':'of','bloque':'block','reintentando':'retrying','tiempo agotado':'timed out','No se pudo descargar':'Could not download','bloque incompleto o de otra versión':'incomplete block or from another version','Datos incompletos al descomprimir':'Incomplete data while unpacking',
  'Descargando el motor…':'Downloading the engine…','Preparando el motor…':'Preparing the engine…','El motor no pudo iniciarse en este navegador.':'The engine could not start in this browser.','Descargando la ciudad…':'Downloading the city…','Encendiendo las hogueras…':'Lighting the pyres…','Abre el juego en un navegador reciente con WebGL 2.':'Open the game in a recent browser with WebGL 2.','No se pudo iniciar el juego.':'The game could not start.',
  'Esperando permiso…':'Waiting for permission…','Giroscopio: ACTIVADO':'Gyroscope: ON','Permiso denegado · reintentar':'Permission denied · try again','Sensor no disponible · reintentar':'Sensor not available · try again',
  // Botón de descarga
  'Descargar para':'Download for','beta 7, sin los mapas nuevos':'beta 7, without the new maps',
  'Descomprime el ZIP entero y abre Andoomjar.exe. Si Windows avisa: «Más información» y «Ejecutar de todas formas».':'Unzip the whole folder and open Andoomjar.exe. If Windows warns you: “More info”, then “Run anyway”.',
  'Descomprime la carpeta y abre Andoomjar.x86_64. En Steam Deck, en modo Escritorio, ejecuta antes Instalar-en-Steam.sh.':'Unzip the folder and open Andoomjar.x86_64. On Steam Deck, in Desktop Mode, run Instalar-en-Steam.sh first.',
  'Abre la imagen, arrastra Andoomjar a Aplicaciones y ábrelo desde ahí. Si macOS lo bloquea: Ajustes del Sistema, Privacidad y seguridad, «Abrir igualmente».':'Open the image, drag Andoomjar to Applications and open it from there. If macOS blocks it: System Settings, Privacy & Security, “Open Anyway”.',
  'Abre el archivo descargado. Si Android lo pide, permite instalar aplicaciones desde tu navegador.':'Open the downloaded file. If Android asks, allow your browser to install apps.',
  'En iPhone y iPad se juega aquí mismo, sin descargar nada. Gratis y sin registro.':'On iPhone and iPad you play right here, nothing to download. Free, no sign-up.',
  // Consejos
  'Las almas de hielo se rompen a tiros.':'Ice souls break when you shoot them.','Tumbar a un jefe borra todas sus balas.':'Bringing down a boss wipes out all its bullets.','Diez balas que te pasan rozando son media caja de munición.':'Ten near misses are worth half an ammo box.','Doble toque en la palanca y esquivas.':'Double tap the stick to dodge.','Con la X esquivas hacia donde corres.':'Press X to dodge the way you’re running.','La lava va por el suelo. Salta.':'Lava hugs the ground. Jump.',
  // Jefes: los mismos textos que en el juego (noche/idioma/ingles.gd)
  'El Bandolero del Olivo':'The Outlaw of the Olive Tree',
  'Olivo de La Higuera':'La Higuera olive tree',
  'Bajo este olivo, junto a una fuente, se veían una joven y un bandolero. Él llegaba antes y esperaba en el hueco del tronco hasta estar seguro de que no había peligro. Un día los descubrieron. A él lo ajusticiaron, y ahí se acabó la historia de los dos.':'A young woman and an outlaw used to meet under this olive tree, beside a spring. He would arrive first and wait in the hollow of the trunk until he was sure it was safe. One day they were found out. He was put to death, and that was the end of their story.',
  'El árbol existe: tiene más de 500 años y procede de un cortijo de La Higuera.':'The tree exists: it is over 500 years old and comes from a farmstead in La Higuera.',
  'La Bruja de Andújar':'The Witch of Andújar',
  'Camino de Sierra Morena':'The road to Sierra Morena',
  '«De Andújar, hombres granujas y mujeres brujas», dice el refrán. Contaban que en las noches de San Andrés se las oía volar hacia Sierra Morena cantando: «Cuatro somos de Andújar, tres de la Higuera y la que toca el pandero de Villanueva».':'“From Andújar, the men are rogues and the women are witches,” goes the saying. On Saint Andrew’s nights, people said, you could hear them fly towards Sierra Morena singing: “Four of us from Andújar, three from La Higuera, and the one with the tambourine from Villanueva.”',
  'El refrán y la copla son populares. Esta bruja no tiene nombre: es invención del juego.':'The saying and the song are traditional. This witch has no name: she was made up for the game.',
  'La Santa Compaña':'The Holy Company',
  'Altozano de Santiago':'Altozano de Santiago',
  'Una fila de ánimas con velas recorre la noche. Delante va quien carga con la cruz y el caldero, condenado a guiarlas. En Andújar esa procesión se cuenta junto al crucero del Altozano de Santiago. Si la ves pasar, no te quedes en medio.':'A line of souls with candles walks the night. At the front goes the one who bears the cross and the cauldron, condemned to lead them. In Andújar the procession is said to pass the stone cross at Altozano de Santiago. If you see it coming, don’t stand in the way.',
  'La Santa Compaña es gallega. A este crucero la unen las visitas nocturnas de Andújar.':'The Holy Company is a Galician legend. Andújar’s night tours are what tie it to this cross.',
  'La Nodriza de la Casa Cuna':'The Nurse of the Foundling House',
  'Antigua Casa Cuna':'The old foundling house',
  'En la Casa Cuna se criaba a los niños abandonados de Andújar. Las rutas nocturnas hablan de apariciones en el viejo hospital y de fantasmas de niños que nunca se fueron.':'The foundling house raised the abandoned children of Andújar. The night tours tell of apparitions in the old hospital and of the ghosts of children who never left.',
  'La casa existió y su portada lleva la fecha de 1710. La Nodriza es invención del juego; los niños sólo dejan sus huellas.':'The house existed, and its doorway bears the date 1710. The Nurse was made up for the game; the children leave only footprints.',
  'La Serpiente de la Judería':'The Serpent of the Jewish Quarter',
  'Calle Serpiente · siglo XIII':'Calle Serpiente · 13th century',
  'El rico mercader Leví no quería que su hija Rebeca se casara con Juan Robledo, un caballero cristiano. Escondió una serpiente en un sótano para librarse de él. Juan mató a la bestia, se casó con Rebeca y la calle se quedó con el nombre.':'Levi, a rich merchant, did not want his daughter Rebecca to marry Juan Robledo, a Christian knight. He hid a serpent in a cellar to be rid of him. Juan killed the beast, married Rebecca, and the street kept the name.',
  'Es una leyenda local. Carlos de Torres Laguna la recogió por escrito en 1966.':'It is a local legend. Carlos de Torres Laguna wrote it down in 1966.',
  'Los Atlantes de Don Gome':'The Stone Giants of Don Gome',
  'Palacio de los Niños de Don Gome':'Palace of the Children of Don Gome',
  'Don Gome perdió el favor del rey Pedro I, que mandó cerrar la puerta de su palacio. Sus hijos juraron que, si su padre no había vuelto a entrar por ella, nadie lo haría. Dos atlantes de piedra guardan la promesa.':'Don Gome lost the favour of King Pedro I, who ordered the door of his palace sealed. His sons swore that if their father could not walk through it again, nobody would. Two stone giants keep the promise.',
  'El propio Ayuntamiento avisa de que no hay nada cierto. El palacio, eso sí, puedes verlo.':'The town council itself says none of it is true. The palace, though, you can visit.',
  'El Decapitado y Egilona':'The Headless Man and Egilona',
  'Antiguo alcázar musulmán':'The old Moorish fortress',
  'Abdelazis, hijo de Muza, se enamoró de Egilona y renunció a su religión para casarse con ella. Los suyos no se lo perdonaron y le cortaron la cabeza. Egilona murió de pena poco después.':'Abd al-Aziz, son of Musa, fell in love with Egilona and gave up his religion to marry her. His own people never forgave him and cut off his head. Egilona died of grief soon after.',
  'Los dos existieron. Un lienzo de azulejos junto al alcázar cuenta la leyenda; otra versión lleva la muerte de él a Sevilla.':'Both of them existed. A tile panel beside the fortress tells the legend; another version places his death in Seville.',
  'El Comediante Apestado':'The Plagued Comedian',
  'Casa de Comedias · 1680':'The playhouse · 1680',
  'Sor Lucía Yáñez, superiora de las Trinitarias, tuvo visiones de muerte. Poco después, en 1680, la epidemia entró en Andújar. Echaron la culpa a los comediantes, cerraron su teatro y dicen que allí no volvió a representarse nada.':'Sister Lucía Yáñez, superior of the Trinitarian nuns, had visions of death. Soon after, in 1680, the plague entered Andújar. The players were blamed, their theatre was closed, and they say nothing was ever performed there again.',
  'El edificio es hoy el Ayuntamiento. Aún se cumple cada año la promesa de ir en procesión a la Inmaculada.':'The building is now the town hall. The vow to walk in procession to the Immaculate is still kept every year.',
  '¿?':'???',
  'San Miguel, oleada veinte':'San Miguel, wave twenty',
  'De ella no se cuenta nada, porque nadie ha vuelto. Si llegas, ya la conocerás.':'No one tells her story, because no one has come back. If you get there, you’ll meet her.',
  'Es invención del juego.':'She was made up for the game.'
 }
 window.idioma=idioma
 window.T=s=>idioma==='en'?(EN[s]??s):s
 window.T.falta=s=>!(s in EN)
 document.documentElement.lang=idioma
 if(idioma==='en'){
  const pasea=document.createTreeWalker(document.documentElement,NodeFilter.SHOW_TEXT)
  while(pasea.nextNode()){
   const n=pasea.currentNode,s=n.data.trim()
   if(s&&EN[s]&&!['SCRIPT','STYLE'].includes(n.parentNode.nodeName))n.data=n.data.replace(s,()=>EN[s])
  }
  for(const e of document.querySelectorAll('[aria-label],[alt],meta[content]'))for(const a of ['aria-label','alt','content']){const v=e.getAttribute(a);if(v&&EN[v])e.setAttribute(a,EN[v])}
 }
 for(const b of document.querySelectorAll('[data-idioma]')){
  b.setAttribute('aria-pressed',String(b.dataset.idioma===idioma))
  b.onclick=()=>{
   if(b.dataset.idioma===idioma)return
   try{localStorage.setItem(CLAVE,b.dataset.idioma)}catch(_){}
   const u=new URL(location.href);u.searchParams.delete('lang')
   // Sin almacenamiento, la elección va en la dirección.
   let vale=false;try{vale=localStorage.getItem(CLAVE)===b.dataset.idioma}catch(_){}
   if(!vale)u.searchParams.set('lang',b.dataset.idioma)
   if(u.href===location.href)location.reload();else location.replace(u.href)
  }
 }
})()
