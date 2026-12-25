extends RefCounted
# Donde se acaba Andújar no hay vacío: la ciudad es un peñasco sobre un mar de lava.
# Sólo decorado del Arcade, dos mallas sin luces ni colisión.
const CENTRO=Vector2(14,14)
const NIVEL=-9.
const VUELTA=120
# Contorno del peñasco: lo más lejano que haya construido en cada rumbo, y roca.
static func contorno(l)->PackedVector2Array:
 var radio:Array=[]
 for i in VUELTA:
  var d=Vector2.from_angle(TAU*i/VUELTA);var r=190.
  while r>30.:
   var q=CENTRO+d*r
   if l.tejados.en(q)>=0 or l.inside(q):break
   r-=1.5
  radio.append(r)
 var pol=PackedVector2Array()
 for i in VUELTA:
  # Sin entrantes bruscos: la orilla no baja de lo que piden sus vecinas.
  var r=0.
  for k in range(-9,10):r=maxf(r,radio[posmod(i+k,VUELTA)]-absf(k)*3.2)
  var a=TAU*i/VUELTA
  pol.append(CENTRO+Vector2.from_angle(a)*(r+6.+sin(a*9.+1.3)*1.7+sin(a*23.)*1.3+sin(a*47.+.7)*.9))
 return pol
static func montar(parent:Node3D,l):
 if parent.has_node("MarLava"):parent.get_node("MarLava").free()
 var raiz=Node3D.new();raiz.name="MarLava";parent.add_child(raiz)
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/mar_lava.gdshader")
 mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"));mat.set_shader_parameter("nivel",NIVEL)
 var plano=PlaneMesh.new();plano.size=Vector2(1400,1400)
 var c=CENTRO;var pol=contorno(l);poner(raiz,plano,mat,Vector3(c.x,NIVEL,c.y))
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var tri=Geometry2D.triangulate_polygon(pol)
 for i in tri:st.add_vertex(Vector3(pol[i].x,-.07,pol[i].y))
 for i in VUELTA:
  var a=pol[i];var b=pol[(i+1)%VUELTA];var a2=c+(a-c)*1.05;var b2=c+(b-c)*1.05
  var q=[Vector3(a.x,-.07,a.y),Vector3(b.x,-.07,b.y),Vector3(b2.x,NIVEL-1.,b2.y),Vector3(a2.x,NIVEL-1.,a2.y)]
  for k in [0,1,2,0,2,3]:st.add_vertex(q[k])
 var roca=mat.duplicate();roca.set_shader_parameter("piedra",true)
 poner(raiz,st.commit(),roca,Vector3.ZERO)
# El plano lejano crece mientras se vuela: el mar se funde siempre justo antes.
static func alcance(parent:Node3D,v:float):
 var raiz=parent.get_node_or_null("MarLava")
 if raiz:
  for m in raiz.get_children():m.material_override.set_shader_parameter("alcance",v)
static func poner(raiz:Node3D,malla:Mesh,mat:Material,at:Vector3):
 var m=MeshInstance3D.new();m.mesh=malla;m.material_override=mat;m.position=at
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(m)
