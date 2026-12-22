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
 g.state="play"
 g.automatic=true
 g.muted=true
 var fx=g.get_node("Atmosfera")
 for i in 8:await process_frame
 var mats=g.city.material
 for n in ["centro","correos","capilla"]:
  if not mats.has(n):continue
  var mat=mats[n]
  check(mat.get_shader_parameter("tiene_cristales"),"Máscara activa "+n)
  var tex=mat.get_shader_parameter("mascara_cristales")
  check(tex!=null,"Máscara presente "+n)
  if tex:
   var im=tex.get_image()
   check(im.get_pixel(0,0).r<.01,"No refleja la esquina de obra "+n)
 for n in ["sillar","caliza","palacio","san_miguel"]:
  if mats.has(n):check(not mats[n].get_shader_parameter("tiene_cristales"),"Sin reflejo extra en "+n)
 check(fx.proximas.cristales.size()>=2,"Materiales de cristales registrados")
 g.hud.hide()
 if DisplayServer.get_name()!="headless":
  for row in [["ollerias",538,606,2.38,.22],["valenciana",562,510,-2.6,.15],["apliques",503,509,-2.62,.35]]:
   g.pos=g.district.place([row[1],row[2]])
   g.yaw=row[3]
   g.pitch=row[4]
   g.update_view()
   for fuerza in [0.,.68]:
    fx.reflejo_cristales=fuerza
    fx.proximas.reflejos(g.city.cam)
    for i in 4:await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("/tmp/cristales-"+row[0]+"-"+("on" if fuerza>0. else "off")+".png")==OK,"Captura "+row[0])
 # Punto real localizado por intersección del rayo reflejado con un paño.
 g.pos=Vector3(48.,0.,46.)
 var d=Vector3(49.30863,1.956797,46.36565)-Vector3(48.,1.65,46.)
 g.yaw=atan2(d.x,-d.z)
 g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
 g.update_view()
 g.camera.position.y=1.65
 fx.proximas.reflejos(g.city.cam)
 var datos:PackedVector4Array=fx.proximas.cristales[0].get_shader_parameter("luces_cristales")
 check(datos.size()==6,"Seis posiciones de reflexión")
 check(datos[0].w>0.,"Luminaria real cercana en los datos")
 if DisplayServer.get_name()!="headless":
  for fuerza in [0.,.68]:
   fx.reflejo_cristales=fuerza
   fx.proximas.reflejos(g.city.cam)
   for i in 8:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("/tmp/cristales-detalle-"+("on" if fuerza>0. else "off")+".png")==OK,"Detalle del escaparate")

 print("CRISTALES · ",fx.proximas.cristales.size()," materiales · ",errores," fallos")
 quit(errores)
