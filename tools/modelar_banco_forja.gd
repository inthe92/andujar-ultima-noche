extends SceneTree
# Un solo ArrayMesh compartido para los bancos de la plaza y los jardines.
var st:=SurfaceTool.new()
const UP=Vector3.UP
const HIERRO=Color("#354444")
const MADERA=Color("#956a49")
func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
 for p in [a,b,c]:
  st.set_color(col)
  st.add_vertex(p)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 tri(a,b,c,col);tri(a,c,d,col)
func liston(p:Vector3,w:float,h:float,d:float,col:Color):
 # Sección de tabla de madera con cuatro cantos biselados.
 var r=.008
 var section=[Vector2(-h/2+r,-d/2),Vector2(h/2-r,-d/2),Vector2(h/2,-d/2+r),Vector2(h/2,d/2-r),Vector2(h/2-r,d/2),Vector2(-h/2+r,d/2),Vector2(-h/2,d/2-r),Vector2(-h/2,-d/2+r)]
 for i in section.size():
  var a=section[i]
  var b=section[(i+1)%section.size()]
  var q=Vector3(-w/2,a.x,a.y)+p
  var v=Vector3(-w/2,b.x,b.y)+p
  quad(q,q+Vector3.RIGHT*w,v+Vector3.RIGHT*w,v,col.lightened(.04) if i%2 else col)
  tri(p-Vector3.RIGHT*w/2,v,q,col.darkened(.17))
  tri(p+Vector3.RIGHT*w/2,q+Vector3.RIGHT*w,v+Vector3.RIGHT*w,col.darkened(.14))
func tubo(path:Array,rr:float,col:Color,seg:int=8):
 var rings:Array=[]
 for i in path.size():
  var p:Vector3=path[i]
  var axis:Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
  var x=axis.cross(Vector3.RIGHT).normalized()
  if x.length_squared()<.01:x=axis.cross(Vector3.UP).normalized()
  var z=axis.cross(x).normalized()
  var ring:Array[Vector3]=[]
  for j in seg:
   var a=TAU*float(j)/seg
   ring.append(p+rr*(x*cos(a)+z*sin(a)))
  rings.append(ring)
 for i in range(rings.size()-1):
  for j in seg:
   var k=(j+1)%seg
   quad(rings[i][j],rings[i][k],rings[i+1][k],rings[i+1][j],col)
 for j in seg:
  var k=(j+1)%seg
  tri(path[0],rings[0][k],rings[0][j],col)
  tri(path[-1],rings[-1][j],rings[-1][k],col)
func _initialize():
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 5:
  var color=MADERA.lightened(.05 if i%2 else 0.)
  liston(Vector3(0,.462,-.208+i*.101),1.88,.047,.088,color)
 for i in 4:
  liston(Vector3(0,.568+i*.103,.249+i*.014),1.88,.084,.043,MADERA.lightened(.025*float(i)))
 for sign_ in [-1.,1.]:
  var x=.72*float(sign_)
  # Forja de fundición: patas curvas, tirante, respaldo y reposabrazos.
  tubo([Vector3(x,.025,-.235),Vector3(x,.095,-.215),Vector3(x,.235,-.151),Vector3(x,.355,-.092),Vector3(x,.446,-.13)],.042,HIERRO)
  tubo([Vector3(x,.025,.22),Vector3(x,.13,.18),Vector3(x,.29,.12),Vector3(x,.446,.14),Vector3(x,.565,.224),Vector3(x,.75,.274),Vector3(x,.924,.302)],.035,HIERRO)
  tubo([Vector3(x,.418,-.22),Vector3(x,.418,.21)],.025,HIERRO)
  tubo([Vector3(x,.461,-.194),Vector3(x,.59,-.194),Vector3(x,.656,-.149),Vector3(x,.671,-.064),Vector3(x,.671,.10),Vector3(x,.657,.21),Vector3(x,.624,.24)],.029,HIERRO)
  # Voluta abierta característica del hierro antiguo.
  var voluta=[]
  for i in 13:
   var t=float(i)/12.*TAU*1.08
   var r=lerpf(.110,.025,float(i)/12.)
   voluta.append(Vector3(x,.566+sin(t)*r,.015+cos(t)*r))
  tubo(voluta,.016,HIERRO)
  # Anclajes de los listones, pequeños remaches físicos.
  for i in 5:
   tubo([Vector3(x,.486,-.208+i*.101),Vector3(x,.492,-.208+i*.101)],.012,Color("#4a4b43"),6)
  for i in 4:
   var p=Vector3(x,.568+i*.103,.224+i*.014)
   tubo([p,p-Vector3.BACK*.008],.012,Color("#4a4b43"),6)
  for z in [-.235,.22]:
   liston(Vector3(x,.019,z),.14,.034,.14,HIERRO.darkened(.15))
 st.index()
 var mesh=st.commit()
 var path="res://noche/objetos/BancoForjaDetallado.res"
 var error=ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)
 print("Banco ",mesh.get_aabb()," · ",mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3," tris · ",error)
 quit(error)
