extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func captura(g,nombre):
 g.reflect();g.update_view();g.hud.queue_redraw()
 if DisplayServer.get_name()=="headless":return
 for i in 4:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-pistola-video-"+nombre+".png")
func toque(g,pos:Vector2,pressed:bool):
 var ev=InputEventScreenTouch.new()
 ev.index=33;ev.position=pos;ev.pressed=pressed
 g._input(ev)
func run():
 root.size=Vector2i(1280,590)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var vista=g.vista_brutal
 var p=g.sim.players[1]
 check(vista.disponible(0) and vista.grupos_propios.has("pistola"),"Pistola propia activa desde el inicio de Arcade")
 var grupo=vista.manifest.sets.pistola
 check(grupo.frames.size()==13 and grupo.states.reload.size()==10,"Doce poses dibujadas y el fogonazo, con la recarga completa")
 for nombre in grupo.frames:
  var tex=vista._textura("pistola",nombre)
  var frame=grupo.frames[nombre]
  var logico=Vector2(tex.get_size())/float(frame.density)
  check(tex!=null and frame.x>=0 and frame.y>=0 and frame.x+logico.x<=320 and is_equal_approx(frame.y+logico.y,168.) and frame.density==2,"Textura nativa y ancla lógica "+nombre)
 check(vista.fotograma(p,0,0.)=="reposo","Reposo nuevo")
 await captura(g,"reposo")
 var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
 if g.touch:toque(g,g.pad_input.centers.fire,true)
 else:g._input(click)
 g._physics_process(1./60.)
 check(p.shots==1 and p.mag==Arms.PISTOL-1 and vista.fotograma(p,0,0.)=="destello","Entrada de disparo real muestra primer fotograma")
 await captura(g,"destello")
 if g.touch:toque(g,g.pad_input.centers.fire,false)
 else:click.pressed=false;g._input(click)
 var vistos={}
 for i in 30:
  g._physics_process(1./60.)
  vistos[vista.fotograma(p,0,0.)]=true
 check(vistos.has("retroceso1") and vistos.has("retroceso2") and vistos.has("reposo"),"Presentación del disparo y retorno a reposo")
 if g.touch:
  var btn=g.pad_input.buttons.reload.get_center()
  toque(g,btn,true);toque(g,btn,false)
 else:
  var tecla=InputEventKey.new();tecla.keycode=KEY_R;tecla.pressed=true;g._input(tecla)
 var poses={}
 var capturado=false
 for i in 90:
  g._physics_process(1./60.)
  var pose=vista.fotograma(p,0,0.);poses[pose]=true
  if pose=="recarga05" and not capturado:
   capturado=true
   await captura(g,"recarga")
 check(poses.size()==10 and poses.has("recarga01") and poses.has("recarga09"),"Recarga por entrada real recorre las poses reales")
 check(p.mag==Arms.PISTOL and p.stage_r==Arms.IDLE and vista.fotograma(p,0,0.)=="reposo","Recarga termina en el mismo reposo")
 g.queue_free();await process_frame
 print("ARCADE PISTOLA VÍDEO · ",errores," fallos");quit(errores)
