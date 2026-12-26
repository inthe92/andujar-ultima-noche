extends RefCounted
# Presentación exclusiva Arcade: no modifica proyectiles, daño ni colisiones.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const TEXTURA="res://noche/arcade/recursos_propios/proyectiles_rituales.png"
const CELDA=144
const FILAS=12
const Leyendas=preload("res://noche/arcade/leyendas.gd")
# Los proyectiles de leyenda revientan con el impacto ritual que más se parece.
const IMPACTO_LEYENDA=[7,2,10,0,2,2,0,7,0,0,0]
const MAX_IMPACTOS=16
# Cuatro poses de impacto: estallido inicial, apertura, fragmentos, humo.
const DURACION=.55
const VUELO_TAM=[.98,1.05,1.,1.,1.02,.92,1.04,1.05,1.06,1.0,1.02,1.10]
const IMPACTO_TAM=[1.22,1.23,1.32,1.20,1.25,1.13,1.26,1.23,1.25,1.20,1.22,1.25]
var raiz:Node3D
var lote:MultiMeshInstance3D
var impactos:Array=[]
static func region(celda:int)->Rect2:
 return Rect2((celda%8)*CELDA,floori(float(celda)/8.)*CELDA,CELDA,CELDA)

static func cuadro_vuelo(arte:int,clock:float)->int:
 return arte*8+posmod(int(clock*13.),4)

static func cuadro_impacto(arte:int,edad:float)->int:
 var fase=0 if edad<.10 else (1 if edad<.22 else (2 if edad<.35 else 3))
 return arte*8+4+fase

static func vuelo(sp:Sprite3D,b:Dictionary,camera:Camera3D,clock:float)->bool:
 var a=int(b.get("arte_proyectil",-1))
 if a>=FILAS and a<FILAS+IMPACTO_LEYENDA.size():return Leyendas.vuelo(sp,b,camera,clock)
 if a<0 or a>=FILAS:
  # El pool de sprites puede reutilizarse para una bala no ritual.
  # Restablecer sólo los atributos que esta presentación cambia.
  if sp.has_meta("ritual"):
   sp.remove_meta("ritual")
   sp.offset=Vector2.ZERO;sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  return false
 var tex=Arte.textura(TEXTURA)
 if tex==null or not is_instance_valid(camera):return false
 sp.set_meta("ritual",true);sp.visible=true;sp.position=b.p
 sp.texture=tex;sp.region_enabled=true
 sp.region_rect=region(cuadro_vuelo(a,clock))
 # La cabeza está en el píxel x=101; el origen del proyectil es la
 # cabeza, no el centro de la estela. El offset rota con el billboard.
 sp.offset=Vector2.ZERO if a==9 else Vector2(-(101-CELDA*.5),0.)
 sp.pixel_size=float(VUELO_TAM[a])/float(CELDA)
 sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
 sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sp.modulate=Color.WHITE;sp.flip_h=false;sp.flip_v=false
 var cb=camera.global_basis.orthonormalized()
 var parent=sp.get_parent() as Node3D
 var base=parent.global_basis.orthonormalized() if is_instance_valid(parent) else Basis.IDENTITY
 var mov:Vector3=base*Vector3(b.get("v",Vector3.ZERO))
 var d=Vector2(mov.dot(cb.x),mov.dot(cb.y))
 # Mirando casi de frente la proyección puede ser nula; el ángulo por
 # defecto evita un atan2 inestable. La simulación sigue intacta.
 var ang=atan2(d.y,d.x) if d.length_squared()>.0004 else 0.
 sp.basis=base.inverse()*cb*Basis(Vector3.BACK,ang)
 return true

func montar(parent:Node3D):
 limpiar()
 if parent.has_node("ImpactosRituales"):parent.get_node("ImpactosRituales").free()
 raiz=Node3D.new();raiz.name="ImpactosRituales";parent.add_child(raiz)
 var tex=Arte.textura(TEXTURA)
 if tex==null:return
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/proyectiles_rituales.gdshader")
 mat.set_shader_parameter("atlas",tex);quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true
 mm.mesh=quad;mm.instance_count=MAX_IMPACTOS;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="Pool";lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 raiz.add_child(lote)
func impacto(at:Vector3,arte:int):
 if arte>=FILAS and arte<FILAS+IMPACTO_LEYENDA.size():arte=IMPACTO_LEYENDA[arte-FILAS]
 if arte<0 or arte>=FILAS:return
 if impactos.size()>=MAX_IMPACTOS:impactos.pop_front()
 impactos.append({"p":at,"arte":arte,"edad":0.})
func actualizar(dt:float):
 for i in range(impactos.size()-1,-1,-1):
  impactos[i].edad+=maxf(0.,dt)
  if impactos[i].edad>=DURACION:impactos.remove_at(i)
func render(_p=null):
 if not is_instance_valid(lote):return
 var cam=raiz.get_viewport().get_camera_3d()
 var b=(raiz.global_basis.orthonormalized().inverse()*cam.global_basis.orthonormalized()) if is_instance_valid(cam) else Basis.IDENTITY
 var mm=lote.multimesh
 mm.visible_instance_count=impactos.size()
 for i in impactos.size():
  var d=impactos[i]
  var t=float(d.edad)
  var escala=float(IMPACTO_TAM[d.arte])*(.90+minf(t/.22,1.)*.14)
  var at:Vector3=d.p
  # Una pequeña elevación visual del humo, no de la posición del impacto.
  if t>.35:at+=Vector3.UP*(t-.35)*.24
  mm.set_instance_transform(i,Transform3D(b.scaled_local(Vector3(escala,escala,1.)),at))
  var alpha=1.-clampf((t-.35)/.20,0.,1.)
  mm.set_instance_custom_data(i,Color(float(cuadro_impacto(d.arte,t))/255.,alpha,0.,1.))
func limpiar():
 impactos.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
