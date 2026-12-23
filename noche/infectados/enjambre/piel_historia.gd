extends MeshInstance3D
# Una única malla tubular por grupo. No se crean cuerpos rígidos ni nodos por punto.
const Sim=preload("res://noche/infectados/enjambre/parasitos.gd")
const N:=Sim.N
const RINGS:=(N-1)*2+1
const SIDES:=8
var indices:=PackedInt32Array()
var vertices:=PackedVector3Array()
var normales:=PackedVector3Array()
var colores:=PackedColorArray()
var uv:=PackedVector2Array()
var ultimo:=-1.
func preparar(grupo):
 name="ParasitosCadaver"+str(grupo.id)
 position=grupo.origen
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/infectados/enjambre/piel_historia.gdshader")
 material_override=mat
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 visibility_range_end=23.
 var cant=grupo.gusanos.size()
 var nv=cant*RINGS*SIDES
 vertices.resize(nv);normales.resize(nv);colores.resize(nv);uv.resize(nv)
 for w in cant:
  var tono=Color(.53+.08*sin(w*2.7),.23+.045*sin(w),.15+.035*cos(w))
  for n in RINGS:
   for j in SIDES:
    var i=(w*RINGS+n)*SIDES+j
    colores[i]=tono.darkened(.19 if j in [2,3,4] else 0.)
    uv[i]=Vector2(float(j)/SIDES,float(n)*.5)
    if n<RINGS-1:
     var b=(w*RINGS+n)*SIDES+(j+1)%SIDES
     indices.append_array(PackedInt32Array([i,i+SIDES,b,b,i+SIDES,b+SIDES]))

func actualizar(grupo,dt=0.):
 if is_equal_approx(ultimo,float(grupo.edad)):return
 ultimo=grupo.edad
 var crecer=smoothstep(.04,.32,grupo.edad)
 if grupo.mordida:crecer*=1.-smoothstep(grupo.final-.35,grupo.final,grupo.edad)
 for w in grupo.gusanos.size():
  var data=grupo.gusanos[w];var puntos:PackedVector3Array=data.puntos
  var side=Vector3.ZERO
  for n in RINGS:
   var nu=float(n)*.5;var i=mini(N-2,int(nu));var f=nu-i
   var p0=puntos[maxi(0,i-1)];var p1=puntos[i];var p2=puntos[i+1];var p3=puntos[mini(N-1,i+2)]
   var pos=p1.cubic_interpolate(p2,p0,p3,f)
   var eje=(p1.cubic_interpolate(p2,p0,p3,minf(1.,f+.05))-p1.cubic_interpolate(p2,p0,p3,maxf(0.,f-.05))).normalized()
   if eje.length_squared()<.001:eje=Vector3.BACK
   side=side.slide(eje).normalized()
   if side.length_squared()<.01:side=eje.cross(Vector3.UP).normalized()
   if side.length_squared()<.01:side=eje.cross(Vector3.RIGHT).normalized()
   var up=side.cross(eje).normalized()
   var r=float(data.radio)*crecer*lerpf(.18,1.,smoothstep(0.,1.1,nu))*lerpf(.08,1.,smoothstep(0.,1.8,float(N-1)-nu))
   pos.y+=.011*sin(nu*1.6-grupo.edad*12.+data.fase)*crecer
   # Sigue el suelo muestreado en los puntos, sin atravesar el pavimento.
   pos.y=maxf(pos.y,lerpf(p1.y,p2.y,f))+maxf(0.,r-Sim.R)+.003
   for j in SIDES:
    var k=(w*RINGS+n)*SIDES+j
    var ang=TAU*float(j)/SIDES
    var norm=side*cos(ang)+up*sin(ang)
    vertices[k]=pos-position+norm*r
    normales[k]=norm
 var arr=[];arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=vertices;arr[Mesh.ARRAY_NORMAL]=normales;arr[Mesh.ARRAY_COLOR]=colores
 arr[Mesh.ARRAY_TEX_UV]=uv;arr[Mesh.ARRAY_INDEX]=indices
 var geo=ArrayMesh.new();geo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 mesh=geo
