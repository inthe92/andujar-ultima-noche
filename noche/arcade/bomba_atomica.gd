extends RefCounted
# La bomba en sí: un cuerpo torneado con cola cuadrada, al estilo de las atómicas
# de 1945. Morro en -Z, cola en +Z y unos dos metros de largo.
const PINTURA="res://noche/arcade/recursos_propios/bomba_atomica.png"
const LADOS=28
# Perfil: distancia al morro y radio. La pintura se reparte por igual a lo largo.
const PERFIL=[[-1.0,.0],[-.99,.09],[-.95,.19],[-.87,.30],[-.74,.395],[-.56,.46],[-.34,.485],[-.10,.475],[.14,.43],[.36,.355],[.56,.265],[.74,.185],[.98,.150]]
static var hecha:ArrayMesh
# El centro de la lámina queda en el lomo y ahí va más apretada, para que quien la
# monta lea la pintada entera; lo que se estira es la panza, que no se ve.
static func vuelta(i:int,diestra:bool)->float:
 var x:float=i*2./LADOS
 return .5+.5*(1.-pow(1.-x,1.6)) if diestra else .5*pow(x-1.,1.6)
static func malla()->ArrayMesh:
 if hecha:return hecha
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in PERFIL.size()-1:
  for k in LADOS:
   for q in [[i,k],[i+1,k],[i+1,k+1],[i,k],[i+1,k+1],[i,k+1]]:
    var a:float=TAU*q[1]/LADOS;var fila:Array=PERFIL[q[0]]
    var antes:Array=PERFIL[maxi(0,q[0]-1)];var luego:Array=PERFIL[mini(PERFIL.size()-1,q[0]+1)]
    var n=Vector3(sin(a),cos(a),0.)*(luego[0]-antes[0])+Vector3(0,0,-(luego[1]-antes[1]))
    st.set_normal(n.normalized());st.set_uv(Vector2(vuelta(q[1],k*2<LADOS),(fila[0]+1.)*.5))
    st.add_vertex(Vector3(sin(a)*fila[1],cos(a)*fila[1],fila[0]))
 # Cuatro aletas en aspa y el cajón que las une.
 var chapa=func(a:Vector3,b:Vector3,c:Vector3,d:Vector3):
  var n=(b-a).cross(d-a).normalized()
  for q in [[a,Vector2(0,.89)],[b,Vector2(.25,.89)],[c,Vector2(.25,.99)],[a,Vector2(0,.89)],[c,Vector2(.25,.99)],[d,Vector2(0,.99)]]:
   st.set_normal(n);st.set_uv(q[1]);st.add_vertex(q[0])
 var esquinas=[]
 for k in 4:esquinas.append(Vector3(sin(TAU*(k+.5)/4.),cos(TAU*(k+.5)/4.),0.))
 for k in 4:
  var e:Vector3=esquinas[k];var s:Vector3=esquinas[(k+1)%4]
  chapa.call(e*.16+Vector3(0,0,.50),e*.52+Vector3(0,0,.74),e*.52+Vector3(0,0,1.14),e*.14+Vector3(0,0,1.02))
  chapa.call(e*.52+Vector3(0,0,.80),s*.52+Vector3(0,0,.80),s*.52+Vector3(0,0,1.14),e*.52+Vector3(0,0,1.14))
 hecha=st.commit();return hecha
static func nueva()->MeshInstance3D:
 var m=MeshInstance3D.new();m.mesh=malla();var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/arcade/bomba_atomica.gdshader");mat.set_shader_parameter("pintura",load(PINTURA))
 m.material_override=mat;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;return m
