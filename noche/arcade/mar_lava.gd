extends RefCounted
# Donde se acaba Andújar no hay vacío: la ciudad es un peñasco sobre un mar de lava.
# Sólo decorado del Arcade: el mar, el peñasco y un lote de burbujas, sin luces ni colisión.
const CENTRO=Vector2(14,14)
const NIVEL=-9.
const VUELTA=120
const CUANTAS=64
const LAMINAS="res://noche/arcade/recursos_propios/lava/"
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
 for n in ["corriente","costra","orilla"]:mat.set_shader_parameter(n,load(LAMINAS+n+".webp"))
 mat.set_shader_parameter("nivel",NIVEL)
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
 raiz.set_meta("costa",pol);hervir(raiz,null)
# Lo que hierve cerca de donde se juega. Mismo dibujo siempre: semilla fija.
static func hervir(raiz:Node3D,campo):
 if raiz.has_node("Hervor"):raiz.get_node("Hervor").free()
 var rng=RandomNumberGenerator.new();rng.seed=1809;var piezas=[];var rio:bool=campo!=null and campo.doble
 var pol:PackedVector2Array=raiz.get_meta("costa");var y:float=NIVEL if campo==null else campo.mar
 # Lejos de la orilla no se ve; dentro de la tierra no hay lava.
 var seco=func(q:Vector2)->bool:return Geometry2D.is_point_in_polygon(q,pol) if campo==null else campo.cota(q.x,q.y)>y-.25
 var medio=CENTRO if campo==null else Vector2(campo.ORIGEN.x,campo.ORIGEN.z)
 var talla=Vector2(1.7,2.9) if rio else Vector2(4.5,8.5)
 for i in 2600:
  if piezas.size()>=CUANTAS:break
  var q=medio+Vector2(rng.randf_range(-1.,1.)*(34. if rio else 135.),rng.randf_range(-1.,1.)*(52. if rio else 135.))
  if seco.call(q):continue
  var orilla=INF
  for k in 8:
   for r in ([1.2,3.] if rio else [4.,10.,18.]):
    if seco.call(q+Vector2.from_angle(TAU*k/8.)*r):orilla=minf(orilla,r)
  # Ni metida en la piedra ni perdida en alta mar.
  if orilla==INF and not rio or orilla<(2. if rio else 6.):continue
  if piezas.any(func(o):return o[0].distance_to(q)<(2.6 if rio else 7.)):continue
  var azar=rng.randf();var clase=0 if azar<.50 else (1 if azar<.66 else (2 if azar<.84 else 3))
  piezas.append([q,rng.randf_range(talla.x,talla.y)*(1.25 if clase==1 else 1.),clase,rng.randf(),[rng.randf_range(3.,7.),rng.randf_range(6.,13.),5.,rng.randf_range(16.,26.)][clase],rng.randf_range(5.,9.)])
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/lava_viva.gdshader");mat.set_shader_parameter("hoja",load(LAMINAS+"salpicaduras.webp"))
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad;mm.instance_count=piezas.size()
 for k in piezas.size():
  var o=piezas[k];mm.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(o[1],o[1],1.)),Vector3(o[0].x,y,o[0].y)));mm.set_instance_custom_data(k,Color(o[2],o[3],o[4],o[5]))
 var m=MultiMeshInstance3D.new();m.name="Hervor";m.multimesh=mm;m.material_override=mat;m.extra_cull_margin=8.;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(m)
# El plano lejano crece mientras se vuela: el mar se funde siempre justo antes.
static func alcance(parent:Node3D,v:float):
 var raiz=parent.get_node_or_null("MarLava")
 if raiz:
  for m in raiz.get_children():m.material_override.set_shader_parameter("alcance",v)
static func poner(raiz:Node3D,malla:Mesh,mat:Material,at:Vector3):
 var m=MeshInstance3D.new();m.mesh=malla;m.material_override=mat;m.position=at
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(m)
# El mar de alrededor, a la cota que pida el mapa; la roca es sólo de la ciudad.
static func nivelar(parent:Node3D,campo):
 var raiz=parent.get_node_or_null("MarLava")
 if raiz==null:return
 var agua:MeshInstance3D=raiz.get_child(0);agua.position.y=NIVEL if campo==null else campo.mar
 raiz.get_child(1).visible=campo==null;hervir(raiz,campo)
 agua.material_override.set_shader_parameter("vivo",1. if campo!=null and campo.doble else 0.)
