extends "res://noche/arcade/terreno.gd"
## Tramo de prueba de «La Subida»: la carretera del cerro, con el monte a la izquierda
## y el barranco de lava a la derecha. Todo se coloca con (s,d): metros de carretera
## recorridos y metros a un lado (negativo, hacia el monte).
const BOUNDS=Rect2(195,-37,210,74)
const ID="subida"
const NOMBRE="LA SUBIDA"
const ULTIMA="LA ÚLTIMA CUESTA"
const SITIO="LA CARRETERA"
const AVISOS=["¡ARRIBA!","¡ABAJO!"]
const LAVA=.3 # al empezar; luego sube (carreta.gd)
const Armas=preload("res://noche/armas.gd")
const REQUISITO={Armas.SHOTGUN:0,Armas.RIFLE:1,Armas.BRUSH:1,Armas.DOBLE:2,Armas.BALLESTA:3,Armas.LANZACOHETES:3,Armas.DESBROZADORA:3}
const OLAS=4 # lo que dura la prueba
const GENTIO=.95 # menos a pie: el peligro son las otras carretas
const MAX_VIVOS=14 # a la vez: que se vea quién viene
const VENTANA=42. # segundos en los que baja la horda de una oleada
const FILA=3 # demonios por fila, de más a más
const CASA_ALTO=8.
const EJE=[Vector3(-92,9,2.4),Vector3(-66,11,5.4),Vector3(-42,-5,9.2),Vector3(-16,-11,12.6),Vector3(8,5,16.2),Vector3(34,10,19.6),Vector3(60,-5,23.6),Vector3(90,-3,27.4)]
# --- Carretera --------------------------------------------------------------------
var via:PackedVector3Array # puntos (x, z, cota) cada metro y medio
var andado:PackedFloat32Array
var largo:=0.
var sd:PackedVector2Array # por vértice del relieve
var carreta=null # la pone el director
# Tablas que piden los demás módulos, en (x,z).
var CASAS:Array=[]
var CARRETAS:Array=[]
var ARBOLES:Array=[]
var MATAS:Array=[]
var PENAS:Array=[]
var FAROLAS:Array=[]
var PIRAS:Array=[]
var AJUSTICIADOS:Array=[]
var SUBIDAS:Array=[]
var IMPULSOS:Array=[]
var ARMAS:Array=[]
var SUMINISTROS:Array=[]
var TESOROS:Array=[]
var SECRETOS:Array=[]
var BARRILES:Array=[]
var COFRES:Array=[]
var BOMBAS:Array=[]
var RELLANOS:Array=[]
var CAMINOS:Array=[]
var MURETES:Array=[] # [centro, giro, medio largo]

func _init():
 esquina=Vector2(-105,-36);nx=141;nz=49;corte=-6.;mar=LAVA;doble=true;canto=.9
 tejados.de=weakref(self)
 trazar()
 colocar()
 relieve()
 arranque=en(sitio(6.,-3.));mirada=rumbo(6.);entrada_final=en(sitio(largo-14.,-3.))
 STARTS=[arranque]
 for m in MURETES:
  var y=en(m[0]).y;caja(m[0],Vector2(m[2],.26),m[1],y-1.5,y+1.02)
 plantar();vestir();make_nav();preparar_saltos();plano()
func trazar():
 for i in EJE.size()-1:
  var a:Vector3=EJE[maxi(0,i-1)];var b:Vector3=EJE[i];var c:Vector3=EJE[i+1];var e:Vector3=EJE[mini(EJE.size()-1,i+2)]
  var n=ceili(Vector2(c.x-b.x,c.y-b.y).length()/1.5)
  for k in n:
   var p=b.cubic_interpolate(c,a,e,float(k)/n);via.append(p)
 via.append(EJE.back());andado.append(0.)
 for i in range(1,via.size()):largo+=Vector2(via[i].x-via[i-1].x,via[i].y-via[i-1].y).length();andado.append(largo)
 sd.resize(nx*nz)
 for j in nz:
  for i in nx:
   var p=esquina+Vector2(i,j)*PASO;var mejor=INF;var r=Vector2.ZERO
   for k in via.size()-1:
    var a=Vector2(via[k].x,via[k].y)
    if a.distance_squared_to(p)>mejor+9.:continue
    var ab=Vector2(via[k+1].x,via[k+1].y)-a;var t=clampf((p-a).dot(ab)/ab.length_squared(),0.,1.);var q=p-a-ab*t;var m=q.length_squared()
    if m<mejor:mejor=m;r=Vector2(andado[k]+(andado[k+1]-andado[k])*t,q.length()*(1. if ab.cross(q)>=0. else -1.))
   sd[j*nx+i]=r
# (x,z) sin el desplazamiento del mapa -> metros de carretera y metros al lado.
func carril(x:float,z:float)->Vector2:
 var u=clampf((x-esquina.x)/PASO,0.,nx-1.01);var v=clampf((z-esquina.y)/PASO,0.,nz-1.01);var i=int(u);var j=int(v);u-=i;v-=j;var k=j*nx+i
 return sd[k].lerp(sd[k+1],u).lerp(sd[k+nx].lerp(sd[k+nx+1],u),v)
func de(p:Vector3)->Vector2:return carril(p.x-ORIGEN.x,p.z)
func tramo(s:float)->Array: # [punto, dirección]
 var i=clampi(andado.bsearch(clampf(s,0.,largo))-1,0,via.size()-2);var t=clampf((s-andado[i])/(andado[i+1]-andado[i]),0.,1.)
 return [via[i].lerp(via[i+1],t),(via[i+1]-via[i])]
func rasante(s:float)->float:return tramo(s)[0].z
func sitio(s:float,d:float)->Vector2:
 var t=tramo(s);var u=Vector2(t[1].x,t[1].y).normalized();return Vector2(t[0].x,t[0].y)+Vector2(-u.y,u.x)*d
func rumbo(s:float)->float: # como la vista del jugador
 var u:Vector3=tramo(s+1.2)[0]-tramo(s-1.2)[0];return atan2(u.x,-u.y)
func ancho(s:float)->float: # medio ancho: se abre en las paradas
 return 9.2+2.6*exp(-pow((s-8.)/9.,2.))+2.4*exp(-pow((s-largo*.5)/10.,2.))+3.2*exp(-pow((s-largo+13.)/12.,2.))
func margen(x:float,z:float)->float:
 var q=carril(x,z);return (ancho(q.x)-absf(q.y))/48.
func natural(x:float,z:float)->float:
 var q=carril(x,z);var ondas=sin(x*.43+z*.21)*.10+sin(x*.19-z*.51)*.10
 return rasante(q.x)+ondas*smoothstep(4.6,6.5,absf(q.y))+maxf(0.,-q.y-6.6)*.22
func fuera(x:float,z:float)->float:
 var q=carril(x,z);var lejos=absf(q.y)-ancho(q.x)
 if q.y>0.:return corte
 return rasante(q.x)+5.+minf(9.,lejos*.42)+1.6*sin(x*.27+z*.13)+1.1*sin(x*.61-z*.34)
func remate(p:Vector2,h:float,_s:int)->Array:
 var q=carril(p.x,p.y);var d=absf(q.y)
 return [h,ASFALTO if d<4.1 else (TIERRA if d<5.7 or sin(p.x*.31+1.)+sin(p.y*.27+p.x*.13)>.35 else HIERBA)]
func colocar():
 var pon=func(s:float,d:float)->Vector2:return sitio(s,d)
 # Muretes blancos: seguidos por el lado del barranco, sueltos y de través por el del monte.
 var s=4.
 while s<largo-4.:
  var a=ancho(s)-.95;MURETES.append([sitio(s,a),rumbo(s)-PI*.5,1.72]);s+=4.1
 for r in [[26.,-5.6,.5],[44.,5.4,-.5],[58.,-6.,.6],[73.,5.2,.55],[88.,-5.6,-.5],[112.,5.4,-.55],[126.,-5.8,.5],[143.,5.4,.5],[158.,-5.6,-.55]]:MURETES.append([sitio(r[0],r[1]),rumbo(r[0])-PI*.5+r[2],1.72])
 for r in [[34.,-6.8,1.2,1.5],[36.,-5.1,.8,.9],[51.,6.2,1.,1.2],[66.,-6.6,1.4,1.8],[80.,-4.9,.9,1.1],[99.,6.8,1.3,1.6],[105.,-7.2,1.5,1.9],[119.,-5.2,1.,1.2],[134.,6.,1.1,1.4],[137.,-7.,1.3,1.7],[151.,-5.,.9,1.1],[165.,6.4,1.2,1.5]]:
  var q=pon.call(r[0],r[1]);PENAS.append([q.x,q.y,r[2],r[3]])
 for r in [[14.,-6.8,1,2.7],[30.,6.4,3,2.6],[62.,5.6,1,2.5],[94.,-7.4,0,1.9],[122.,6.2,3,2.6],[147.,-7.2,1,2.6]]:
  var q=pon.call(r[0],r[1]);CARRETAS.append([q.x,q.y,r[2],r[3]])
 # Pinos y encinas del monte, y alguno ardiendo: por el borde de arriba.
 for k in 26:
  var t=7.+k*(largo-14.)/25.;var q=pon.call(t,-ancho(t)+.9+.5*sin(k*2.3));ARBOLES.append([q.x,q.y,[0,1,2,3][k%4],6.4+1.5*sin(k*1.7)])
 for k in 60:
  var t=5.+k*(largo-9.)/59.;var lado=-1. if k%3 else 1.;var q=pon.call(t,lado*(ancho(t)-1.9-.8*absf(sin(k*1.3))));MATAS.append([q.x,q.y,6+k%2])
 for r in [[20.,6.6,2],[48.,-7.2,0],[76.,7.,2],[91.,7.6,3],[108.,6.2,5],[131.,-7.,2],[156.,6.8,0],[172.,-7.4,2]]:
  var q=pon.call(r[0],r[1]);PIRAS.append([q.x,q.y,r[2]])
 for r in [[23.,-7.,1],[41.,-7.4,7],[70.,7.2,2],[84.,-7.4,0],[115.,7.,3],[140.,7.,1],[161.,-7.2,2],[176.,7.2,0]]:
  var q=pon.call(r[0],r[1]);AJUSTICIADOS.append([q.x,q.y,r[2]])
 # Armas y botín van saliendo cuesta arriba, en el orden de pickups.gd.
 for r in [[152.,3.6],[133.,3.4],[109.,-3.6],[17.,3.2],[61.,3.4],[40.,-3.6],[169.,-3.6]]:ARMAS.append(pon.call(r[0],r[1]))
 for k in 14:SUMINISTROS.append(pon.call(18.+k*11.4,(4.6 if k%2 else -4.6)))
 for r in [[56.,-7.6],[102.,8.],[145.,8.]]:TESOROS.append(pon.call(r[0],r[1]))
 for r in [[95.,9.6],[46.,7.4],[78.,-7.8],[128.,-7.8],[170.,8.6]]:SECRETOS.append(pon.call(r[0],r[1]))
 for r in [[32.,3.6],[54.,-4.],[69.,-4.],[90.,3.8],[113.,-4.4],[129.,3.8],[148.,3.8],[167.,-4.4]]:BARRILES.append(pon.call(r[0],r[1]))
 for r in [[22.,-5.4],[49.,3.8],[64.,-4.4],[83.,5.8],[103.,4.4],[124.,-4.],[141.,-4.6],[163.,3.8]]:COFRES.append(pon.call(r[0],r[1]))
func tablero(x:float,z:float)->float:return carreta.cubierta(x,z) if carreta!=null else -INF
func arde(p:Vector3)->bool:return p.y<mar+.12 and cota(p.x,p.z)<mar-.02
func district(p:Vector3)->String:
 var s=de(p).x
 return "LA SALIDA" if s<22. else ("LAS PRIMERAS CURVAS" if s<largo*.42 else ("EL DESCANSADERO" if s<largo*.58 else ("LA CUESTA GRANDE" if s<largo-26. else "EL MIRADOR")))
# --- Horda en filas ------------------------------------------------------------------
const CALLES=[0.,-2.,2.,-4.,4.,-6.,6.]
var turno:=0
func aparecer(d,sim,p,radio:float,jefe:bool,excluir:int)->Vector3:
 var yo_s=de(p.p).x;var s=clampf(maxf(carreta.s+15.,yo_s+(14. if jefe else 21.)),4.,largo-3.)
 # Arriba del todo ya no hay por dónde venir: entran por el fondo y por los lados.
 for intento in 24:
  var lado:float=0. if jefe and intento==0 else CALLES[(turno+intento)%CALLES.size()]
  var q=en(sitio(s-1.7*floorf(intento/float(CALLES.size())),lado))
  if q.distance_to(p.p)<6. or arde(q) or blocked(q,radio):continue
  if sim.enemies.any(func(e):return e.life>0 and e.id!=excluir and Vector2(e.p.x-q.x,e.p.z-q.z).length()<1.5):continue
  turno=(turno+intento+1)%CALLES.size();return q
 return Vector3.INF
func formar(e):e.carril=clampf(de(e.p).y,-6.4,6.4)
# Bajan en su calle hasta tenerte cerca; entonces, a por ti.
func marcha(e,meta:Vector3)->Vector3:
 if not e.has("carril"):return meta
 var q=de(e.p);var r=de(meta)
 if q.x-r.x<7.5 or e.p.distance_to(meta)<8.:e.erase("carril");return meta
 return en(sitio(maxf(r.x,q.x-6.),e.carril))
# --- Rebotes ---------------------------------------------------------------------------
# Normal de lo que toca una bola en p; cero si no toca nada.
func choque(p:Vector3,r:float)->Vector3:
 var x=p.x-ORIGEN.x
 if margen(x,p.z)*48.<r+.15:
  var g=Vector2(margen(x+.4,p.z)-margen(x-.4,p.z),margen(x,p.z+.4)-margen(x,p.z-.4)).normalized()
  return Vector3(g.x,0,g.y)
 for k in celdas.get(Vector2i(floori(p.x/4.),floori(p.z/4.)),[]):
  var b=cajas[k]
  if p.y>=b[7] or p.y<=b[6]:continue
  var dx=p.x-b[0];var dz=p.z-b[1]
  if b[8]>0.:
   if dx*dx+dz*dz<(r+b[8])*(r+b[8]):return Vector3(dx,0,dz).normalized()
   continue
  var lu=dx*b[2]+dz*b[3];var lv=dz*b[2]-dx*b[3];var u=absf(lu)-b[4];var v=absf(lv)-b[5]
  if u>=r or v>=r:continue
  if u>v:return Vector3(b[2],0,b[3])*signf(lu)
  return Vector3(-b[3],0,b[2])*signf(lv)
 return Vector3.ZERO
func plano():
 var borde=PackedVector2Array();var otro=PackedVector2Array();var s=0.
 while s<=largo:borde.append(sitio(s,-ancho(s))+CENTRO);otro.append(sitio(s,ancho(s))+CENTRO);s+=4.
 otro.reverse();borde.append_array(otro);borde.append(borde[0]);rings.append(borde)
 for r in ARBOLES:trees.append([en(Vector2(r[0],r[1])),r[3]])
