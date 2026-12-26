extends RefCounted
## Lo común a los mapas del Arcade con cuestas: suelo de malla regular, choques,
## visión, caminos y saltos. Cada mapa pone sus tablas y su forma; puede tener
## además un segundo piso (un puente) con "tablero".
const UP=Vector3.UP
const ORIGEN=Vector3(300,0,0) # lejos de la ciudad, que se oculta
const CENTRO=Vector2(300,0)
const BRIDGE=Rect2()
const PASO=1.5
const BORDILLO=1. # escalón que se sube andando para ponerse en un tablero
const PENDIENTE=1.05 # metros por metro que se suben andando
enum {HIERBA,LOSA,TIERRA,ASFALTO}
var yo:Variant: # las tablas son constantes de cada mapa
 get:return self
var ladera:=true # hay cuestas: el suelo no está a cota cero
var aceras: # quien pregunta por la acera quiere la cota
 get:return self
# Malla del relieve, que es la misma que se dibuja.
var esquina:=Vector2(-72,-60)
var nx:=97
var nz:=81
var corte:=-13. # hasta aquí baja el cantil
var mar:=-9. # nivel de la lava de alrededor
var doble:=false # hay segundo piso
var canto:=.9 # grueso del segundo piso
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
 func rincones(_n:int,llega:=false)->Array:return mapa.sitios(mapa.BOMBAS) if llega else []
 func montar(parent:Node3D,_calor):
  var nombre="Subidas_"+str(mapa.ID)
  if parent.has_node(nombre):return
  var raiz=Node3D.new();raiz.name=nombre;parent.add_child(raiz)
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
# --- Lo que decide cada mapa ----------------------------------------------------
func margen(_x:float,_z:float)->float:return 1. # contorno: 1 dentro, 0 en el filo
func natural(_x:float,_z:float)->float:return 0. # terreno sin caminos
func remate(_p:Vector2,h:float,s:int)->Array:return [h,s] # última palabra sobre un punto
func tablero(_x:float,_z:float)->float:return -INF # segundo piso, si lo hay
func arde(_p:Vector3)->bool:return false # suelo que quema
func fuera(_x:float,_z:float)->float:return corte # lo que hay pasado el contorno
func enlazar():pass

# --- Suelo ---------------------------------------------------------------------
func relieve():
 cotas.resize(nx*nz);suelos.resize(nx*nz)
 for j in nz:
  for i in nx:
   var p=esquina+Vector2(i,j)*PASO;var h=natural(p.x,p.y);var s=HIERBA;var peso=.45
   for r in yo.RELLANOS:
    var fuera=p.distance_to(p.clamp(r[0].position,r[0].end))
    if fuera>=r[2]:continue
    var w=1.-smoothstep(0.,r[2],fuera);h=lerpf(h,r[1],w)
    if w>peso:s=r[3]
   # El último camino manda: la calzada pisa a los demás en los cruces.
   for c in yo.CAMINOS:
    var cerca=INF;var alto=0.
    for k in c[3].size()-1:
     var a:Vector3=c[3][k];var b:Vector3=c[3][k+1];var ab=Vector2(b.x-a.x,b.y-a.y)
     var t=clampf((p-Vector2(a.x,a.y)).dot(ab)/ab.length_squared(),0.,1.)
     var d=p.distance_to(Vector2(a.x,a.y)+ab*t)
     if d<cerca:cerca=d;alto=lerpf(a.z,b.z,t)
    if cerca>=c[0]+c[1]:continue
    var w=1.-smoothstep(c[0],c[0]+c[1],cerca);h=lerpf(h,alto,w)
    if cerca<c[0]+.2:s=c[2]
   var fin=remate(p,h,s);h=fin[0];s=fin[1]
   var m=margen(p.x,p.y);h=maxf(h,0.)
   if m<0.:h=lerpf(h,fuera(p.x,p.y),smoothstep(0.,-.085,m));s=HIERBA
   cotas[j*nx+i]=h;suelos[j*nx+i]=s
func cota(x:float,z:float)->float:
 var u=(x-ORIGEN.x-esquina.x)/PASO;var v=(z-esquina.y)/PASO
 if u<0. or v<0. or u>=nx-1 or v>=nz-1:return corte
 var i=int(u);var j=int(v);u-=i;v-=j;var k=j*nx+i
 if u+v<1.:return cotas[k]+(cotas[k+1]-cotas[k])*u+(cotas[k+nx]-cotas[k])*v
 return cotas[k+nx+1]+(cotas[k+nx]-cotas[k+nx+1])*(1.-u)+(cotas[k+1]-cotas[k+nx+1])*(1.-v)
func altura(p:Vector3)->float:return cota(p.x,p.z)
# Lo que pisa quien está a esa altura: el tablero, si lo tiene a los pies, o el suelo.
func pisa(x:float,z:float,y:float)->float:
 var h=cota(x,z)
 if doble:
  var t=tablero(x,z)
  # Donde no queda hueco para nadie entre los dos pisos, manda el de arriba.
  if t>h and (t<=y+.55 or t-h<BORDILLO):return t
 return h
func normal(x:float,z:float)->Vector3:
 return Vector3(cota(x-.5,z)-cota(x+.5,z),1.,cota(x,z-.5)-cota(x,z+.5)).normalized()
# Lo más alto que se pisa en ese punto.
func alto(x:float,z:float)->float:return maxf(cota(x,z),tablero(x,z)) if doble else cota(x,z)
# Sitio de una tabla: (x,z) va arriba del todo; (x,z,y) dice por qué piso se busca.
func en(q:Variant,alza:=0.)->Vector3:
 var x:float=q.x+ORIGEN.x
 return Vector3(x,(pisa(x,q.y,q.z) if q is Vector3 else alto(x,q.y))+alza,q.y)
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
func dentro(x:float,z:float,r:float)->bool:
 return margen(x-ORIGEN.x,z)>r/48.
func tapado(p:Vector3,r:float)->bool:
 if doble:
  # Con el tablero encima hace falta sitio para la cabeza.
  var t=tablero(p.x,p.z)
  if t>p.y+BORDILLO-.2 and t-canto<p.y+1.5:return true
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
 var h=pisa(x,z,y)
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
 if doble and cruza(a,v,largo):return false
 var vistas={}
 var pasos=maxi(1,ceili(largo/2.))
 for i in pasos+1:
  var p=a+v*(float(i)/pasos)
  for k in celdas.get(Vector2i(floori(p.x/4.),floori(p.z/4.)),[]):
   if vistas.has(k):continue
   vistas[k]=true
   if cajas[k][9] and corta(cajas[k],a,v):return false
 return true
# ¿La línea atraviesa el tablero de arriba abajo?
func cruza(a:Vector3,v:Vector3,largo:float)->bool:
 var n=maxi(4,ceili(maxf(largo,absf(v.y))/.9));var antes=INF
 for i in n+1:
  var p=a+v*(float(i)/n);var t=tablero(p.x,p.z)
  if t==-INF:antes=INF;continue
  var d=p.y-t+canto*.5
  if absf(d)<canto*.5 or (antes!=INF and d*antes<0.):return true
  antes=d
 return false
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

# Lo que hay plantado en cualquier mapa: casas, carretas, árboles, peñas y farolas.
func plantar():
 for c in yo.CASAS:
  var q=Vector2(c[0],c[1]);var y=en(q).y
  caja(q,Vector2(c[2]*.5,c[3]*.5),-c[4],y-2.,y+yo.CASA_ALTO+2.4)
 for r in yo.CARRETAS:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-1.,h+2.2,1.35)
 for r in yo.ARBOLES:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-1.,h+r[3]*.4,.42)
 for r in yo.PENAS:
  var h=en(Vector2(r[0],r[1])).y;caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,h-2.,h+r[3]*.86,r[2]*.80)
 for q in yo.FAROLAS:
  var h=en(q).y;caja(q,Vector2.ZERO,0.,h-1.,h+4.2,.13)
# Piras y ajusticiados: mismas tablas que la ciudad.
func vestir():
 var D=preload("res://noche/arcade/decorado_infernal.gd")
 for r in yo.PIRAS:
  var p=en(Vector2(r[0],r[1]))
  decorado.append({"tipo":r[2],"p":p,"r":D.PIEZAS[r[2]][2]});fuegos.append([p,4.6])
  caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,p.y-1.,p.y+1.3,D.PIEZAS[r[2]][2]);luces.append({"p":p+UP*1.1,"fuego":true})
 for r in yo.AJUSTICIADOS:
  var p=en(Vector2(r[0],r[1]));decorado.append({"figura":r[2],"p":p,"r":.3});caja(Vector2(r[0],r[1]),Vector2.ZERO,0.,p.y-1.,p.y+2.6,.3)
 for r in yo.CARRETAS:
  if r[2]==3:var p=en(Vector2(r[0],r[1]));fuegos.append([p,5.4]);luces.append({"p":p+UP*1.5,"fuego":true})
 for r in yo.ARBOLES:
  if r[2]==4:var p=en(Vector2(r[0],r[1]));fuegos.append([p,6.2]);luces.append({"p":p+UP*3.,"fuego":true})
 for q in yo.FAROLAS:luces.append({"p":en(q,3.9),"fuego":false})
# --- Moverse -------------------------------------------------------------------
# Cuesta abajo, siempre; cuesta arriba, hasta la pendiente que se sube andando.
func sube(p:Vector3,q:Vector3)->bool:
 var h=pisa(q.x,q.z,p.y)
 # Bordillo del tablero; quien cae de un salto bajo su canto, trepa algo más.
 if doble and h==tablero(q.x,q.z) and h-p.y<=(BORDILLO if tablero(p.x,p.z)==-INF else BORDILLO+.35):return true
 return h<=p.y+.03 or h-maxf(p.y,pisa(p.x,p.z,p.y))<=PENDIENTE*Vector2(q.x-p.x,q.z-p.z).length()+.03
func slide(p:Vector3,delta:Vector3)->Vector3:
 var n=maxi(1,ceili(delta.length()/.24));var d=Vector3(delta.x,0.,delta.z)/n;var y=p.y
 var clavado=tapado(p,.34)
 for i in n:
  for paso in [d,Vector3(d.x,0,0),Vector3(0,0,d.z)]:
   if paso==Vector3.ZERO:continue
   var q=p+paso
   if not dentro(q.x,q.z,.34) or not sube(p,q):continue
   if tapado(Vector3(q.x,maxf(q.y,pisa(q.x,q.z,p.y)),q.z),.34) and not clavado:continue
   var h=pisa(q.x,q.z,p.y);p=q;p.y=maxf(p.y,h);break
 # Arrimado a una pared en diagonal, resbala a lo largo.
 return Vector3(p.x,y,p.z)
# ¿Se llega andando en línea recta? Lo usa la horda en las cuestas.
func recto(a:Vector3,b:Vector3)->bool:
 var v=(b-a)*Vector3(1,0,1);var n=ceili(v.length()/.7);var p=Vector3(a.x,pisa(a.x,a.z,a.y),a.z)
 for i in range(1,n):
  var q=a+v*(float(i)/n);q.y=pisa(q.x,q.z,p.y)
  if not sube(p,q) or tapado(q,.44):return false
  if doble and (arde(q) or p.y-q.y>2.):return false
  p=q
 return not doble or absf(pisa(b.x,b.z,b.y)-pisa(b.x,b.z,p.y))<.6
func make_nav():
 var grid={}
 for iz in range(int(esquina.y)+10,-int(esquina.y)-9,2):
  for ix in range(int(esquina.x)+10,-int(esquina.x)-9,2):
   var at=Vector3(ix+ORIGEN.x,cota(ix+ORIGEN.x,iz),iz)
   if blocked(at,.66) or normal(at.x,at.z).y<.74 or arde(at) or pisa(at.x,at.z,at.y)>at.y+.05:continue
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
# Nodos puestos a mano, cosidos a los que se alcanzan andando.
func coser(lista:Array,alcance:=2.5):
 for at in lista:
  if blocked(at,.5):continue
  var id=bot_points.size();bot_points.append(at);nodes.add_point(id,at)
  for j in id:
   if bot_points[j].distance_to(at)<alcance and recto(at,bot_points[j]) and recto(bot_points[j],at):nodes.connect_points(id,j)
func waypoint(p:Vector3,q:Vector3)->Vector3:return paso(nodes,p,q)
func paso(red:AStar3D,p:Vector3,q:Vector3)->Vector3:
 var ruta=red.get_point_path(red.get_closest_point(p),red.get_closest_point(q))
 if ruta.size()<=1:return q
 # Se salta los nodos que ya ve: sin zigzag de rejilla.
 for i in range(mini(4,ruta.size()-1),0,-1):
  if recto(p,ruta[i]):return ruta[i]
 return ruta[0]
# Cada salto azul se calcula una vez: alto de la parábola y dónde cae.
func preparar_saltos():
 var g=21.5
 for s in yo.SUBIDAS:
  var a=en(s[0]);var b=en(s[1]);var cima=maxf(s[2],maxf(a.y,b.y)+2.)
  var vy=sqrt(2.*g*(cima-a.y));var t=vy/g+sqrt(2.*(cima-b.y)/g)
  tejados.subidas.append({"p":a,"v":(b-a)*Vector3(1,0,1)/t,"vy":vy,"meta":b,"msg":yo.AVISOS[0 if b.y>a.y else 1]})
 for q in yo.IMPULSOS:saltos.append({"p":en(q),"salidas":12})
