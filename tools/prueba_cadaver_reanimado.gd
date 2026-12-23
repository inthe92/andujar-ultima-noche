extends SceneTree
# Godot --headless --script res://tools/prueba_cadaver_reanimado.gd -- --centro --solo --historia
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func foto(g,n):
 if DisplayServer.get_name()=="headless":return
 for i in 5:await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png("/tmp/mountains-cadaver/"+n+".png")==OK,"Captura "+n)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true;g.automatic=true
 g.begin()
 var s=g.sim;var m=s.rescue;var p=s.players[1];var v=g.story_view
 p.p=m.targets[0];m.advance(s,.1)
 p.p=m.pistola
 g.pos=p.p
 var at:Vector3=m.cadaver_at;var n:Vector3=m.cadaver_rumbo
 var cuerpo=v.hallazgo.get_node("AgenteCaido")
 v.advance(g,.016)
 check(cuerpo.visible and s.enemies.is_empty(),"Cadáver sentado sin enemigo activo")
 check(cuerpo.global_position.distance_to(at)<.01 and at.distance_to(m.pistola)<1.4,"Pistola junto al cuerpo")
 check(not g.district.blocked(at,.58),"Puesto de pie sin colisión")
 var pelvis=cuerpo.huesos.find_bone("Pelvis")
 var sentado:Vector3=cuerpo.huesos.get_bone_global_pose(pelvis).origin
 check(sentado.y<.35,"Pelvis a altura sentada")
 g.hud.hide()
 g.city.cam.global_position=at+n*2.7+n.cross(Vector3.UP)*.7+Vector3.UP*1.47
 g.city.cam.look_at(at+Vector3.UP*.7,Vector3.UP)
 await foto(g,"00-sentado")
 m.use(s);v.advance(g,.016)
 check(s.enemies.size()==1 and p.owned==1 and p.mag==7,"Recogida única; un enemigo real")
 if s.enemies.is_empty():quit(1);return
 var e=s.enemies[0];var a=e.mordisco
 check(e.puesto==m.PUESTO_CADAVER and a.estado==a.LEVANTAR and not cuerpo.visible,"Mismo cadáver sustituido por actor levantándose")
 var actor=v.agentes[e.id].actor
 check(actor.position.distance_to(at)<.01 and actor.huesos.get_bone_global_pose(pelvis).origin.distance_to(sentado)<.01,"Continuidad de posición y pose")
 var pos:Vector3=e.p
 var hp:int=p.hp;p.safe=0.;p.hurt=0.
 var tiempos=[.4,1.3,2.1,2.75]
 var total=0.
 for t in tiempos:
  while total<t:
   s.timer+=.05;s.monsters(.05);total+=.05
   v.advance(g,.05)
  check(e.p.distance_to(pos)<.02 and p.hp==hp,"Quieto y sin daño durante la animación")
  await foto(g,"levantamiento-"+str(t))
 # El jugador puede seguir andando y atacar; prueba de transición de combate.
 for i in 220:
  p.safe=0.;p.hurt=0.
  s.timer+=.016667;s.monsters(.016667)
  v.advance(g,.016667)
  if p.hp<hp:break
 check(a.estado!=a.LEVANTAR and p.hp<hp,"Tras levantarse, intenta agredir y el ataque hace daño")
 await foto(g,"05-agresion")
 print("CADÁVER · pose inicial ",sentado," · vida ",hp," → ",p.hp," · ",errores," fallos")
 g.queue_free();await process_frame
 quit(errores)
