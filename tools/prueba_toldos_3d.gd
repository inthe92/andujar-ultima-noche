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
 g.hud.hide()
 var mat=g.city.material.get("toldos")
 check(mat is ShaderMaterial,"Material de lona")
 var lotes=0
 var tris=0
 var minimo=INF
 for mesh in g.city.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh or mesh.mesh.surface_get_material(0)!=mat:continue
  lotes+=1
  var ar=mesh.mesh.surface_get_arrays(0)
  tris+=ar[Mesh.ARRAY_VERTEX].size()/3
  for v in ar[Mesh.ARRAY_VERTEX]:minimo=minf(minimo,v.y)
 check(lotes>10 and tris>300,"Mallas por zonas y geometría")
 check(minimo>2.05,"Altura libre de paso")
 var s=g.city.find_child("RotuloDulceAroma",true,false)
 check(s!=null,"Rótulo de la cafetería conservado")
 print("TOLDOS · ",lotes," lotes · ",tris," triángulos · altura libre ",minimo," m · ",errores," fallos")
 if DisplayServer.get_name()=="headless":quit(errores);return
 var p:Vector3=s.global_position
 var normal:Vector3=s.global_basis.z.normalized()
 var u:Vector3=s.global_basis.x.normalized()
 var views=[["aroma",p+normal*3.0-u*7.0,p+u*2.7],["lateral",p+normal*3.3+u*8.,p-u*3.9],["detalle",p+normal*1.8-u*4.2,p-normal*.35-u*3.4]]
 for row in views:
  var eye:Vector3=row[1];eye.y=0.
  var d:Vector3=row[2]-eye-Vector3.UP*1.65
  g.pos=eye
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=1.65
  for i in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/toldos-"+row[0]+".png")
 for row in [["valenciana",562,510,-2.6,.15],["ollerias",538,606,2.38,.22]]:
  g.pos=g.district.place([row[1],row[2]])
  g.yaw=row[3]
  g.pitch=row[4]
  g.update_view()
  for i in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/toldos-"+row[0]+".png")
 quit(errores)
