extends SceneTree
var errores=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var r=level.relieve_fachadas
 var s=level.servicios_fachada
 var p=level.detalles_pavimento
 check(r.balcones>400 and r.marcos>400,"Balcones y marcos 3D de viviendas y comercios")
 check(r.miradores>0,"Miradores verdes con geometría exterior")
 check(s.aire==37 and s.caja==40 and s.cableado==40 and s.antena==34,"Servicios 3D recuento en mapa")
 check(p.alcantarillas==20 and p.rejillas==12 and p.bordillos==6 and p.pasos_peatonales==3 and p.marcas_laterales==5,"Detalles de pavimento y señalización")
 var keys=["balcon_relieve","mirador_3d","servicio_fachada","detalle_tapa","detalle_rejilla","detalle_pintura","detalle_bordillo"]
 var mats=[]
 for k in keys:mats.append(g.city.material[k])
 var lotes=g.city.get_children().filter(func(node):return node is MeshInstance3D and node.mesh and mats.has(node.mesh.surface_get_material(0)))
 var tris=0
 for mesh in lotes:
  var arrays=mesh.mesh.surface_get_arrays(0);tris+=arrays[Mesh.ARRAY_VERTEX].size()/3
 check(lotes.size()>=30 and lotes.size()<130,"Lotes optimizados por sector")
 print("RELIEVE URBANO · ",r," · SERVICIOS ",s," · PAVIMENTO ",p," · ",lotes.size()," lotes · ",tris," triángulos · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var views=[["ollerias",Vector3(24,0,-55),Vector3(42,4,-42)],["valenciana",Vector3(38,0,45),Vector3(36,4,52)],["constitucion",Vector3(-3,0,21),Vector3(-12,4,22)],["plaza",Vector3(-38,0,91),Vector3(-60,5,106)]]
 # Recorre las calles con detalles a pie de suelo, dirigidos a las nuevas marcas.
 for line in level.road:
  if line[0] not in ["HOYO","TRUCO","VALENCIANA","OLLERÍAS"]:continue
  var a:Vector3=level.v(line[1]);var b:Vector3=level.v(line[2])
  if a.distance_to(b)<8.:continue
  var u=a.direction_to(b);var n=u.cross(Vector3.UP)
  var q=a.lerp(b,.50)
  var eye=q-u*2.7+n*.9
  if level.blocked(eye,.30):continue
  views.append(["suelo"+str(views.size()),eye,q+Vector3.UP*.1+u*1.6])
 for row in views:
  var eye:Vector3=row[1];eye.y=0.
  var d:Vector3=row[2]-eye-Vector3.UP*1.65
  g.pos=eye;g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=1.65;g.camera.fov=83.
  for i in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/relieve-"+row[0]+".png")
 quit(errores)
