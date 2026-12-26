extends RefCounted
# Acciones ficticias inspiradas por los controles del mod, integradas en
# la simulación arcade. Piscinas fijas: no se crean nodos por cada disparo.
const Caida=preload("res://noche/arcade/caida.gd")
const Suave=preload("res://noche/arcade/suavizado.gd")
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const PREMIOS_ARTE=[Arte.CRUZ,Arte.BAUL,Arte.ESCUDO,Arte.COMBUSTIBLE]
const ARMADURA_SECRETA=4
const Llamas=preload("res://noche/arcade/lanzallamas.gd")
const ANTORCHA=12
const DURACION_REMATE=.95
# Segundo de la toma en que el golpe llega a la víctima. Lo comparten la caída,
# la sangre y el sonido. El puño toca al empezar su tercer dibujo; en primera
# persona, machete y patada tocan en el quinto de ocho.
const CONTACTO_PUNO=DURACION_REMATE*.30
const CONTACTO_PATADA=DURACION_REMATE*.32
const DISTANCIA_REMATE=2.4
const VIDA_REMATE=28.
const MAX_GRANADAS=4
const MAX_BARRILES=8
const MAX_PREMIOS=8
const Impulsos=preload("res://noche/arcade/impulsos.gd")
# Cinco alrededor de la plaza donde empieza la partida y tres en las bocas hacia
# el resto de la ciudad. Luego siguen al jugador: ver acercar_barriles.
const ANCLAS=[Vector3(-26,0,67),Vector3(-49,0,66),Vector3(-48,0,80),Vector3(-34,0,87),Vector3(-37,0,59),Vector3(-19,0,46),Vector3(8,0,26),Vector3(12,0,76)]
const HUECO_BARRIL=2.6 # con armas, objetos y plataformas
const BARRIL_LEJOS=34.
const PREMIOS=["BERSERK","MEGASALUD","INVULNERABILIDAD","CAOS"]
const COLORES=[Color("#fa5343"),Color("#7bdd7e"),Color("#f9d56e"),Color("#ec82fc")]
var granadas:Array=[]
var barriles:Array=[]
var premios:Array=[]
# Estado exclusivamente visual. Daño, vivos y cadena se resuelven como antes.
var barril_desde:Dictionary={}
var bajas:=0
var patadas:=0
var remates:=0
var infighting:=0
var raiz:Node3D
var lanzadas:MultiMeshInstance3D
var bidones:MultiMeshInstance3D
var bonus:MultiMeshInstance3D
var linterna:SpotLight3D
var reloj:=0.
func equipar(p):
 p.arcade_granadas=3
 p.arcade_kick=0.;p.arcade_kick_fx=0.;p.arcade_remate_fx=0.;p.arcade_remate_evento={};p.arcade_remate_seq=0;p.arcade_roll=0.;p.arcade_roll_cd=0.
 p.arcade_roll_dir=Vector3.ZERO;p.arcade_roll_sign=0.
 p.arcade_eye=1.48;p.arcade_marcha=1.;p.arcade_ads=false
 p.arcade_linterna=false;p.arcade_escudo=-1;p.arcade_escudo_hp=0
 p.arcade_llamas=0.;p.arcade_bomba=0;p.arcade_berserk=0.;p.arcade_arma_preberserk=-1;p.arcade_invul=0.;p.arcade_burla_cd=0.;p.arcade_grenade_fx=0.;p.arcade_taunt_fx=0.
# Un barril no pisa nunca un arma, un objeto ni una plataforma de salto.
static func sitio_barril(level,q:Vector3,objetos:Array)->bool:
 return not level.blocked(q,.82) and not objetos.any(func(o):return o.p.distance_squared_to(q)<HUECO_BARRIL*HUECO_BARRIL) and not Impulsos.ANCLAS.any(func(a):return a.distance_squared_to(q)<HUECO_BARRIL*HUECO_BARRIL)
# Al acabar la oleada, los que siguen enteros pero lejos pasan a tu zona, uno por
# lado y sin que los veas aparecer. Los que ya explotaron no vuelven.
func acercar_barriles(sim,d,p):
 var lejos=barriles.filter(func(b):return b.vivo and b.p.distance_to(p.p)>BARRIL_LEJOS)
 if lejos.is_empty():return
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var lados={}
 for b in barriles:
  if b.vivo and not b in lejos:lados[d.sector_aparicion(b.p,p.p)]=lados.get(d.sector_aparicion(b.p,p.p),0)+1
 var sitios=[]
 for q in d.puntos:
  var dist:float=q.distance_to(p.p)
  if dist>8. and dist<22. and absf(q.y-p.p.y)<1.5 and sitio_barril(sim.level,q,d.pickups.objetos):sitios.append({"p":q,"lado":d.sector_aparicion(q,p.p),"nota":absf(dist-13.)+d.rng.randf()*3.})
 for b in lejos:
  sitios=sitios.filter(func(s):return not barriles.any(func(o):return o.vivo and o.p.distance_squared_to(s.p)<25.))
  if sitios.is_empty():return
  sitios.sort_custom(func(x,y):return x.nota+6.*lados.get(x.lado,0)<y.nota+6.*lados.get(y.lado,0))
  for s in sitios.slice(0,24):
   if frente.dot((s.p-p.p).normalized())>0. and sim.level.visible(p.p+Vector3.UP*1.4,s.p+Vector3.UP*.7):continue
   b.p=s.p;lados[s.lado]=lados.get(s.lado,0)+1;break
func preparar(level,puntos:Array,objetos:Array=[],anclas:Array=ANCLAS):
 barriles.clear();barril_desde.clear()
 for anchor in anclas:
  var opciones=puntos.filter(func(q):return q.distance_to(anchor)<12. and sitio_barril(level,q,objetos) and not barriles.any(func(b):return b.p.distance_squared_to(q)<16.))
  if opciones.is_empty():continue
  opciones.sort_custom(func(a,b):return a.distance_squared_to(anchor)<b.distance_squared_to(anchor))
  barriles.append({"p":opciones[0],"vivo":true})
func objetivo(sim,p,front:Vector3,r:float,solo_remate=false)->Variant:
 var best=r;var target=null
 for e in sim.enemies:
  if e.life<=0 or e.has("carro") or e.get("arcade_held",false) or (solo_remate and not es_rematable(e)):continue
  var dv:Vector3=e.p-p.p;dv.y=0.
  var dist=dv.length()
  if dist>best or dv.normalized().dot(front)<.40 or absf(e.p.y-p.p.y)>1.25:continue
  if not sim.level.visible(p.p+Vector3.UP*p.arcade_eye,e.p+Vector3.UP*.7):continue
  target=e;best=dist
 return target
# Una sola regla para el golpe y el indicador, también durante el derribo final del jefe.
func es_rematable(e)->bool:
 if e==null or e.life<=0. or e.get("arcade_held",false):return false
 if e.get("jefe_arcade",false):
  return e.get("jefe_fase",0)==3 and e.get("jefe_stun",0.)>0. and e.jefe_stun<=e.jefe_stun_total-.45
 return e.life<=VIDA_REMATE*float(e.get("remate_de",1.))
func objetivo_remate(sim,p,front:Vector3):
 if p.get("arcade_kick",0.)>0. or p.get("arcade_remate_fx",0.)>0.:return null
 return objetivo(sim,p,front,DISTANCIA_REMATE,true)
func patada(sim,d,p,front):
 if p.arcade_kick>0. or p.get("arcade_remate_fx",0.)>0.:return
 var e=objetivo_remate(sim,p,front)
 p.arcade_kick=.55;p.arcade_kick_fx=.3;patadas+=1
 if e==null:e=objetivo(sim,p,front,DISTANCIA_REMATE)
 # Sin nadie delante, la patada abre cofres.
 if e==null:d.cofres.patada(sim,d,p,front);return
 if es_rematable(e):
  d.resaca.dano(sim,d,p,e,e.life+1.,-1,e.get("jefe_arcade",false))
  # Las fases del jefe nunca se saltan ni se premia una baja inexistente.
  if e.life<=0.:
   remates+=1
   var cura:int=d.bendiciones.cura_remate()
   p.hp=mini(p.get("arcade_vida_max",100),p.hp+cura);d.puntuacion+=150
   d.bendiciones.remate(p,e)
   d.anuncio="¡REMATE! +%d VIDA"%cura;d.aviso=maxf(1.4,DURACION_REMATE+.18)
   p.arcade_remate_fx=DURACION_REMATE
   p.arcade_remate_seq=int(p.get("arcade_remate_seq",0))+1
   p.arcade_remate_evento={"seq":p.arcade_remate_seq,"id":e.id,"alias":e.get("brutal",""),"origen":p.p,"victima":e.p,"flota":e.get("brutal_flota",0.),"jefe":e.get("jefe_arcade",false),"contacto":CONTACTO_PATADA}
   d.demonios.retener_muerte(p.arcade_remate_evento)
  return
 var golpe=(80. if p.arcade_berserk>0. else 30.)*d.resaca.poder()
 d.resaca.dano(sim,d,p,e,golpe)
 if e.life>0:
  e.p=sim.level.slide(e.p,front*.62)
  e.delay=maxf(e.delay,.7)
func buscar_escudo(sim,p):
 for e in sim.enemies:
  if e.id==p.arcade_escudo and e.life>0:return e
 return null
func soltar(sim,d,p,matar=false):
 var e=buscar_escudo(sim,p)
 p.arcade_escudo=-1;p.arcade_escudo_hp=0
 if e==null:return
 e.arcade_held=false
 if matar:d.resaca.dano(sim,d,p,e,e.life+1.)
 else:
  e.delay=1.2
  var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
  e.p=sim.level.slide(p.p,frente*1.65)
func escudo(sim,d,p,front):
 if p.arcade_escudo>=0:soltar(sim,d,p);return
 var e=objetivo(sim,p,front,2.3)
 if e==null or e.get("jefe_arcade",false) or e.k not in [0,1,4,5,7,8] or e.get("brutal","") not in ["","romero","romera"] or e.life>32.:
  p.msg="ESCUDO: ACERCA UN INFECTADO DEBILITADO";p.note=1.4
  return
 e.arcade_held=true;e.charge=0.;e.release=0.
 p.arcade_escudo=e.id;p.arcade_escudo_hp=38
 d.anuncio="¡ESCUDO HUMANO!";d.aviso=1.8
func absorber(sim,d,p,dmg:int)->int:
 if p.arcade_invul>0.:return 0
 if p.arcade_escudo<0:return dmg
 var e=buscar_escudo(sim,p)
 if e==null:p.arcade_escudo=-1;return dmg
 var absorbed=mini(p.arcade_escudo_hp,dmg)
 p.arcade_escudo_hp-=absorbed
 if p.arcade_escudo_hp<=0:soltar(sim,d,p,true)
 return dmg-absorbed
func entrada(sim,d,p,input,dt,landed,front,right):
 for k in ["arcade_kick","arcade_kick_fx","arcade_remate_fx","arcade_roll_cd","arcade_roll","arcade_berserk","arcade_invul","arcade_burla_cd","arcade_grenade_fx","arcade_taunt_fx"]:p[k]=maxf(0.,p[k]-dt)
 if p.arcade_berserk<=0. and p.get("arcade_arma_preberserk",-1)>=0:Arms.terminar_berserk(p)
 p.arcade_ads=input.get("ads",false) and Arms.firearm(p.gun) and p.arcade_roll<=0.
 var crouch=input.get("crouch",false)
 p.arcade_eye=move_toward(p.arcade_eye,.87 if crouch or p.arcade_roll>0. else 1.48,dt*4.)
 p.arcade_marcha=.6 if crouch else (.76 if p.arcade_ads else (1.25 if input.get("sprint",false) else 1.))
 if input.get("roll",0)!=0 and landed and p.arcade_roll_cd<=0. and not p.get("impulso_aire",false):
  p.arcade_roll=.32;p.arcade_roll_cd=.85;p.arcade_roll_sign=float(input.roll)
  p.arcade_roll_dir=right*p.arcade_roll_sign;p.safe=maxf(p.safe,.16)
  # Con palanca se esquiva hacia donde empujas; la cámara sólo ladea lo lateral.
  if input.has("esquive"):
   var e:Vector2=input.esquive
   p.arcade_roll_dir=(right*e.x-front*e.y).normalized();p.arcade_roll_sign=e.x
 if p.arcade_roll>0.:
  p.v=p.arcade_roll_dir*8.6;p.arcade_marcha=1.;p.arcade_ads=false
 if input.get("kick",false):patada(sim,d,p,front)
 if input.get("shield",false):escudo(sim,d,p,front)
 if input.get("light",false):p.arcade_linterna=not p.arcade_linterna
 if input.get("unload",false):descargar(p)
 if input.get("dropammo",false):d.botin.soltar(p,front,sim.level)
 if input.get("taunt",false) and p.arcade_burla_cd<=0.:
  p.arcade_burla_cd=5.;p.arcade_taunt_fx=.56
  d.anuncio=["¡VENGA, QUE CIERRA EL BAR!","¡A RECOGER, ROMEROS!","¡OTRA RONDITA!"][p.kills%3];d.aviso=1.6
  for e in sim.enemies:
   if e.life>0 and e.p.distance_to(p.p)<16. and not e.get("arcade_held",false):e.last_seen=p.p;e.memory=8.;e.awake=true
 if input.get("grenade",false) and p.arcade_granadas>0 and granadas.size()<MAX_GRANADAS:
  p.arcade_granadas-=1;p.arcade_grenade_fx=.48
  granadas.append({"p":p.p+Vector3.UP*p.arcade_eye+front*.45,"v":front*(8.+2.*maxf(0.,sin(p.dir.y)))+Vector3.UP*4.,"t":1.1})
  d.anuncio="¡VA UN PETARDO!";d.aviso=1.2
func actualizar(sim,d,p,dt):
 reloj+=dt
 var e=buscar_escudo(sim,p)
 if e!=null:
  var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
  e.p=sim.level.slide(p.p,front*.9)
  if d.pendientes==0 and d.vivos(sim)==1:soltar(sim,d,p,true)
 elif p.arcade_escudo>=0:p.arcade_escudo=-1
 for b in granadas.duplicate():
  b.t-=dt
  b.v.y-=13.*dt
  var q=b.p+b.v*dt
  var base=sim.level.surface(q.x,q.z,q.y)+.14
  if not sim.level.visible(b.p,q):
   b.v.x*=-.45;b.v.z*=-.45;q=b.p
  if q.y<base:q.y=base;b.v.y=absf(b.v.y)*.32;b.v.x*=.8;b.v.z*=.8
  b.p=q
  if b.t<=0.:
   explotar(sim,d,p,b.p,5.,100.)
   d.bendiciones.petardo(b.p)
   granadas.erase(b)
 for a in premios.duplicate():
  a.t-=dt;Caida.avanzar(sim.level,a,dt)
  if a.t<=0.:premios.erase(a);continue
  if a.p.distance_squared_to(p.p)>2.25 or not sim.level.visible(p.p+Vector3.UP*.4,a.p+Vector3.UP*.4):continue
  otorgar(d,p,a.k)
  p.collect+=1;premios.erase(a)
# Una única definición para botín y tesoros ocultos del mapa.
func otorgar(d,p,k:int,secreto=false):
 match k:
  0:
   p.arcade_berserk=maxf(p.arcade_berserk,15.);p.hp=mini(100,p.hp+25)
   Arms.iniciar_berserk(p)
  1:p.hp=100;p.armour=mini(100,p.armour+45)
  2:p.arcade_invul=maxf(p.arcade_invul,10.)
  3:d.caos_tiempo=maxf(d.caos_tiempo,15.)
  ARMADURA_SECRETA:p.armour=100
  Llamas.PREMIO:
   d.lanzallamas.dar(p);d.anuncio="¡LANZALLAMAS!  MANTÉN FUEGO";d.aviso=2.;return
  _:return
 var nombre:String=PREMIOS[k] if k<PREMIOS.size() else "ARMADURA PESADA"
 d.anuncio=("¡SECRETO · %s!" if secreto else "¡%s!")%nombre+(" · CAMBIA DE ARMA PARA SALIR" if k==0 else "");d.aviso=2.8 if secreto else 2.
func baja(d,p,e):
 bajas+=1
 if d.lanzallamas.toca(bajas):
  soltar_premio(e.get("p",p.p),Llamas.PREMIO)
  d.anuncio="¡UNA ANTORCHA!  ES UN LANZALLAMAS";d.aviso=2.;return
 if bajas%36!=0 and not e.get("elite_arcade",false):return
 soltar_premio(e.get("p",p.p),int(bajas/36)%4)
func soltar_premio(at:Vector3,k:int):
 if premios.size()>=MAX_PREMIOS:premios.pop_front()
 premios.append({"p":at,"k":k,"t":45.,"suelto":true})
func explotar(sim,d,p,at:Vector3,radio:float,dmg:float):
 d.resaca.pulso(sim,d,p,at,radio,dmg,Color("#ff9d38"))
 detonar_barriles(sim,d,p,at,radio)
# Cada barril alcanzado prende a los suyos. Hay ocho como mucho y ninguno
# estalla dos veces, así que la cadena siempre termina.
func detonar_barriles(sim,d,p,at:Vector3,radio:float):
 var focos=[[at,radio]]
 while not focos.is_empty():
  var foco=focos.pop_front()
  d.cofres.explosion(sim,d,p,foco[0],foco[1])
  for b in barriles:
   if not b.vivo or b.p.distance_squared_to(foco[0])>=foco[1]*foco[1] or not sim.level.visible(foco[0]+Vector3.UP*.5,b.p+Vector3.UP*.5):continue
   b.vivo=false
   d.resaca.pulso(sim,d,p,b.p,4.5,90.*d.bendiciones.factor_barril(),Color("#ff6640"))
   focos.append([b.p,4.5])
  if d.cuesta:
   for b in d.cuesta.rodantes.vivos:
    if b.vivo and b.espera<=0. and b.p.distance_squared_to(foco[0])<foco[1]*foco[1]:b.vivo=false;d.resaca.pulso(sim,d,p,b.p,3.4,85.*d.bendiciones.factor_barril(),Color("#ff6640"));focos.append([b.p,3.4])
func disparar_barril(sim,d,p,eye,front:Vector3,rows:Array)->bool:
 var primero=INF
 for row in rows:primero=minf(primero,row[0])
 var best=null
 for b in barriles+(d.cuesta.rodantes.vivos if d.cuesta else []):
  if not b.vivo or b.get("espera",0.)>0.:continue
  var delta:Vector3=b.p+Vector3.UP*(0. if b.has("rueda") else .55)-eye
  var avance=delta.dot(front)
  if avance<0. or avance>(Arms.ARCADE_ALCANCE[Arms.DESBROZADORA] if p.gun==Arms.DESBROZADORA else 30.) or avance>=primero:continue
  if absf(delta.y-tan(p.dir.y)*avance)>.65 or (delta-front*avance).slide(Vector3.UP).length()>.65:continue
  if not sim.level.visible(eye,b.p+Vector3.UP*.5):continue
  primero=avance;best=b
 if best==null:return false
 if best.has("rueda"):d.cuesta.rodantes.reventar(sim,d,p,best);return true
 best.vivo=false
 explotar(sim,d,p,best.p,5.,110.*d.bendiciones.factor_barril())
 d.anuncio="¡BARRIL EXPLOSIVO!";d.aviso=1.2
 return true
func lote(parent:Node3D,mesh:Mesh,count:int,col:Color,variar=false)->MultiMeshInstance3D:
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=col;mat.vertex_color_use_as_albedo=variar;mesh.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=variar;mm.mesh=mesh;mm.instance_count=count;mm.visible_instance_count=0
 var n=MultiMeshInstance3D.new();n.multimesh=mm;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;parent.add_child(n);return n
func montar(parent:Node3D,camera:Camera3D):
 if parent.has_node("AccionesBrutal"):parent.get_node("AccionesBrutal").free()
 if camera.has_node("LinternaArcade"):camera.get_node("LinternaArcade").free()
 raiz=Node3D.new();raiz.name="AccionesBrutal";parent.add_child(raiz)
 # Granada de arte propio: ocho poses, un solo atlas y el mismo pool.
 lanzadas=Arte.lote(raiz,"res://noche/arcade/recursos_propios/granada_proyectil.png",4,2,MAX_GRANADAS)
 if not lanzadas:
  # Respaldo sólo si falta un recurso en una instalación incompleta.
  var bola=SphereMesh.new();bola.radius=.15;bola.height=.30;bola.radial_segments=6;bola.rings=3
  lanzadas=lote(raiz,bola,MAX_GRANADAS,Color("#667548"))
 lanzadas.name="GranadasProyectilArcade"
 var barril=CylinderMesh.new();barril.height=1.03;barril.top_radius=.30;barril.bottom_radius=.33;barril.radial_segments=10
 bidones=Arte.lote(raiz,Arte.BARRILES,4,3,MAX_BARRILES)
 if not bidones:bidones=lote(raiz,barril,MAX_BARRILES,Color("#b94b38"))
 barril_desde.clear()
 var caja=BoxMesh.new();caja.size=Vector3(.48,.48,.48)
 bonus=Arte.lote(raiz,Arte.OBJETOS,Arte.COLS,Arte.FILAS,MAX_PREMIOS)
 if not bonus:bonus=lote(raiz,caja,MAX_PREMIOS,Color.WHITE,true)
 linterna=SpotLight3D.new();linterna.name="LinternaArcade";linterna.spot_range=13.;linterna.spot_angle=36.;linterna.light_energy=2.;linterna.shadow_enabled=false
 camera.add_child(linterna);linterna.hide()
func render(p):
 if not is_instance_valid(raiz):return
 linterna.visible=p.arcade_linterna
 lanzadas.multimesh.visible_instance_count=granadas.size()
 var cam_granadas=raiz.get_viewport().get_camera_3d()
 for i in granadas.size():
  var granada=granadas[i]
  if lanzadas.multimesh.use_custom_data:
   # b.t es tiempo de simulación: cuando el remate congela el mundo,
   # también se conserva la pose del proyectil. El centro es b.p exacto.
   Arte.poner(lanzadas,i,fase_granada(float(granada.t)),Suave.punto(granada),Vector2(.42,.42),cam_granadas)
  else:lanzadas.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Suave.punto(granada)))
 if bidones.multimesh.use_custom_data:
  # Mantener una plaza visual por barril (8), hasta después de su detonación.
  # El daño ya fue instantáneo: estas fases no intervienen en la simulación.
  bidones.multimesh.visible_instance_count=barriles.size()
  var cam=raiz.get_viewport().get_camera_3d()
  for i in barriles.size():
   var b=barriles[i]
   var celda:int=[0,8,9,10][i%4]
   if b.vivo:barril_desde.erase(i)
   else:
    if not barril_desde.has(i):barril_desde[i]=reloj
    celda=fase_barril(reloj-float(barril_desde[i]))
   Arte.poner(bidones,i,celda,b.p+Vector3.UP*.675,Vector2(1.55,1.55),cam)
 else:
  var visibles=barriles.filter(func(b):return b.vivo)
  bidones.multimesh.visible_instance_count=visibles.size()
  for i in visibles.size():bidones.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,visibles[i].p+Vector3.UP*.51))
 bonus.multimesh.visible_instance_count=premios.size()
 for i in premios.size():
  var a=premios[i]
  var at:Vector3=a.p+Vector3.UP*(float(a.get("cae",0.))+.40+.10*sin(reloj*3.))
  if bonus.multimesh.use_custom_data:Arte.poner(bonus,i,ANTORCHA if a.k==Llamas.PREMIO else PREMIOS_ARTE[a.k],at+(Vector3.UP*.25 if a.k==Llamas.PREMIO else Vector3.ZERO),Vector2.ONE*(1.45 if a.k==Llamas.PREMIO else .86),raiz.get_viewport().get_camera_3d())
  else:
   bonus.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,reloj*2.),at))
   bonus.multimesh.set_instance_color(i,COLORES[a.k%COLORES.size()])

# Ocho poses rotatorias originales; 16 poses/s por la edad simulada.
static func fase_granada(restante:float)->int:
 return posmod(floori(maxf(0.,1.1-restante)*16.),8)

# Mecha, daño, ruptura en tres ilustraciones; luego dos restos acotados.
static func fase_barril(t:float)->int:
 if t<.055:return 1
 if t<.135:return 2
 if t<.255:return 3
 if t<.40:return 4
 if t<.62:return 5
 return 6 if t<1.6 else 7

func descargar(p):
 if p.gun==Arms.DESBROZADORA:return
 if p.gun==Arms.SHOTGUN:p.tube=0
 elif p.gun==Arms.SIDEARM:p.mag=0
 elif p.gun==Arms.RIFLE:
  var libres=210-p.reserve
  var cantidad=mini(libres,p.rifle);p.reserve+=cantidad;p.rifle-=cantidad
 elif p.gun>=Arms.COUNT:
  var libres=Arms.ARCADE_RES_MAX[p.gun]-p.arcade_reserva[p.gun]
  var cantidad=mini(libres,p.arcade_cargas[p.gun]);p.arcade_reserva[p.gun]+=cantidad;p.arcade_cargas[p.gun]-=cantidad
 else:return
 p.stage_r=0;p.progress=0.;p.queued=false;p.msg="CARGADOR DESCARGADO";p.note=1.2
