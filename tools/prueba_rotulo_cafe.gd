extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 var signs=g.city.find_children("RotuloDulceAroma","MeshInstance3D",true,false)
 if signs.size()!=1:
  push_error("No hay exactamente un nuevo rótulo")
  quit(1)
  return
 var s:MeshInstance3D=signs[0]
 var ok=s.mesh is QuadMesh and s.mesh.material.get_shader_parameter("rotulo")!=null and abs(s.mesh.size.x/s.mesh.size.y-1359./428.)<.01
 # El paño acristalado del atlas de café comienza en Y=396.
 for edge in g.district.edges:
  if edge[4]=="EL BUEN AROMA":
   var limite:float=edge[2]*(1.-396./512.)
   var borde:float=s.global_position.y-s.mesh.size.y*.5
   ok=ok and borde>=limite+.09
   print("Cristal hasta ",limite," m; rótulo empieza ",borde," m")
 print("ROTULO · ",s.global_position," · ",s.mesh.size," · ", "OK" if ok else "FALLO")
 if not ok or DisplayServer.get_name()=="headless":quit(0 if ok else 1);return
 var p=s.global_position
 var normal=s.global_basis.z.normalized()
 var u=s.global_basis.x.normalized()
 g.hud.hide()
 var i=0
 for distance in [5.0,7.0]:
  var pos=p+normal*distance-u*(.8 if i==0 else 2.2)
  pos.y=0.
  var d=p-pos-Vector3.UP*1.65
  g.pos=pos
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=1.65
  for x in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/rotulo-cafe-"+str(i)+".png")
  i+=1
 quit()
