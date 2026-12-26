extends SceneTree
# Jugador automático: partidas enteras del Arcade para nivelar la dureza, la cantidad de
# demonios y las mejoras. No es una prueba: mide. Se usa con variables de entorno:
# MAPA, PLAN (azar, familia o una build), MANOS (0 torpe - 1 fino), SEMILLA, TABERNA (0-1), DT, HASTA.
const Arms=preload("res://noche/armas.gd")
const PLANES={
 "plomo":["abanico","gatillo","tracatra","sinfin","cargador","ojo","despensa","agonia","botas"],
 "compana":["animas","explosivas","compana","racimo","polvora","gatillo","traca","agonia","manto"],
 "fundicion":["rebote","gatillo","tormenta","brasas","polvora","infierno","cera","ojo","cargador"],
 "quema":["brasas","polvora","infierno","cera","explosivas","rebote","gatillo","manto","botas"],
 "quemaolivos":["brasas","aceite","pies","mar","fuelle","cera","polvora","gatillo","infierno"],
 "pirotecnico":["explosivas","mecha","traca","gran_traca","metralla","polvora","gatillo","cera","ojo"],
 "procesion":["animas","racimo","procesion","luto","noche","vela","silencio","gatillo","agonia"],
 "campanas":["rebote","badajo","campanero","volteo","rebato","gatillo","tormenta","ojo","cargador"],
 "untiro":["plomo","ojo","unica","taladro","bala_sangre","agonia","mala_hora","cargador","despensa"],
 "ultimas":["plomo","ojo","unica","taladro","gatillo","cargador","abanico","despensa","agonia"],
 "hirviendo":["brasas","sangria","hirviendo","fuelle","polvora","infierno","gatillo","cera","manto"],
 "avaro":["cuenta","locura","fiesta_mayor","avaro","fiesta","gatillo","rebote","explosivas","ojo"],
 "espejo":["agonia","espejo","sangre","gatillo","abanico","bala_sangre","animas","vino","mala_hora"],
 "borde":["sangre","agonia","gatillo","vino","brasas","rebote","polvora","ojo","infierno"],
 "campanero":["rebote","gatillo","tormenta","explosivas","animas","polvora","ojo","agonia","fiesta"],
}
# Daño por segundo aproximado, hasta dónde rinde.
const DPS={Arms.SIDEARM:[50.,26.],Arms.SHOTGUN:[150.,11.],Arms.RIFLE:[230.,34.],Arms.DOBLE:[215.,12.],Arms.BALLESTA:[150.,30.],Arms.LANZACOHETES:[190.,18.],Arms.BRUSH:[166.,2.],Arms.DESBROZADORA:[150.,2.9]}
var g;var sim;var d;var p;var l
var rng:=RandomNumberGenerator.new()
var manos:=.6
var plan:="familia"
var ruido:=Vector2.ZERO
var t_ruido:=0.
var lado:=1.
var t_lado:=0.
var ruta:PackedVector3Array=[]
var t_ruta:=0.
var fuego_antes:=false
var recibido:=0
var rumbo:=Vector3.ZERO
var t_rumbo:=0.
var quieto:=0.
var ancla:=Vector3.ZERO
var perdido:=0.
var ultimo:Dictionary={}
var lejos:Dictionary={} # sitios a los que no se llega andando
func _initialize():run.call_deferred()
func env(k:String,v:String)->String:
 var x=OS.get_environment(k);return x if not x.is_empty() else v
func run():
 var mapa=env("MAPA","plaza");plan=env("PLAN","familia");manos=float(env("MANOS","0.6"));var dt=1./float(env("DT","30"));var hasta=int(env("HASTA","20"));var tab=float(env("TABERNA","0.5"))
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.menu_arcade.persistir=false;g.checkpoint_arcade=null;g.stop("title");g.mapas.todo_abierto=true
 for a in g.taberna.ARTICULOS:
  if a.id not in ["bomba"]:
   var n=roundi(a.precios.size()*tab)
   if n>0:g.taberna.niveles[a.id]=n
 if env("BOMBA","0")!="0":g.taberna.niveles["bomba"]=int(env("BOMBA","0"))
 var hechos=int(env("MAPAS","-1"));if hechos<0:hechos={"plaza":0,"puente":1,"subida":2,"santuario":2}[mapa]
 for i in hechos:g.mapas.hechos[["plaza","puente","santuario"][i]]=true
 if env("TODAS","1")=="1":g.desbloqueos.regaladas=["cera","vino","ojo","racimo","traca","barril","empujon","despensa","sinfin","locura","pisoton","mecha","aceite","fuelle","pies","metralla","badajo","campanero","luto","procesion","espejo","vela","sangria","bala_sangre","rebato","taladro","cuenta","plomo"]
 for x in env("SEMILLAS",env("SEMILLA","1")).split(","):partida(int(x),mapa,dt,hasta,tab)
 quit()
func partida(semilla:int,mapa:String,dt:float,hasta:int,tab:float):
 lejos.clear();rng.seed=semilla*7919+hash(plan);seed(semilla)
 ruido=Vector2.ZERO;t_ruido=0.;lado=1.;t_lado=0.;ruta=PackedVector3Array();t_ruta=0.;fuego_antes=false;recibido=0;rumbo=Vector3.ZERO;t_rumbo=0.;quieto=0.;perdido=0.
 if g.state!="title":g.state="dead"
 g.sim.arcade.semilla=semilla;g.iniciar_arcade(false,mapa)
 sim=g.sim;d=sim.arcade;p=sim.players[1];l=sim.level;d.rng.seed=semilla;d.leyendas.barajar(d.rng)
 if OS.has_environment("LEYENDA"):for i in d.leyendas.orden.size():d.leyendas.orden[i]=OS.get_environment("LEYENDA")
 var inicio=Time.get_ticks_msec();var olas=[];var marca=0.;var antes=0;var tope=float(env("TOPE","4200"));var limite=float(env("ATASCO","420"))
 while not sim.finished and p.hp>0 and sim.timer<tope and d.superadas<hasta and sim.timer-marca<limite:
  var b=d.bendiciones
  if not b.oferta.is_empty():elegir(b)
  if sim.level!=l:l=sim.level;ruta.clear()
  var vida:int=p.hp+p.armour
  ultimo=mando(dt);sim.step({1:ultimo},dt)
  recibido+=maxi(0,vida-p.hp-p.armour)
  if OS.has_environment("GOLPES") and vida>p.hp+p.armour:
   var x=null
   for e in sim.enemies:
    if e.life>0. and (x==null or e.p.distance_to(p.p)<x.p.distance_to(p.p)):x=e
   print("GOLPE ola=%d menos=%d lava=%s cerca=%s jefe=%s a=%.0f vivos=%d en=%s y=%.1f vida=%d"%[d.ronda,vida-p.hp-p.armour,quema(p.p),x.brutal if x!=null else "-",x!=null and x.get("jefe_arcade",false),x.p.distance_to(p.p) if x!=null else 0.,d.vivos(sim),Vector2i(int(p.p.x),int(p.p.z)),p.p.y,p.hp])
  if OS.has_environment("TRAZA") and sim.tick%int(OS.get_environment("TRAZA"))==0:
   var x=null
   for e in sim.enemies:
    if e.life>0. and (x==null or e.p.distance_to(p.p)<x.p.distance_to(p.p)):x=e
   if x!=null:print("TRAZA %.1f gun=%d mag=%d ammo=%d est=%d vida=%d tiros=%s | %s d=%.1f ve=%s v=%s fase=%s yaw=%.2f quiere=%.2f pitch=%.2f vel=%.1f ruta=%d pend=%d arde=%s y=%.1f en=%s"%[sim.timer,p.gun,p.mag,p.ammo,p.stage_r,p.hp,ultimo.fire,x.brutal,x.p.distance_to(p.p),ve(x),x.life,x.get("jefe_fase",-1),p.dir.x,atan2(x.p.x-p.p.x,-(x.p.z-p.p.z)),p.dir.y,Vector2(p.v.x,p.v.z).length(),ruta.size(),d.pendientes,d.campo!=null and d.campo.arde(p.p),p.p.y,Vector2i(int(p.p.x),int(p.p.z))])
  if d.ronda>antes and d.superadas>antes:pass
  if d.superadas>antes:
   antes=d.superadas;olas.append({"ola":antes,"seg":snappedf(sim.timer-marca,.1),"vida":p.hp+p.armour,"dano":recibido,"nv":b.niveles.values().reduce(func(a,x):return a+x,0),"cr":d.zonas.creditos,"bajas":p.kills});marca=sim.timer;recibido=0
 var b=d.bendiciones
 if OS.has_environment("LEYENDA") and p.hp>0 and d.superadas<hasta:
  for e in sim.enemies:
   if e.life>0.:print("ATASCO ",e.brutal," vida=",e.life," en=",e.p," yo=",p.p," ve=",ve(e)," bajo=",e.get("enterrado",false)," quieto=",e.get("arcade_held",false)," ley=",e.get("ley",{})," bloq=",l.blocked(e.p,.5)," arma=",p.gun," punto=",d.jefe_derrotado)
 print("SIM ",JSON.stringify({"mapa":mapa,"plan":plan,"manos":manos,"semilla":semilla,"tab":tab,"ganada":d.superadas>=20,"ola":d.superadas,"min":snappedf(sim.timer/60.,.1),"murio":p.hp<=0,"por":muerte(),"bajas":p.kills,"cr":d.zonas.creditos,"mejoras":b.niveles,"armas":range(12).filter(func(i):return p.owned&(1<<i)),"vivos":sim.enemies.filter(func(e):return e.life>0.).map(func(e):return [e.brutal,roundi(e.p.distance_to(p.p)),e.life,e.get("jefe_fase",-1)]).slice(0,6),"pend":d.pendientes,"en":[roundi(p.p.x),roundi(p.p.z)],"real":snappedf((Time.get_ticks_msec()-inicio)/1000.,.1),"olas":olas}))
func muerte()->String:
 if p.hp>0:return ""
 var j=d.jefe(sim);return ("jefe "+j.brutal) if j!=null else "horda"
# --- Mejoras ---------------------------------------------------------------------
func valor(b,id:String)->float:
 if not b.CARTAS.has(id):return .1 if p.hp>50 else (3. if id=="r_vida" else .1)
 var c=b.CARTAS[id];var x=rng.randf()*.5
 match plan:
  "azar":return rng.randf()
  "familia":
   if c.has("receta"):return 20.
   x+=2.*b.juntas(c.familia) if c.familia!="comodin" else 0.
   if b.nivel(id)>0:x+=1.5
   if c.get("arma",false):x+=2.
   if not b.pista(id).is_empty():x+=3.
   if c.get("pacto",false):x-=3.
   return x
 var lista:Array=PLANES[plan];var i=lista.find(id)
 if i>=0:return 30.-i*1.5+(8. if c.has("receta") else 0.)+(3. if b.nivel(id)>0 else 0.)
 if c.get("pacto",false):return -1.
 return x+(1. if b.nivel(id)>0 else 0.)
func elegir(b):
 var mejor=0;var v=-INF
 for i in b.oferta.size():
  var x=valor(b,b.oferta[i])
  if x>v:v=x;mejor=i
 if plan!="azar" and v<15. and plan!="familia" and b.precio_otras()<=mini(d.zonas.creditos,45):
  if b.otras(d,p):return
 b.elegir(d,p,mejor)
# --- Manos -----------------------------------------------------------------------
func ve(e)->bool:return l.visible(p.p+Vector3.UP*p.arcade_eye,e.p+Vector3.UP*minf(1.4,float(e.get("brutal_altura",1.75))*.6))
func arma(dist:float,e)->int:
 var mejor=Arms.SIDEARM;var v=0.
 for gun in DPS:
  if not p.owned&(1<<gun) or not Arms.available(gun,p.ammo,true):continue
  if Arms.seca(p,gun):continue
  var q=DPS[gun];var x:float=q[0]*(1. if dist<=q[1] else (0. if gun in [Arms.BRUSH,Arms.DESBROZADORA] else .35))
  if e!=null:x*=lerpf(1.,d.resaca.multiplicador(e,gun),.3+.7*manos)
  if gun==Arms.LANZACOHETES and dist<4.5:x=0.
  if gun==p.gun:x*=1.25
  if x>v:v=x;mejor=gun
 return mejor
func mando(dt:float)->Dictionary:
 var yo:Vector3=p.p;var ojo=yo+Vector3.UP*p.arcade_eye
 # A quién: el más cercano a la vista; el jefe, si no hay nadie encima.
 var presa=null;var mejor=INF;var encima=0
 for e in sim.enemies:
  if e.life<=0. or e.get("arcade_held",false):continue
  var v:Vector3=e.p-yo;v.y=0.;var q=v.length()
  encima+=int(q<4.5)
  var x=q+(6. if e.get("jefe_arcade",false) else 0.)+(0. if q<30. else 40.)
  if x<mejor and ve(e):mejor=x;presa=e
 # Apuntado con pulso: ruido que cambia varias veces por segundo y giro limitado.
 t_ruido-=dt
 if t_ruido<=0.:t_ruido=.16;var s=lerpf(.075,.016,manos);ruido=Vector2(rng.randfn(0.,s),rng.randfn(0.,s*.6))
 var dir:Vector2=p.dir;var dispara=false;var gun:int=p.gun
 if presa!=null:
  var c:Vector3=presa.p+Vector3.UP*float(presa.get("brutal_altura",1.75))*.55-ojo;var plano=Vector2(c.x,c.z).length()
  var quiere=Vector2(atan2(c.x,-c.z),atan2(c.y,maxf(.4,plano)))+ruido
  var falta=angle_difference(dir.x,quiere.x);var giro=lerpf(4.,9.,manos)*dt
  dir.x+=clampf(falta,-giro,giro);dir.y=clampf(move_toward(dir.y,quiere.y,giro),-1.2,1.2)
  gun=arma(plano,presa)
  dispara=absf(angle_difference(dir.x,quiere.x))<.09+.3/maxf(1.,plano) and plano<float(DPS[p.gun][1] if DPS.has(p.gun) else 3.)*1.5
 var frente=Vector3(sin(dir.x),0,-cos(dir.x));var derecha=Vector3(cos(dir.x),0,sin(dir.x))
 # Por dónde: lo que falta (arma, vida, munición), si no hay nadie encima; si no, en círculo.
 t_ruta-=dt
 if t_ruta<=0.:t_ruta=.7;buscar(encima)
 t_lado-=dt
 if t_lado<=0.:t_lado=rng.randf_range(1.,2.6);lado=-lado
 var mueve=Vector3.ZERO
 if ruta.size()>0:
  while ruta.size()>1 and Vector2(ruta[0].x-yo.x,ruta[0].z-yo.z).length()<1.1:ruta.remove_at(0)
  mueve=ruta[0]-yo;mueve.y=0.;mueve=mueve.normalized()*1.3
 if presa!=null:mueve+=derecha*lado*(.55 if ruta.is_empty() else .2)
 # El remate del jefe hay que ir a dárselo.
 var j=d.jefe(sim);var patada=d.acciones.objetivo_remate(sim,p,frente)!=null
 if j!=null and d.acciones.es_rematable(j):
  var v:Vector3=j.p-yo;v.y=0.
  if v.length()<6. and ve(j) or ruta.is_empty():mueve=v.normalized()
  dispara=false;dir.x=atan2(v.x,-v.z);frente=Vector3(sin(dir.x),0,-cos(dir.x));derecha=Vector3(cos(dir.x),0,sin(dir.x))
 # Esquivar lo que viene: de lado al disparo, y rodando si ya está encima.
 var rueda=0
 var tiros:Array=sim.bolts.map(func(b):return [b.p,b.v])
 var f=d.infierno
 for i in f.n:tiros.append([f.pos[i],f.vel[i]])
 for b in tiros:
   var v:Vector3=yo+Vector3.UP-b[0];v.y=0.;var q=v.length()
   if q>8. or q<.1:continue
   var vel=Vector3(b[1].x,0,b[1].z)
   if vel.normalized().dot(v/q)<.90:continue
   if rng.randf()>.25+.7*manos:continue
   var s=signf(vel.cross(v).y);if s==0.:s=lado
   var fuera=vel.normalized().cross(Vector3.UP)*-s
   mueve+=fuera*1.4
   if q<vel.length()*.22+.6 and p.arcade_roll_cd<=0. and rng.randf()<manos*.5:rueda=1 if fuera.dot(derecha)>0. else -1
 for e in sim.enemies:
  if e.life>0. and float(e.get("charge",0.))>0. and e.get("brutal_maza",false) and e.p.distance_to(yo)<4.8 and rng.randf()<manos*.5:
   mueve+=(yo-e.p).normalized()*2.
   if p.arcade_roll_cd<=0. and e.p.distance_to(yo)<3.4 and rng.randf()<manos*.2:rueda=int(lado)
 # Mira alrededor y va por donde hay sitio: hacia lo que quiere y lejos de quien pega.
 # Si lleva un rato en el mismo palmo sin pelear, da un paseo al azar.
 quieto+=dt
 if yo.distance_to(ancla)>2.5:ancla=yo;quieto=0.
 if quieto>5.:quieto=0.;perdido=1.8;rumbo=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
 perdido=maxf(0.,perdido-dt);t_rumbo-=dt
 if quema(yo):
  # A tierra firme por lo más corto, y saltando.
  var pasos=99
  for i in 16:
   var u=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/16.);var q=yo
   for paso in mini(12,pasos):
    q=l.slide(q,u*.6)
    if not quema(q):
     if paso<pasos:pasos=paso;rumbo=u
     break
  ruta.clear();t_ruta=.5;perdido=0.
 elif j!=null and d.acciones.es_rematable(j) and not quema(yo+mueve.normalized()*1.2):rumbo=mueve.normalized()
 elif perdido>0. and not quema(yo+rumbo*1.2) and not quema(yo+rumbo*2.4):pass
 elif t_rumbo<=0.:
  t_rumbo=lerpf(.34,.10,manos);var v=-INF;var n=roundi(lerpf(7.,14.,manos));var gira=rng.randf()*TAU
  for i in n:
   var u=Vector3.RIGHT.rotated(Vector3.UP,gira+TAU*i/n);var q=yo
   for paso in 3:q=l.slide(q,u*.6)
   var x:float=(q-yo).dot(mueve)*1.1+.25*(q-yo).dot(rumbo)
   # La lava quema: ni pisarla ni quedarse dentro.
   if quema(q) or quema(yo.lerp(q,.5)) or quema(yo+u*.7):x-=40.
   # La orilla resbala: cuanto más cerca, peor.
   for m in [1.4,2.1,2.8]:
    if quema(yo+u*m):x-=12.
   for e in sim.enemies:
    if e.life<=0.:continue
    var a=Vector2(e.p.x-q.x,e.p.z-q.z).length()
    if a<8.:x-=(3.2 if e.get("jefe_arcade",false) else 1.2)*(8.-a)/(a+1.)
   if x>v:v=x;rumbo=u
 mueve=rumbo
 # En La Subida se conduce: a la carreta, adelante, y encima del jefe cuando cae.
 var c=d.carreta
 if c!=null and not c.rota:
  if c.mando.activo:
   mueve=c.dir+Vector3(-c.dir.z,0,c.dir.x)*lado*.5
   if j!=null and d.acciones.es_rematable(j):mueve=(j.p-c.centro).normalized()
  else:mueve=c.centro-yo;mueve.y=0.;mueve=mueve.normalized()
 if rueda!=0 and quema(yo+derecha*rueda*2.7):rueda=0
 var ejes=Vector2(mueve.dot(derecha),-mueve.dot(frente))
 var vacia:bool=(p.gun==Arms.SHOTGUN and p.tube<=0) or (p.gun==Arms.RIFLE and p.rifle<=0) or (p.gun==Arms.SIDEARM and p.mag<=0) or (p.gun>=Arms.COUNT and Arms.firearm(p.gun) and p.arcade_cargas[p.gun]<=0)
 var pide:bool=(presa==null or vacia) and p.stage_r==Arms.IDLE and Arms.can_load(p)
 var semi:bool=Arms.semiautomatica(p.gun)
 if semi and fuego_antes:dispara=false
 fuego_antes=dispara
 return {"axes":ejes,"dir":dir,"fire":dispara,"jump":quema(yo),"fast":false,"gun":gun,"reload":pide,"kick":patada,"roll":rueda,"sprint":encima>2 and not dispara,
  "grenade":encima>=4 and p.arcade_granadas>0 and rng.randf()<.02+.03*manos,"clasico":true}
func quema(at:Vector3)->bool:
 if d.campo==null:return false
 return d.campo.arde(Vector3(at.x,l.surface(at.x,at.z,at.y),at.z))
# Sin brincos: el robot no salta de piedra en piedra.
func red():return l.a_pie if "a_pie" in l and l.a_pie!=null and l.a_pie.get_point_count()>0 else l.nodes
# El punto de la red más cercano con su altura: en el Puente hay un piso encima de otro.
func cercano(at:Vector3)->int:
 var mejor=INF;var r=-1
 for id in red().get_point_ids():
  var q:Vector3=red().get_point_position(id);var x=Vector2(q.x-at.x,q.z-at.z).length()+4.*maxf(0.,absf(q.y-at.y)-.8)
  if x<mejor:mejor=x;r=id
 return r
# Y además que se llegue andando en línea recta, sin río ni muro por medio.
func andando(at:Vector3)->int:
 var todos:=[]
 for id in red().get_point_ids():
  var q:Vector3=red().get_point_position(id)
  if absf(q.y-at.y)<4. and Vector2(q.x-at.x,q.z-at.z).length()<16.:todos.append([Vector2(q.x-at.x,q.z-at.z).length()+2.*absf(q.y-at.y),id,q])
 todos.sort_custom(func(x,y):return x[0]<y[0])
 for t in todos.slice(0,14):
  var q=at;var falta=INF
  for i in 30:
   var v:Vector3=t[2]-q;v.y=0.;falta=v.length()
   if falta<.8:break
   q=l.slide(q,v.normalized()*.6)
   if quema(q):falta=INF;break
  if falta<.8:return t[1]
 return cercano(at)
func buscar(encima:int):
 ruta.clear()
 var falta_vida:bool=p.hp<60;var mejor=INF;var meta=Vector3.INF
 for o in d.pickups.objetos:
  if o.t!=0.:continue
  var gana=0.
  if o.gun>=0:
   if p.owned&(1<<o.gun) or d.pickups.sellada(o.gun,d.superadas):continue
   gana=200.
  elif o.has("secreto"):gana=8.
  elif o.k==d.pickups.Arte.BOTIQUIN:
   if p.hp>=80:continue
   gana=60. if falta_vida else 14.
  elif o.k==d.pickups.Arte.MEDALLA:
   if p.armour>=70:continue
   gana=16.
  else:
   gana=12. if p.ammo<20 or p.reserve<60 else 2.
  var q:float=o.p.distance_to(p.p)
  if (q>70. and gana<100.) or (encima>3 and q>18.):continue
  if lejos.has(o.p):continue
  if q-gana<mejor:mejor=q-gana;meta=o.p
 for lista in [d.botin.cajas,d.acciones.premios]:
  for c in lista:
   var q:float=c.p.distance_to(p.p)
   if q<16. and q-14.<mejor:mejor=q-14.;meta=c.p
 # Sin nadie a la vista, a por el que quede; al jefe derribado, siempre.
 var caza=null;var cerca=INF
 for e in sim.enemies:
  if e.life<=0.:continue
  var q:float=e.p.distance_to(p.p)
  if d.acciones.es_rematable(e) and e.get("jefe_arcade",false):caza=e;break
  if q<cerca:cerca=q;caza=e
 if caza!=null:
  if d.acciones.es_rematable(caza) and caza.get("jefe_arcade",false):meta=caza.p
  elif meta==Vector3.INF and (not ve(caza) or cerca>(9. if d.vivos(sim)<3 else 22.)):meta=caza.p
 if meta==Vector3.INF:return
 var a=andando(p.p);var b=cercano(meta)
 if a>=0 and b>=0:
  ruta=red().get_point_path(a,b)
  if ruta.is_empty():
   if caza==null or meta!=caza.p:lejos[meta]=true
   return
  ruta.append(meta)
  if ruta.size()>1 and ruta[0].distance_to(p.p)<2.5:ruta.remove_at(0)
