extends "res://noche/arcade/terreno.gd"
## Segundo mapa del Arcade: el Puente Romano de Andújar sobre un Guadalquivir de lava.
## No es una maqueta a escala: guarda lo que se reconoce (arenisca roja, ojos
## desiguales con arquillos en las pilas, tajamares, los dos arcos grandes y
## rebajados, el sauce y las dos orillas) en un circuito de dos pisos: se cruza por
## arriba, por debajo de los arcos y por la rampa del arco hundido.
const BOUNDS=Rect2(236,-50,128,100)
const ID="puente"
const NOMBRE="EL PUENTE ROMANO"
const ULTIMA="LA ÚLTIMA CRECIDA"
const SITIO="EL RÍO"
const AVISOS=["¡ARRIBA!","¡AL RÍO!"]
const LAVA=1.2 # nivel del río
const CAUCE=Vector4(318.6,7.4,277.1,3.) # sus dos brazos: centro y medio ancho
const CIUDAD=9. # cota de la orilla de Andújar
const VEGA=8.6 # cota de la otra orilla
# --- Puente: corre a lo largo de x, con el eje en z=0 ----------------------------
const MEDIO=3.75 # medio ancho del tablero
const LARGO=43. # de estribo a estribo, a cada lado
const RASANTE=[[-43.,9.],[-16.,9.2],[4.,9.35],[10.,9.7],[26.,9.75],[43.,8.6]]
# Ojos: x de cada lado, arranque del arco y flecha. El quinto es el hundido.
const OJOS=[[-39.6,-34.6,5.2,2.5],[-31.6,-25.6,4.9,3.],[-22.6,-16.2,4.7,3.2],[-13.2,-6.4,4.6,3.4],[-3.4,4.4,4.2,3.9],[8.6,24.4,5.2,3.5],[27.4,41.,5.3,2.6]]
const HUNDIDO=4
const BOQUETE=Rect2(-3.4,.9,7.8,4.) # lo que le falta al tablero
const ARQUILLOS=[1,2,3,4,6] # pilas con su arquillo de desagüe
const TAJAMARES=[1,2,3,4,5,6]
# Pretil roto: [lado, x desde, x hasta]
const HUECOS=[[-1.,-30.4,-27.8],[1.,-4.4,5.4],[1.,33.,35.6]]
const PONTON=Rect2(10.2,-28.7,17.6,3.4)
const PONTON_ALTO=2.72
# --- Piedras que levitan ----------------------------------------------------------
# x, z, radio y cota de arriba. Cuatro escaleras, de salto en salto (de 1,3 a 1,5 m
# cada escalón), y arriba del todo LA CORONA, a la que sólo se llega con los saltos azules.
# No van sobre el tablero: en cada punto hay un segundo piso y nada más.
const PIEDRAS=[
 # Del pontón al tablero y, por encima, al alto del norte.
 [19.,-21.4,2.2,4.1],[14.5,-17.4,2.2,5.4],[19.4,-13.9,2.2,6.7],[14.9,-10.,2.2,8.],[20.,-7.3,2.2,9.3],[26.2,-9.4,2.2,10.6],[24.8,-15.8,2.2,11.9],[28.6,-21.1,2.2,13.2],[31.4,-28.,3.1,14.5],
 # Del azud al tablero y al alto del sur.
 [15.,22.9,2.2,3.4],[20.6,20.2,2.2,4.85],[15.6,16.4,2.2,6.35],[20.9,12.5,2.2,7.85],[16.2,7.6,2.2,9.35],[22.5,7.3,2.2,10.65],[28.2,10.,2.2,11.95],[27.6,16.4,2.2,13.2],[29.6,23.4,3.1,14.5],
 # Las dos de la alameda.
 [-14.2,-12.6,2.2,3.8],[-19.4,-9.6,2.2,5.1],[-25.2,-11.8,2.2,6.4],[-30.4,-8.3,2.2,7.7],[-36.4,-7.,2.2,9.],[-42.,-10.2,2.2,10.3],
 [-20.2,19.8,2.2,3.2],[-24.6,15.2,2.2,4.5],[-20.4,10.8,2.2,5.9],[-26.4,8.2,2.2,7.3],[-32.6,7.6,2.2,8.7],[-38.4,9.8,2.2,10.1],
 [-3.,-12.6,3.6,17.],
]
const CORONA=30
# --- Relieve ---------------------------------------------------------------------
# Caminos: medio ancho, caída lateral, suelo y puntos (x,z,cota).
const CAMINOS=[
 [3.2,4.,ASFALTO,[Vector3(-53,-24,9),Vector3(-53,24,9)]],
 [4.2,3.,ASFALTO,[Vector3(-63,0,9),Vector3(-41.5,0,9)]],
 [4.2,3.,ASFALTO,[Vector3(41.5,0,8.6),Vector3(63,0,8.6)]],
 # Bajadas al río, dos por orilla.
 [2.9,3.2,TIERRA,[Vector3(-52,-19,9),Vector3(-45,-26,7.4),Vector3(-37,-30,4.6),Vector3(-31,-29,3.3)]],
 [2.9,3.2,TIERRA,[Vector3(-52,19,9),Vector3(-45,26,7.4),Vector3(-37,30,4.6),Vector3(-31,29,3.3)]],
 [2.9,3.2,TIERRA,[Vector3(51,-14,8.6),Vector3(46,-23,7.),Vector3(39,-28,4.4),Vector3(32,-27,3.)]],
 [2.9,3.2,TIERRA,[Vector3(51,14,8.6),Vector3(46,23,7.),Vector3(39,28,4.4),Vector3(32,27,3.)]],
 # Vados del brazo chico, azud del grande y cabezas del pontón.
 [2.2,1.3,LOSA,[Vector3(-29,-14,3.1),Vector3(-22.5,-14,1.75),Vector3(-16.5,-14,2.3)]],
 [2.2,1.3,LOSA,[Vector3(-29,16,3.1),Vector3(-22.5,16,1.75),Vector3(-16.5,16,2.3)]],
 [1.9,1.4,LOSA,[Vector3(8,25,2.3),Vector3(18,28,1.8),Vector3(29,26,2.9)]],
 [1.8,1.6,TIERRA,[Vector3(5,-27,2.4),Vector3(10.6,-27,2.7)]],
 [1.8,1.6,TIERRA,[Vector3(27.4,-27,2.7),Vector3(32,-27,3.)]],
 # El arco hundido: un pedregal que sube del arenal al tablero.
 [2.8,2.6,TIERRA,[Vector3(.5,25,2.4),Vector3(.5,15,4.9),Vector3(.5,6,8.1),Vector3(.5,1.1,9.2)]],
]
const RELLANOS=[[Rect2(-62,-25,17,50),9.,3.5,HIERBA],[Rect2(46.5,-22,15,44),8.6,3.5,HIERBA]]
# --- Lo que hay ------------------------------------------------------------------
# Casas: x, z, ancho de fachada, fondo, giro (hacia dónde mira la puerta), lámina.
const CASAS=[
 [-60.4,-13.,9.4,7.,PI*.5,0],[-60.,12.5,9.4,7.,PI*.5,2],[-54.,-31.4,9.4,7.,0.,1],[-54.,31.4,9.4,7.,PI,3],
 [59.6,-12.,9.4,7.,-PI*.5,2],[59.6,12.5,9.4,7.,-PI*.5,3],
]
const CASA_ALTO=8.
# Bultos: x, z, celda, alto. La 3 arde.
const CARRETAS=[[-47,-9,1,2.7],[-46.5,10.5,5,3.8],[-24.,2.,1,2.4],[14.5,-1.7,3,2.9],[34.,1.8,4,1.9],[52,-8,4,2.3],[50.5,7.5,3,3.1],[-8,-22,0,1.9],[-10,27,2,5.2],[6.5,-14,4,2.3],[34.5,14,0,1.9],[-33,-9,0,1.8],[33,-13.5,2,5.4]]
# Árboles: x, z, celda, alto. 0 sauce, 1 álamo, 2 fresno, 3 taray, 4 sauce ardiendo, 5 álamo quemado.
const ARBOLES=[ # lejos del puente, que se tiene que ver
 [7.4,8.6,0,8.],[-35.5,15,1,11.],[-31,22,1,12.],[-37,-16,1,11.5],[-33,-21.5,2,8.6],[-29.5,-25,1,10.5],[-37,22,2,8.4],[-28.4,12.5,3,3.8],[-28.,-19,3,4.],
 [-12,-33,0,8.6],[-3,34,4,8.4],[-15.5,22,3,4.],[-3,-29,5,8.],[4.5,-22,3,4.],[-17,-26,1,10.],[-14,34,1,10.5],[-16.6,37,2,8.],
 [35.5,-20,1,11.],[31,-34,0,8.6],[36.8,20,2,8.4],[33.,34,1,11.5],[30.5,18.5,3,4.],[38.6,-15.5,1,10.5],[38.6,15.5,5,8.4],[31.4,13.6,4,7.6],
 [48,-30,2,8.4],[47.5,30.5,1,11.],[57,-22.5,1,10.],[56.5,23,2,8.],[-43.8,-20.5,2,8.],[-46.5,18,5,8.6],[-43.8,-33,1,11.],[-43.,36.5,0,8.4],
]
const MATAS=[
 [-18.4,-20,6],[-18,-6.6,6],[-18.4,7,6],[-17.4,27,6],[-27.,-6.6,6],[-27,24,6],[8.6,-19,6],[9.4,-10,6],[9,16,6],[7.4,21,6],[27.4,-20,6],[29,14,6],[28,31,6],[27.6,-33,6],[7.4,-34,6],
 [-15,-18,7],[-10,14,7],[-5,-9,7],[-7,20,7],[4.6,14.6,7],[2,-34,7],[-30,6,7],[-38,8,7],[-38,-7,7],[34,-7,7],[36,7,7],[43.5,-12,7],[-42.4,13,7],[-49,-21,7],[-47,24,7],[55,-17,7],[54,19,7],[-14,-9,7],[-4,28,7],[-57,22,7],
]
# Sillares caídos y cantos: x, z, radio, alto.
const PENAS=[[-3.4,9,1.2,1.3],[4.4,8,1.1,1.2],[-2.9,14.5,1.3,1.1],[4.8,18.5,1.1,1.],[-4.2,-6,1.2,1.2],[1.6,-6.2,1.5,1.4],[-3.,20.5,.9,.8],[-14,-24,1.4,1.2],[-9,33.5,1.6,1.3],[-6,-15,1.1,.9],[-36.5,-25,1.4,1.2],[-28,34,1.5,1.3],[37,-34,1.6,1.4],[29.6,22,1.2,1.],[42.5,17,1.5,1.4],[-41,-21,1.6,1.5]]
# El puente de verdad no tiene farolas: lo alumbran ojos de buey en el suelo, a los
# dos lados de la calzada. Farolas sólo hay en las orillas.
const FAROLAS=[Vector2(-48.6,-5.6),Vector2(-48.6,5.6),Vector2(-56.6,-20),Vector2(-56.6,20),Vector2(48,-5.6),Vector2(48,5.6),Vector2(55.4,16.8),Vector2(54.6,-18.5)]
const PIRAS=[[-49.6,14.,2],[-49.5,-13,1],[54.,-2.2,2],[-31,1.6,0],[-10.,3.6,2],[-7.6,-27.,3],[11.,8.,5],[32.6,-23,1],[36.5,27.,0],[-13,17.5,5],[-35.4,-35,2]]
const AJUSTICIADOS=[[-43.6,-5.2,2],[-43.6,5.2,1],[43.6,-5.2,0],[43.6,5.2,2],[-5.4,11.5,7],[6.2,-7.4,3],[-26.8,20.5,1],[29.,6.5,2],[-17.6,12.4,0],[53,-13,1]]
# Saltos. Los azules cruzan medio mapa y siempre caen en el mismo sitio.
const SUBIDAS=[[Vector2(-49.8,-17.5),Vector2(-9,-14.5),15.],[Vector2(-7,24),Vector2(-48.5,20.4),16.],[Vector2(-1,-22.5),Vector2(49,-17.5),17.],[Vector2(34.5,23.5),Vector2(-12,20.5),15.],[Vector2(-32.5,-14.8),Vector2(-20,0),15.],[Vector2(49,18.4),Vector2(18,1.4),15.],
 # De piedra en piedra, por encima del puente.
 [Vector3(31.4,-28.,14.5),Vector3(29.6,24.2,14.5),20.],[Vector3(29.6,22.6,14.5),Vector3(-2.,-12.,17.),21.],[Vector3(-42.,-10.2,10.3),Vector3(-4.,-12.6,17.),20.],[Vector3(-38.4,9.8,10.1),Vector3(-3.4,-11.6,17.),20.]]
const IMPULSOS=[Vector2(-56,3),Vector2(-10,-1.6),Vector2(-13,-4.8),Vector2(34.,-17.5),Vector2(-33.5,25.)]
# Recogidas: el orden es el de pickups.gd. (x,z,y): por el piso de abajo.
const INICIO=Vector2(-56,-3)
const ARMAS=[Vector2(17,1.6),Vector2(-48,1.),Vector2(-30.6,-1.4),Vector2(-9.8,5.8),Vector3(34.2,0.,3.),Vector2(-4,-32),Vector2(53,15)]
const SUMINISTROS=[Vector2(-58,-6.6),Vector2(-51,9),Vector2(-34,-28),Vector2(-33,17),Vector3(-28.6,0,3.),Vector2(-15,2),Vector2(-13.6,-29),Vector2(1.6,-13),Vector2(2,29),Vector2(26,-1.4),Vector2(33.5,-29.5),Vector2(31.6,30),Vector2(50,3.4),Vector2(46,-14)]
const TESOROS=[Vector3(-9.8,0,2.5),Vector2(-59,26),Vector2(58,-20),Vector2(40,-1.6)]
const SECRETOS=[Vector2(-15.5,38),Vector2(19,-27),Vector2(-39,-37),Vector2(40.5,36),Vector2(20,28)]
const BARRILES=[Vector2(-45.4,2.8),Vector2(-21,-2.6),Vector2(20.5,2.6),Vector2(30,-2.4),Vector2(-10,-7.4),Vector2(-6,17),Vector2(32.6,4.8),Vector2(52,-17)]
const COFRES=[Vector2(-58,20),Vector2(-57,-23.4),Vector2(-36.8,-2.6),Vector2(-38.6,24.6),Vector2(-14.4,-20),Vector2(-14,28),Vector3(-18.,4.8,2.3),Vector2(5.6,-30.6),Vector2(5.6,26.4),Vector2(29.5,-30),Vector2(37.2,-15),Vector2(56,6.6),Vector2(56,-6.6),Vector2(36,31),Vector3(32.8,-29.6,14.5),Vector3(31.,24.8,14.5),Vector3(-3.,-14.8,17.)]
const BOMBAS=[Vector2(56,0),Vector2(-1,-26),Vector2(-34,26),Vector2(37,-24),Vector2(-51,16),Vector3(-3.,-10.2,17.)]

func _init():
 esquina=Vector2(-72,-57);nz=77;corte=-4.;mar=LAVA;doble=true;canto=1.
 tejados.de=weakref(self)
 for i in PIEDRAS.size():
  var r=PIEDRAS[i]
  for ix in range(floori((r[0]-r[2])/4.),floori((r[0]+r[2])/4.)+1):
   for iz in range(floori((r[1]-r[2])/4.),floori((r[1]+r[2])/4.)+1):
    var q=Vector2i(ix,iz)
    if not rejilla.has(q):rejilla[q]=[]
    rejilla[q].append(i)
 arranque=Vector3(INICIO.x+ORIGEN.x,CIUDAD,INICIO.y);mirada=PI*.5;entrada_final=Vector3(-8.+ORIGEN.x,rasante(-8.),0)
 STARTS=[arranque];enemies=[]
 relieve()
 obra()
 plantar()
 vestir()
 make_nav()
 preparar_saltos()
 plano()
func margen(x:float,z:float)->float:
 var a=atan2(z,x)
 var r=pow(pow(absf(x)/65.,4.)+pow(absf(z)/42.,4.),.25)
 return 1.-r-.012*sin(a*9.+1.)-.008*sin(a*21.)
func natural(x:float,z:float)->float:
 var ondas=sin(x*.31+z*.17)*.15+sin(x*.13-z*.41)*.13;var h=2.35+ondas
 h=lerpf(h,3.2+ondas,smoothstep(-25.,-28.5,x));h=lerpf(h,3.+ondas,smoothstep(27.,30.5,x))
 h=lerpf(h,CIUDAD,smoothstep(-40.,-45.,x));h=lerpf(h,VEGA,smoothstep(41.,46.,x))
 # Los dos brazos del río: el grande bajo el arco grande, el chico junto a la alameda.
 h=lerpf(.35,h,smoothstep(6.4,9.2,absf(x-18.6-1.8*sin(z*.07+.6))+.5*sin(z*.23)))
 return lerpf(.35,h,smoothstep(2.1,4.4,absf(x+22.9-1.2*sin(z*.09))+.3*sin(z*.31)))
# El lecho es arena; la hierba aguanta a corros y en las dos alamedas.
func remate(p:Vector2,h:float,s:int)->Array:
 if s==HIERBA and h<4.2 and p.x>-26. and p.x<29. and sin(p.x*.37+1.)+sin(p.y*.29+p.x*.11)<1.05:s=TIERRA
 return [h,s]
static func ojos_de_buey()->Array:
 var r=[]
 for lado in [-1.,1.]:
  for k in 19:
   var q=Vector2(-40.5+k*4.5,lado*3.2)
   if not BOQUETE.grow(.4).has_point(q):r.append(q)
 return r
func vestir():
 super()
 for q in ojos_de_buey():luces.append({"p":en(q,.4),"fuego":false,"r":3.6,"k":.72})
static func rasante(x:float)->float:
 for i in RASANTE.size()-1:
  if x<=RASANTE[i+1][0]:return lerpf(RASANTE[i][1],RASANTE[i+1][1],clampf((x-RASANTE[i][0])/(RASANTE[i+1][0]-RASANTE[i][0]),0.,1.))
 return RASANTE.back()[1]
func tablero(x:float,z:float)->float:
 x-=ORIGEN.x
 if absf(z)<=MEDIO:
  if absf(x)>LARGO or BOQUETE.has_point(Vector2(x,z)):return -INF
  return rasante(x)
 if PONTON.has_point(Vector2(x,z)):return PONTON_ALTO
 var i=piedra(x,z);return PIEDRAS[i][3] if i>=0 else -INF
# Qué piedra hay en ese punto (sin el desplazamiento del mapa); -1 si ninguna.
var rejilla:Dictionary={}
func piedra(x:float,z:float)->int:
 for i in rejilla.get(Vector2i(floori(x/4.),floori(z/4.)),[]):
  var r=PIEDRAS[i];var dx:float=x-r[0];var dz:float=z-r[1]
  if dx*dx+dz*dz<=r[2]*r[2]:return i
 return -1
func isla(p:Vector3)->int:
 var i=piedra(p.x-ORIGEN.x,p.z);return i if i>=0 and p.y>PIEDRAS[i][3]-.6 else -1
# Lo que se coloca con (x,z) va al puente o al suelo, no encima de una piedra.
func alto(x:float,z:float)->float:
 return cota(x,z) if piedra(x-ORIGEN.x,z)>=0 else super(x,z)
# El río quema a quien tenga los pies dentro.
func arde(p:Vector3)->bool:return p.y<LAVA+.12 and cota(p.x,p.z)<LAVA-.02
static func pilas()->Array:
 var r=[];var x=-LARGO
 for o in OJOS:r.append([x,o[0]]);x=o[1]
 r.append([x,LARGO]);return r
func obra():
 var p=pilas()
 for k in p.size():
  var m:float=(p[k][0]+p[k][1])*.5;var a:float=(p[k][1]-p[k][0])*.5
  caja(Vector2(m,0),Vector2(a,MEDIO-.15),0.,-1.,rasante(m)-canto*.5)
  if k in TAJAMARES:
   # Espolón aguas arriba y espalda redonda aguas abajo.
   caja(Vector2(m,-MEDIO+.1),Vector2(a,a)*.7071,PI*.25,-1.,6.3);caja(Vector2(m,MEDIO-.4),Vector2.ZERO,0.,-1.,6.3,a)
 for lado in [-1.,1.]:
  var x=-LARGO
  while x<LARGO:
   var b=minf(x+2.,LARGO)
   if not HUECOS.any(func(h):return h[0]==lado and b>h[1]+.05 and x<h[2]-.05):
    var y=rasante((x+b)*.5);caja(Vector2((x+b)*.5,lado*(MEDIO+.02)),Vector2((b-x)*.5,.22),0.,y-1.,y+1.02)
   x=b
# Pretiles sobre la lava por los que se puede trepar (trepador.gd).
func muros()->Array:
 var r:Array=[]
 for lado in [-1.,1.]:
  var x=-LARGO+1.;var k:=1
  while x<LARGO:
   var borde=en(Vector2(x,0.));var z:float=lado*(MEDIO+.02);var y:float=rasante(x)
   var a=Vector3(borde.x,y,lado*(MEDIO-2.6));var sano:bool=(k*7)%11!=0 and not HUECOS.any(func(h):return h[0]==lado and x+1.>h[1]+.05 and x-1.<h[2]-.05)
   if sano and k%2==0 and cota(borde.x,z+lado*1.4)<LAVA-.35 and tablero(borde.x,z+lado*1.4)==-INF and tablero(a.x,a.z)>-INF and not blocked(a,.5):
    r.append({"de":Vector3(borde.x,y-.6,z),"a":a,"trepa":true,"muro":Vector3(borde.x,y+1.,z),"ve":Vector3(0,0,-lado)})
   x+=2.;k+=1
 return r
func enlazar():
 # Tablero y pontón: su propia rejilla, cosida al suelo donde se tocan.
 var lista=[]
 for ix in range(-42,43,2):
  for z in [-2.4,0.,2.4]:
   var h=tablero(ix+ORIGEN.x,z)
   if h>cota(ix+ORIGEN.x,z):lista.append(Vector3(ix+ORIGEN.x,h,z))
 for ix in range(11,28,2):lista.append(Vector3(ix+ORIGEN.x,PONTON_ALTO,-27.))
 for q in [[.5,2.4],[.5,.2],[-1.2,-.2],[2.2,-.2]]:lista.append(en(Vector2(q[0],q[1])))
 coser(lista,3.1)
 # Copia sin brincos: la de quien no salta (los jefes).
 for id in nodes.get_point_ids():a_pie.add_point(id,nodes.get_point_position(id))
 for id in nodes.get_point_ids():
  for j in nodes.get_point_connections(id):
   if j>id:a_pie.connect_points(id,j)
 enlazar_piedras()
# La horda va de piedra en piedra a brincos: cada brinco es un tramo más de la red, y
# quien llega a su pie salta (caldera.gd). Se prueba el arco en los dos sentidos.
func enlazar_piedras():
 var C=load("res://noche/arcade/caldera.gd");var abajo=bot_points.size();var centros=[]
 for i in PIEDRAS.size():
  var r=PIEDRAS[i];var c=Vector3(r[0]+ORIGEN.x,r[3],r[1]);var ids=[]
  for k in 5:
   var at=c if k==0 else c+Vector3(cos(TAU*k/4.),0,sin(TAU*k/4.))*(r[2]-.85)
   var id=bot_points.size();bot_points.append(at);nodes.add_point(id,at);ids.append(id);de_piedra[id]=i
   if k>0:nodes.connect_points(id,ids[0])
  centros.append(ids[0]);nodos_piedra.append(ids)
 var une=func(a:int,b:int)->bool:
  var p:Vector3=bot_points[a];var q:Vector3=bot_points[b]
  if not C.libre(self,p+UP*.8,q,C.BRINCO) or not C.libre(self,q+UP*.8,p,C.BRINCO):return false
  nodes.connect_points(a,b);brincos[Vector2i(a,b)]=true;brincos[Vector2i(b,a)]=true;return true
 for i in PIEDRAS.size():
  for j in i:
   if Vector2(PIEDRAS[i][0]-PIEDRAS[j][0],PIEDRAS[i][1]-PIEDRAS[j][1]).length()<8.4:une.call(centros[i],centros[j])
  # Y desde abajo o desde el puente, por varios lados.
  var c:Vector3=bot_points[centros[i]];var sectores={};var pies=[]
  for id in abajo:
   var d=Vector2(bot_points[id].x-c.x,bot_points[id].z-c.z).length()
   if d>PIEDRAS[i][2]+1.3 and d<9.5:pies.append([d,id])
  pies.sort_custom(func(a,b):return a[0]<b[0])
  for par in pies:
   var q:Vector3=bot_points[par[1]];var s=posmod(roundi(atan2(q.z-c.z,q.x-c.x)/(TAU/6.)),6)
   if sectores.has(s):continue
   if une.call(centros[i],par[1]):sectores[s]=true
   if sectores.size()>=4:break
var a_pie:=AStar3D.new()
func waypoint(p:Vector3,q:Vector3)->Vector3:return paso(a_pie,p,q)
func waypoint_brincos(p:Vector3,q:Vector3)->Vector3:return paso(nodes,p,q)
var brincos:Dictionary={}
var de_piedra:Dictionary={}
var nodos_piedra:Array=[]
func district(p:Vector3)->String:
 var x=p.x-ORIGEN.x;var z=p.z
 var i=isla(p)
 if i>=0:return "LA CORONA" if i==CORONA else "LAS PIEDRAS"
 if absf(z)<4.4 and absf(x)<43.:return "PUENTE ROMANO" if p.y>7.5 else "BAJO LOS ARCOS"
 if x<-42.:return "EJIDO DEL PUENTE"
 if x>43.:return "LA VEGA"
 if PONTON.grow(1.5).has_point(Vector2(x,z)):return "EL PONTÓN"
 if x<-24.:return "ALAMEDA DEL RÍO"
 if absf(x-.5)<4. and z>4. and z<24.:return "EL ARCO HUNDIDO"
 return "ARENAL DEL GUADALQUIVIR" if x<27. else "RIBERA DE LA VEGA"
# Plano de la pausa: contorno, puente, brazos del río, casas y arbolado.
func plano():
 var orilla=PackedVector2Array()
 for i in 72:
  var d=Vector2.from_angle(TAU*i/72.);var r=78.
  while r>20. and margen(d.x*r,d.y*r)<0.:r-=.5
  orilla.append(d*r+CENTRO)
 rings.append(orilla)
 for r in [Rect2(-LARGO,-MEDIO,LARGO*2.,MEDIO*2.),PONTON]:rings.append(PackedVector2Array([r.position+CENTRO,Vector2(r.end.x,r.position.y)+CENTRO,r.end+CENTRO,Vector2(r.position.x,r.end.y)+CENTRO]))
 for c in CASAS:
  var q=Vector2(c[0],c[1])+CENTRO;var n=Vector2(sin(c[4]),cos(c[4]))*c[3]*.5;var u=Vector2(n.y,-n.x).normalized()*c[2]*.5
  rings.append(PackedVector2Array([q+n+u,q+n-u,q-n-u,q-n+u]))
 for r in PIEDRAS:
  var aro=PackedVector2Array()
  for k in 9:aro.append(Vector2(r[0],r[1])+CENTRO+Vector2.from_angle(TAU*k/8.)*r[2])
  rings.append(aro)
 for r in ARBOLES:trees.append([en(Vector2(r[0],r[1])),r[3]])
