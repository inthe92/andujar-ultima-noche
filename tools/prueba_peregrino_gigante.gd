extends SceneTree
const Ataque=preload("res://noche/infectados/mordisco.gd")
const Armas=preload("res://noche/armas.gd")
var g
var s
var p
var fallos:=0
func _initialize():run.call_deferred()
func check(ok:bool,label_:String):
 print("OK " if ok else "FALLO ",label_)
 if not ok:fallos+=1
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.begin();g.muted=true;g.automatic=true
 s=g.sim;p=s.players[1]
 var m=s.rescue;m.change(m.VOCES)
 s.enemies.clear()
 var at=g.district.place([512,531])
 for q in g.district.reachable:
  if q.distance_to(at)>16.:continue
  if not g.district.blocked(q,.7) and not g.district.blocked(q+Vector3.BACK*4.,.6) and not g.district.blocked(q+Vector3.RIGHT*1.6,.6) and g.district.visible(q+Vector3.UP,q+Vector3.BACK*4.+Vector3.UP):at=q;break
 p.p=at+Vector3.BACK*4.;p.safe=8.;g.pos=p.p
 m.infectado(s,at,9)
 var grande=s.enemies.back()
 grande.mordisco.rumbo=Vector3.BACK
 m.infectado(s,at+Vector3.RIGHT*1.6,0)
 var normal=s.enemies.back();normal.mordisco.rumbo=Vector3.BACK
 g.story_view.patrullas(g)
 var actor=g.story_view.agentes[grande.id].actor
 var normal_actor=g.story_view.agentes[normal.id].actor
 check(is_equal_approx(grande.mordisco.altura(),3.) and is_equal_approx(actor.modelo.scale.y*1.697,3.),"Peregrino de tres metros y volumen de contacto coherente")
 check(grande.life==170. and normal.life==90.,"Resistencia aumentada solo en peregrino")
 check(s.trafico_infectados.radio(grande)>.6 and s.trafico_infectados.radio(normal)<.45,"Ajusta radio de separación al tamaño")
 if DisplayServer.get_name()!="headless":
  g.camera.position=p.p+Vector3.UP*1.48
  g.camera.look_at(at+Vector3(.55,1.58,0.))
  g.hud.hide()
  for i in 5:await RenderingServer.frame_post_draw
  check(root.get_texture().get_image().save_png("/tmp/mountains-peregrino-gigante.png")==OK,"Captura a la altura de los ojos")
 p.gun=Armas.SIDEARM;p.owned=1;p.mag=7;p.balas=0;p.cool=0.;p.stage_r=Armas.IDLE
 p.dir=Vector2(0.,atan2(1.70-1.48,4.0))
 s.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
 check(grande.life<170. and grande.life>100. and normal.life==90.,"El impacto lleva daño real; el peregrino resiste")
 print("Peregrino vida tras impacto ",grande.life)
 print("PEREGRINO · ",fallos," fallos")
 g.queue_free();await process_frame;quit(fallos)
