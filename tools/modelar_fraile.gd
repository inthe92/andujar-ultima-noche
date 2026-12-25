extends SceneTree
# Pedestal de la estatua del parque de San Miguel, tomado de la foto: losa y esquinas
# de granito, cinco hiladas de piedra roja rústica y placa de bronce.
# El alfa del color elige el material en fraile.gdshader.
const ROJO=Color(1,1,1,.05)
const GRANITO=Color(1,1,1,.3)
const PLACA=Color(1,1,1,.6)
var st:=SurfaceTool.new()
func caja(p:Vector3,s:Vector3,c:Color):
 var ar=BoxMesh.new().get_mesh_arrays()
 for i in ar[Mesh.ARRAY_INDEX]:
  st.set_color(c);st.set_normal(ar[Mesh.ARRAY_NORMAL][i]);st.add_vertex(p+ar[Mesh.ARRAY_VERTEX][i]*s)
func _initialize():
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 caja(Vector3(0,.1,0),Vector3(1.62,.2,1.62),GRANITO)
 for i in 5:
  var y=.2+i*.3
  caja(Vector3(0,y+.15,0),Vector3(1.03,.292,1.03),ROJO)
  for x in [-1.,1.]:
   for z in [-1.,1.]:caja(Vector3(x*.45,y+.15,z*.45),Vector3(.2,.294,.2),GRANITO)
 caja(Vector3(0,.95,0),Vector3(1.,1.5,1.),ROJO)
 caja(Vector3(0,1.76,0),Vector3(1.2,.12,1.2),GRANITO)
 caja(Vector3(.06,1.2,-.535),Vector3(.46,.40,.05),PLACA)
 st.index()
 var malla=st.commit();print("Pedestal ",malla.get_aabb())
 quit(ResourceSaver.save(malla,"res://noche/objetos/FraileSanMiguel.res",ResourceSaver.FLAG_COMPRESS))
