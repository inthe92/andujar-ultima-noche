extends SceneTree
# Comprueba únicamente los píxeles y la presentación en la escena real.
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var vista=g.vista_brutal;var p=g.sim.players[1]
 for k in [Arms.SIDEARM,Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE]:
  var alias:String=vista.ALIAS[k]
  check(vista.disponible(k) and vista.grupos_propios.has(alias),"Arte propio disponible "+alias)
  var grupo=vista.manifest.sets[alias]
  for nombre in grupo.frames:
   var tex=vista._textura(alias,nombre);var f=grupo.frames[nombre]
   var density=float(f.get("density",1))
   var logico=Vector2(tex.get_size())/density
   if f.has("logical_size"):logico=Vector2(float(f.logical_size[0]),float(f.logical_size[1]))
   check(density>=1.6 and f.x>=0 and f.y>=0 and f.x+logico.x<=320.01 and f.y+logico.y<=168.01,"Dimensiones lógicas conservadas: "+alias+"/"+nombre)
  p.owned|=1<<k;p.gun=k;p.swap_from=k;p.swap_time=0.;p.stage_r=0;p.progress=0.;p.shot=0.;p.shots=0;p.cool=0.
  for fase in ["reposo","destello"]:
   if fase=="destello":p.shots=1;p.cool=Arms.cadencia(p,k);p.shot=.1
   g.reflect();g.update_view();g.hud.queue_redraw()
   check(vista.fotograma(p,k,0.)!="",alias+" "+fase)
   if DisplayServer.get_name()!="headless":
    for i in 6:await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("/tmp/arcade-hd-"+alias+"-"+fase+".png")
 # Repetir la doble con las dos orientaciones y recarga visual.
 var k=Arms.DOBLE
 var grupo=vista.manifest.sets.doble
 check(grupo.frames.size()==8 and grupo.states.fire.size()==3 and grupo.states.reload.size()==4,"Doble conserva ocho poses y todos sus estados")
 var idle=grupo.frames.reposo;var lista=grupo.frames.lista
 var centro_idle=float(idle.x)+vista._textura("doble","reposo").get_width()/4.
 var centro_lista=float(lista.x)+vista._textura("doble","lista").get_width()/4.
 check(absf(centro_idle-centro_lista)<.51 and idle.y==lista.y,"Doble regresa al mismo pivote de reposo")
 for orientacion in ["horizontal","vertical"]:
  root.size=Vector2i(1280,720) if orientacion=="horizontal" else Vector2i(486,864)
  await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
  for fase in ["reposo","destello","recarga"]:
   p.gun=k;p.swap_from=k;p.swap_time=0.;p.stage_r=0;p.progress=0.;p.shot=0.;p.shots=0;p.cool=0.
   if fase=="destello":p.shots=1;p.cool=Arms.cadencia(p,k);p.shot=.1
   elif fase=="recarga":p.stage_r=Arms.INSERT;p.progress=.08
   g.reflect();g.update_view();g.hud.queue_redraw()
   var pose=vista.fotograma(p,k,0.)
   check(pose==({"reposo":"reposo","destello":"destello","recarga":"inserta"}[fase]),"Doble "+orientacion+" "+fase)
   if DisplayServer.get_name()!="headless":
    for i in 6:await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("/tmp/arcade-doble-hd-"+orientacion+"-"+fase+".png")
 g.queue_free();await process_frame
 print("ARCADE FPP HD · ",errores," fallos");quit(errores)
