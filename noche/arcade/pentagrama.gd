extends RefCounted
# FX de aparición. Sólo dibuja; ni el director ni las colisiones dependen de él.
const TEX="res://noche/arcade/recursos_propios/pentagrama_spawn.png"
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const CAP=24
const DURACION=1.36
const FASES=[.0,.13,.28,.45,.65,.87,1.04,1.20]
var activos:Array=[]
var lote:MultiMeshInstance3D
func montar(parent:Node3D):
 if parent.has_node("PentagramasSpawn"):parent.get_node("PentagramasSpawn").free()
 var tex=Arte.textura(TEX)
 if not tex:return
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/pentagrama.gdshader")
 mat.set_shader_parameter("atlas",tex)
 quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true
 mm.mesh=quad;mm.instance_count=CAP;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="PentagramasSpawn";lote.multimesh=mm
 lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(lote)
 limpiar()
func limpiar():
 activos.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
func aparecer(at:Vector3,radio:float):
 if activos.size()>=CAP:activos.pop_front()
 activos.append({"p":at,"tam":clampf(radio*2.9,1.65,3.8),"t":0.})
func actualizar(dt:float):
 for f in activos:f.t+=dt
 while not activos.is_empty() and activos.front().t>=DURACION:activos.pop_front()
static func frame(t:float)->int:
 for i in range(7,0,-1):
  if t>=FASES[i]:return i
 return 0
func render():
 if not is_instance_valid(lote):return
 lote.multimesh.visible_instance_count=activos.size()
 for i in activos.size():
  var f=activos[i]
  var tam:float=f.tam
  var base=Basis(Vector3.RIGHT,-PI*.5).scaled_local(Vector3(tam,tam*1.30,1.))
  var at:Vector3=f.p+Vector3.UP*.045
  lote.multimesh.set_instance_transform(i,Transform3D(base,at))
  lote.multimesh.set_instance_custom_data(i,Color(float(frame(f.t))/255.,1.-smoothstep(1.20,DURACION,f.t),0.,1.))
