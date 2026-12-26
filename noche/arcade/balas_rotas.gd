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
const MAX_CHARCOS=40
const TIC_FUEGO=.4
const CHARCO=[[18.,1.7,3.],[27.,1.7,3.],[27.,2.3,3.],[27.,2.3,6.],[52.,2.5,6.]] # daño por tic, radio y segundos
const RASTRO=[[14.,1.,2.5],[22.,1.,3.5],[36.,1.35,4.],[46.,1.5,4.5],[56.,1.6,5.],[66.,1.7,5.5]]
const CERCA_FUELLE=12.
const MAX_FUELLE=10
const ESPERAN=24 # ánimas que pueden aguardar contigo
const FUELLE_JEFE=10 # contra un jefe solo también tiene que servir
# Daño de referencia de un disparo completo, para repartirlo entre las ánimas.
const LEJOS_SALTO=[7.,11.,11.]
const DISPARO={Arms.SIDEARM:14.,Arms.SHOTGUN:70.,Arms.RIFLE:27.,Arms.DOBLE:190.,Arms.BALLESTA:145.,Arms.LANZACOHETES:115.}
var animas:Array=[]
var rayos:Array=[]
var reloj_brasa:=0.
var contagios:Array=[]
var herencias:Array=[]
var charcos:Array=[] # {"p","r","d","muere","s","rastro"}: con reloj propio, no viaja a cada paso
var reloj:=0.
var pisadas:Dictionary={} # jugador: dónde dejó la última llama
var suelos:MultiMeshInstance3D
var sueltas:=0 # para saber cuándo toca una gigante
var lote:MultiMeshInstance3D
var fuegos:MultiMeshInstance3D # la bala con calavera, una por ánima

func limpiar():animas.clear();rayos.clear();contagios.clear();herencias.clear();charcos.clear();pisadas.clear();sueltas=0
func estalla_ardiendo(b,e):
 b.explotar(e.p,4.,170.)
 if contagios.size()<24:contagios.append(e.p)
# Con cuatro de Fuego, quien muere ardiendo deja la llama al más cercano.
func heredar(e):
 if herencias.size()<24:herencias.append(e.p)
func dura(b)->float:return 6. if b.bono("fuego")>0 else 3.
# Charcos: cerca de otro igual no nace uno nuevo, se aviva el que hay.
func charco(b,sim,at:Vector3,que:Array,rastro:=false):
 var radio:float=que[1]*(1.25 if b.nivel("mar")>0 else 1.)
 var suelo:float=sim.level.surface(at.x,at.z,at.y+.3)
 if absf(suelo-at.y)>1.6:return
 at.y=suelo
 var quema:float=que[0]*(2. if b.nivel("mar")>0 else 1.)
 for c in charcos:
  if c.rastro==rastro and c.p.distance_squared_to(at)<c.r*c.r*.36:c.muere=reloj+que[2];c.d=quema;c.r=radio;return
 if charcos.size()>=MAX_CHARCOS:charcos.pop_front()
 charcos.append({"p":at,"r":radio,"d":quema,"nace":reloj,"muere":reloj+que[2],"s":fposmod(at.x*.37+at.z*.61,1.),"rastro":rastro})
# Mar de aceite: cada baja los mantiene vivos.
func avivar():
 for c in charcos:c.muere=maxf(c.muere,reloj+3.5)
func arde(b)->bool:return b.lleva(["brasas","cera","aceite","pies"])
func pisar(b,sim):
 var n:int=b.nivel("pies")
 if n<1:return
 for id in sim.players:
  var q=sim.players[id];var antes=pisadas.get(id)
  if antes==null:pisadas[id]=q.p;continue
  if q.p.distance_squared_to(antes)<1.7:continue
  pisadas[id]=q.p
  if q.hp>0 and not q.get("impulso_aire",false):charco(b,sim,antes,RASTRO[b.ef("pies")-1],true)
# La metralla enciende y rebota una vez, pero no vuelve a explotar: la cadena siempre termina.
func esquirlas(sim,d,p,b,at:Vector3):
 var n:int=b.nivel("metralla");var vistos=[]
 for i in [2,3,3,4,6][n-1]:
  var e=cercano(sim,at,8.,vistos)
  if e==null:return
  vistos.append(e.id)
  if rayos.size()>=MAX_RAYOS:rayos.pop_front()
  rayos.append({"a":at+Vector3.UP*.7,"b":centro(e),"t":.16,"c":BRASA})
  var dano:float=[30.,30.,48.,48.,52.][n-1]
  d.resaca.dano(sim,d,p,e,dano,p.gun if DISPARO.has(p.gun) else Arms.SIDEARM)
  impacto(sim,d,p,b,e,dano,p.gun,false,true)
# Con dos de Fuego, quien arde pega casi un tercio menos: el fuego mata despacio y hay que aguantar.
func aflojar(b,e):
 var flojo:bool=b.bono("fuego")>0 and float(e.get("brasa",0.))>0.
 if flojo==e.has("pega") or not e.has("brutal_dmg"):return
 if flojo:e.pega=e.brutal_dmg;e.brutal_dmg=ceili(e.brutal_dmg*.7)
 else:e.brutal_dmg=e.pega;e.erase("pega")
func quemar(sim,d,p,b):
 var x:float=2. if b.nivel("lumbre")>0 else 1.
 for e in sim.enemies.duplicate():
  if e.life<=0.:continue
  aflojar(b,e)
  # Sólo cuenta el charco más fuerte: pisar tres no quema el triple.
  var peor:=0.
  for c in charcos:
   if c.d>peor and absf(e.p.y-c.p.y)<1.5 and c.p.distance_squared_to(e.p)<(c.r+.35)*(c.r+.35):peor=c.d
  if peor>0.:
   e.brasa=maxf(float(e.get("brasa",0.)),1.3);d.resaca.dano(sim,d,p,e,peor*x)
   if e.life<=0.:continue
  if float(e.get("brasa",0.))<=0.:continue
  e.brasa-=TIC_FUEGO;d.resaca.chispa(centro(e));d.resaca.dano(sim,d,p,e,[9.,12.,18.,29.,45.,68.][b.nivel("brasas")]*x)
 for q in sim.players.values():
  if b.nivel("fuelle")>0:
   var n:=0
   for e in sim.enemies:
    if e.life>0. and float(e.get("brasa",0.))>0. and e.p.distance_squared_to(q.p)<CERCA_FUELLE*CERCA_FUELLE:n+=FUELLE_JEFE if e.get("jefe_arcade",false) else 1
   q.arcade_fuelle=mini(MAX_FUELLE,n)
  # Tu propio rastro no te quema al nacer: sólo si vuelves a pisarlo.
  if b.nivel("lumbre")<1 or q.hp<=0 or float(q.get("arcade_roll",0.))>0.:continue
  for c in charcos:
   if reloj-c.nace>.8 and absf(q.p.y-c.p.y)<.4 and c.p.distance_squared_to(q.p)<c.r*c.r*.8:b.castigo(sim,q,5,c.p);break
func prender(b,sim,at:Vector3,radio:float):
 for e in sim.enemies:
  if e.life>0. and at.distance_squared_to(e.p)<radio*radio:e.brasa=maxf(float(e.get("brasa",0.)),dura(b))
func anima(b,at:Vector3,dir:Vector3,dano:float,gun:int,partida:=0):
 sueltas+=1;var gigante:bool=b.bono("animas")>1 and sueltas%10==0
 var pasa:int=(4 if b.nivel("compana")>0 else 1)+int(b.bono("animas")>0)+(3 if gigante else 0)
 if animas.size()>=MAX_ANIMAS:animas.pop_front()
 animas.append({"desde":at,"p":at,"v":dir.normalized()*VEL,"d":dano*(4. if gigante else 1.),"g":2.4 if gigante else 1.,"pasa":pasa,"gun":gun,"t":VIDA,"id":-1,"busca":0.,"vistos":[],"partida":partida})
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
func impacto(sim,d,p,b,e,dano:float,gun:int,es_anima:=false,esquirla:=false):
 if b.nivel("aceite")>0 and float(e.get("brasa",0.))>0.:charco(b,sim,e.p,CHARCO[b.nivel("aceite")-1])
 if b.nivel("brasas")>0 and e.life>0.:e.brasa=dura(b)
 var x:int=b.nivel("explosivas")
 if x>0 and not esquirla:b.explotar(e.p,[1.8,1.8,2.2,2.7,3.3][x-1],[26.,36.4,46.,57.,70.][x-1])
 if b.nivel("sangria")>0 and e.life>0. and not esquirla:e.herida=float(e.get("herida",0.))+dano*[.3,.4,.5,.66,.8][b.nivel("sangria")-1]
 if b.nivel("rebato")>0:repicar(sim,d,p,b,e,dano,gun)
 var r:int=b.nivel("rebote")
 var todos:bool=b.tiro_salta and not esquirla
 if es_anima or r<1 and not todos:return
 var desde=e;var vistos=[e.id]
 var alcance:float=LEJOS_SALTO[b.bono("campanas")];var vuelve:bool=b.bono("campanas")>1
 var bd:int=b.nivel("badajo");var sube:float=[0.,.15,.25,.25,.4,.4][bd];var k:=0
 var saltos:int=1 if esquirla else mini(24,(12 if todos else [0,1,1,2,3,4][r]+[0,0,0,1,1,2][bd])*(2 if b.nivel("sordo")>0 else 1))
 # Volteo general: al acabar, otra vuelta desde el último, y ya pueden repetir todos.
 var otra:int=saltos if b.nivel("volteo")>0 and not esquirla else -1
 for i in saltos*(2 if otra>0 else 1):
  if i==otra:vistos=[desde.id]
  var otro=cercano(sim,desde.p,alcance,vistos)
  # Con cuatro de Campanas, cuando no queda nadie nuevo el salto vuelve al primero.
  if otro==null and vuelve and desde.id!=e.id and e.life>0.:otro=e;vuelve=false
  # Un jefe a solas también oye la campana: el golpe vuelve a él una vez.
  if otro==null and k==0 and i==0 and e.life>0. and not esquirla:d.resaca.dano(sim,d,p,e,dano*[.6,.6,.85,.8,.85,.9][r],gun);return
  if otro==null:
   if i>=otra:break
   otra=i+1;continue
  vistos.append(otro.id);k+=1
  if rayos.size()>=MAX_RAYOS:rayos.pop_front()
  rayos.append({"a":centro(desde),"b":centro(otro),"t":.16})
  d.resaca.dano(sim,d,p,otro,dano*[.6,.6,.85,.8,.85,.9][r]*(1.+sube*k),gun)
  if b.nivel("rebato")>0:repicar(sim,d,p,b,otro,dano,gun)
  if b.nivel("tormenta")>0 and not esquirla:b.explotar(otro.p,2.8,75.)
  desde=otro

# Toque a rebato: cuentan las balas, las ánimas y los saltos. Lo que repite ya no vuelve a contar.
func repicar(sim,d,p,b,e,dano:float,gun:int):
 var n:int=b.nivel("rebato")-1;b.toques+=1
 if b.toques<[12,10,10,8,6][n]:return
 b.toques=0;var radio:float=5. if n<4 else 7.;var quedan:=14
 d.resaca.fx(e.p,e.p,ORO,radio)
 for o in sim.enemies.duplicate():
  if o.life<=0. or o.get("arcade_held",false) or o.p.distance_squared_to(e.p)>radio*radio:continue
  d.resaca.dano(sim,d,p,o,maxf(25.,dano)*(1. if n<2 else 1.5),gun);quedan-=1
  if quedan<=0:return
# La herida se vacía sola. Con Sangre hirviendo, la de quien arde revienta.
func sangrar(sim,d,p,b):
 for e in sim.enemies.duplicate():
  var h:float=e.get("herida",0.)
  if h<=0. or e.life<=0.:continue
  if b.nivel("hirviendo")>0 and h>=60. and float(e.get("brasa",0.))>0.:e.herida=0.;b.poner(e.p,.02,3.8,h*2.5,true);continue
  var sale:float=minf(h,maxf(2.,h*.25));e.herida=h-sale;d.resaca.dano(sim,d,p,e,sale)
# Vuelve a tu mano y carga el siguiente disparo.
func volver(a,p,b,dt:float)->bool:
 var falta:Vector3=p.p+Vector3.UP*1.1-a.p
 if falta.length()<VEL*dt*1.4+.5:b.velas=mini(b.VELAS,b.velas+1);return true
 a.v=falta.normalized()*VEL*1.4;a.p+=a.v*dt;return false
# Noche de ánimas: aguardan en corro por encima de tu cabeza hasta que hay a quién ir.
func aguardar(sim,a,p,i:int,dt:float):
 # Dos corros de doce, altos y abiertos: se ven sin tapar a quien viene.
 var alto:int=int(i/12.)%2;var t:float=reloj*.7+(i%12+.5*alto)*TAU/12.;var r:float=4.2+.9*alto
 a.p=a.p.lerp(p.p+Vector3(cos(t)*r,3.3+.8*alto+.2*sin(t*3.),sin(t)*r),clampf(dt*6.,0.,1.));a.v=Vector3(-sin(t),0.,cos(t))*VEL
 a.busca-=dt
 if a.busca>0.:return
 a.busca=.2;var c=cercano(sim,p.p,ALCANCE,[])
 if c!=null:a.espera=false;a.t=VIDA;a.id=c.id;a.vistos=[];a.v=(centro(c)-a.p).normalized()*VEL
func actualizar(sim,d,p,b,dt:float):
 reloj+=dt
 for i in range(charcos.size()-1,-1,-1):
  if reloj>charcos[i].muere:charcos.remove_at(i)
 pisar(b,sim)
 for r in rayos:r.t-=dt
 while not rayos.is_empty() and rayos[0].t<=0.:rayos.pop_front()
 var en_corro:=0;var esperan:int=animas.filter(func(a):return a.get("espera",false)).size()
 for a in animas.duplicate():
  if a.get("espera",false):aguardar(sim,a,p,en_corro,dt);en_corro+=1;continue
  if a.get("vuelve",false):
   if volver(a,p,b,dt):animas.erase(a)
   continue
  a.t-=dt;a.busca-=dt
  if a.t<=0.:
   if b.nivel("noche")>0 and esperan<ESPERAN:a.espera=true;esperan+=1
   else:animas.erase(a)
   continue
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
    if a.vistos.size()<a.pasa:a.t=maxf(a.t,1.2)
    elif b.nivel("vela")>0 and b.velas<b.VELAS:a.vuelve=true
    else:animas.erase(a)
    d.resaca.chispa(centro(presa))
    var pega:float=a.d*(2. if b.nivel("silencio")>0 else 1.)
    d.resaca.dano(sim,d,p,presa,pega,a.gun)
    var pr:int=b.nivel("procesion")
    if pr>0 and presa.life<=0. and int(a.get("partida",0))<(1 if pr<3 else 2):
     for i in 2 if pr<4 else 3:anima(b,centro(presa),a.v.rotated(Vector3.UP,(i*2-1)*1.1)+Vector3.UP*4.,a.d*[.5,.7,.7,.7,1.][pr-1]/float(a.get("g",1.)),a.gun,int(a.get("partida",0))+1)
    impacto(sim,d,p,b,presa,pega,a.gun,true)
    continue
  a.p+=a.v*dt
 var sangra:bool=b.nivel("sangria")>0
 if not arde(b) and not sangra:return
 for f in contagios:prender(b,sim,f,4.)
 contagios.clear()
 for f in herencias:
  var otro=cercano(sim,f,9.,[])
  if otro!=null:otro.brasa=maxf(float(otro.get("brasa",0.)),dura(b))
 herencias.clear()
 reloj_brasa+=dt
 if reloj_brasa<TIC_FUEGO:return
 reloj_brasa=0.
 if arde(b):quemar(sim,d,p,b)
 if sangra:sangrar(sim,d,p,b)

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
 var q=QuadMesh.new();q.size=Vector2.ONE*2.;q.orientation=PlaneMesh.FACE_Y
 var suelo=ShaderMaterial.new();suelo.shader=preload("res://noche/arcade/charcos.gdshader");q.material=suelo
 var cm=MultiMesh.new();cm.transform_format=MultiMesh.TRANSFORM_3D;cm.use_custom_data=true;cm.mesh=q;cm.instance_count=MAX_CHARCOS;cm.visible_instance_count=0
 suelos=MultiMeshInstance3D.new();suelos.multimesh=cm;suelos.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;lote.add_child(suelos)
func trazo(i:int,a:Vector3,b:Vector3,grueso:float,col:Color):
 var dir=b-a;var largo=maxf(.01,dir.length());dir/=largo
 var arriba=Vector3.UP if absf(dir.y)<.95 else Vector3.RIGHT
 lote.multimesh.set_instance_transform(i,Transform3D(Basis.looking_at(dir,arriba).scaled_local(Vector3(grueso,grueso,largo)),(a+b)*.5))
 lote.multimesh.set_instance_color(i,col)
# El dibujo apunta arriba a la derecha. Se gira hacia donde vuela en pantalla y
# se refleja al ir a la izquierda, para que la calavera nunca quede boca abajo.
func poner_anima(i:int,en:Vector3,v:Vector3,cam:Camera3D,tam:=1.):
 var hacia:Vector3=cam.global_position-en if is_instance_valid(cam) else Vector3.BACK
 # De cerca encogen: en pantalla nunca ocupan más que a seis metros.
 tam*=clampf(hacia.length()/6.,.12,1.)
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
  if a.get("espera",false):
   if fuegos:poner_anima(n,en,a.v,cam,.45);n+=1
   continue
  # La estela no pasa del sitio donde nació: nunca tapa la cámara.
  trazo(i,en-dir*minf(1.1,en.distance_to(a.desde)),en,.035,Color(col,.55));i+=1
  if fuegos:poner_anima(n,en,a.v,cam,float(a.get("g",1.)));n+=1
 for r in rayos:
  trazo(i,r.a,r.b,.07,Color(r.get("c",AZUL),clampf(r.t/.16,0.,1.)));i+=1
 lote.multimesh.visible_instance_count=i
 if fuegos:fuegos.multimesh.visible_instance_count=n
 var k=0
 for c in charcos:
  if k>=MAX_CHARCOS:break
  # Crece al nacer y se apaga en el último medio segundo. Alturas distintas: dos juntos no parpadean.
  var v=clampf((c.muere-reloj)*2.,0.,1.);var r=c.r*1.2*smoothstep(-.12,.22,reloj-c.nace)
  suelos.multimesh.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(r,1.,r)),c.p+Vector3.UP*(.035+.0012*k)))
  suelos.multimesh.set_instance_custom_data(k,Color(c.s,v,1. if c.rastro else 0.,0.));k+=1
 suelos.multimesh.visible_instance_count=k
