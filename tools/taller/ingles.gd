extends SceneTree
# Enseña en inglés los menús y la pelea. PARTE=menus o pelea; VERT=1, en vertical.
const Idioma=preload("res://noche/idioma/idioma.gd")
var g
func _initialize():run.call_deferred()
func foto(n:String):
 RenderingServer.render_loop_enabled=true
 if g.sim and g.sim.players.has(1):g.pos_previa=g.sim.players[1].p;g.pos=g.sim.players[1].p;g.yaw=g.sim.players[1].dir.x;g.pitch=g.sim.players[1].dir.y
 for i in 6:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/en%s-%s.png"%["-v" if OS.get_environment("VERT")!="" else "",n]);RenderingServer.render_loop_enabled=false
func run():
 if OS.get_environment("VERT")!="":root.size=Vector2i(540,960)
 RenderingServer.render_loop_enabled=false
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null;Idioma.elegir(2);Idioma.vigilar=true
 g.stop("title");var m=g.menu_arcade
 if OS.get_environment("PARTE")!="pelea":
  await foto("portada")
  for v in ["ajustes","taberna","mapas","coop"]:m.vista=v;m.seleccionado=1;await foto(v)
  m.abrir_leyendas();m.leyenda=1;await foto("leyenda")
 else:
  g.iniciar_arcade(false,"plaza");var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
  for i in 420:p.safe=9.;sim.step({1:{"axes":Vector2(0,.2),"dir":p.dir,"fire":i%40<20,"jump":false,"fast":false,"gun":0,"reload":false}},1./60.)
  await foto("pelea")
  d.bendiciones.ofrecer(d,p);m.abrir_mejora(g);g.state="pause"
  for i in 60:g._process(1./60.)
  await foto("mejora")
  d.bendiciones.oferta=[];g.stop("pause")
  m.reiniciar(g);await foto("pausa")
 print("SIN INGLÉS: ",Idioma.faltan.keys());quit()
