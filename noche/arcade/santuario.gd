extends RefCounted
## Segundo mapa del Arcade: el Santuario de la Virgen de la Cabeza sobre su cerro.
## No es una maqueta a escala: guarda lo que se reconoce (plaza con casas de
## cofradías, arco, calzada, fachada con espadaña, carretas, carretera en S y la
## Virgen de la Paz) en un circuito en ocho con tres subidas.
## Es sólo la partida: suelo, choques, visión y caminos. Lo que se ve está en
## santuario_obra.gd y lee estas mismas tablas.
const UP=Vector3.UP
const ORIGEN=Vector3(300,0,0) # lejos de la ciudad, que se oculta
const CENTRO=Vector2(300,0)
const BOUNDS=Rect2(236,-52,128,104)
const BRIDGE=Rect2()
const NOMBRE="SANTUARIO"
var ladera:=true # hay cuestas: el suelo no está a cota cero
var aceras: # quien pregunta por la acera quiere la cota
 get:return self
const ALTO=10. # cota de la explanada
# --- Relieve: malla regular, la misma que se dibuja ---------------------------
const PASO=1.5
const ESQUINA=Vector2(-72,-60)
const NX=97
const NZ=81
const CORTE=-13. # hasta aquí baja el cantil
const PENDIENTE=1.05 # metros por metro que se suben andando
# Caminos: medio ancho, caída lateral, suelo y puntos (x,z,cota).
enum {HIERBA,LOSA,TIERRA,ASFALTO}
const CAMINOS=[
 [4.6,4.5,ASFALTO,[Vector3(-34,20,0),Vector3(-26,34,0),Vector3(-12,40,1.0),Vector3(6,40,2.8),Vector3(24,38,5.),Vector3(37,34,7.4),Vector3(43,28,9.3),Vector3(42,23,10.)]],
 [4.4,4.5,TIERRA,[Vector3(-36,-14,0),Vector3(-30,-27,.9),Vector3(-16,-33,1.4),Vector3(4,-34,1.8),Vector3(20,-36,4.6),Vector3(36,-36.5,7.4),Vector3(45,-32,9.2),Vector3(46,-26,10.)]],
 # Cornisa: rodea la iglesia por detrás, asomada a la lava.
 [2.4,4.,TIERRA,[Vector3(44,29,8.9),Vector3(53,26,7.8),Vector3(58.8,14,7.2),Vector3(60,0,7.),Vector3(58.8,-14,7.2),Vector3(54,-29,8.),Vector3(47,-33,8.9)]],
 [3.,3.5,TIERRA,[Vector3(4,38,2.7),Vector3(-1,31,5.2),Vector3(-3,24,6.4)]],
 [3.,3.5,TIERRA,[Vector3(-3,22,6.4),Vector3(-5,13,5.5),Vector3(-4,3,5.2)]],
 [2.8,3.5,TIERRA,[Vector3(-8,-28,1.6),Vector3(-6,-16,3.4),Vector3(-4,-4,5.1)]],
 [5.,3.,LOSA,[Vector3(-29,2,0),Vector3(-22,1.8,.4),Vector3(-4,-.6,5.2),Vector3(4,-1,8.3),Vector3(9.5,-1,10.)]],
]
# Rellanos: rectángulo, cota, caída y suelo.
const RELLANOS=[
 [Rect2(-52,-19,25,42),0.,5.,ASFALTO],
 [Rect2(-26,-44,40,17),1.7,5.,TIERRA],
 [Rect2(-9,17,13,12),6.4,4.5,LOSA],
]
const EXPLANADA=Rect2(9,-25.5,46.5,48)
# --- Edificios: centro, tamaño, cota de arranque y giro ------------------------
# Casas: x, z, ancho de fachada, fondo, giro (hacia dónde mira la puerta), lámina.
const CASAS=[
 [-55.5,-13.,9.4,8.,PI*.5,0],[-56.2,-1.5,9.4,8.,PI*.5,3],[-56.,10.,9.4,8.,PI*.5,1],[-52.6,21.5,9.4,8.,PI*.5,2],
 [-44.,-24.,9.4,8.,0.,1],[-41.,29.5,9.4,8.,PI,0],[-22.,14.5,9.4,8.,-PI*.5,3],[-23.,-13.,9.4,8.,-PI*.5,2],
 [-23.,-46.,9.4,7.,0.,0],[-9.5,-46.4,9.4,7.,0.,2],
]
const CASA_ALTO=8.
const PX=26./1932. # metros por píxel de la lámina de la fachada
const IGLESIA=Rect2(34,-18.76,17,32.88) # la fachada es el lado x=34
const PUERTA_Z=-1. # centro de la puerta
const PUERTA_ANCHO=2.75
# Alas macizas a los lados del atrio: z desde, z hasta, fondo.
const ALAS=[[-18.76,-8.64,42.],[5.9,14.12,42.]]
# Nave de cañón: cuatro tramos con capilla a cada lado, reja y altar mayor.
const NAVE=Rect2(35,-8,14,14) # hueco libre; el eje es z=-1
const TRAMO=3.5
const IMPOSTA=5.4 # de aquí arranca la bóveda
const CAPILLA=2.7 # fondo de las capillas
const CAPILLA_ANCHO=2.7
const CAPILLA_ALTO=4.3
# Por tramo y lado: capilla con su retablo (celda) o -1, muro reventado al exterior.
const CAPILLAS=[[0,3],[2,-1],[-1,1],[1,0]]
const FONDO=54.6
const PRESBITERIO=Vector2(-5.2,3.2)
const REJA_ALTO=6.4
# [mural, tramo o -1 = sobre la puerta, lado]
const MURALES=[[2,-1,0],[0,0,1],[1,1,0],[3,3,1]]
const LAMPARAS=[[40.25,-1.,5.2]]
# [x, z, dibujo, ancho de celda en metros]
const ENSERES=[[51.6,-4.1,4,1.95],[51.6,2.1,4,1.95],[42.2,-9.6,3,2.],[45.2,4.2,2,2.3],[39.,8.7,3,1.7]]
const BANCOS=[[38.8,-5.],[41.2,-4.7],[43.,3.]]
const ARCO=[Vector2(-23.4,-4.),Vector2(-23.4,8.)] # al pie de la calzada
const ARCO_LUZ=6.2
const VIRGEN=Vector2(-3,23)
# Pretil de la explanada: tramos con paso libre donde llegan los caminos.
const PRETIL=[
 [Vector2(9,-25.5),Vector2(9,-7.2)],[Vector2(9,5.2),Vector2(9,22.5)],
 [Vector2(9,-25.5),Vector2(40.2,-25.5)],[Vector2(51.4,-25.5),Vector2(55.5,-25.5)],
 [Vector2(9,22.5),Vector2(36.6,22.5)],[Vector2(47.4,22.5),Vector2(55.5,22.5)],
 [Vector2(55.5,-25.5),Vector2(55.5,22.5)],
]
# Carretas y árboles: x, z, celda, alto. La celda ardiendo da luz.
const CARRETAS=[[-19,-38.6,0,3.6],[-12.5,-39,3,4.5],[-2,-41,1,3.7],[6,-40,4,3.4],[-22,-30,5,3.3],[9,-29.5,2,3.5],[-1,-29.5,0,3.6],[-47,17,2,3.5],[-31,-16.5,1,3.7],[14,14,3,4.5],[27,-17,5,3.3],[-14,35,4,3.4],[27,31.5,1,3.7]]
const ARBOLES=[
 [-13,8.5,0,8.5],[-12,-8,1,7.],[-1,9,5,6.6],[2,-9.5,4,8.8],[-12,18,3,6.2],[-17,27,0,8.6],[8,31,1,7.],[16,28,4,8.4],[30,26,2,10.5],[-15,-21,2,10.],[2,-21,0,8.4],[14,-29,5,6.6],[28,-29,1,7.2],[34,-43,2,10.5],[20,-44,4,8.6],
 [-36,-37,2,10.],[-46,-34,0,8.4],[-42,39,2,10.4],[-29,42,1,7.],[14,45,0,8.4],[33,40,2,10.5],[49,33,0,8.4],[55,-31,0,8.4],[-7,-13.5,3,5.6],[-16,13.5,5,6.4],[53,27,4,8.4],
 [15,-16,0,6.8],[14.5,8.5,1,5.8],[27,18.6,3,6.2],[29,-22.6,1,6.],
]
const MATAS=[[-19.5,-7.2,6],[-19.5,10.6,6],[-14,-5.6,7],[-9,5.,7],[1,5.4,6],[2,-7,7],[-9,28,7],[3,28.5,6],[-15,-14,7],[11,25,7],[20,33,7],[31,-32,7],[12,-27.6,7],[21,25.4,6],[-33,31,6],[-11,-26,7],[33,-40,7],[44,37,6],[-49,29,7],[-50,-24,6],[10.8,-23.8,6],[10.8,20.8,6],[25,-28.,7],[33,25.6,7],[52,-35,7]]
# Bolos de granito: x, z, radio, alto.
const PENAS=[[-8,-10,1.7,1.5],[-16,7.4,1.3,1.1],[5,12,2.2,2.],[-9,11.,1.1,.9],[3.5,-14,2.4,2.3],[-2,-21,1.4,1.2],[-14,21,1.6,1.4],[12,33,1.5,1.3],[17,-27.5,1.7,1.6],[31,-41,2.,1.8],[50,-39,2.4,2.2],[-38,-31,1.8,1.6],[-33,40,2.1,1.9],[24,43,2.,1.7],[45,40,2.4,2.1],[-48,33,2.,1.8],[-7,34.5,1.2,1.],[56,24,1.6,1.7]]
const HORNACINAS=[Vector2(-15,-4.6),Vector2(-9.5,5.6),Vector2(-1,-6.6),Vector2(4.5,5.)]
const FAROLAS=[Vector2(-31,-9.),Vector2(-30,9.8),Vector2(-46,-5),Vector2(-43,13),Vector2(-18,38.5),Vector2(12,34.4),Vector2(32,35),Vector2(12.4,-11.4),Vector2(14,6.5),Vector2(28,-10),Vector2(28,8.4),Vector2(38.6,-22.4),Vector2(35.4,20.4),Vector2(-9,-34),Vector2(-9.2,18)]
const PIRAS=[[-39,3,2],[-48,-17,0],[-16,-35.5,2],[1,-36.5,3],[20,-14,1],[22,11,2],[-6,26.5,5],[33,-39,0],[-20,36.5,1],[47,-6,5],[37.2,4.2,5]]
const AJUSTICIADOS=[[-26.6,-4.6,2],[-26.5,11,0],[12,-6.4,1],[12,4.4,1],[22,-22,7],[35.4,18.4,3],[-28,-31,2],[7,43.6,0],[47,-17,2],[-1.5,18.3,1]]
# Saltos. Los azules cruzan medio mapa y siempre caen en el mismo sitio.
const SUBIDAS=[[Vector2(-30.4,-6.2),Vector2(17,-10),15.],[Vector2(-8,-38),Vector2(24,-15.5),15.],[Vector2(2,20),Vector2(21,8),14.],[Vector2(20,40),Vector2(26,13),15.],[Vector2(53.4,-16.5),Vector2(12,-34.5),17.]]
const IMPULSOS=[Vector2(-37,15),Vector2(-20,-34.5),Vector2(19,2),Vector2(29,34),Vector2(-14,3.5)]
# Recogidas: el orden es el de pickups.gd.
const INICIO=Vector2(-40,-4)
const ARMAS=[Vector2(51,-1),Vector2(-3,20.4),Vector2(18,-4),Vector2(-44,6),Vector2(-14,-30),Vector2(-27,35.5),Vector2(28,-36)]
const SUMINISTROS=[Vector2(-36,9),Vector2(-30,-22),Vector2(5,-32),Vector2(38,-33),Vector2(16,-1),Vector2(30,-19),Vector2(46,-1),Vector2(20,16),Vector2(30,34),Vector2(2,41),Vector2(-31,28),Vector2(-12,.5),Vector2(-5,8),Vector2(-6,-12)]
const TESOROS=[Vector2(50.6,-4),Vector2(-24,-41.5),Vector2(53.6,14),Vector2(-50,-8)]
const SECRETOS=[Vector2(60,1),Vector2(11.5,-40),Vector2(-7.4,27.4),Vector2(53.4,10),Vector2(-38,36)]
const BARRILES=[Vector2(-47,0),Vector2(-34,-13),Vector2(-32,16),Vector2(-24,-36),Vector2(24,-8),Vector2(24,6),Vector2(12,37),Vector2(40,-31)]
const COFRES=[Vector2(-50,-12),Vector2(-49,14),Vector2(-29,-19),Vector2(-24.5,-39),Vector2(10,-42),Vector2(11,-13),Vector2(11,12),Vector2(32,-13),Vector2(32,12),Vector2(53.6,7),Vector2(47,-12.4),Vector2(-8,19),Vector2(-20,42),Vector2(49,28.6)]
const BOMBAS=[Vector2(47,2),Vector2(-6.5,20),Vector2(-24,-31),Vector2(53,-20),Vector2(-31,35.5)]

# Lo que el director esperaría de los tejados de la ciudad, aquí en llano.
class SinTejados extends RefCounted:
 var nivel=null
 var subidas:Array=[]
 var nodos:Dictionary={}
 var de:WeakRef
 var mapa:
  get:return de.get_ref()
 static func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
 func en(_q)->int:return -1
 func suelo(_i,q:Vector2)->float:return mapa.cota(q.x,q.y)
 func sobre(_p)->bool:return false
 func vecinos_de(_p)->Array:return []
 func desatascar(_p):pass
 func colocar_subidas(_a,_b,_c):pass
 func normal_en(p:Vector3)->Vector3:return mapa.normal(p.x,p.z)
 func rincones(_n:int,llega:=false)->Array:return mapa.sitios(BOMBAS) if llega else []
 func montar(parent:Node3D,_calor):
  if parent.has_node("SubidasSantuario"):return
  var raiz=Node3D.new();raiz.name="SubidasSantuario";parent.add_child(raiz)
  for s in subidas:preload("res://noche/arcade/impulsos.gd").plataforma(raiz,s.p,true,atan2(s.v.x,s.v.z))

var cotas:=PackedFloat32Array()
var suelos:=PackedByteArray()
var cajas:Array=[] # [cx,cz,cos,sen,medio x,medio z,y0,y1,redondeo,tapa la vista]
var celdas:Dictionary={}
var nodes=AStar3D.new()
var cells:Dictionary={} # paredes en tramos, para las manchas de sangre
var arranque:Vector3
var mirada:=0.
var entrada_final:Vector3
var rings:Array=[]
var edges:Array=[]
var cuts:Array=[]
var trees:Array=[]
var fires:Array=[]
var bells:Array=[]
var supplies:Array=[]
var bot_points:Array[Vector3]=[]
var tejados:=SinTejados.new()
var saltos:Array=[]
var arcade_limite_z=INF
var arcade_limite_perfil:=PackedVector2Array()
var has_roof=false
var has_props=false
# Vacíos: los lee quien prepara una partida de ciudad.
var SUPPLIES:Array=[]
var STARTS:Array=[]
var enemies:Array=[]
var reachable:Array=[]
var decorado:Array=[]
var luces:Array=[] # {"p","fuego"}: focos fijos del mapa
var fuegos:Array=[]

static func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func _init():
 tejados.de=weakref(self)
 arranque=Vector3(INICIO.x+ORIGEN.x,0,INICIO.y);mirada=atan2(16.6,-6.4);entrada_final=Vector3(36.4+ORIGEN.x,ALTO,PUERTA_Z)
 STARTS=[arranque];enemies=[]
 relieve()
 poner_choques()
 vestir()
 make_nav()
 preparar_saltos()
 plano()

# --- Suelo ---------------------------------------------------------------------
# Contorno del peñasco: 1 dentro, 0 en el filo.
static func margen(x:float,z:float)->float:
 var a=atan2(z,x)
 var r=pow(pow(absf(x)/64.,3.)+pow(absf(z)/50.,3.),1./3.)
 return 1.-r-.012*sin(a*9.+1.)-.008*sin(a*21.)
static func natural(x:float,z:float)->float:
 var d=Vector2((x-30.)/42.,(z+1.)/38.).length()
 var h=ALTO*.93*(1.-smoothstep(.42,1.,d))
 return h+(sin(x*.31+z*.17)*.30+sin(x*.13-z*.41)*.24)*smoothstep(-20.,-8.,x)
func relieve():
 cotas.resize(NX*NZ);suelos.resize(NX*NZ)
 for j in NZ:
  for i in NX:
   var p=ESQUINA+Vector2(i,j)*PASO;var h=natural(p.x,p.y);var s=HIERBA;var peso=.45
   for r in RELLANOS:
    var fuera=p.distance_to(p.clamp(r[0].position,r[0].end))
    if fuera>=r[2]:continue
    var w=1.-smoothstep(0.,r[2],fuera);h=lerpf(h,r[1],w)
    if w>peso:s=r[3]
   # El último camino manda: la calzada pisa a los demás en los cruces.
   for c in CAMINOS:
    var cerca=INF;var alto=0.
    for k in c[3].size()-1:
     var a:Vector3=c[3][k];var b:Vector3=c[3][k+1];var ab=Vector2(b.x-a.x,b.y-a.y)
     var t=clampf((p-Vector2(a.x,a.y)).dot(ab)/ab.length_squared(),0.,1.)
     var d=p.distance_to(Vector2(a.x,a.y)+ab*t)
     if d<cerca:cerca=d;alto=lerpf(a.z,b.z,t)
    if cerca>=c[0]+c[1]:continue
    var w=1.-smoothstep(c[0],c[0]+c[1],cerca);h=lerpf(h,alto,w)
    if cerca<c[0]+.2:s=c[2]
   if EXPLANADA.grow(.01).has_point(p):h=ALTO;s=LOSA
   var m=margen(p.x,p.y);h=maxf(h,0.)
   if m<0.:h=lerpf(h,CORTE,smoothstep(0.,-.085,m));s=HIERBA
   cotas[j*NX+i]=h;suelos[j*NX+i]=s
func cota(x:float,z:float)->float:
 var u=(x-ORIGEN.x-ESQUINA.x)/PASO;var v=(z-ESQUINA.y)/PASO
 if u<0. or v<0. or u>=NX-1 or v>=NZ-1:return CORTE
 var i=int(u);var j=int(v);u-=i;v-=j;var k=j*NX+i
 if u+v<1.:return cotas[k]+(cotas[k+1]-cotas[k])*u+(cotas[k+NX]-cotas[k])*v
 return cotas[k+NX+1]+(cotas[k+NX]-cotas[k+NX+1])*(1.-u)+(cotas[k+1]-cotas[k+NX+1])*(1.-v)
func altura(p:Vector3)->float:return cota(p.x,p.z)
func normal(x:float,z:float)->Vector3:
 return Vector3(cota(x-.5,z)-cota(x+.5,z),1.,cota(x,z-.5)-cota(x,z+.5)).normalized()
func en(q:Vector2,alza:=0.)->Vector3:
 return Vector3(q.x+ORIGEN.x,cota(q.x+ORIGEN.x,q.y)+alza,q.y)
func sitios(lista:Array)->Array:
 var r=[]
 for q in lista:r.append(en(q))
 return r

# --- Choques -------------------------------------------------------------------
func caja(c:Vector2,medio:Vector2,giro:float,y0:float,y1:float,radio:=0.,opaca:=true):
 var k=cajas.size();c.x+=ORIGEN.x
 cajas.append([c.x,c.y,cos(giro),sin(giro),medio.x,medio.y,y0,y1,radio,opaca])
 if radio==0. and y1-y0>1.6:fachadas(c,medio,giro,y0,y1)
 var lejos=medio.length()+radio+1.3
 for ix in range(floori((c.x-lejos)/4.),floori((c.x+lejos)/4.)+1):
  for iz in range(floori((c.y-lejos)/4.),floori((c.y+lejos)/4.)+1):
   var q=Vector2i(ix,iz)
   if not celdas.has(q):celdas[q]=[]
   celdas[q].append(k)
func fachadas(c:Vector2,medio:Vector2,giro:float,y0:float,y1:float):
 var u=Vector2.from_angle(giro)*medio.x;var w=Vector2(-sin(giro),cos(giro))*medio.y;var p=[c+u+w,c-u+w,c-u-w,c+u-w]
 for i in 4:
  var a=p[i];var b=p[(i+1)%4]
  if a.distance_to(b)<.8:continue
  var fila=[a,b,0.,y1,null,y0];var lo=Vector2i((a.min(b)/8.).floor());var hi=Vector2i((a.max(b)/8.).floor())
  for x in range(lo.x,hi.x+1):
   for z in range(lo.y,hi.y+1):
    var q=Vector2i(x,z)
    if not cells.has(q):cells[q]=[]
    cells[q].append(fila)
func tabique(a:Vector2,b:Vector2,grueso:float,y0:float,y1:float):
 caja((a+b)*.5,Vector2(a.distance_to(b)*.5,grueso*.5),(b-a).angle(),y0,y1)
func muro(a:Vector2,b:Vector2,grueso:float,y0:float,alto:float,huecos:Array):
 var u=(b-a).normalized();var s=0.
 for h in huecos:
  if h[0]>s:tabique(a+u*s,a+u*h[0],grueso,y0-1.,y0+alto)
  tabique(a+u*h[0],a+u*(h[0]+h[1]),grueso,y0+(h[2] if h[3] else -1.),y0+alto)
  s=h[0]+h[1]
 if s<a.distance_to(b):tabique(a+u*s,b,grueso,y0-1.,y0+alto)
func poner_choques():
 for c in CASAS:
  var q=Vector2(c[0],c[1]);var y=en(q).y
  caja(q,Vector2(c[2]*.5,c[3]*.5),-c[4],y-2.,y+CASA_ALTO+2.4)
 var z0=IGLESIA.position.y;var z1=IGLESIA.end.y
 muro(Vector2(34.4,z0),Vector2(34.4,z1),1.1,ALTO,13.,[[PUERTA_Z-PUERTA_ANCHO*.5-z0,PUERTA_ANCHO,3.6,true]])
 nave()
 var largo=ARCO[0].distance_to(ARCO[1]);var base=en((ARCO[0]+ARCO[1])*.5).y
 muro(ARCO[0],ARCO[1],1.8,base,9.4,[[(largo-ARCO_LUZ)*.5,ARCO_LUZ,6.4,true]])
 for p in PRETIL:tabique(p[0],p[1],.5,-2.,ALTO+.95)
 var y=en(VIRGEN).y
 caja(VIRGEN,Vector2.ZERO,0.,y-1.,y+9.,1.75)
 for r in CARRETAS:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-1.,h+2.2,1.35)
 for r in ARBOLES:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-1.,h+r[3]*.4,.42)
 for r in PENAS:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-2.,h+r[3]*.86,r[2]*.80)
 for q in HORNACINAS:
  var h=en(q).y;caja(q,Vector2(.42,.42),0.,h-1.,h+2.5)
 for q in FAROLAS:
  var h=en(q).y;caja(q,Vector2.ZERO,0.,h-1.,h+4.2,.13)
func nave():
 var x0:float=NAVE.position.x;var x1:float=NAVE.end.x;var y0:float=ALTO-1.;var arriba:float=ALTO+IMPOSTA+2.
 for lado in 2:
  var z:float=NAVE.position.y if lado==0 else NAVE.end.y;var s=-1. if lado==0 else 1.
  # Machones entre capillas, con el muro que cierra encima del arco.
  for k in 5:
   var medio=(TRAMO-CAPILLA_ANCHO)*.5
   var a=x0+k*TRAMO-medio;var b=a+medio*2.
   caja(Vector2((maxf(a,x0-.1)+b)*.5,z+s*CAPILLA*.5),Vector2((b-maxf(a,x0-.1))*.5,CAPILLA*.5),0.,y0,arriba)
  for k in 4:
   var c=x0+(k+.5)*TRAMO
   caja(Vector2(c,z+s*CAPILLA*.5),Vector2(CAPILLA_ANCHO*.5,CAPILLA*.5),0.,ALTO+CAPILLA_ALTO,arriba)
   if CAPILLAS[k][lado]>=0:caja(Vector2(c,z+s*(CAPILLA+.3)),Vector2(TRAMO*.5,.3),0.,y0,arriba)
   # Mesa del altar: medio parapeto dentro de la capilla.
   if CAPILLAS[k][lado]>=0:caja(Vector2(c,z+s*(CAPILLA-.4)),Vector2(1.05,.4),0.,y0,ALTO+1.)
 # Ala norte y ala sur, por fuera de las capillas.
 for a in ALAS:
  var z0:float=a[0] if a[0]<0. else NAVE.end.y+CAPILLA;var z1:float=NAVE.position.y-CAPILLA if a[0]<0. else a[1]
  # El tramo reventado se abre paso hasta la calle por en medio del ala.
  var hueco=x0+(2.5 if a[0]<0. else 1.5)*TRAMO;var m=CAPILLA_ANCHO*.5
  for par in [[34.4,minf(a[2],hueco-m)],[minf(a[2],hueco+m),a[2]]]:
   if par[1]-par[0]>.1:caja(Vector2((par[0]+par[1])*.5,(z0+z1)*.5),Vector2((par[1]-par[0])*.5,(z1-z0)*.5),0.,y0,ALTO+11.8)
  if hueco<a[2]:caja(Vector2(minf(hueco,a[2]),(z0+z1)*.5),Vector2(m,(z1-z0)*.5),0.,ALTO+CAPILLA_ALTO,ALTO+11.8)
 # Muro del arco toral y presbiterio.
 caja(Vector2(x1+.4,(NAVE.position.y+PRESBITERIO.x)*.5-1.35),Vector2(.4,(PRESBITERIO.x-NAVE.position.y)*.5+1.35),0.,y0,ALTO+12.)
 caja(Vector2(x1+.4,(NAVE.end.y+PRESBITERIO.y)*.5+1.35),Vector2(.4,(NAVE.end.y-PRESBITERIO.y)*.5+1.35),0.,y0,ALTO+12.)
 for z in [PRESBITERIO.x-.4,PRESBITERIO.y+.4]:caja(Vector2((x1+FONDO)*.5,z),Vector2((FONDO-x1)*.5,.4),0.,y0,ALTO+8.)
 caja(Vector2(FONDO+.2,PUERTA_Z),Vector2(.4,(PRESBITERIO.y-PRESBITERIO.x)*.5+.8),0.,y0,ALTO+8.)
 # Reja: dos paños fijos y la puerta abierta en medio. No tapa la vista.
 for s in [-1.,1.]:caja(Vector2(x1+.1,PUERTA_Z+s*2.95),Vector2(.12,1.25),0.,y0,ALTO+REJA_ALTO,0.,false)
 caja(Vector2(FONDO-1.5,PUERTA_Z),Vector2(.6,1.9),0.,y0,ALTO+1.1)
 for b in BANCOS:caja(Vector2(b[0],b[1]),Vector2(.42,1.7),0.,y0,ALTO+.95)
# Piras y ajusticiados: mismas tablas que la ciudad.
func vestir():
 var D=preload("res://noche/arcade/decorado_infernal.gd")
 for r in PIRAS:
  var p=en(Vector2(r[0],r[1]))
  decorado.append({"tipo":r[2],"p":p,"r":D.PIEZAS[r[2]][2]});fuegos.append([p,4.6])
  caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,p.y-1.,p.y+1.3,D.PIEZAS[r[2]][2]);luces.append({"p":p+UP*1.1,"fuego":true})
 for r in AJUSTICIADOS:
  var p=en(Vector2(r[0],r[1]));decorado.append({"figura":r[2],"p":p,"r":.3});caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,p.y-1.,p.y+2.6,.3)
 for r in CARRETAS:
  if r[2]==3:var p=en(Vector2(r[0],r[1]));fuegos.append([p,5.4]);luces.append({"p":p+UP*1.5,"fuego":true})
 for r in ARBOLES:
  if r[2]==4:var p=en(Vector2(r[0],r[1]));fuegos.append([p,6.2]);luces.append({"p":p+UP*3.,"fuego":true})
 for q in FAROLAS:luces.append({"p":en(q,3.9),"fuego":false})
 for q in HORNACINAS:luces.append({"p":en(q,1.4),"fuego":false})
static func dentro(x:float,z:float,r:float)->bool:
 return margen(x-ORIGEN.x,z)>r/48.
func tapado(p:Vector3,r:float)->bool:
 for k in celdas.get(Vector2i(floori(p.x/4.),floori(p.z/4.)),[]):
  var b=cajas[k]
  if p.y>=b[7]-.005 or p.y+1.5<=b[6]:continue
  var dx=p.x-b[0];var dz=p.z-b[1]
  var u=absf(dx*b[2]+dz*b[3])-b[4];var v=absf(dz*b[2]-dx*b[3])-b[5];var t=r+b[8]
  if u<=0. and v<t or v<=0. and u<t or u*u+v*v<t*t and u>0. and v>0.:return true
 return false
func blocked(p:Vector3,r:float=.34)->bool:
 if not dentro(p.x,p.z,r):return true
 # Dentro del monte sólo se está si te lo pide quien no sabe la cota.
 if p.y>.01 and cota(p.x,p.z)>p.y+.62:return true
 return tapado(p if p.y>.01 else Vector3(p.x,maxf(p.y,cota(p.x,p.z)),p.z),r)
func surface(x:float,z:float,y:float)->float:
 var h=cota(x,z)
 for k in celdas.get(Vector2i(floori(x/4.),floori(z/4.)),[]):
  var b=cajas[k]
  if b[7]>y+.02 or b[7]<=h:continue
  var dx=x-b[0];var dz=z-b[1]
  var u=maxf(absf(dx*b[2]+dz*b[3])-b[4],0.);var v=maxf(absf(dz*b[2]-dx*b[3])-b[5],0.)
  if u*u+v*v<=(.28+b[8])*(.28+b[8]):h=b[7]
 return h
func visible(a:Vector3,b:Vector3,_exclude=null)->bool:
 var v=b-a;var largo=Vector2(v.x,v.z).length()
 # El monte también tapa.
 var n=ceili(largo/1.6)
 for i in range(1,n):
  var p=a+v*(float(i)/n)
  if cota(p.x,p.z)>p.y+.05:return false
 var vistas={}
 var pasos=maxi(1,ceili(largo/2.))
 for i in pasos+1:
  var p=a+v*(float(i)/pasos)
  for k in celdas.get(Vector2i(floori(p.x/4.),floori(p.z/4.)),[]):
   if vistas.has(k):continue
   vistas[k]=true
   if cajas[k][9] and corta(cajas[k],a,v):return false
 return true
static func corta(b:Array,a:Vector3,v:Vector3)->bool:
 var dx=a.x-b[0];var dz=a.z-b[1];var t0=0.;var t1=1.
 if b[8]>0.:
  var A=v.x*v.x+v.z*v.z;var B=dx*v.x+dz*v.z;var C=dx*dx+dz*dz-b[8]*b[8]
  if A<1e-9:
   if C>0.:return false
  else:
   var D=B*B-A*C
   if D<=0.:return false
   D=sqrt(D);t0=maxf(t0,(-B-D)/A);t1=minf(t1,(-B+D)/A)
 else:
  for eje in [[dx*b[2]+dz*b[3],v.x*b[2]+v.z*b[3],b[4]],[dz*b[2]-dx*b[3],v.z*b[2]-v.x*b[3],b[5]]]:
   if absf(eje[1])<1e-9:
    if absf(eje[0])>eje[2]:return false
   else:
    var q0=(-eje[2]-eje[0])/eje[1];var q1=(eje[2]-eje[0])/eje[1]
    t0=maxf(t0,minf(q0,q1));t1=minf(t1,maxf(q0,q1))
 if absf(v.y)<1e-9:
  if a.y<b[6] or a.y>b[7]:return false
 else:
  var q0=(b[6]-a.y)/v.y;var q1=(b[7]-a.y)/v.y
  t0=maxf(t0,minf(q0,q1));t1=minf(t1,maxf(q0,q1))
 return t0<t1

# --- Moverse -------------------------------------------------------------------
# Cuesta abajo, siempre; cuesta arriba, hasta la pendiente que se sube andando.
func sube(p:Vector3,q:Vector3)->bool:
 var h=cota(q.x,q.z)
 return h<=p.y+.03 or h-maxf(p.y,cota(p.x,p.z))<=PENDIENTE*Vector2(q.x-p.x,q.z-p.z).length()+.03
func slide(p:Vector3,delta:Vector3)->Vector3:
 var n=maxi(1,ceili(delta.length()/.24));var d=Vector3(delta.x,0.,delta.z)/n;var y=p.y
 var clavado=tapado(p,.34)
 for i in n:
  for paso in [d,Vector3(d.x,0,0),Vector3(0,0,d.z)]:
   if paso==Vector3.ZERO:continue
   var q=p+paso
   if not dentro(q.x,q.z,.34) or not sube(p,q):continue
   if tapado(Vector3(q.x,maxf(q.y,cota(q.x,q.z)),q.z),.34) and not clavado:continue
   p=q;p.y=maxf(p.y,cota(p.x,p.z));break
 # Arrimado a una pared en diagonal, resbala a lo largo.
 return Vector3(p.x,y,p.z)
# ¿Se llega andando en línea recta? Lo usa la horda en las cuestas.
func recto(a:Vector3,b:Vector3)->bool:
 var v=(b-a)*Vector3(1,0,1);var n=ceili(v.length()/.7);var p=Vector3(a.x,cota(a.x,a.z),a.z)
 for i in range(1,n):
  var q=a+v*(float(i)/n);q.y=cota(q.x,q.z)
  if not sube(p,q) or tapado(q,.44):return false
  p=q
 return true
func make_nav():
 var grid={}
 for iz in range(-50,51,2):
  for ix in range(-62,63,2):
   var at=en(Vector2(ix,iz))
   if blocked(at,.66) or normal(at.x,at.z).y<.74:continue
   var id=bot_points.size();bot_points.append(at);nodes.add_point(id,at)
   for off in [Vector2i(-2,0),Vector2i(0,-2),Vector2i(-2,-2),Vector2i(2,-2)]:
    var j=grid.get(Vector2i(ix,iz)+off,-1)
    if j<0:continue
    var q=bot_points[j]
    if absf(q.y-at.y)>.78*Vector2(off).length():continue
    var libre=true
    for t in [.25,.5,.75]:
     var m=at.lerp(q,t);m.y=cota(m.x,m.z)
     if tapado(m,.58):libre=false;break
    if libre:nodes.connect_points(j,id)
   grid[Vector2i(ix,iz)]=id
 enlazar()
func enlazar():
 # La puerta cae entre dos filas de la rejilla: sus nodos se ponen a mano.
 var sitios_:Array=[31.,33.,34.4,36.,37.8,47.6,49.2,51.].map(func(x):return Vector2(x,PUERTA_Z))
 for z in [-7.,-3.,1.,5.]:
  for x in [37.,39.,41.,43.,45.,47.]:sitios_.append(Vector2(x,z))
 sitios_.append_array([Vector2(43.75,-9.5),Vector2(40.25,7.5),Vector2(40.25,9.5)])
 for q in sitios_:
  var at=en(q)
  if blocked(at,.5):continue
  var id=bot_points.size();bot_points.append(at);nodes.add_point(id,at)
  for j in id:
   if bot_points[j].distance_to(at)<2.5 and recto(at,bot_points[j]) and recto(bot_points[j],at):nodes.connect_points(id,j)
func waypoint(p:Vector3,q:Vector3)->Vector3:
 var ruta=nodes.get_point_path(nodes.get_closest_point(p),nodes.get_closest_point(q))
 if ruta.size()<=1:return q
 # Se salta los nodos que ya ve: sin zigzag de rejilla.
 for i in range(mini(4,ruta.size()-1),0,-1):
  if recto(p,ruta[i]):return ruta[i]
 return ruta[0]
# Cada salto azul se calcula una vez: alto de la parábola y dónde cae.
func preparar_saltos():
 var g=21.5
 for s in SUBIDAS:
  var a=en(s[0]);var b=en(s[1]);var cima=maxf(s[2],maxf(a.y,b.y)+2.)
  var vy=sqrt(2.*g*(cima-a.y));var t=vy/g+sqrt(2.*(cima-b.y)/g)
  tejados.subidas.append({"p":a,"v":(b-a)*Vector3(1,0,1)/t,"vy":vy,"meta":b,"msg":"¡AL SANTUARIO!" if b.y>a.y else "¡A LAS CARRETAS!"})
 for q in IMPULSOS:saltos.append({"p":en(q),"salidas":12})
func district(p:Vector3)->String:
 var x=p.x-ORIGEN.x;var z=p.z
 if IGLESIA.has_point(Vector2(x,z)):return "IGLESIA EN RUINAS"
 if EXPLANADA.has_point(Vector2(x,z)):return "EXPLANADA DEL SANTUARIO"
 if x<-26. and z>-20. and z<27.:return "PLAZA DE LAS COFRADÍAS"
 if z<-24.:return "CAMPAMENTO DE CARRETAS" if x<16. else "SENDERO DE LAS ENCINAS"
 if Vector2(x,z).distance_to(VIRGEN)<9.:return "VIRGEN DE LA PAZ"
 if z>28.:return "CARRETERA DEL SANTUARIO"
 return "LA CALZADA" if absf(z-1.)<8. else "CERRO DEL CABEZO"
# Plano de la pausa: contorno del cerro, edificios y arbolado.
func plano():
 var orilla=PackedVector2Array()
 for i in 72:
  var d=Vector2.from_angle(TAU*i/72.);var r=70.
  while r>20. and margen(d.x*r,d.y*r)<0.:r-=.5
  orilla.append(d*r+CENTRO)
 rings.append(orilla);rings.append(PackedVector2Array([EXPLANADA.position+CENTRO,Vector2(EXPLANADA.end.x,EXPLANADA.position.y)+CENTRO,EXPLANADA.end+CENTRO,Vector2(EXPLANADA.position.x,EXPLANADA.end.y)+CENTRO]))
 for c in CASAS:
  var q=Vector2(c[0],c[1])+CENTRO;var n=Vector2(sin(c[4]),cos(c[4]))*c[3]*.5;var u=Vector2(n.y,-n.x).normalized()*c[2]*.5
  rings.append(PackedVector2Array([q+n+u,q+n-u,q-n-u,q-n+u]))
 for r in [Rect2(34,-18.76,8,7.9),Rect2(34,8.8,8,5.3),NAVE]:rings.append(PackedVector2Array([r.position+CENTRO,Vector2(r.end.x,r.position.y)+CENTRO,r.end+CENTRO,Vector2(r.position.x,r.end.y)+CENTRO]))
 for r in ARBOLES:trees.append([en(Vector2(r[0],r[1])),r[3]])
