extends SceneTree
# ./Jugar.command --resolution 960x540 --script res://tools/prueba_atmosfera.gd -- --centro --visita
var errors := 0

func _initialize():
 run.call_deferred()

func check(ok,what):
 if not ok:
  errors += 1
  push_error(what)

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.state="play"
 g.automatic=true
 g.muted=true
 var fx=g.get_node("Atmosfera")
 var world=fx.environment
 var lamps=g.district.farolas_ollerias(g.get_node("Centro"))
 check(world.fog_enabled and world.fog_mode==Environment.FOG_MODE_DEPTH and not world.volumetric_fog_enabled,"Niebla de profundidad")
 check(world.fog_depth_begin<world.fog_depth_end,"Intervalo de niebla")
 check(lamps.size()==g.district.lamps.size() and not lamps.is_empty(),"Registro de postes 3D")
 check(g.district.fixtures(g.get_node("Centro"),"Farolas").is_empty(),"Quedan postes de sprites")
 var all_sources=fx.sources.duplicate()
 var wall=get_nodes_in_group("aplique_ollerias")
 print("Apliques ",wall.size())
 for item in lamps+wall:
  check(item.poste.mesh==lamps[0].poste.mesh and item.poste.material_override==lamps[0].poste.material_override,"Malla y material compartidos")
  check(fx.sources.count(item)==1 and item.energia_hdr>1.,"Una fuente HDR por linterna")
 for lamp in lamps:
  check(g.district.inside(g.district.xy(lamp.global_position)),"Pie fuera del mapa")
 print("Farolas ",lamps.size()," · emisores ",fx.sources.size())
 var lamp=g.get_node("Farola_08")
 fx.sources.assign([lamp])
 g.pos=g.district.place([538,606])
 g.yaw=2.38
 g.pitch=.16
 g.update_view()
 await process_frame
 await process_frame
 check(fx.used==2,"Núcleo y velo en Ollerías")
 lamp.energia_hdr=0.
 await process_frame
 check(fx.used==0,"Halo sin emisión HDR")
 lamp.energia_hdr=6.5
 lamp.hide()
 await process_frame
 check(fx.used==0,"Halo huérfano")
 lamp.show()
 lamp.modulate.a=0.
 await process_frame
 check(fx.used==0,"Farola apagada")
 lamp.modulate.a=1.
 var old=lamp.position
 lamp.position=g.pos+Vector3(18.,0.,2.)
 check(not g.district.inside(g.district.xy(lamp.position)) and not g.city.cam.is_position_behind(lamp.position),"El punto de control debe quedar detrás de la pared")
 await process_frame
 check(fx.used==0,"Se ve a través de la fachada")
 lamp.position=old
 var reach=fx.distancia
 fx.distancia=1.
 await process_frame
 check(fx.used==0,"Halo fuera de alcance")
 fx.distancia=reach
 fx.sources.assign(all_sources)
 if DisplayServer.get_name()!="headless":
  if "--medir" in OS.get_cmdline_user_args():await benchmark(g,fx)
  DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://revision"))
  for row in [["apliques",503,509,-2.62,.35],["ollerias",538,606,2.38,.16],["sur",534,610,-.76,.18],["constitucion",512,531,-2.49,.08],["correos",497,513,-2.56,.19],["espana",482,474,-2.84,.22],["miguel",471,454,1.63,.40],["hoyo",541,535,2.29,.17],["valenciana",562,510,-2.6,.09],["truco",541,469,-1.24,.15],["jardines",513,476,-2.53,-.01]]:
   g.pos=g.district.place([row[1],row[2]])
   g.yaw=row[3]
   g.pitch=row[4]
   g.update_view()
   g.hud.queue_redraw()
   for _i in 3:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("res://revision/niebla-"+row[0]+".png")==OK,"Captura "+row[0])
 print("Atmósfera · ",errors," fallos")
 g.queue_free()
 await process_frame
 await process_frame
 quit(errors)

func benchmark(g,fx):
 var world=fx.environment
 var saved=[fx.halos,world.glow_enabled]
 g.pos=g.district.place([558,584])
 g.yaw=-.78
 g.pitch=.14
 g.update_view()
 g.hud.queue_redraw()
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 print("fuentes ",fx.sources.size()," vsync ",DisplayServer.window_get_vsync_mode())
 for state in [0,1,2,2,1,0]:
  fx.halos=state>0
  world.glow_enabled=state==2
  for i in 30:await RenderingServer.frame_post_draw
  var samples=[]
  var stamp=Time.get_ticks_usec()
  for i in 140:
   await RenderingServer.frame_post_draw
   var t=Time.get_ticks_usec()
   samples.append((t-stamp)/1000.)
   stamp=t
  samples.sort()
  print("modo ",state," mediana ",samples[70]," ms p95 ",samples[133]," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," inst ",fx.used)
 fx.halos=saved[0]
 world.glow_enabled=saved[1]
