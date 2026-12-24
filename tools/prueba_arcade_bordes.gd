extends SceneTree
const Bordes=preload("res://noche/arcade/bordes.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func capturar(path:String):
 for i in 8:await RenderingServer.frame_post_draw
 return root.get_texture().get_image().save_png(path)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var d=g.sim.arcade;var dem=d.demonios;var p=g.sim.players[1]
 var anchor=Vector3(-32,0,72)
 p.p=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(anchor)<a.distance_squared_to(anchor) else a,d.natal)
 g.sim.enemies.clear()
 for i in 3:
  var alias=["romera","romero","cofrade_maza"][i]
  var at=p.p+Vector3((i-1)*2.1,0,5.5)
  g.sim.add_enemy(at,dem.ESPECIES[alias].k)
  var e=g.sim.enemies.back();dem.configurar(e,alias,15);e.arcade=true;e.brutal_rumbo=(p.p-e.p).normalized()
 g.arcade_hud.mostrar_fps=false;g.reflect();g.yaw=PI;g.pitch=0.;g.update_view();g.hud.queue_redraw()
 check(g.vista_suave!=null and g.vista_suave.show_behind_parent,"Capa de arma bajo la interfaz y sin bloquear controles")
 check(g.sprites[0][0].material_override is ShaderMaterial,"Enemigo realmente usa filtro de borde")
 check(g.sprites[0][0].texture==dem.info_frame(g.sim.enemies[0],p.p,g.clock).tex,"No sustituye ni reescala la textura original")
 if DisplayServer.get_name()!="headless":
  # Misma cámara, misma animación, primero sin tratamiento; luego con tratamiento.
  Bordes.intensidad=0.;g.update_view();g.hud.queue_redraw()
  await capturar('/tmp/arcade-bordes-antes.png')
  Bordes.intensidad=1.;g.update_view();g.hud.queue_redraw()
  await capturar('/tmp/arcade-bordes-despues.png')
  check(g.vista_suave.material.get_shader_parameter("suavizado_borde")==1.,"Efecto activo en el arma")
  check(g.sprites[0][0].material_override.get_shader_parameter("suavizado_borde")==1.,"Efecto activo en el enemigo")
  var a=Image.load_from_file('/tmp/arcade-bordes-antes.png');var b=Image.load_from_file('/tmp/arcade-bordes-despues.png')
  check(a.get_size()==b.get_size(),"Encuadre idéntico")
  var diferencia=0
  for y in range(int(a.get_height()*.15),int(a.get_height()*.75)):
   for x in range(int(a.get_width()*.16),int(a.get_width()*.80)):
    if a.get_pixel(x,y).to_rgba32()!=b.get_pixel(x,y).to_rgba32():diferencia+=1
  check(diferencia>0,"El render real cambia píxeles: "+str(diferencia))
  g.state="pause";g.hud.queue_redraw();await process_frame;await process_frame
  check(not g.vista_suave.visible,"El arma no atraviesa menús")
 g.queue_free();await process_frame
 print("ARCADE BORDES · ",errores," fallos");quit(errores)
