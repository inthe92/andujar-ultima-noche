extends SceneTree
const Ataque=preload("res://noche/infectados/mordisco.gd")
const Armas=preload("res://noche/armas.gd")
const DT=1./60.
var g
var s
var m
var p
var at:Vector3
var fallos:=0
func _initialize():run.call_deferred()
func check(ok:bool,etiqueta:String):
 print("OK " if ok else "FALLO ",etiqueta)
 if not ok:fallos+=1
func nuevo():
 for ficha in g.story_view.agentes.values():ficha.actor.queue_free()
 g.story_view.agentes.clear();s.enemies.clear()
 g.pos=at+Vector3.BACK*4.
 m.infectado(s,at,0)
 var e=s.enemies.back();e.mordisco.rumbo=Vector3.BACK;e.delay=1.
 g.story_view.patrullas(g)
 return e
func tiro(e,x:float,h:float):
 p.p=at+Vector3(x,0.,4.);p.gun=Armas.SIDEARM;p.owned=1;p.mag=7;p.balas=0;p.cool=0.;p.stage_r=Armas.IDLE;p.dir=Vector2(0.,atan2(h-1.48,4.));p.safe=2.
 g.pos=p.p
 s.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
 g.story_view.patrullas(g)
func tiempo(n:int):
 for i in n:
  s.timer+=DT;s.monsters(DT);g.story_view.patrullas(g)
func foto(tag:String,e):
 if DisplayServer.get_name()=="headless":return
 g.pos=p.p
 g.yaw=0.;g.pitch=-.10;g.camera.position=at+Vector3(2.15,1.35,2.1);g.camera.look_at(at+Vector3.UP*.83)
 g.hud.hide()
 for i in 4:await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png("/tmp/mountains-reaccion-"+tag+".png")==OK,"Captura "+tag)
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.begin();g.muted=true;g.automatic=true
 s=g.sim;m=s.rescue;p=s.players[1]
 m.change(m.VOCES)
 at=g.district.place([512,531])
 # Zona despejada real: conserva espacio para caer lateralmente y retroceder.
 for q in g.district.reachable:
  if q.distance_to(at)>12.:continue
  var libre=true
  for d in [Vector3.BACK*4.,Vector3.FORWARD*1.3,Vector3.RIGHT*2.15,Vector3.LEFT*1.1]:
   if g.district.blocked(q+d,.48):libre=false;break
  if libre and g.district.visible(q+Vector3.UP,q+Vector3.BACK*4.+Vector3.UP):at=q;break
 var e=nuevo();var actor=g.story_view.agentes[e.id].actor
 tiro(e,.32,1.22)
 check(e.life<90. and e.mordisco.zona_impacto==Ataque.Zona.BRAZO_I,"Disparo real al lado izquierdo del modelo")
 tiempo(8)
 var i=actor.huesos.get_bone_pose_rotation(actor.indices.BrazoI)
 var d=actor.huesos.get_bone_pose_rotation(actor.indices.BrazoD)
 print("Ángulo brazo ",i.angle_to(d)," pulso ",e.mordisco.intensidad_golpe())
 check(i.angle_to(d)>.18,"Reacción esquelética diferenciada del brazo alcanzado")
 await foto("brazo",e)
 check(e.p.z<at.z-.06 and not g.district.blocked(e.p),"Empuje hacia atrás respetando obstáculos")
 e=nuevo();tiro(e,-.14,.47)
 check(e.life>0 and e.mordisco.zona_impacto==Ataque.Zona.PIERNA_D and e.mordisco.estado==Ataque.DERRIBADO,"Impacto en pierna tumba al infectado vivo")
 var vida=p.hp
 tiempo(20);actor=g.story_view.agentes[e.id].actor
 print("Caída ",e.mordisco.caida_viva()," pelvis ",actor.huesos.get_bone_global_pose(actor.indices.Pelvis).origin, " compacta ",e.mordisco.caida_compacta)
 check(actor.huesos.get_bone_global_pose(actor.indices.Pelvis).origin.y<.8 and actor.modelo.rotation.length()<.05,"Cede la pierna sin volcar el modelo")
 await foto("caida",e)
 tiempo(53)
 check(e.mordisco.altura()<.65 and e.life>0 and not actor.caido,"Permanece en el suelo sin morir")
 var y_pelvis=(actor.modelo.transform*actor.huesos.get_bone_global_pose(actor.indices.Pelvis).origin).y
 print("Pelvis en suelo ",y_pelvis)
 check(y_pelvis<.40,"Pelvis cercana al suelo durante la caída")
 var transcurrido=e.mordisco.tiempo
 e.mordisco.reaccionar(25.,false,false,e,Ataque.Zona.PIERNA_I,Vector3.FORWARD)
 check(is_equal_approx(e.mordisco.tiempo,transcurrido),"Otro golpe no prolonga indefinidamente el derribo")
 await foto("suelo",e)
 tiempo(55)
 check(e.mordisco.estado==Ataque.DERRIBADO and p.hp==vida,"No ataca durante la recuperación")
 await foto("incorporacion",e)
 tiempo(70)
 check(e.mordisco.estado!=Ataque.DERRIBADO and e.life>0 and absf(actor.modelo.rotation.z)<.05,"Se incorpora y vuelve a ser una amenaza")
 e=nuevo();tiro(e,0.,1.04)
 check(e.mordisco.zona_impacto==Ataque.Zona.TRONCO and e.mordisco.estado==Ataque.HERIDO,"Golpe central provoca tambaleo, no caída automática")
 tiempo(10);await foto("torso",e)
 e=nuevo();tiro(e,.14,.45);tiempo(73)
 e.life=1.;e.dead=.66
 # Una baja mientras está tendido termina en la misma postura, no se alza.
 e.life=0.;g.story_view.patrullas(g);tiempo(45)
 actor=g.story_view.agentes[e.id].actor
 check(actor.caido and actor.huesos.get_bone_global_pose(actor.indices.Pelvis).origin.y<.35 and actor.modelo.rotation.length()<.05,"Un infectado que muere caído permanece tendido")
 print("REACCIONES LOCALIZADAS · ",fallos," fallos")
 g.queue_free();await process_frame;quit(fallos)
