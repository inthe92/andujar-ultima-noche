extends SceneTree
# Módulos de 1.96 m: murete de ladrillo viejo, albardilla de arenisca, verja y pilares.
# El alfa del color le dice al shader qué lámina de piedra lleva cada pieza.
# Los largos se ajustan conservando los transform originales de cada tramo.
const DIR="res://noche/atrezzo/Calle/"
const MURO=Color(1,1,1,.05)
const ZOCALO=Color(1,1,1,.2)
const ALBARDILLA=Color(1,1,1,.33)
const PILAR=Color(1,1,1,.45)
var st:SurfaceTool
var unit:=BoxMesh.new()
var rng:=RandomNumberGenerator.new()
func caja(p:Vector3,s:Vector3,c:Color):
 var ar=unit.get_mesh_arrays()
 var vs=ar[Mesh.ARRAY_VERTEX]
 var ns=ar[Mesh.ARRAY_NORMAL]
 for i in ar[Mesh.ARRAY_INDEX]:
  st.set_color(c)
  st.set_normal(ns[i])
  st.add_vertex(p+vs[i]*s)
func pilar(x:float):
 # Arenisca roja lisa, como los del parque: basa, dado, fuste y sombrerete.
 for row in [[0.,.17,.46],[.17,.52,.395],[.52,1.03,.35],[1.03,1.09,.45]]:
  caja(Vector3(x,(row[0]+row[1])*.5,0),Vector3(row[2],row[1]-row[0],row[2]),PILAR)
 # Remate a cuatro aguas, muy tendido.
 var lados=[Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(1,0,1),Vector3(-1,0,1)]
 var bajo=lados.map(func(q):return Vector3(x,1.09,0)+q*.215)
 var alto=lados.map(func(q):return Vector3(x,1.16,0)+q*.05)
 for i in 4:
  var j=(i+1)%4
  cara([bajo[i],bajo[j],alto[j],alto[i]],PILAR)
 cara(alto,PILAR)
func cara(p:Array,c:Color):
 var normal:Vector3=(p[2]-p[0]).cross(p[1]-p[0]).normalized()
 for i in [0,1,2,0,2,3]:st.set_color(c);st.set_normal(normal);st.add_vertex(p[i])
func construir(izq:bool,der:bool)->ArrayMesh:
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);rng.seed=7123
 # Zócalo labrado, murete de ladrillo y albardilla con vuelo.
 caja(Vector3(0,.085,0),Vector3(1.982,.17,.33),ZOCALO)
 caja(Vector3(0,.365,0),Vector3(1.98,.40,.29),MURO)
 caja(Vector3(0,.608,0),Vector3(1.99,.096,.368),ALBARDILLA)
 var hierro=Color(.33,.34,.34,.67)
 # Barrotes sencillos, cuadrados; sin puntas ornamentales inexistentes en la foto.
 caja(Vector3(0,1.032,0),Vector3(1.98,.035,.038),hierro)
 caja(Vector3(0,.664,0),Vector3(1.98,.027,.033),hierro.darkened(.07))
 for i in 12:
  var x=-.90+float(i)*1.8/11.
  if (izq and x<-.74) or (der and x>.74):continue
  caja(Vector3(x,.85,0),Vector3(.022,.37,.025),hierro.lightened(rng.randf_range(0.,.09)))
 if izq:pilar(-.98)
 if der:pilar(.98)
 st.index()
 return st.commit()
func _initialize():
 for info in [["Tramo",false,false],["Izquierda",true,false],["Derecha",false,true],["DosPilares",true,true]]:
  var mesh=construir(info[1],info[2])
  var err=ResourceSaver.save(mesh,DIR+"VerjaSanMiguel"+info[0]+".res",ResourceSaver.FLAG_COMPRESS)
  if err!=OK:quit(err);return
  print(info[0]," ",mesh.get_aabb()," tris=",mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3)
 quit()
