extends SceneTree
var faces:PackedVector3Array
var st:SurfaceTool
var col:Color
func _initialize():run.call_deferred()
func point(x:float,a:float,center:Vector2,extra:float)->Vector3:
 var c=Vector3(x,center.x,center.y)
 var dir=Vector3(0,cos(a),-sin(a))
 var start=c+dir*1.1
 var best:Variant=null
 var dist=INF
 for i in range(0,faces.size(),3):
  var hit=Geometry3D.segment_intersects_triangle(start,c,faces[i],faces[i+1],faces[i+2])
  if hit!=null and start.distance_squared_to(hit)<dist:
   best=hit;dist=start.distance_squared_to(hit)
 if best==null:return c+dir*.22
 return best+dir*extra
func tri(a:Vector3,b:Vector3,c:Vector3,ua:Vector2,ub:Vector2,uc:Vector2,kind:float=3.):
 for d in [[a,ua],[b,ub],[c,uc]]:
  st.set_uv(d[1]);st.set_uv2(Vector2(kind,0));st.set_color(col);st.add_vertex(d[0])
func envolver(x0:float,x1:float,a0:float,a1:float,c:Vector2,nx:int,na:int,kind:float=3.):
 var pts=[]
 for i in range(nx+1):
  var row=[]
  for j in range(na+1):row.append(point(lerpf(x0,x1,float(i)/nx),lerpf(a0,a1,float(j)/na),c,.018))
  pts.append(row)
 for i in nx:
  for j in na:
   var a=Vector2(float(i)/nx,float(j)/na);var b=Vector2(float(i+1)/nx,float(j)/na);var c0=Vector2(float(i+1)/nx,float(j+1)/na);var d=Vector2(float(i)/nx,float(j+1)/na)
   tri(pts[i][j],pts[i+1][j],pts[i+1][j+1],a,b,c0,kind)
   tri(pts[i][j],pts[i+1][j+1],pts[i][j+1],a,c0,d,kind)
func run():
 if OS.get_cmdline_user_args().size()!=1:
  push_error("Uso: -- <caballo-horneado.res>");quit(2);return
 var m:Mesh=load(OS.get_cmdline_user_args()[0])
 faces=m.get_faces()
 var arr=m.surface_get_arrays(0)
 for variant in 2:
  st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
  # Dorsal mantle conforming to the actual posed triangle surface, not the old horse.
  col=Color("#741f29") if variant==0 else Color("#293f71")
  envolver(-.27,.53,-.42,2.38,Vector2(.36,-.30),14,20)
  col=Color("#472e21")
  envolver(-.30,-.24,-.60,2.42,Vector2(.36,-.30),2,20,2.)
  # Noseband: the original mesh is oriented diagonally, so use a separate local centre.
  envolver(-1.22,-1.16,-.50,2.25,Vector2(.23,-.99),3,12,2.)
  st.generate_normals()
  var cloth=st.commit()
  var o=ArrayMesh.new();o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr);o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,cloth.surface_get_arrays(0))
  var name0="CaballoCastanoArtista" if variant==0 else "CaballoTordoArtista"
  print(name0," ",o.get_aabb()," tris ",o.get_faces().size()/3)
  ResourceSaver.save(o,"res://noche/atrezzo/Restos/"+name0+".res")
 quit()
