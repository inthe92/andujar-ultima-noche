extends RefCounted
# Marcas ambientales permanentes (no son puntos de aparición ni objetos).
# Un solo lote de planos, sin luces, física, ni _process.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const TEXTURA="res://noche/arcade/recursos_propios/pentagrama_spawn.png"
static func montar(g):
 if not g.arcade_mode or not g.district or not g.sim.arcade:return
 if g.city.has_node("CiudadMalditaArcade"):return
 var lote=MultiMeshInstance3D.new();lote.name="CiudadMalditaArcade"
 var nivel=g.district
 var puntos=g.sim.arcade.puntos
 var poses:Array[Transform3D]=[]
 var tonos:Array[float]=[]
 var usados:Array[Vector3]=[]
 var barrios={}
 # Cada ruta real obtiene su propia marca; Ollerías (tramo largo) recibe varias.
 for tramo in nivel.road:
  var centro:Vector2=(tramo[1]+tramo[2])*.5
  var objetivo=Vector3(centro.x,0.,centro.y)
  var opciones=puntos.filter(func(q):return absf(q.y)<.2 and q.distance_squared_to(objetivo)<144. and not nivel.blocked(q,1.4) and not usados.any(func(v):return v.distance_squared_to(q)<13.*13.) and not g.sim.arcade.pickups.objetos.any(func(o):return q.distance_squared_to(o.p)<3.5*3.5))
  if opciones.is_empty():continue
  opciones.sort_custom(func(a,b):return a.distance_squared_to(objetivo)<b.distance_squared_to(objetivo))
  var at:Vector3=opciones[0]
  var escala=2.8+float(poses.size()%3)*.35
  poses.append(Transform3D(Basis(Vector3.RIGHT,-PI*.5).scaled_local(Vector3(escala,escala*1.3,1)),at+Vector3.UP*.045))
  usados.append(at);tonos.append(.35);barrios[tramo[0]]=true
  # Una marca vertical sobre una fachada sin rótulo, sólo si la cara
  # que mira a la calle es accesible; no tapa carteles ni bloquea rutas.
  var mejor=INF;var pared=Transform3D();var hay=false
  for borde in nivel.edges:
   var a:Vector3=borde[0];var b:Vector3=borde[1]
   if not String(borde[4]).is_empty() or a.distance_to(b)<4.0:continue
   var medio=a.lerp(b,.5)
   var dist=medio.distance_squared_to(at)
   if dist>=mejor or dist>14.*14. or dist<3.:continue
   var eje=(b-a).normalized();eje.y=0.;eje=eje.normalized()
   if eje.length_squared()<.9:continue
   var normal=eje.cross(Vector3.UP).normalized()
   if normal.dot(at-medio)<0.:normal=-normal
   var frente=medio+normal*.6
   if nivel.blocked(frente,.15):continue
   if not nivel.visible(at+Vector3.UP*1.5,frente+Vector3.UP*1.5):continue
   var horizontal=Vector3.UP.cross(normal)
   var basis=Basis(horizontal,Vector3.UP,normal).scaled_local(Vector3(2.2,2.85,1.))
   pared=Transform3D(basis,medio+normal*.095+Vector3.UP*2.15)
   hay=true;mejor=dist
  if hay:poses.append(pared);tonos.append(.85)
 if poses.is_empty():lote.free();return
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/ritos_ciudad.gdshader");mat.set_shader_parameter("atlas",Arte.textura(TEXTURA));quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad;mm.instance_count=poses.size()
 for i in poses.size():
  mm.set_instance_transform(i,poses[i]);mm.set_instance_custom_data(i,Color(tonos[i],0.,0.,1.))
 lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.city.add_child(lote)
 g.set_meta("arcade_ritos_ciudad",{"total":poses.size(),"suelo":usados.size(),"zonas":barrios.keys()})
 print("ARCADE CIUDAD MALDITA · ",poses.size()," marcas estáticas · ",barrios.keys())
