extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func foto(g,tag,at):
 if DisplayServer.get_name()=="headless":return
 var p=g.sim.players[1]
 var q=g.sim.arcade.puntos.filter(func(v):return v.distance_to(at)>3.5 and v.distance_to(at)<6. and g.sim.level.visible(v+Vector3.UP*1.48,at+Vector3.UP*.1))
 if q.is_empty():return
 p.p=q[0]
 var delta:Vector3=at-p.p
 g.yaw=atan2(delta.x,-delta.z)+.17
 g.pitch=atan2(.8-1.48,Vector2(delta.x,delta.z).length())
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/pentagrama-"+tag+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var fx=d.pentagramas
 var tex=load(fx.TEX)
 check(tex is Texture2D and tex.get_size()==Vector2(1024,832),"Atlas original de ocho fotos sin ampliar: 256×416 por celda")
 check(fx.lote!=null and fx.lote.multimesh.instance_count==fx.CAP and fx.CAP==24,"Un lote de 24 quads")
 for i in range(8):
  check(fx.frame(fx.FASES[i]+.001)==i,"Fotograma real "+str(i+1))
 d.rng.seed=1234;d.empezar(p);d.siguiente=0.
 var pendientes=d.pendientes
 for i in 8:
  d.actualizar(sim,1./60.)
  if not sim.enemies.is_empty():break
 check(sim.enemies.size()>0 and fx.activos.size()==sim.enemies.size() and sim.enemies.size()+d.pendientes==pendientes,"Apariciones naturales mantienen cuota, sin retraso ni spawn adicional")
 if sim.enemies.is_empty():quit(1);return
 var e=sim.enemies[0];var f=fx.activos[0];var at:Vector3=f.p
 check(Vector2(at.x,at.z).is_equal_approx(Vector2(e.p.x,e.p.z)) and is_equal_approx(at.y,sim.level.surface(at.x,at.z,e.p.y)),"Efecto bajo punto de aparición real, incluida altura de calle")
 var vida=e.life;var hp=p.hp;var score=d.puntuacion
 fx.actualizar(.89);fx.render()
 check(fx.frame(f.t)==5 and e.life==vida and p.hp==hp and d.puntuacion==score,"Fase de fuego total sin daño o puntuación")
 if DisplayServer.get_name()!="headless":
  var transform=fx.lote.multimesh.get_instance_transform(0)
  check(transform.origin.is_equal_approx(at+Vector3.UP*.045) and transform.basis.z.normalized().dot(Vector3.UP)>.99,"Quad real plano sobre el suelo")
  await foto(g,"calle",at)
 e.p+=Vector3.RIGHT*2.
 check(f.p==at,"El círculo no sigue al enemigo")
 fx.actualizar(2.);fx.render()
 check(fx.activos.is_empty() and fx.lote.multimesh.visible_instance_count==0,"Desaparece completamente después de 1.36s")
 for i in range(100):fx.aparecer(Vector3(i,0,0),.55)
 fx.render()
 check(fx.activos.size()==24 and fx.lote.multimesh.visible_instance_count==24 and fx.activos.front().p.x==76.,"Cap fijo con reciclaje de los más antiguos")
 fx.limpiar()
 sim.enemies.clear();d.pendientes=1;d.siguiente=0.
 d.actualizar(sim,.01)
 check(fx.activos.size()==1 and d.jefe(sim)!=null,"Jefe natural también aparece con pentagrama")
 # Transición real; suprime cualquier círculo exterior.
 check(g.entrar_iglesia_arcade() and fx.activos.is_empty(),"Iglesia descarta FX de la calle")
 d.iglesia=true;d.ronda=19;d.empezar(p);d.siguiente=0.
 for i in 8:
  d.actualizar(sim,1./60.)
  if not sim.enemies.is_empty():break
 check(sim.enemies.size()>0 and fx.activos.size()==sim.enemies.size() and fx.activos.all(func(s):return sim.level.dentro(s.p)),"Nacimientos naturales en el interior usan el mismo lote")
 if not fx.activos.is_empty():
  fx.actualizar(.89);fx.render();await foto(g,"iglesia",fx.activos.front().p)
 g.prepare()
 check(g.sim.arcade.pentagramas.activos.is_empty() and g.city.get_node("PentagramasSpawn")==g.sim.arcade.pentagramas.lote,"Reinicio libera lote anterior sin dejar rastros")
 print("ARCADE PENTAGRAMAS · ",errores," fallos")
 quit(errores)
