extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  errores+=1
  push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 g.hud.hide()
 var fx=g.get_node("Atmosfera")
 for i in 8:await process_frame
 var mat=g.city.material["centro"]
 check(mat.get_shader_parameter("tiene_cristales"),"Máscaras de vidrio activas")
 check(is_equal_approx(float(mat.get_shader_parameter("interiores")),.88),"Intensidad del interior")
 var sign=g.city.find_child("RotuloDulceAroma",true,false)
 check(sign!=null,"Fachada de prueba")
 if DisplayServer.get_name()=="headless":
  print("INTERIORES · ",errores," fallos")
  quit(errores);return
 var p:Vector3=sign.global_position
 var normal:Vector3=sign.global_basis.z.normalized()
 var u:Vector3=sign.global_basis.x.normalized()
 var objetivo=p-u*3.7
 objetivo.y=1.55
 var count=0
 for offset in [-1.25,1.25]:
  var pos=objetivo+normal*2.7+u*offset
  pos.y=0.
  var d=objetivo-pos-Vector3.UP*1.65
  g.pos=pos
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=1.65
  for fuerza in [0.,.88]:
   fx.interiores_cristales=fuerza
   fx.proximas.reflejos(g.city.cam)
   for i in 6:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("/tmp/interior-"+str(count)+"-"+("on" if fuerza>0. else "off")+".png")==OK,"Captura")
  count+=1
 if "--medir" in OS.get_cmdline_user_args():
  DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
  for fuerza in [0.,.88,.88,0.]:
   fx.interiores_cristales=fuerza
   fx.proximas.reflejos(g.city.cam)
   for i in 20:await RenderingServer.frame_post_draw
   var muestras=[]
   var anterior=Time.get_ticks_usec()
   for i in 120:
    await RenderingServer.frame_post_draw
    var ahora=Time.get_ticks_usec()
    muestras.append((ahora-anterior)/1000.)
    anterior=ahora
   muestras.sort()
   print("INTERIOR ",fuerza," · mediana ",muestras[60]," ms · p95 ",muestras[114]," ms")
  fx.interiores_cristales=.88
  fx.proximas.reflejos(g.city.cam)
 # Calle normal, sin modificar la intensidad de las luces exteriores.
 g.pos=g.district.place([562,510])
 g.yaw=-2.6
 g.pitch=.12
 g.update_view()
 for i in 8:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/interior-valenciana.png")
 print("INTERIORES · ",errores," fallos")
 quit(errores)
