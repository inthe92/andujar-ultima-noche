extends SceneTree
# Godot --script tools/prueba_parpadeo.gd -- --centro --solo --historia
var errores=0
func comprobar(ok,label):
 if not ok:
  errores+=1
  push_error(label)

func _initialize():run.call_deferred()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.begin()
 var s=g.sim
 var p=s.players[1]
 var m=s.rescue
 var v=g.story_view
 g.get_node("Atmosfera").oscilacion_red=0.
 if g.get_node("Atmosfera").red:g.get_node("Atmosfera").red.avanzar(0.)
 p.p=m.targets[0]
 m.advance(s,.1)
 m.elapsed_act=8.
 p.p=m.pistola
 m.use(s)
 m.advance(s,.1)
 comprobar(m.fallo_ollerias<0.,"No anticipar al recoger la pistola")
 comprobar(s.enemies.size()==1 and s.enemies[0].puesto==m.PUESTO_CADAVER,"Solo el cadáver de la pistola")
 var foco=m.ancla_aviso_ollerias(s)
 var dir=foco.direction_to(m.pistola)
 for i in 45:
  p.p=foco+dir*(23.-i*.2)
  m.advance(s,.033)
  if m.fallo_ollerias>=0.:break
 comprobar(m.fallo_ollerias>=0. and p.p.distance_to(foco)>15.,"Aviso antes de la detección")
 var cuando=m.fallo_ollerias
 g.yaw=atan2(-dir.x,dir.z)
 g.pitch=.1
 g.reflect()
 g.update_view()
 m.banner=0.
 v.advance(g,.016)
 print("Primer contacto a ",p.p.distance_to(foco)," m · postes ",v.tramo_fallo.size())
 comprobar(v.tramo_fallo.size()>=2,"Faltan postes")
 var tenues={}
 var otra=g.get_node("Centro/Farolas/FarolaPlaza02")
 for i in 46:
  m.advance(s,.1)
  v.advance(g,.1)
  for row in v.tramo_fallo:
   if row[0].intensidad()<.1:tenues[row[0]]=true
  comprobar(otra.intensidad()==1.,"Se apagó otra plaza")
  if DisplayServer.get_name()!="headless" and i in [3,8,24,45]:
   g.hud.queue_redraw()
   for frame in 4:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("res://revision/parpadeo-%02d.png"%i)
 comprobar(tenues.size()>=2 and v.tramo_fallo.is_empty(),"Secuencia incompleta")
 comprobar(tenues.keys().all(func(n):return n.intensidad()==1.),"Luz sin recuperar")
 p.p=m.pistola
 m.advance(s,.1)
 p.p=foco+dir*16.
 m.advance(s,.1)
 comprobar(m.fallo_ollerias==cuando,"Se repite al regresar")
 print("Parpadeo · fallos ",errores)
 g.queue_free()
 await process_frame
 await process_frame
 quit(errores)
