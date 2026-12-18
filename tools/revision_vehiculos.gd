extends SceneTree
func _initialize():run.call_deferred()
func run():
 var scene=Node3D.new()
 root.add_child(scene)
 var cam=Camera3D.new()
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=4.2
 cam.position=Vector3(0,3.8,9)
 cam.look_at_from_position(cam.position,Vector3(0,1.05,0))
 var bg=Environment.new()
 bg.background_mode=Environment.BG_COLOR
 bg.background_color=Color("343645")
 cam.environment=bg
 scene.add_child(cam)
 var sheet=Image.create(1920,2700,false,Image.FORMAT_RGBA8)
 var j=0
 for n in ["CocheRojo","CochePolicia","Furgoneta","Ambulancia112","AmbulanciaSiniestrada"]:
  var prop=load("res://noche/atrezzo/modelos/"+n+".glb").instantiate()
  scene.add_child(prop)
  for i in 2:
   prop.rotation.y=(.68 if i==0 else .68+PI)
   await RenderingServer.frame_post_draw
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.convert(Image.FORMAT_RGBA8)
   sheet.blit_rect(img,Rect2i(0,0,960,540),Vector2i(i*960,j*540))
   if i==0:img.save_png("res://revision/"+n+".png")
  prop.free()
  j+=1
 sheet.save_png("res://revision/vehiculos.png")
 quit()
