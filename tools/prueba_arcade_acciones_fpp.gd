extends SceneTree
# Prueba el arte real a través de la escena Arcade y sus entradas existentes.
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func foto(g,archivo:String):
 if DisplayServer.get_name()=="headless":return
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 8:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/"+archivo+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var vista=g.vista_brutal;var sim=g.sim;var d=sim.arcade;var a=d.acciones;var p=sim.players[1]
 check(vista.cargar(),"Manifiestos FPP cargados")
 var bytes:=0
 for alias in ["accion_patada","accion_granada","accion_remate"]:
  check(vista.grupos_propios.has(alias),"Arte propio disponible "+alias)
  var grupo=vista.manifest.sets[alias]
  check(grupo.frames.size()==8 and grupo.states.idle.size()==(7 if alias=="accion_granada" else 8),"Ocho poses originales, se evita una segunda granada al terminar")
  for nombre in grupo.frames:
   var tex=vista._textura(alias,nombre);var f=grupo.frames[nombre]
   var logico=Vector2(tex.get_size())/float(f.density)
   var img=tex.get_image()
   bytes+=tex.get_width()*tex.get_height()*4
   check(f.density==2 and f.x>=0 and f.y>=0 and f.x+logico.x<=320.01 and f.y+logico.y<=168.01 and img.detect_alpha()!=Image.ALPHA_NONE,"Lona y alfa HD "+alias+"/"+nombre)
 check(bytes<7*1024*1024,"Presupuesto total FPP acciones <7 MiB RGBA: "+str(bytes))
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 var right=Vector3(-front.z,0,front.x)
 var i=InputEventKey.new();i.keycode=KEY_Q;i.pressed=true;g._input(i)
 check(g.acciones_pulsadas.get("kick",false),"Q solicita patada en entrada real")
 sim.enemies.clear()
 a.entrada(sim,d,p,g.acciones_pulsadas,.01,true,front,right);g.acciones_pulsadas.clear()
 check(p.arcade_kick_fx>0. and vista.accion_visual(p).grupo=="accion_patada","Patada normal real activa sprite propio")
 p.arcade_kick_fx=0.;p.arcade_kick=0.
 i=InputEventKey.new();i.keycode=KEY_G;i.pressed=true;g._input(i)
 check(g.acciones_pulsadas.get("grenade",false),"G solicita petardo en entrada real")
 var antes=p.arcade_granadas
 a.entrada(sim,d,p,g.acciones_pulsadas,.01,true,front,right);g.acciones_pulsadas.clear()
 check(p.arcade_granadas==antes-1 and a.granadas.size()==1 and vista.accion_visual(p).grupo=="accion_granada","Petardo real consume una unidad y activa arte propio")
 p.arcade_grenade_fx=0.;p.arcade_kick_fx=0.
 # Flag de presentación del remate, separado de su lógica y cámara externa.
 p.arcade_remate_fx=preload("res://noche/arcade/brutal_acciones.gd").DURACION_REMATE;p.arcade_kick_fx=.3
 p.arcade_remate_evento={"arma":"patada"};check(vista.accion_visual(p).grupo=="accion_patada" and vista.accion_visual(p).nombre=="inicio","Remate de patada, con su propia hoja")
 p.arcade_remate_evento={"arma":"machete"};check(vista.accion_visual(p).grupo=="accion_remate" and vista.accion_visual(p).nombre=="tiende","Remate de machete, con su propia hoja")
 check(vista.manifest.sets.accion_remate.states.idle==["tiende","agarra","alza","tajo","corta","remata","empuja","sacude"],"La armadura en las manos ya no existe")
 p.arcade_remate_fx=0.;check(vista.accion_visual(p).grupo=="accion_patada","Sin remate se mantiene patada")
 p.arcade_kick_fx=0.;check(vista.accion_visual(p).is_empty(),"Al acabar la acción, vuelve al arma")
 g.yaw=2.46;g.pitch=0.;g.arcade_hud.mostrar_fps=false
 for orient in ["horizontal","vertical"]:
  g.touch=orient=="vertical"
  root.size=Vector2i(1280,720) if orient=="horizontal" else Vector2i(486,864)
  await process_frame;g.fit_window();await process_frame
  g.pad_input.layout(g.hud.size)
  var botones=g.pad_input.buttons.keys()
  check(not "kick" in botones and not "grenade" in botones and not "remate" in botones,"No se añaden botones táctiles")
  for prueba in [["accion_patada","arcade_kick_fx",.3,"impacto"],["accion_granada","arcade_grenade_fx",.48,"lanza"],["accion_remate","arcade_remate_fx",preload("res://noche/arcade/brutal_acciones.gd").DURACION_REMATE,"corta"]]:
   var alias:String=prueba[0]
   var sec:Array=vista.manifest.sets[alias].states.idle
   var indice=sec.find(prueba[3])
   check(indice>=0,"Pose de impacto real "+alias)
   p.arcade_kick_fx=0.;p.arcade_grenade_fx=0.;p.arcade_remate_fx=0.
   p[prueba[1]]=float(prueba[2])*(1.-(float(indice)+.5)/float(sec.size()))
   # El remate va a su ritmo: la pose del golpe llega con el contacto.
   if prueba[1]=="arcade_remate_fx":p[prueba[1]]=float(prueba[2])-preload("res://noche/arcade/brutal_acciones.gd").CONTACTO_PATADA-.02
   var visual=vista.accion_visual(p)
   check(visual.grupo==alias and visual.nombre==prueba[3],orient+" selecciona "+alias+"/"+str(prueba[3]))
   await foto(g,"arcade-acciones-hd-"+orient+"-"+alias)
  p.arcade_kick_fx=0.;p.arcade_grenade_fx=0.;p.arcade_remate_fx=0.
 g.queue_free();await process_frame
 print("ARCADE ACCIONES FPP HD · ",errores," fallos");quit(errores)
