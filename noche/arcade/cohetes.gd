extends RefCounted
# Proyectil visual de arcade: esfera luminosa de juego sin balística ni
# navegación. Emplea sólo colisiones ficticias y el pulso circular existente.
const Suave=preload("res://noche/arcade/suavizado.gd")
const Arms=preload("res://noche/armas.gd")
const MAX_COHETES=21 # siete por disparo con el abanico completo
const PASO=22.
const DISTANCIA=20.
const RADIO=4.2
const IMPACTO=115.
var bolas:Array=[]
var vista:Node3D
var lote:MultiMeshInstance3D
func puede_lanzar()->bool:return bolas.size()<MAX_COHETES
func lanzar(at:Vector3,dir:Vector3):
 if not puede_lanzar() or dir.length_squared()<.001:return
 bolas.append({"p":at,"dir":dir.normalized(),"restante":DISTANCIA})
func resolver(sim,d,p,at:Vector3):
 if d.resaca.visibles(sim,at,RADIO).size()>0:p.hit=maxf(p.hit,.16)
 d.resaca.pulso(sim,d,p,at,RADIO,IMPACTO,Color("#ff652b"),Arms.LANZACOHETES)
 d.acciones.detonar_barriles(sim,d,p,at,RADIO)
func actualizar(sim,d,p,dt):
 for b in bolas.duplicate():
  var paso=minf(PASO*clampf(dt,0.,.12),b.restante)
  var anterior:Vector3=b.p
  var siguiente:Vector3=anterior+b.dir*paso
  var choque=not sim.level.visible(anterior,siguiente) or sim.level.blocked(siguiente,.12) or siguiente.y<sim.level.surface(siguiente.x,siguiente.z,siguiente.y)+.08
  if not choque:
   for e in sim.enemies:
    if e.life<=0 or e.get("arcade_held",false):continue
    var centro:Vector3=e.p+Vector3.UP*minf(1.25,float(e.get("brutal_altura",1.75))*.6)
    if Geometry3D.get_closest_point_to_segment(centro,anterior,siguiente).distance_squared_to(centro)<.75*.75:
     choque=true;break
  b.restante-=paso
  if choque or b.restante<=0.:
   resolver(sim,d,p,anterior if choque else siguiente)
   bolas.erase(b)
  else:b.p=siguiente
func limpiar():
 bolas.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
func montar(parent:Node3D):
 if parent.has_node("CohetesArcade"):parent.get_node("CohetesArcade").free()
 vista=Node3D.new();vista.name="CohetesArcade";parent.add_child(vista)
 var mesh=SphereMesh.new();mesh.radius=.16;mesh.height=.32;mesh.radial_segments=8;mesh.rings=4
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color("#ff912c");mesh.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=mesh
 mm.instance_count=MAX_COHETES;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(lote)
func render():
 if not is_instance_valid(lote):return
 lote.multimesh.visible_instance_count=bolas.size()
 for i in bolas.size():lote.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Suave.punto(bolas[i])))
