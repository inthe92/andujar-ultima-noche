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
 tiempo(12)
 var y0=(actor.huesos.global_transform*actor.huesos.get_bone_global_pose(actor.indices.Pelvis)).origin.y
 e.life=1.;tiro(e,0.,1.04)
 check(actor.ragdoll!=null and e.life<=0.,"Muerte activa la simulación física desde la pose actual")
 tiempo(16)
 var r=actor.ragdoll
 var y1=r.p[actor.indices.Pelvis].y
 print("Pelvis inicial ",y0," tras 0,27 s ",y1)
 check(y1<y0-.18,"Gravedad y pérdida de apoyo")
 await foto("ragdoll-caida",e)
 tiempo(54)
 var y2=r.p[actor.indices.Pelvis].y
 print("Pelvis final ",y2," error ",r.max_error," contactos ",r.suelo_contactos)
 check(actor.caido and y2<.56 and r.suelo_contactos>0,"Contacto y asentamiento del cuerpo")
 check(r.max_error<.10 and actor.modelo.rotation.length()<.05,"Mantiene articulaciones; no gira la malla como una tabla")
 var bajos=0;var no_finitos=0
 for i in r.p.size():
  if not r.p[i].is_finite():no_finitos+=1
  if r.p[i].y<g.district.surface(r.p[i].x,r.p[i].z,r.p[i].y)-.01:bajos+=1
 check(no_finitos==0 and bajos==0,"Ninguna articulación atraviesa el suelo")
 await foto("ragdoll-suelo",e)
 print("RAGDOLL · ",fallos," fallos")
 g.queue_free();await process_frame;quit(fallos)
