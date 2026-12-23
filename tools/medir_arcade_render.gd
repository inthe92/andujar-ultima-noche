extends SceneTree
# Prueba gráfica, no FPS directos: render sin presentar más sincronización y
# lectura de textura. Separa el límite de refresco del coste de dibujar.
# Ejecutar --disable-vsync --script res://tools/medir_arcade_render.gd -- --centro --arcade
var g
var fx
var fire_nodes:Array=[]
var red
var vp:SubViewport
func _initialize():run.call_deferred()
func cambiar(c:String):
 vp.scaling_3d_scale=float(c)
func medir(nombre:String,c:String,frames:int):
 cambiar(c)
 for i in 12:await RenderingServer.frame_post_draw
 var times:Array[float]=[]
 var cpu:Array[float]=[]
 var gpu:Array[float]=[]
 var rid=vp.get_viewport_rid()
 # RenderingServer.force_draw sin presentación, lectura de imagen para sincronizar GPU.
 for i in frames:
  var ahora=Time.get_ticks_usec()
  RenderingServer.force_draw(false,1./120.)
  RenderingServer.force_sync()
  var img=vp.get_texture().get_image()
  times.append((Time.get_ticks_usec()-ahora)/1000.)
  if not img or img.is_empty():push_error("Imagen vacía")
  cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
  gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
 times.sort();cpu.sort();gpu.sort()
 print("MEDICION ",nombre," ",c," frame=",snappedf(times[frames/2],.01)," p95=",snappedf(times[int(frames*.95)],.01)," cpu=",snappedf(cpu[frames/2],.01)," gpu=",snappedf(gpu[frames/2],.01)," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func run():
 Engine.max_fps=0
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 root.size=Vector2i(640,360)
 vp=SubViewport.new();vp.size=Vector2i(1280,720);vp.scaling_3d_scale=.75;vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;vp.positional_shadow_atlas_size=512;root.add_child(vp)
 g=load("res://noche/centro.tscn").instantiate()
 vp.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var sim=g.sim
 var p=sim.players[1]
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":4,"reload":false}
 for i in 200:
  p.safe=10.
  sim.step({1:inp},1./60.)
 g.reflect()
 g.update_view()
 fx=g.get_node("Atmosfera")
 for n in g.find_children("*","Sprite3D",true,false):
  if n.get_script() and "hoguera_volumen.gd" in n.get_script().resource_path:fire_nodes.append(n)
 await process_frame
 red=fx.red
 RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(),true)
 print("EFECTOS ",fire_nodes.size()," cuerpos ",g.foes.size()," tamaño real ",vp.size," fps cap ",Engine.max_fps," atlas ",vp.positional_shadow_atlas_size)
 # cámara de Plaza, centro de arcade.
 g.pos=Vector3(-31,0,72);g.yaw=-.08;g.pitch=.02;g.update_view()
 for i in 50:await RenderingServer.frame_post_draw
 await medir("plaza","0.75",40)
 # Vista de una calle con fuego, escaparates, farolas y árboles.
 g.pos=Vector3(23,0,-54);g.yaw=2.38;g.pitch=.07;g.update_view()
 for i in 25:await RenderingServer.frame_post_draw
 await medir("ollerias","0.75",40)
 cambiar("0.75")
 vp.scaling_3d_scale=.75
 for i in 12:await RenderingServer.frame_post_draw
 g.queue_free();await process_frame;quit()
