extends RefCounted
# Lluvias de balas de los jefes: lentas, brillantes y con hueco. Cada color pide
# una cosa y ninguna sale sin aviso. Van aparte de sim.bolts, que conserva su tope.
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
const Suave=preload("res://noche/arcade/suavizado.gd")
const Recetas=preload("res://noche/arcade/recetas_jefes.gd")
const UP=Vector3.UP
const MAX=260
const NARANJA=0 # se esquiva
const MORADA=1 # te sigue un momento
const AZUL=2 # se rompe a tiros
const ROJA=3 # va baja: se salta
const TONOS=[Color("#ff8a2b"),Color("#c06bff"),Color("#4cc4ff"),Color("#ff3b2e")]
const LECCION=["CALAVERAS · CUÉLATE ENTRE ELLAS","OJOS · TE SIGUEN, ESQUIVA TARDE","ALMAS DE HIELO · RÓMPELAS A TIROS","OLA DE LAVA · ¡SALTA!"]
const ALTO=1.05
const BAJO=.42
const RADIO=.27 # de la bala
const CUERPO=.17 # algo menos que el cuerpo: los roces no hieren
const ROCE=.95
const VIDA=5.
const AVISO=.75
const DESCANSO=[2.,1.4,.9]
const PRIMERA=1.3
const DESQUITE=.45 # lo que tarda en contestar cuando se levanta
const TROPA_DESDE=3 # oleada desde la que cantan también los demonios corrientes
const TROPA=[5.,2.4] # segundos entre uno y otro, al principio y en la 20
const REPASO=6 # cada cuántos pasos mira cada bala si topa con una pared
const GIRO=1.35 # radianes por segundo que corrige una morada
const PERSIGUE=1.5
const ROCES_CAJA=10
const ATLAS="res://noche/arcade/recursos_propios/balas_jefes.png"
# Tamaño de la celda en metros; el cuerpo dibujado mide lo que hiere.
const CELDA=[1.22,1.26,1.12,1.10]
const CHISPAS=24
const CHISPA=.30
static var vistas:Dictionary={}
var tactil:=false
var n:=0
var pos:=PackedVector3Array()
var previa:=PackedVector3Array()
var vel:=PackedVector3Array()
var resta:=PackedFloat32Array()
var edad:=PackedFloat32Array()
var espera:=PackedFloat32Array()
var curva:=PackedFloat32Array()
var suelo:=PackedFloat32Array()
var dano:=PackedInt32Array()
var tipo:=PackedByteArray()
var rozada:=PackedByteArray()
var pasos:=0
# Quién canta ahora: {"e","capas","t","fase","hueco"}; uno cada vez.
var turno:Dictionary={}
var de_jefe:=false
var tumbado:=false
var pausa:=PRIMERA
var cuenta:Dictionary={}
var ultimo:=-1
var roces:=0
var racha:=0
var racha_t:=0.
var sonidos:Array=[]
var lote:MultiMeshInstance3D
var reloj:=0.
var chispas:Array=[] # [sitio, tiempo, tipo]
func _init():
 pos.resize(MAX);previa.resize(MAX);vel.resize(MAX);resta.resize(MAX);edad.resize(MAX);espera.resize(MAX)
 curva.resize(MAX);suelo.resize(MAX);dano.resize(MAX);tipo.resize(MAX);rozada.resize(MAX)
func limpiar():
 callar();n=0;chispas.clear();cuenta.clear();ultimo=-1;pausa=PRIMERA;de_jefe=false;tumbado=false;racha=0;racha_t=0.;sonidos.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
func callar():
 if not turno.is_empty():
  turno.e.canta=false
  if turno.has("posa"):turno.e.pose_ley=""
 turno={}

# --- El jefe ------------------------------------------------------------------
func canta(e)->bool:return not turno.is_empty() and is_same(turno.e,e)
func puede(sim,e,p)->bool:
 if e.life<=0. or e.get("jefe_stun",0.)>0. or e.get("enterrado",false) or e.get("arcade_held",false) or e.get("presenta",false):return false
 # Los que se plantan esperan a terminar su propio golpe.
 if e.has("ley"):
  if e.ley.ataque!="" and int(e.jefe_fase)<2:return false
 elif e.charge>0. or e.release>0.:return false
 return sim.level.visible(e.p+UP*1.4,p.p+UP*1.08)
func empezar(sim,d,e,p,capas:Array):
 var jefe:bool=e.get("jefe_arcade",false);var plantado:bool=int(e.get("jefe_fase",0))<2
 if jefe:de_jefe=true
 turno={"e":e,"t":0.,"ronda":d.ronda,"dano":clampi(roundi(e.brutal_dmg*.60),8,16) if jefe else clampi(roundi(e.brutal_dmg*.35),4,8),"capas":[],"plantado":plantado,"fin":0.}
 for c in capas:
  var x:Dictionary=c.duplicate();x.hechas=0;x.sig=AVISO+float(c.get("tras",0.));x.ang=d.rng.randf()*TAU;x.lado=1. if d.rng.randf()<.5 else -1.
  turno.capas.append(x)
 turno.tono=int(capas[0].get("tipo",NARANJA))
 e.canta=plantado
 if plantado:
  # Cada uno prepara y suelta con sus propios dibujos de ataque.
  turno.poses=poses(d,e);turno.posa=true
 sonidos.append(["descarga",-9.,.62])
 for c in capas:
  var k:int=c.get("tipo",NARANJA)
  if not vistas.has(k):vistas[k]=true;d.anuncio="DOBLE TOQUE EN LA PALANCA · ESQUIVAS" if tactil and k==NARANJA else LECCION[k];d.aviso=2.6;break
static func poses(d,e)->Array:
 if e.has("ley"):
  for a in d.leyendas.ATAQUES[e.brutal].values():
   if a.tipo in ["abanico","grito","peste","cabeza","cura"]:return a.poses
  return d.leyendas.ATAQUES[e.brutal].values()[0].poses
 var s:Array=d.demonios.manifest.get(e.brutal,{}).get("states",{}).get("attack",[])
 return ["",""] if s.is_empty() else [s[0],s[mini(s.size()-1,int(s.size()*.55))]]
func conducir(sim,d,p,dt:float):
 if not turno.is_empty():
  var e=turno.e
  if e.life<=0. or e.get("jefe_stun",0.)>0. or e.get("enterrado",false) or p.hp<=0 or not sim.enemies.any(func(o):return is_same(o,e)):
   callar();pausa=maxf(pausa,1.4 if e.get("jefe_arcade",false) else .8);return
  turno.t+=dt
  if turno.plantado:
   var v:Vector3=p.p-e.p;v.y=0.
   if v.length_squared()>.01:e.brutal_rumbo=v.normalized()
   e.pose_ley=turno.poses[0 if turno.t<AVISO else 1]
  var vivo=false
  for c in turno.capas:
   if c.hechas>=c.veces:continue
   vivo=true
   while c.hechas<c.veces and turno.t>=c.sig:
    soltar(sim,d,e,p,c);c.hechas+=1;c.sig+=c.cada
  if not vivo:
   if turno.plantado:e.delay=maxf(e.delay,.35)
   var dura:float=clampf(d.ronda/20.,0.,1.)
   if e.get("jefe_arcade",false):pausa=DESCANSO[mini(2,int(e.jefe_fase))]*lerpf(1.15,.75,dura)*(.7 if e.get("enfurecido",false) else 1.)
   else:pausa=lerpf(TROPA[0],TROPA[1],dura)*d.rng.randf_range(.8,1.25)
   callar()
  return
 pausa=maxf(0.,pausa-dt)
 if pausa>0. or p.hp<=0:return
 var jefes=sim.enemies.filter(func(o):return o.get("jefe_arcade",false) and o.life>0.)
 if jefes.is_empty():tropa(sim,d,p);return
 # Si son dos, cantan por turnos.
 if jefes.size()>1 and jefes[0].id==ultimo:jefes.reverse()
 for e in jefes:
  if not puede(sim,e,p):continue
  var lista:Array=Recetas.de(e.brutal,mini(2,int(e.jefe_fase)),d.ronda)
  if lista.is_empty():continue
  var i:int=cuenta.get(e.id,0);cuenta[e.id]=i+1;ultimo=e.id
  empezar(sim,d,e,p,lista[i%lista.size()]);return
 pausa=.15
# Mientras no hay jefe, un tirador que te tenga a la vista suelta una figura corta.
# Uno cada vez: el hueco entre dos siempre existe.
func tropa(sim,d,p):
 pausa=.4
 if d.ronda<TROPA_DESDE:return
 var quien=null;var nota=INF
 for e in sim.enemies:
  if e.life<=0. or not e.get("lanzador_arcade",false) or e.has("mordisco") or e.has("ley") or e.k==Clan.BIRD or e.id==ultimo:continue
  var lejos:float=e.p.distance_to(p.p)
  if lejos<5. or lejos>19. or lejos>=nota or not puede(sim,e,p):continue
  nota=lejos;quien=e
 if quien==null:return
 ultimo=quien.id
 var i:int=cuenta.get("tropa",0);cuenta["tropa"]=i+1
 empezar(sim,d,quien,p,Recetas.tropa(i,d.ronda))

# --- Las figuras --------------------------------------------------------------
func ritmo(d)->float:return lerpf(1.02,1.42,clampf(d.ronda/20.,0.,1.))
func soltar(sim,d,e,p,c:Dictionary):
 var k:int=c.get("tipo",NARANJA)
 var h:float=BAJO if k==ROJA else ALTO
 var piso:float=sim.level.surface(e.p.x,e.p.z,e.p.y)
 var at=Vector3(e.p.x,piso+h,e.p.z)
 var meta=Vector3(p.p.x,sim.level.surface(p.p.x,p.p.z,p.p.y)+h,p.p.z)
 var hacia:Vector3=meta-at;var sube:float=clampf(hacia.y/maxf(2.,Vector2(hacia.x,hacia.z).length()),-.7,.7);hacia.y=0.
 var frente:Vector3=hacia.normalized() if hacia.length_squared()>.01 else Vector3.BACK
 var v:float=c.vel*ritmo(d);var sale:float=e.get("brutal_radio",.8)+.35
 match c.forma:
  "anillo":
   # El primero te apunta y cada uno tapa los huecos del anterior.
   if c.hechas==0:c.ang=atan2(frente.z,frente.x)
   var base:float=c.ang+c.hechas*PI/c.n*(1. if c.get("cruza",true) else 0.)
   for i in c.n:
    var a:float=base+TAU*i/c.n
    if c.has("petalos"):
     bala(sim,at,Vector3(cos(a),sube,sin(a)),v*(1.+c.abre*cos(c.petalos*(a-c.ang))),k,sale,c.get("curva",0.)*c.lado)
    else:bala(sim,at,Vector3(cos(a),sube,sin(a)),v,k,sale,c.get("curva",0.)*c.lado*(1. if c.hechas%2==0 else -1.))
  "espiral":
   var a:float=c.ang+c.lado*c.gira*c.hechas*c.cada
   for i in c.brazos:
    var b:float=a+TAU*i/c.brazos
    bala(sim,at,Vector3(cos(b),sube,sin(b)),v,k,sale,c.get("curva",0.)*c.lado)
  "abanico":
   # Pares e impares alternan: quedarse quieto sólo salva de la mitad.
   var m:int=c.n if c.get("fijo",false) or c.n<2 else c.n-(c.hechas%2)
   for i in m:bala(sim,at,(frente+UP*sube).rotated(UP,(i-(m-1)*.5)*c.abre),v,k,sale)
  "chorro":
   var a:float=sin(c.hechas*c.cada*c.ritmo)*c.vaiven*c.lado
   bala(sim,at,(frente+UP*sube).rotated(UP,a),v,k,sale)
  "muro":
   var lado=frente.cross(UP);var hueco:int=int(c.n*.5)+roundi(c.lado*(2.+c.hechas%2)*(1. if c.hechas%2==0 else -1.))
   for i in c.n:
    if absi(i-hueco)<=1:continue
    bala(sim,at+lado*(i-(c.n-1)*.5)*c.paso,frente+UP*sube,v,k,sale)
  "cerco":
   # Aparecen quietas a tu alrededor y luego se cierran: hay dos salidas.
   var salida:int=d.rng.randi_range(0,c.n-1)
   for i in c.n:
    var j:int=posmod(i-salida,c.n)
    if j%int(c.n*.5)<=1:continue
    var a:float=c.ang+TAU*i/c.n;var fuera=Vector3(cos(a),0.,sin(a))
    if not sim.level.visible(meta,meta+fuera*c.radio):continue
    bala(sim,meta+fuera*c.radio,-fuera,v,k,0.,0.,.85)
 sonidos.append(["siseo",-13.,1.25+.15*k])
func bala(sim,at:Vector3,rumbo:Vector3,v:float,k:int,sale:float,dobla:=0.,quieta:=0.):
 if n>=MAX:return
 var llano=Vector3(rumbo.x,0.,rumbo.z).normalized()
 var p:Vector3=at+llano*sale
 if quieta<=0. and not sim.level.visible(at,p):return
 var i=n;n+=1
 pos[i]=p;previa[i]=p;vel[i]=(llano+UP*rumbo.y)*v;resta[i]=VIDA;edad[i]=0.;espera[i]=quieta;curva[i]=dobla
 suelo[i]=p.y-(BAJO if k==ROJA else ALTO);dano[i]=turno.dano if not turno.is_empty() else 6;tipo[i]=k;rozada[i]=0
func estallar(i:int):
 if chispas.size()>=CHISPAS:chispas.pop_front()
 chispas.append([pos[i],0.,tipo[i]])
func quitar(i:int):
 n-=1
 if i==n:return
 pos[i]=pos[n];previa[i]=previa[n];vel[i]=vel[n];resta[i]=resta[n];edad[i]=edad[n];espera[i]=espera[n];curva[i]=curva[n]
 suelo[i]=suelo[n];dano[i]=dano[n];tipo[i]=tipo[n];rozada[i]=rozada[n]

# --- El vuelo -------------------------------------------------------------------
func actualizar(sim,d,p,dt:float):
 reloj+=dt;racha_t=maxf(0.,racha_t-dt)
 for c in chispas:c[1]+=dt
 while not chispas.is_empty() and chispas[0][1]>=CHISPA:chispas.pop_front()
 if racha_t<=0.:racha=0
 if d.bomba.manda():
  if n>0 or not turno.is_empty():limpiar()
  return
 if d.presentacion.activa():pausa=maxf(pausa,PRIMERA);return
 # Al caer un jefe o tambalearse, sus balas se vuelven puntos.
 var vivos=sim.enemies.filter(func(e):return e.get("jefe_arcade",false) and e.life>0.)
 var en_pie:bool=vivos.any(func(e):return e.get("jefe_stun",0.)<=0.)
 if de_jefe and not en_pie:
  if n>0:deshacer(d)
  de_jefe=false;tumbado=not vivos.is_empty()
 # Al levantarse contesta enseguida.
 elif tumbado and en_pie:tumbado=false;pausa=minf(pausa,DESQUITE)
 conducir(sim,d,p,dt)
 pasos+=1
 if float(p.get("arcade_chorro",0.))>0.:romper(d,p,p.p+UP*p.get("arcade_eye",1.48),Vector3(sin(p.dir.x),0.,-cos(p.dir.x)),6.5,.9,INF,sim)
 var rueda:bool=float(p.get("arcade_roll",0.))>0.
 var pies:float=p.p.y+.12;var cara:float=p.p.y+float(p.get("arcade_eye",1.48))+.05
 var pecho=Vector3(p.p.x,p.p.y+ALTO,p.p.z)
 var i=n-1
 while i>=0:
  var q:Vector3=pos[i];previa[i]=q;edad[i]+=dt
  if espera[i]>0.:espera[i]-=dt;i-=1;continue
  resta[i]-=dt
  var v:Vector3=vel[i]
  if tipo[i]==MORADA and edad[i]<PERSIGUE:
   var va=Vector2(v.x,v.z);var giro:float=va.angle_to(Vector2(pecho.x-q.x,pecho.z-q.z))
   v=v.rotated(UP,-clampf(giro,-GIRO*dt,GIRO*dt));vel[i]=v
  elif curva[i]!=0. and edad[i]<2.2:v=v.rotated(UP,curva[i]*dt);vel[i]=v
  if (pasos+i)%REPASO==0 or edad[i]<=dt*1.5:
   var luego:Vector3=q+v*dt*(REPASO+1)
   if not sim.level.visible(q,luego):
    resta[i]=minf(resta[i],0.);estallar(i)
   else:suelo[i]=sim.level.surface(q.x,q.z,q.y)
  if resta[i]<=0. or q.y<suelo[i]+.12:quitar(i);i-=1;continue
  q+=v*dt;pos[i]=q
  var dx:float=q.x-p.p.x;var dz:float=q.z-p.p.z;var lejos:float=dx*dx+dz*dz
  if lejos>4. or p.hp<=0:
   i-=1;continue
  var dy:float=q.y-clampf(q.y,pies,cara);var dist:float=sqrt(lejos+dy*dy)
  if dist<RADIO+CUERPO and not rueda and p.safe<=0.:
   sim.wound(p,dano[i],-v);estallar(i)
   rozada[i]=2;quitar(i);i-=1;continue
  if rozada[i]==0:
   if dist<ROCE and (p.safe<=0. or rueda):rozada[i]=1
  elif rozada[i]==1 and dx*v.x+dz*v.z>0.:rozada[i]=2;roce(d,p,1)
  i-=1
# Arriesgar paga: la racha no se cae y cada tanto hay munición.
func roce(d,p,cuanto:int):
 var antes:int=roces/ROCES_CAJA
 roces+=cuanto;racha+=cuanto;racha_t=1.6;d.puntuacion+=15*cuanto
 if d.combo>0:d.combo_tiempo=maxf(d.combo_tiempo,d.bendiciones.tiempo_racha())
 if roces/ROCES_CAJA==antes:return
 var gun:int=d.botin.elegir(p)
 if gun<0:p.armour=mini(100,maxi(p.armour,mini(50,p.armour+4)));return
 var cuantas:int=maxi(1,int(d.botin.LOTES[gun]*.5))
 if d.botin.recoger(p,{"k":d.botin.tipo(gun),"gun":gun,"amount":cuantas}):p.note=1.3;p.msg="POR LOS PELOS · %s +%d"%[d.botin.NOMBRES[d.botin.tipo(gun)],cuantas]
func deshacer(d):
 d.puntuacion+=10*n
 for i in mini(n,CHISPAS):estallar(i*maxi(1,n/mini(n,CHISPAS)))
 n=0;callar();pausa=maxf(pausa,1.2)
# Un tiro rompe lo azul que lleva delante sin gastarse: también llega al jefe.
func disparar(sim,d,p,eye:Vector3,front:Vector3,rows:Array):
 if n==0:return
 var tope:float=26. if Arms.firearm(p.gun) else 2.8
 for r in rows:tope=minf(tope,float(r[0])+1.)
 romper(d,p,eye,front,tope,.95 if p.gun in [Arms.SHOTGUN,Arms.DOBLE] or not Arms.firearm(p.gun) else .42,tan(p.dir.y),sim)
func romper(d,p,eye:Vector3,front:Vector3,tope:float,ancho:float,sube:float,sim):
 var rotas=0
 for i in range(n-1,-1,-1):
  if tipo[i]!=AZUL:continue
  var delta:Vector3=pos[i]-eye;var avance:float=delta.dot(front)
  if avance<0. or avance>tope:continue
  var margen:float=ancho+.02*avance
  if (delta-front*avance).slide(UP).length()>margen or (sube<INF and absf(delta.y-sube*avance)>margen+.1):continue
  if not sim.level.visible(eye,pos[i]):continue
  estallar(i);quitar(i);rotas+=1
  if rotas>=6:break
 if rotas>0:d.puntuacion+=10*rotas;roce(d,p,rotas)
func explosion(at:Vector3,radio:float):
 for i in range(n-1,-1,-1):
  if tipo[i]==AZUL and pos[i].distance_squared_to(at)<radio*radio:estallar(i);quitar(i)

# --- Dibujo ---------------------------------------------------------------------
func montar(parent:Node3D):
 limpiar()
 if parent.has_node("InfiernoBalas"):parent.get_node("InfiernoBalas").free()
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/infierno_balas.gdshader");mat.set_shader_parameter("atlas",load(ATLAS));quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad
 mm.instance_count=MAX*2+1+CHISPAS;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="InfiernoBalas";lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 lote.custom_aabb=AABB(Vector3(-400,-20,-400),Vector3(800,80,800))
 parent.add_child(lote)
func render():
 if not is_instance_valid(lote):return
 var mm=lote.multimesh;var cam=lote.get_viewport().get_camera_3d()
 if (n==0 and turno.is_empty() and chispas.is_empty()) or not is_instance_valid(cam):mm.visible_instance_count=0;return
 var cara:Basis=lote.global_basis.orthonormalized().inverse()*cam.global_basis.orthonormalized()
 var tumbada=Basis(Vector3.RIGHT,-PI*.5);var ojo:Vector3=lote.to_local(cam.global_position)
 for i in n:
  var at:Vector3=Suave.entre(previa[i],pos[i]) if Suave.tramo<1. else pos[i]
  var nace:float=minf(1.,.35+edad[i]*5.);var tam:float=CELDA[tipo[i]]*nace*clampf(at.distance_to(ojo)*.42,.45,1.)
  # Mientras espera late más pequeña: aún no hiere.
  if espera[i]>0.:tam*=.62+.12*sin(reloj*14.)
  # La lava va pegada al suelo: al encoger baja, no flota.
  if tipo[i]==ROJA:at.y-=(CELDA[ROJA]-tam)*.38
  var dato=Color(float(tipo[i])/8.,fposmod(edad[i]*2.4+i*.13,1.),0.,1.)
  mm.set_instance_transform(i*2,Transform3D(cara.scaled_local(Vector3(tam,tam,1.)),at))
  mm.set_instance_custom_data(i*2,dato)
  # La mancha del suelo dice a qué distancia pasa de verdad.
  dato.b=1.
  mm.set_instance_transform(i*2+1,Transform3D(tumbada.scaled_local(Vector3(.62,.62,1.)*nace),Vector3(at.x,suelo[i]+.045,at.z)))
  mm.set_instance_custom_data(i*2+1,dato)
 var total=n*2
 if not turno.is_empty() and turno.t<AVISO:
  var e=turno.e;var u:float=turno.t/AVISO;var tam:float=lerpf(5.2,1.1,u*u)
  var pecho:Vector3=e.p+UP*e.brutal_altura*.6
  # Un aro que se cierra sobre el pecho: cuando llega, dispara.
  mm.set_instance_transform(total,Transform3D(cara.scaled_local(Vector3(tam,tam,1.)),pecho+(ojo-pecho).normalized()*(e.brutal_radio+.25)))
  mm.set_instance_custom_data(total,Color(turno.tono/8.,minf(.99,u),.5,1.));total+=1
 for c in chispas:
  var tam:float=1.15+.5*c[1]/CHISPA
  mm.set_instance_transform(total,Transform3D(cara.scaled_local(Vector3(tam,tam,1.)),c[0]+(ojo-c[0]).normalized()*.15))
  mm.set_instance_custom_data(total,Color(c[2]/8.,minf(.99,c[1]/CHISPA),.25,1.));total+=1
 mm.visible_instance_count=total
# Lo que viene por la espalda se señala en el borde, del color de la bala.
func avisos(p)->Array:
 var fila:Array=[]
 for i in n:
  if espera[i]>0.:continue
  var a=Vector2(p.p.x-pos[i].x,p.p.z-pos[i].z);var lejos=a.length()
  if lejos>7.5 or lejos<.4:continue
  var v=Vector2(vel[i].x,vel[i].z)
  if v.length_squared()<.01 or v.normalized().dot(a/lejos)<.93:continue
  var ang:float=angle_difference(p.dir.x,atan2(-a.x,a.y))
  if absf(ang)>.85:fila.append([lejos,ang,tipo[i]])
 fila.sort_custom(func(x,y):return x[0]<y[0])
 return fila.slice(0,6)
func dibujar(g,marco:Rect2):
 tactil=g.touch
 if g.weapon.is_empty() or not g.sim.players.has(1):return
 var c=marco.get_center();var r=Vector2(marco.size.x*.34,marco.size.y*.33);var u:float=minf(marco.size.x,marco.size.y)
 if n>0:
  for f in avisos(g.sim.players[1]):
   var dir=Vector2(sin(f[1]),-cos(f[1]));var lado=dir.orthogonal();var at=c+dir*r;var s:float=u*lerpf(.052,.030,f[0]/7.5)
   var punta=PackedVector2Array([at+dir*s,at-dir*s*.35+lado*s*.95,at,at-dir*s*.35-lado*s*.95])
   g.hud.draw_colored_polygon(punta,Color(TONOS[f[2]],lerpf(.95,.35,f[0]/7.5)))
 if racha>=3 and racha_t>0.:g.arcade_hud.decor.titulo(g,"ROCE ×%d"%racha,c.x,c.y+u*.17,u*.5,20,Color("#ffd98a",minf(1.,racha_t*2.)))
