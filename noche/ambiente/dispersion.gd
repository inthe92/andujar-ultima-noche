extends WorldEnvironment
## Niebla en Environment > Fog. Dispersión de los emisores en un solo lote.
@export_group("Dispersión")
@export var halos := true
@export_range(0.0, 3.0, .01) var intensidad := 1.0
@export_range(.1, 3.0, .01) var tamano := 1.0
@export_range(5.0, 100.0, .5, "suffix:m") var distancia := 43.0
@export_range(.1, .95, .01) var inicio_fundido := .48
@export_group("Faroles")
@export_color_no_alpha var ambar := Color("ff9130")
@export_range(0., 1., .01) var potencia_farol := .56
@export_range(.5, 10., .1, "suffix:m") var diametro_farol := 5.5
@export_group("Hogueras")
@export_color_no_alpha var llama := Color("ff6423")
@export_range(0., 1., .01) var potencia_fuego := .33
@export_range(.1, 3., .05) var escala_fuego := 1.35

const STREET = "res://noche/objetos/Farola.tscn"
const WALL = "res://noche/atrezzo/Calle/FarolMural.tscn"
const FIRE = "res://noche/objetos/Hoguera.tscn"
@export_group("Iluminación urbana")
@export_range(0.,2.,.01) var potencia_adorno:=.88
@export_range(0.,2.,.01) var potencia_faros:=.85
const VANO=preload("res://noche/ambiente/tendido.gd")
var sources: Array[Node3D] = []
var batch := MultiMesh.new()
var used := 0

func _ready():
 process_priority = 10
 var plane := QuadMesh.new()
 plane.size = Vector2.ONE
 plane.material = preload("res://noche/ambiente/dispersion.tres")
 batch.transform_format = MultiMesh.TRANSFORM_3D
 batch.use_custom_data = true
 batch.mesh = plane
 var display := MultiMeshInstance3D.new()
 display.multimesh = batch
 display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 display.name = "Halos"
 add_child(display)
 for item in get_parent().find_children("*","Sprite3D",true,false):
  if item.scene_file_path in [STREET,WALL,FIRE]:
   sources.append(item)
 sources.append_array(preload("res://noche/centro.gd").farolas_ollerias(get_parent().get_node("Centro")))
 for light in get_parent().find_children("*","OmniLight3D",true,false):
  sources.append(light)
 for span in get_parent().get_node("Centro/Tendidos").get_children():
  if span.get_script()==VANO:sources.append(span)
 for car in get_tree().get_nodes_in_group("vehiculo_centro"):
  if get_parent().is_ancestor_of(car) and car.has_node("Barrera/Limite"):sources.append(car)
 batch.instance_count = 6 * sources.size()
 batch.visible_instance_count = 0

func emit_halo(p: Vector3, size: Vector2, tint: Color, strength: float):
 if strength < .002:return
 var s := size * tamano
 batch.set_instance_transform(used,Transform3D(Basis.from_scale(Vector3(s.x,s.y,1.)),p))
 batch.set_instance_custom_data(used,Color(tint,clampf(strength,0.,1.)))
 used += 1

func _process(_delta):
 used = 0
 var cam := get_viewport().get_camera_3d()
 if halos and intensidad > 0. and cam and get_parent().district:
  var reach := distancia
  if environment and environment.fog_enabled and environment.fog_mode == Environment.FOG_MODE_DEPTH:
   reach = minf(reach,environment.fog_depth_end)
  var eye := cam.global_position
  for source in sources:
   if not is_instance_valid(source) or not source.is_visible_in_tree():continue
   if eye.distance_squared_to(source.global_position) > (reach + 6.) ** 2:continue
   scatter(source,cam,eye,reach)
 batch.visible_instance_count = used

func scatter(source,cam: Camera3D,eye: Vector3,reach: float):
 var at: Vector3 = source.global_position
 var tint := ambar
 var power := potencia_farol
 var size := Vector2.ONE * diametro_farol
 var drop := 0.
 var street: bool = source.scene_file_path == STREET
 if source.get_script()==VANO or source.is_in_group("vehiculo_centro"):
  urbano(source,cam,eye,reach)
  return
 if source.is_in_group("farola_ollerias"):
  at = source.luz.global_position.move_toward(eye,.30)
  power *= source.intensidad()
 elif source is OmniLight3D:
  tint = source.light_color
  power *= maxf(0.,source.light_energy)
  size = Vector2.ONE * source.omni_range
 else:
  var unit: float = source.pixel_size * source.global_basis.y.length()
  if street:
   # Centros de los tres cristales del atlas, incluidos el pivote y el sesgo vertical.
   at.y += (source.offset.y + 149.) * unit
   drop = 51. * unit
  elif source.scene_file_path == WALL:
   at = source.to_global(Vector3(180.,12.,0.) * source.pixel_size)
   size *= .82
  else:
   var height: float = unit * source.texture.get_height()
   at.y += height * .23
   size = Vector2(.85,1.18) * height * escala_fuego
   tint = llama
   power = potencia_fuego
  tint *= source.modulate
  power *= source.modulate.a
 if source is GeometryInstance3D and source.visibility_range_end > 0.:reach = minf(reach,source.visibility_range_end)
 var d := eye.distance_to(at)
 if power <= 0. or d >= reach or cam.is_position_behind(at):return
 var edge := 1. - smoothstep(reach * inicio_fundido,reach,d)
 power *= intensidad * edge * smoothstep(.15,1.25,d)
 # Evitar que asome el halo de una luz tapada en una esquina. El último
 # tramo pertenece al propio poste, que también figura en el índice del mapa.
 if not get_parent().district.visible(eye,at.move_toward(eye,.2)):return
 emit_halo(at,size,tint,power)
 if street:
  at.y -= drop
  for card in [source,source.get_node("Cruz")]:
   var arms: Vector3 = card.global_basis.x * (72. * card.pixel_size)
   for side in [-1,1]:
    var bulb: Vector3 = at + arms * side
    if get_parent().district.visible(eye,bulb):
     emit_halo(bulb,size * .75,tint,power * .55)

func urbano(n,cam,eye,reach):
 var d=eye.distance_to(n.global_position)
 var fade=intensidad*(1.-smoothstep(reach*inicio_fundido,reach,d))
 if fade<.002:return
 if n.get_script()==VANO:
  if not n.adorno or n.encendido<=0.:return
  for x in [-2.4,-.78,0.,.78,2.4]:
   var p=n.to_global(Vector3(x,.26 if absf(x)>1. else -.25,0))
   if not cam.is_position_behind(p) and get_parent().district.visible(eye,p):
    emit_halo(p,Vector2(3.2,2.8),ambar,fade*potencia_adorno*n.encendido)
  return
 var dims=n.get_node("Barrera/Limite").shape.size
 var local=n.to_local(eye)
 var front=local.x<0.
 var sign_x=-1. if front else 1.
 var direction=sign_x*local.x-dims.x*.5
 if direction<0.:return
 var height=.67
 for child in n.get_children():
  if child.visible and child.scene_file_path.ends_with(".glb"):
   height*=child.scale.y
 var tint=Color("ffdaa2") if front else Color("ad170d")
 var strength=fade*potencia_faros*smoothstep(0.,.55,direction/maxf(.1,local.length()))
 for side in [-1,1]:
  var p=n.to_global(Vector3(sign_x*(dims.x*.5+.015),height,side*dims.z*(.339 if front else .381)))
  if cam.is_position_behind(p) or not get_parent().district.visible(eye,p.move_toward(eye,.13)):continue
  emit_halo(p,Vector2(.63,.39),tint,strength*1.6)
  emit_halo(p,Vector2(3.9,3.3) if front else Vector2(2.,1.7),tint,strength*.75)
