extends SceneTree
# --disable-vsync --max-fps 0 --resolution 1280x720 --script tools/medir_escritorio.gd -- --centro --solo --historia
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.muted=true
 Engine.max_fps=0
 var times=[]
 for place in [Vector3(-31,0,72),Vector3(48,0,-28),Vector3(16,0,68)]:
  g.sim.players[1].p=place
  g.yaw=-2.98
  for i in 45:await process_frame
  var last=Time.get_ticks_usec()
  for i in 120:
   g.yaw+=.005
   await process_frame
   var now=Time.get_ticks_usec()
   times.append((now-last)/1000.)
   last=now
 times.sort()
 print("MEDIDA ",RenderingServer.get_current_rendering_method()," ",root.size," fps ",360000./times.reduce(func(a,b):return a+b)," p95 ms ",times[341]," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
 g.queue_free()
 await process_frame
 quit()
