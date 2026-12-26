extends RefCounted
# Efectos de arma que se acumulan: ánimas que persiguen, rebotes, brasas y
# explosiones. Cada carta alimenta a las demás. Todo lleva tope: una partida
# muy rota llena la pantalla, no la memoria.
const Suave=preload("res://noche/arcade/suavizado.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Arms=preload("res://noche/armas.gd")
const MAX_ANIMAS=48
const MAX_RAYOS=24
const VEL=21.
const VIDA=2.4
const ALCANCE=18.
const ORO=Color("#ffd98a")
const BRASA=Color("#ff7a2e")
const AZUL=Color("#8fe3ff")
# Daño de referencia de un disparo completo, para repartirlo entre las ánimas.
const LEJOS_SALTO=[7.,11.,11.]
const DISPARO={Arms.SIDEARM:14.,Arms.SHOTGUN:70.,Arms.RIFLE:27.,Arms.DOBLE:190.,Arms.BALLESTA:145.,Arms.LANZACOHETES:115.}
var animas:Array=[]
var rayos:Array=[]
var reloj_brasa:=0.
var contagios:Array=[]
var herencias:Array=[]
var sueltas:=0 # para saber cuándo toca una gigante
var lote:MultiMeshInstance3D
var fuegos:MultiMeshInstance3D # la bala con calavera, una por ánima

func limpiar():animas.clear();rayos.clear();contagios.clear();herencias.clear();sueltas=0
func estalla_ardiendo(b,e):
 b.explotar(e.p,4.,170.)
 if contagios.size()<24:contagios.append(e.p)
# Con cuatro de Fuego, quien muere ardiendo deja la llama al más cercano.
func heredar(e):
 if herencias.size()<24:herencias.append(e.p)
func dura(b)->float:return 6. if b.bono("fuego")>0 else 3.
func prender(b,sim,at:Vector3,radio:float):
 for e in sim.enemies:
  if e.life>0. and at.distance_squared_to(e.p)<radio*radio:e.brasa=maxf(float(e.get("brasa",0.)),dura(b))
func anima(b,at:Vector3,dir:Vector3,dano:float,gun:int):
 sueltas+=1;var gigante:bool=b.bono("animas")>1 and sueltas%10==0
 var pasa:int=(4 if b.nivel("compana")>0 else 1)+int(b.bono("animas")>0)+(3 if gigante else 0)
 if animas.size()>=MAX_ANIMAS:animas.pop_front()
 animas.append({"desde":at,"p":at,"v":dir.normalized()*VEL,"d":dano*(4. if gigante else 1.),"g":2.4 if gigante else 1.,"pasa":pasa,"gun":gun,"t":VIDA,"id":-1,"busca":0.,"vistos":[]})
func disparo(b,at:Vector3,dir:Vector3,gun:int):
 var nv:int=b.nivel("animas")
 if nv<1 or not DISPARO.has(gun):return
 var n:int=[1,1,2,2,3][nv-1]
 var lado=dir.cross(Vector3.UP).normalized()
 for i in n:
  var s=(float(i)-float(n-1)*.5)*.9+(.35 if n==1 else 0.)
  anima(b,at+dir*1.1+lado*s*.5-Vector3.UP*.3,dir+lado*s+Vector3.UP*.25,DISPARO[gun]*[.4,.65,.45,.6,.52][nv-1],gun)
func racimo(b,at:Vector3):
 var nv:int=b.nivel("racimo")
 for i in [1,2,2,3,4][nv-1]:anima(b,at+Vector3.UP*.9,Vector3(sin(i*2.4+at.x),1.1,cos(i*2.4+at.z)),[40.,40.,56.,56.,60.][nv-1],-1)

func cercano(sim,at:Vector3,radio:float,menos:Array):
 var mejor=radio*radio;var elegido=null
 for e in sim.enemies:
  if e.life<=0. or e.get("arcade_held",false) or e.id in menos:continue
  var q:float=at.distance_squared_to(e.p)
  if q<mejor:mejor=q;elegido=e
 return elegido
static func centro(e)->Vector3:return e.p+Vector3.UP*minf(1.5,float(e.get("brutal_altura",1.75))*.55)

# Cada blanco que recibe un disparo pasa por aquí. Una ánima también enciende
# y explota, pero no rebota: así la cadena siempre termina.
func impacto(sim,d,p,b,e,dano:float,gun:int,es_anima:=false):
 if b.nivel("brasas")>0 and e.life>0.:e.brasa=dura(b)
 var x:int=b.nivel("explosivas")
 if x>0:b.explotar(e.p,[1.8,1.8,2.2,2.7,3.3][x-1],[18.,27.,38.,50.,65.][x-1])
 var r:int=b.nivel("rebote")
 if r<1 or es_anima:return
 var desde=e;var vistos=[e.id]
 var alcance:float=LEJOS_SALTO[b.bono("campanas")];var vuelve:bool=b.bono("campanas")>1
 for i in [1,1,2,3,4][r-1]:
  var otro=cercano(sim,desde.p,alcance,vistos)
  # Con cuatro de Campanas, cuando no queda nadie nuevo el salto vuelve al primero.
  if otro==null and vuelve and desde.id!=e.id and e.life>0.:otro=e;vuelve=false
  if otro==null:break
  vistos.append(otro.id)
  if rayos.size()>=MAX_RAYOS:rayos.pop_front()
  rayos.append({"a":centro(desde),"b":centro(otro),"t":.16})
  d.resaca.dano(sim,d,p,otro,dano*[.6,.85,.8,.85,.9][r-1],gun)
  if b.nivel("tormenta")>0:b.explotar(otro.p,2.8,75.)
  desde=otro

func actualizar(sim,d,p,b,dt:float):
 for r in rayos:r.t-=dt
 while not rayos.is_empty() and rayos[0].t<=0.:rayos.pop_front()
 for a in animas.duplicate():
  a.t-=dt;a.busca-=dt
  if a.t<=0.:animas.erase(a);continue
  if a.busca<=0.:
   var c=cercano(sim,a.p,ALCANCE,a.vistos);a.busca=.12
   a.id=c.id if c!=null else -1
  var presa=null
  if a.id>=0:
   for e in sim.enemies:
    if e.id==a.id:presa=e if e.life>0. else null;break
   if presa==null:a.busca=0.
  if presa!=null:
   var falta:Vector3=centro(presa)-a.p
   # Gira más cuanto más cerca está: nunca se queda dando vueltas.
   var giro=clampf(dt*(7.+22./maxf(.5,falta.length())),0.,1.)
   a.v=a.v.lerp(falta.normalized()*VEL,giro).normalized()*VEL
   if falta.length()<=VEL*dt+.35+float(presa.get("brutal_radio",.5)):
    a.vistos.append(presa.id);a.id=-1;a.busca=0.
    if a.vistos.size()>=a.pasa:animas.erase(a)
    else:a.t=maxf(a.t,1.2)
    d.resaca.chispa(centro(presa))
    d.resaca.dano(sim,d,p,presa,a.d,a.gun)
    impacto(sim,d,p,b,presa,a.d,a.gun,true)
    continue
  a.p+=a.v*dt
 if b.nivel("brasas")<1 and b.nivel("cera")<1:return
 for f in contagios:prender(b,sim,f,4.)
 contagios.clear()
 for f in herencias:
  var otro=cercano(sim,f,9.,[])
  if otro!=null:otro.brasa=maxf(float(otro.get("brasa",0.)),dura(b))
 herencias.clear()
 reloj_brasa+=dt
 if reloj_brasa<.4:return
 reloj_brasa=0.
 for e in sim.enemies.duplicate():
  if e.life<=0. or float(e.get("brasa",0.))<=0.:continue
  e.brasa-=.4;d.resaca.chispa(centro(e));d.resaca.dano(sim,d,p,e,[7.,9.,14.,22.,34.,52.][b.nivel("brasas")])

func montar(parent:Node3D):
 if parent.has_node("BalasRotas"):parent.get_node("BalasRotas").free()
 limpiar()
 var mesh=BoxMesh.new();mesh.size=Vector3.ONE
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD;mat.vertex_color_use_as_albedo=true
 mesh.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=mesh
 mm.instance_count=MAX_ANIMAS+MAX_RAYOS;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="BalasRotas";lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(lote)
 fuegos=Arte.lote(lote,Arte.RELIQUIAS,4,3,MAX_ANIMAS)
func trazo(i:int,a:Vector3,b:Vector3,grueso:float,col:Color):
 var dir=b-a;var largo=maxf(.01,dir.length());dir/=largo
 var arriba=Vector3.UP if absf(dir.y)<.95 else Vector3.RIGHT
 lote.multimesh.set_instance_transform(i,Transform3D(Basis.looking_at(dir,arriba).scaled_local(Vector3(grueso,grueso,largo)),(a+b)*.5))
 lote.multimesh.set_instance_color(i,col)
# El dibujo apunta arriba a la derecha. Se gira hacia donde vuela en pantalla y
# se refleja al ir a la izquierda, para que la calavera nunca quede boca abajo.
func poner_anima(i:int,en:Vector3,v:Vector3,cam:Camera3D,tam:=1.):
 var hacia:Vector3=cam.global_position-en if is_instance_valid(cam) else Vector3.BACK
 var cara=Basis(Vector3.UP,atan2(hacia.x,hacia.z))
 var plano=Vector2(v.dot(cara.x),v.y);var reflejo=-1. if plano.x<0. else 1.
 var giro=0. if plano.length()<VEL*.12 else atan2(plano.y,absf(plano.x))-PI*.25
 var b=cara*Basis(Vector3.BACK,giro*reflejo)
 fuegos.multimesh.set_instance_transform(i,Transform3D(b.scaled_local(Vector3(.6*tam*reflejo,.6*tam,1.)),en))
 fuegos.multimesh.set_instance_custom_data(i,Color(0.,0.,0.,1.))
func render():
 if not is_instance_valid(lote):return
 var i=0;var n=0;var cam=lote.get_viewport().get_camera_3d()
 for a in animas:
  var en=Suave.punto(a);var dir:Vector3=a.v.normalized();var col=ORO if a.gun>=0 else BRASA
  # La estela no pasa del sitio donde nació: nunca tapa la cámara.
  trazo(i,en-dir*minf(1.1,en.distance_to(a.desde)),en,.035,Color(col,.55));i+=1
  if fuegos:poner_anima(n,en,a.v,cam,float(a.get("g",1.)));n+=1
 for r in rayos:
  trazo(i,r.a,r.b,.07,Color(AZUL,clampf(r.t/.16,0.,1.)));i+=1
 lote.multimesh.visible_instance_count=i
 if fuegos:fuegos.multimesh.visible_instance_count=n
