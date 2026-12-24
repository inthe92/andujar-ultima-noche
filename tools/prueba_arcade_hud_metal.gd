extends SceneTree
const Arms=preload("res://noche/armas.gd")
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.size=Vector2i(1280,720)
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var d=g.sim.arcade;var p=g.sim.players[1]
 p.hp=83;p.armour=49;d.ronda=4;d.zonas.creditos=270;d.puntuacion=16234;d.combo=3;g.sim.timer=42.
 p.owned|=1<<Arms.SHOTGUN;p.ammo=24;p.tube=8;p.gun=Arms.SHOTGUN;p.swap_from=Arms.SHOTGUN;p.swap_time=0.;p.stage_r=0;p.progress=0.;p.shot=0.;p.shots=0.;p.cool=0.
 g.arcade_hud.mostrar_fps=false;g.yaw=2.46;g.pitch=0.
 var etiqueta="antes" if "--antes" in OS.get_cmdline_user_args() else "despues"
 for i in 4:
  var sizes=[Vector2i(1280,720),Vector2i(1280,800),Vector2i(486,1053),Vector2i(1053,486)]
  g.touch=i>=2;g.pad_input.arcade=g.touch;g.perfil_deck=i==1
  if g.perfil_deck and not g.rueda_deck:
   g.rueda_deck=load("res://noche/arcade/rueda_deck.gd").new();g.hud.add_child(g.rueda_deck)
  root.size=sizes[i];await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
  g.reflect();g.update_view();g.hud.queue_redraw()
  if DisplayServer.get_name()!="headless":
   for j in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/arcade-hud-metal-%s-%d.png"%[etiqueta,i])
  print("HUD ",i," ",g.hud.size," touch=",g.touch)
 g.queue_free();await process_frame;quit()
