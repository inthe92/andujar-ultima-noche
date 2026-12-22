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
 var level=g.district
 var s=level.soportales[0]
 var n:Vector3=s.n
 var u:Vector3=s.u
 var a:Vector3=s.a
 var grupo=g.get_node("Centro/PlazaEspana/TerrazaMisaDeSiete")
 var mesas=0
 var sillas=0
 var mesa:Node3D
 var table_nodes:Array[Node3D]=[]
 var chair_nodes:Array[Node3D]=[]
 var umbrellas:Array[Node3D]=[]
 for item in grupo.get_children():
  var p:Vector3=item.global_position
  var x=(p-a).dot(u)
  var depth=(p-a).dot(n)
  check(x>=0. and x<20.8 and depth>.8 and depth<5.6,"En terraza de Misa de Sie7e "+item.name)
  if String(item.name).begins_with("Mesa"):
   mesas+=1
   table_nodes.append(item)
   if mesa==null:mesa=item
   var malla:MeshInstance3D=item.get_node("Modelo")
   check(malla.mesh.get_aabb().size.x>.77 and malla.mesh.get_aabb().size.z>.77,"Tablero cuadrado a escala")
   check(malla.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()>750,"Cuatro patas curvas y tablero biselado")
   check(level.blocked(p,.34) and item.has_node("Modelo"),"Mesa 3D con colisión "+item.name)
  elif String(item.name).begins_with("Silla"):
   sillas+=1
   chair_nodes.append(item)
   var malla:MeshInstance3D=item.get_node("Modelo")
   check(malla.mesh.get_aabb().size.x>.50 and malla.mesh.get_aabb().size.y>.85,"Silla con brazos y respaldo ancho")
   check(malla.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()>1000,"Malla de silla detallada")
   check(level.blocked(p,.30) and item.has_node("Modelo"),"Silla 3D con colisión "+item.name)
  elif String(item.name).begins_with("Sombrilla"):
   umbrellas.append(item)
   check(item.get_node("Modelo").mesh.get_aabb().size.x>4.5,"Cubierta grande para cuatro mesas")
 check(mesas==16 and sillas==64 and umbrellas.size()==4,"2 filas de 8 mesas, 4 sillas por mesa y 4 sombrillas")
 var filas=[0,0]
 for t in table_nodes:
  var depth=(t.global_position-a).dot(n)
  filas[0 if depth<3.50 else 1]+=1
  check(abs(abs(t.global_transform.basis.x.dot(u))-.7071)<.01,"Mesa en rombo respecto a fachada")
  var count=0
  for chair in chair_nodes:
   var delta=t.global_position-chair.global_position
   if delta.length()<.80:
    count+=1
    check(chair.global_basis.z.dot(delta.normalized())>.99,"Silla mirando a su mesa")
    check(abs(delta.length()-.78)<.01,"Separación correcta")
  check(count==4,"Cuatro sillas en cada mesa")
 check(filas==[8,8],"Ocho mesas en cada fila")
 for sombrilla in umbrellas:
  var count=0
  for t in table_nodes:
   if t.global_position.distance_to(sombrilla.global_position)<1.9:count+=1
  check(count==4,"Una sombrilla por grupo de cuatro mesas")
 for i in range(40):
  var aisle=a+u*(.5+i*.48)+n*.94
  check(not level.blocked(aisle,.30),"Paso longitudinal paralelo al soportal")

 var sign=g.city.find_child("RotuloMisaDeSie7e",true,false)
 check(sign!=null,"Rótulo de la foto")
 for i in [0,1]:
  var p=(s.pilares[i]+s.pilares[i+1])*.5
  check(not level.blocked(p-n*1.35,.34),"Acceso al bar libre")
 print("MISA DE SIETE · ",mesas," mesas · ",sillas," sillas · ",umbrellas.size()," sombrillas · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var p:Vector3=(s.pilares[0]+s.pilares[1])*.5
 var views=[["terraza-ampliada",a+u*9.5+n*10.,a+u*9.5+Vector3.UP*1.6+n*2.7],["terraza",p+n*9.6-u*3.5,p+Vector3.UP*2.15-n*.9],["fachada",p+n*.80,p+Vector3.UP*1.85-n*1.5],["desde-dentro",p-n*.9+u*.4,p+Vector3.UP*2.75-n*2.0],["lateral",p+n*5.9+u*5.5,p+Vector3.UP*2.-n*.8]]
 if mesa!=null:
  var m:Vector3=mesa.global_position
  views.append(["mobiliario",m+n*1.72-u*1.10,m+Vector3.UP*.60])
 views.append(["distribucion",a+u*10.2+n*13.,a+u*10.2+n*3.1])
 views.append(["distribucion-sin-cubierta",a+u*10.2+n*13.,a+u*10.2+n*3.1])
 for row in views:
  var eye:Vector3=row[1];eye.y=0.
  var altura=12.0 if String(row[0]).begins_with("distribucion") else 1.65
  for sombrilla in umbrellas:sombrilla.visible=row[0]!="distribucion-sin-cubierta"
  var d:Vector3=row[2]-eye-Vector3.UP*altura
  g.pos=eye
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=altura
  for i in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/misa-"+row[0]+".png")
 quit()
