extends SceneTree
# Un material, una superficie por modelo. Medidas en centímetros.
var st
func face(a,b,c,d,color,uv=Rect2(258,2,250,250)):
 for i in [0,1,2,0,2,3]:
  st.set_color(Color(color))
  st.set_uv((uv.position+uv.size*[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][i])/512.)
  st.add_vertex([a,b,c,d][i]*.01)
func box(x,y,z,w,h,d,c,tag=-1):
 var a=x-w*.5
 var b=x+w*.5
 var l=z-d*.5
 var r=z+d*.5
 var t=y+h
 var A=Vector3(a,t,r)
 var B=Vector3(b,t,r)
 var C=Vector3(b,t,l)
 var D=Vector3(a,t,l)
 var u=Vector3.UP*h
 var uv=Rect2(.5,tag*80+.5,159,79) if tag>=0 else Rect2(1,257,253,250)
 var end=Rect2(164.5,tag*80+.5,87,78) if tag>=0 else Rect2(1,257,253,250)
 face(A,B,B-u,A-u,Color(c)*.81,uv)
 face(C,D,D-u,C-u,c,uv)
 face(D,A,A-u,D-u,Color(c)*.72,end)
 face(B,C,C-u,B-u,Color(c)*.77,end)
 face(D,C,B,A,c,uv)
 face(A-u,B-u,C-u,D-u,Color(c)*.52)
func round_part(x,y,z,r,h,r2,c,label=false):
 for j in 8:
  var a=Vector3(cos(j*PI/4.),0,sin(j*PI/4.))
  var b=Vector3(cos((j+1)*PI/4.),0,sin((j+1)*PI/4.))
  var o=Vector3(x,y,z)
  var t=o+Vector3.UP*h
  if label:
   face(o+b*r,t+b*r2,t+a*r2,o+a*r,c,Rect2(257,257+32*(7-j),253,32))
  else:
   face(o+a*r,o+b*r,t+b*r2,t+a*r2,Color(c)*[.64,.88,1.,.51,.49,.79,1.,.64][j],Rect2(258+j*30,2,29,250))
  if j%2==0:face(t,t+a*r2,t+b*r2,t+Vector3(b.x*.707-b.z*.707,0,b.z*.707+b.x*.707)*r2,c)
func _initialize():
 for kind in 4:
  st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  if kind==3:
   # Tubo, etiqueta, tapón de percusión y anilla.
   round_part(0,0,0,2.1,28,2.1,"ec3525")
   round_part(0,6,0,2.15,16,2.15,"ffffff",true)
   for y in [.2,4.7,23.,26.]:round_part(0,y,0,2.23,.7,2.23,"ead3a5")
   round_part(0,28,0,2.32,2.6,2.32,"302c2c")
   box(0,30.6,0,.4,1.8,1.9,"a89e86")
   box(0,32.4,0,.5,.5,2.6,"e1d9bf")
  elif kind==2:
   box(0,0,0,33,12,17,"dad2bf",2)
   box(0,12,0,33.6,.7,17.6,"393432")
   box(0,12.7,0,33.5,2,17.5,"c0b9a6")
   for s in [-1,1]:
    box(s*11,9,8.85,3,5,.9,"534b3a")
    box(s*11,10,9.4,2.1,2.6,.5,"d9b786")
    box(s*5,14.7,0,1.5,3.8,2,"352f2d")
    box(s*14.8,.1,0,3.8,1.1,17.5,"555046")
   box(0,18,0,11.5,1.4,2,"292724")
   box(0,14.71,5,4,.1,1.2,"175541")
   box(0,14.72,5,1.2,.1,4,"175541")
  elif kind==0:
   box(-2.2,0,0,13,5.3,8.4,"ffffff",0)
   box(6.6,.15,0,4.7,1.,8.1,"332c28")
   for i in 2:
    for j in 4:
     var x=5.45+i*1.93
     var z=j*1.91-2.85
     round_part(x,1,z,.82,2.7,.82,"e5b356")
     round_part(x,3.7,z,.74,1.25,.36,"cb7847")
  else:
   box(0,0,0,14.5,7.7,10.2,"ffffff",1)
   box(0,7.7,0,14.3,.14,10.1,"37261e")
   box(0,7.65,-5.,14.5,5.4,.28,"b09265")
   for i in 3:
    for j in 3:
     var x=-4.35+i*4.35
     var z=-3.3+j*3.3
     round_part(x,7.8,z,1.42,1.5,1.42,"a32217")
     round_part(x,9.3,z,1.5,.75,1.55,"d9a24c")
     round_part(x,10.05,z,.51,.08,.51,"65462d")
  var mat=StandardMaterial3D.new()
  mat.albedo_texture=load("res://noche/suministros/etiquetas.png")
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  st.set_material(mat)
  st.index()
  var mesh=st.commit()
  if kind==3:
   var arrays=mesh.surface_get_arrays(0)
   var points=arrays[Mesh.ARRAY_VERTEX]
   for i in points.size():
    var p=points[i]
    points[i]=Vector3(p.y-.1645,.024-p.x,p.z)
   arrays[Mesh.ARRAY_VERTEX]=points
   mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   mesh.surface_set_material(0,mat)
  ResourceSaver.save(mesh,"res://noche/suministros/"+["Balas","Cartuchos","Botiquin","Bengala"][kind]+".res")
 quit()
