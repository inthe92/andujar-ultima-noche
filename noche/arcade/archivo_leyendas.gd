extends RefCounted
# El archivo de la portada: qué se cuenta en Andújar de cada jefe de leyenda y
# qué hay de cierto. Textos propios a partir de las fuentes de docs/leyendas.md.
const Idioma=preload("res://noche/idioma/idioma.gd")
const Hud=preload("res://noche/arcade/hud_metal.gd")
const Roge=preload("res://noche/arcade/pantallas_roge.gd")
const FONDO="res://noche/arcade/recursos_propios/leyendas.webp"
const RAIZ="res://noche/arcade/recursos_propios/"
const CAMBIA=10. # segundos que pasa cada una en la portada
const FICHAS=[
 {"id":"olivo","nombre":"EL BANDOLERO DEL OLIVO","sitio":"Olivo de La Higuera",
  "texto":"Bajo este olivo, junto a una fuente, se veían una joven y un bandolero. Él llegaba antes y esperaba en el hueco del tronco hasta estar seguro de que no había peligro. Un día los descubrieron. A él lo ajusticiaron, y ahí se acabó la historia de los dos.",
  "cierto":"El árbol existe: tiene más de 500 años y procede de un cortijo de La Higuera."},
 {"id":"bruja","nombre":"LA BRUJA DE ANDÚJAR","sitio":"Camino de Sierra Morena",
  "texto":"«De Andújar, hombres granujas y mujeres brujas», dice el refrán. Contaban que en las noches de San Andrés se las oía volar hacia Sierra Morena cantando: «Cuatro somos de Andújar, tres de la Higuera y la que toca el pandero de Villanueva».",
  "cierto":"El refrán y la copla son populares. Esta bruja no tiene nombre: es invención del juego."},
 {"id":"compania","con":"anima","nombre":"LA SANTA COMPAÑA","sitio":"Altozano de Santiago",
  "texto":"Una fila de ánimas con velas recorre la noche. Delante va quien carga con la cruz y el caldero, condenado a guiarlas. En Andújar esa procesión se cuenta junto al crucero del Altozano de Santiago. Si la ves pasar, no te quedes en medio.",
  "cierto":"La Santa Compaña es gallega. A este crucero la unen las visitas nocturnas de Andújar."},
 {"id":"nodriza","nombre":"LA NODRIZA DE LA CASA CUNA","sitio":"Antigua Casa Cuna",
  "texto":"En la Casa Cuna se criaba a los niños abandonados de Andújar. Las rutas nocturnas hablan de apariciones en el viejo hospital y de fantasmas de niños que nunca se fueron.",
  "cierto":"La casa existió y su portada lleva la fecha de 1710. La Nodriza es invención del juego; los niños sólo dejan sus huellas."},
 {"id":"serpiente","nombre":"LA SERPIENTE DE LA JUDERÍA","sitio":"Calle Serpiente · siglo XIII",
  "texto":"El rico mercader Leví no quería que su hija Rebeca se casara con Juan Robledo, un caballero cristiano. Escondió una serpiente en un sótano para librarse de él. Juan mató a la bestia, se casó con Rebeca y la calle se quedó con el nombre.",
  "cierto":"Es una leyenda local. Carlos de Torres Laguna la recogió por escrito en 1966."},
 {"id":"atlante","con":"atlante","nombre":"LOS ATLANTES DE DON GOME","sitio":"Palacio de los Niños de Don Gome",
  "texto":"Don Gome perdió el favor del rey Pedro I, que mandó cerrar la puerta de su palacio. Sus hijos juraron que, si su padre no había vuelto a entrar por ella, nadie lo haría. Dos atlantes de piedra guardan la promesa.",
  "cierto":"El propio Ayuntamiento avisa de que no hay nada cierto. El palacio, eso sí, puedes verlo."},
 {"id":"decapitado","con":"egilona","nombre":"EL DECAPITADO Y EGILONA","sitio":"Antiguo alcázar musulmán",
  "texto":"Abdelazis, hijo de Muza, se enamoró de Egilona y renunció a su religión para casarse con ella. Los suyos no se lo perdonaron y le cortaron la cabeza. Egilona murió de pena poco después.",
  "cierto":"Los dos existieron. Un lienzo de azulejos junto al alcázar cuenta la leyenda; otra versión lleva la muerte de él a Sevilla."},
 {"id":"comediante","nombre":"EL COMEDIANTE APESTADO","sitio":"Casa de Comedias · 1680",
  "texto":"Sor Lucía Yáñez, superiora de las Trinitarias, tuvo visiones de muerte. Poco después, en 1680, la epidemia entró en Andújar. Echaron la culpa a los comediantes, cerraron su teatro y dicen que allí no volvió a representarse nada.",
  "cierto":"El edificio es hoy el Ayuntamiento. Aún se cumple cada año la promesa de ir en procesión a la Inmaculada."},
]
static var primera:=-1
var fondo:Texture2D
var dibujos:Dictionary={}
var medido:Array=[]

# Empieza por una al azar y va pasando a la siguiente.
static func destacada()->int:
 if primera<0:primera=randi()%FICHAS.size()
 return (primera+int(Time.get_ticks_msec()/(CAMBIA*1000.)))%FICHAS.size()
static func indice(id:String)->int:
 return FICHAS.find_custom(func(f):return f.id==id)
func soltar():
 fondo=null;dibujos.clear();medido=[]
func dibujo(alias:String,pose:="VISTA1")->Texture2D:
 var ruta=RAIZ+alias+"/"+pose+".png"
 if not dibujos.has(ruta):dibujos[ruta]=load(ruta)
 return dibujos[ruta]
# Figura con los pies en el borde de abajo del hueco; su acompañante, detrás.
func figura(decor,ficha:Dictionary,r:Rect2,luz:=1.):
 var solo=not ficha.has("con");var tex=dibujo(ficha.id)
 var alto=r.size.y;var tam:Vector2=tex.get_size()
 var k=minf(alto/tam.y,r.size.x*(1. if solo else .72)/tam.x)
 if not solo:
  var otro=dibujo(ficha.con);var t2:Vector2=otro.get_size()*k*(.94 if ficha.con!="anima" else .74)
  decor.imagen(otro,Rect2(Vector2(r.end.x-t2.x,r.end.y-t2.y-alto*.03),t2),Color(.62*luz,.60*luz,.64*luz))
 var t:Vector2=tam*k
 decor.imagen(tex,Rect2(Vector2(r.get_center().x-t.x*.5 if solo else r.position.x,r.end.y-t.y),t),Color(luz,luz,luz))

# Hueco de la portada para la leyenda destacada; sin tamaño si no cabe.
static func hueco_portada(w:float,h:float,logo:Rect2)->Rect2:
 if w>=h:
  var libre=(w-logo.size.x)*.5
  if libre<130.:return Rect2()
  var ancho=minf(libre*.86,w*.22)
  return Rect2(w-libre*.5-ancho*.5,h*.27,ancho,h*.445)
 var arriba=maxf(logo.end.y+6.,h*.375);var alto=h*.53-arriba
 return Rect2(w*.08,arriba,w*.84,alto) if alto>=84. else Rect2()
func portada(g,decor,r:Rect2):
 if r.size.x<=0.:return
 var ficha:Dictionary=FICHAS[destacada()];var ancha:bool=g.hud.size.x>=g.hud.size.y
 var t=fposmod(Time.get_ticks_msec()/1000.,CAMBIA);var luz=clampf(minf(t,CAMBIA-t)*3.,0.,1.)
 if ancha:
  figura(decor,ficha,Rect2(r.position,Vector2(r.size.x,r.size.y-46.)),luz)
  decor.titulo(g,"LEYENDAS DE ANDÚJAR",r.get_center().x,r.end.y-24.,r.size.x*1.14,15,Hud.TENUE)
  decor.titulo(g,ficha.nombre,r.get_center().x,r.end.y-4.,r.size.x*1.14,18,Color(Hud.ORO,luz))
  return
 figura(decor,ficha,Rect2(r.position,Vector2(r.size.x*.38,r.size.y)),luz)
 var x=r.position.x+r.size.x*.71;var tw=r.size.x*.56;var y=r.get_center().y
 decor.texto_fino(g,"LEYENDAS DE ANDÚJAR",x,y-20.,tw,15,Hud.TENUE)
 var partes=Roge.lineas(decor,ficha.nombre,tw,19)
 for i in partes.size():decor.texto_fino(g,partes[i],x,y+4.+i*22.,tw,19,Color(Hud.ORO,luz))

# Letra más grande con la que caben la historia y lo que hay de cierto.
func maquetar(decor,ficha:Dictionary,tam:Vector2)->Array:
 if not medido.is_empty() and medido[0]==ficha.id+Idioma.lengua() and medido[1]==tam:return medido
 var cuerpo=24
 while cuerpo>12:
  var historia=Roge.lineas(decor,ficha.texto,tam.x,cuerpo);var cierto=Roge.lineas(decor,ficha.cierto,tam.x,cuerpo-1)
  if (historia.size()+cierto.size()+2.1)*cuerpo*1.27<=tam.y:break
  cuerpo-=1
 medido=[ficha.id+Idioma.lengua(),tam,cuerpo,Roge.lineas(decor,ficha.texto,tam.x,cuerpo),Roge.lineas(decor,ficha.cierto,tam.x,cuerpo-1)]
 return medido
func pagina(hud,g,w:float,h:float):
 var m=g.menu_arcade;var decor=hud.decor;var vertical=h>w
 if fondo==null:fondo=load(FONDO)
 # Cubre la pantalla entera; en vertical se ve el lado del libro abierto.
 var tam:Vector2=fondo.get_size();var k=maxf(w/tam.x,h/tam.y);var trozo=Vector2(w,h)/k
 decor.trozo(fondo,Rect2(0.,0.,w,h),Rect2((tam-trozo)*Vector2(.20 if vertical else .5,.5),trozo),Color(.78,.74,.74))
 var ficha:Dictionary=FICHAS[m.leyenda]
 decor.titulo(g,"LEYENDAS DE ANDÚJAR",w*.5,h*(.052 if vertical else .095),w*.92,clampi(int(minf(w,h)*.066),25,40),Hud.ORO)
 var hoja:Rect2=Rect2(w*.04,h*.405,w*.92,h*.455) if vertical else Rect2(w*.40,h*.135,w*.565,h*.70)
 figura(decor,ficha,Rect2(w*.16,h*.075,w*.68,h*.32) if vertical else Rect2(w*.035,h*.15,w*.345,h*.665))
 decor.losa(g,hoja,false)
 var cx=hoja.get_center().x;var arriba=hoja.position.y;var cab=clampi(int(minf(w,h)*.052),20,30)
 decor.texto_fino(g,ficha.nombre,cx,arriba+cab*1.35,hoja.size.x-24.,cab,Hud.ORO)
 decor.texto_fino(g,ficha.sitio,cx,arriba+cab*2.2,hoja.size.x-24.,clampi(cab-8,15,20),Hud.TENUE)
 decor.filete(cx,arriba+cab*2.65,hoja.size.x*.6)
 var y0=arriba+cab*2.95;var margen=clampf(hoja.size.x*.045,14.,30.)
 var datos=maquetar(decor,ficha,Vector2(hoja.size.x-margen*2.,hoja.end.y-10.-y0));var f:int=datos[2];var paso=f*1.27
 var x=hoja.position.x+margen;var y=y0+f
 for linea in datos[3]:decor.renglon(linea,x,y,f,Hud.ALMA);y+=paso
 y+=paso*.35
 decor.renglon("¿QUÉ HAY DE CIERTO?",x,y,f-2,Hud.SANGRE);y+=paso
 for linea in datos[4]:decor.renglon(linea,x,y,f-1,Hud.ORO);y+=paso
 var filas=m.opciones(g)
 for i in filas.size():hud.boton(g,m.rectangulo(g,i),filas[i].txt,Hud.ALMA,i==m.seleccionado,18)
