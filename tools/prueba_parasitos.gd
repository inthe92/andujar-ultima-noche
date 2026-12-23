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
 var marcados=m.marcadores(s,1).filter(func(pt):return pt.liberar_parasitos)
 print("Marcadores de parásitos: ",marcados.map(func(pt):return pt.name))
 check(marcados.size()==6,"Seis infectados señalados en el mapa, no todos")
 var e=nuevo()
 e.life=1.
 tiro(e,0.,1.04);tiempo(48)
 check(s.parasitos.grupos.is_empty(),"Un infectado normal no libera gusanos")
 e=nuevo();e.parasitos=true;e.life=1.
 tiro(e,0.,1.04)
 check(e.life<=0. and s.parasitos.grupos.is_empty(),"El cadáver debe terminar de caer primero")
 tiempo(72)
 check(s.parasitos.grupos.size()==1,"Un cadáver marcado libera exactamente un grupo")
 if s.parasitos.grupos.is_empty():quit(1);return
 var grupo=s.parasitos.grupos[0]
 check(grupo.gusanos.size()==6 and g.story_view.pieles_parasitos.size()==1,"Seis cadenas y una malla")
 check(is_equal_approx(s.parasitos.L*(s.parasitos.N-1),.352) and grupo.gusanos.all(func(w):return w.radio<.025),"Parásitos de unos 35 cm, no serpientes")
 var posiciones=grupo.gusanos.map(func(w):return w.puntos[0])
 var distancia_inicial=posiciones[0].distance_to(p.p)
 p.safe=0.;p.hurt=0.;var hp=p.hp
 tiempo(100)
 print("Distancia inicial ",distancia_inicial," actual ",grupo.gusanos[0].puntos[0].distance_to(p.p))
 check(grupo.gusanos[0].puntos[0].distance_to(p.p)<distancia_inicial-.4,"Busca al jugador sin ruta pregrabada")
 var inv=0
 for w in grupo.gusanos:
  for q in w.puntos:
   if not q.is_finite() or g.district.blocked(q,.03):inv+=1
 check(inv==0,"Partículas finitas y fuera de obstáculos")
 await foto("parasitos",e)
 tiempo(240)
 check(p.hp<hp,"Contacto real causa daño al jugador")
 check(s.parasitos.grupos.size()==0,"Después de morder el grupo desaparece")
 s.parasitos.liberar(s,e)
 check(s.parasitos.grupos.size()==0,"El mismo cadáver no genera otro grupo")
 print("PARÁSITOS · ",fallos," fallos · ",float(s.parasitos.tiempo_us)/maxi(1,s.parasitos.revisiones)/1000.," ms/tick")
 g.queue_free();await process_frame;quit(fallos)
