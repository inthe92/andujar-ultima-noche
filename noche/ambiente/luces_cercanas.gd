extends Node3D
## Dos focos reutilizables para todo el Centro, nunca uno por farola.
const PAVIMENTO=preload("res://noche/pavimento_humedo.gdshader")
const FACHADA=preload("res://noche/fachada.gdshader")
const SOPORTAL=preload("res://noche/soportales.gdshader")
const RADIO=18.
const RELEVO=2.5
var fx
var juego
var fuentes:Array[Node3D]=[]
var focos:Array[SpotLight3D]=[]
var asignadas:Array[Node3D]=[null,null]
var nivel:Array[float]=[0.,0.]
var materiales:Array[ShaderMaterial]=[]
var cristales:Array[ShaderMaterial]=[]
var estaticas:Array[MeshInstance3D]=[]
var activadas:Dictionary={}
var espera:=0.

func preparar(ambiente):
 fx=ambiente
 juego=fx.get_parent()
 fuentes.assign(fx.postes)
 # Reutilizar los mismos dos focos cerca de los faroles del soportal.
 for item in fx.sources:
  if item.is_in_group("farol_soportal") and not fuentes.has(item):fuentes.append(item)
 for _i in range(2):
  var foco:=SpotLight3D.new()
  foco.name="FocoProximo"+str(focos.size()+1)
  foco.light_color=Color("ffb36b")
  foco.light_energy=0.
  foco.spot_range=10.5
  foco.spot_angle=70.
  foco.spot_attenuation=.75
  foco.spot_angle_attenuation=1.0
  foco.light_specular=.8
  foco.shadow_enabled=false
  foco.shadow_bias=.04
  foco.shadow_normal_bias=.16
  foco.rotation.x=-PI*.5
  foco.hide()
  add_child(foco)
  focos.append(foco)
 for mat in juego.city.material.values():
  if mat is ShaderMaterial and mat.shader==PAVIMENTO:materiales.append(mat)
  if mat is ShaderMaterial and mat.shader==FACHADA and (mat.get_shader_parameter("tiene_cristales") or mat.get_shader_parameter("tiene_huecos")):cristales.append(mat)
 for mesh in juego.city.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh:continue
  var mat=mesh.mesh.surface_get_material(0)
  if mat is ShaderMaterial and mat.shader in [FACHADA,SOPORTAL]:estaticas.append(mesh)
 for grupo in ["modelo_3d_sustituto","vehiculo_centro","misa_terraza_3d","terraza_3d","banco_3d","verja_san_miguel_3d","caballo_3d"]:
  for item in get_tree().get_nodes_in_group(grupo):
   if not juego.is_ancestor_of(item):continue
   if item is MeshInstance3D and item.mesh and not estaticas.has(item):estaticas.append(item)
   for mesh in item.find_children("*","MeshInstance3D",true,false):
    if mesh.mesh and not estaticas.has(mesh):estaticas.append(mesh)

func potencia(poste:Node3D)->float:
 if not is_instance_valid(poste) or not poste.is_visible_in_tree() or poste.energia_hdr<.1:return 0.
 return poste.intensidad()*clampf(poste.energia_hdr/6.5,0.,1.4)

func elegir(ojo:Vector3,cantidad:int):
 var posibles=fuentes.filter(func(p):return potencia(p)>.04 and p.global_position.distance_squared_to(ojo)<RADIO*RADIO)
 posibles.sort_custom(func(a,b):
  var da=a.global_position.distance_to(ojo)-(RELEVO if asignadas.has(a) else 0.)
  var db=b.global_position.distance_to(ojo)-(RELEVO if asignadas.has(b) else 0.)
  return da<db)
 var deseadas=posibles.slice(0,cantidad)
 # Conservar los slots existentes al cruzar el punto medio entre dos postes.
 for i in range(2):
  if is_instance_valid(asignadas[i]) and deseadas.has(asignadas[i]):deseadas.erase(asignadas[i])
  else:asignadas[i]=null
 for i in range(2):
  if asignadas[i]==null and not deseadas.is_empty():
   asignadas[i]=deseadas.pop_front()
   nivel[i]=0.

func reflejos(cam:Camera3D):
 var ojo:=cam.global_position
 var datos:=PackedVector4Array()
 var visibles=fuentes.filter(func(p):return potencia(p)>.04 and p.global_position.distance_squared_to(ojo)<27.*27.)
 visibles.sort_custom(func(a,b):return a.global_position.distance_squared_to(ojo)<b.global_position.distance_squared_to(ojo))
 for poste in visibles:
  var p:Vector3=poste.luz.global_position
  if cam.is_position_behind(p) or not juego.district.visible(ojo,p.move_toward(ojo,.30)):continue
  var fade:=1.-smoothstep(17.,27.,p.distance_to(ojo))
  datos.append(Vector4(p.x,p.y,p.z,potencia(poste)*fade))
  if datos.size()==6:break
 while datos.size()<6:datos.append(Vector4.ZERO)
 for mat in materiales:mat.set_shader_parameter("reflejos",datos)
 # Una farola fuera de pantalla también puede verse reflejada en el cristal.
 var reflejadas:=PackedVector4Array()
 var candidatas=fx.sources.filter(func(p):return is_instance_valid(p) and (p.is_in_group("farola_ollerias") or p.is_in_group("aplique_ollerias") or p.is_in_group("farol_soportal")) and potencia(p)>.04 and p.global_position.distance_squared_to(ojo)<27.*27.)
 candidatas.sort_custom(func(a,b):return a.global_position.distance_squared_to(ojo)<b.global_position.distance_squared_to(ojo))
 for poste in candidatas:
  var p:Vector3=poste.luz.global_position
  if not juego.district.visible(ojo,p.move_toward(ojo,.30)):continue
  reflejadas.append(Vector4(p.x,p.y,p.z,potencia(poste)*(1.-smoothstep(18.,27.,p.distance_to(ojo)))))
  if reflejadas.size()==6:break
 while reflejadas.size()<6:reflejadas.append(Vector4.ZERO)
 for mat in cristales:
  mat.set_shader_parameter("luces_cristales",reflejadas)
  mat.set_shader_parameter("reflejo_cristales",fx.reflejo_cristales)
  mat.set_shader_parameter("interiores",fx.interiores_cristales)

func sombras(ojo:Vector3):
 var candidatas:=estaticas.duplicate()
 for mesh in get_tree().get_nodes_in_group("actor_sombra_cercana"):
  if juego.is_ancestor_of(mesh):candidatas.append(mesh)
 var nuevas:Dictionary={}
 if fx.sombras_cercanas and get_viewport().positional_shadow_atlas_size>512:
  for mesh in candidatas:
   if not is_instance_valid(mesh) or not mesh.is_visible_in_tree():continue
   var caja:AABB=mesh.global_transform*mesh.get_aabb()
   for i in range(2):
    if not focos[i].shadow_enabled or not is_instance_valid(asignadas[i]):continue
    var p:Vector3=asignadas[i].luz.global_position
    # Usar el punto más cercano de cada AABB también para fachadas por lotes de 30 m.
    var q:Vector3=p.clamp(caja.position,caja.end)
    if q.distance_squared_to(p)<11.*11.:
     nuevas[mesh]=true
     if not activadas.has(mesh):
      activadas[mesh]=mesh.cast_shadow
      mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
     break
 for mesh in activadas.keys():
  if not is_instance_valid(mesh):activadas.erase(mesh)
  elif not nuevas.has(mesh):
   mesh.cast_shadow=activadas[mesh]
   activadas.erase(mesh)

func actualizar(delta:float,cam:Camera3D):
 if not is_instance_valid(cam):return
 var ojo:=cam.global_position
 var atlas:=get_viewport().positional_shadow_atlas_size
 var cantidad:=2 if atlas>=2048 else 1
 espera-=delta
 var cambio:=espera<=0.
 if cambio:
  espera=.15
  elegir(ojo,cantidad if fx.luces_reales else 0)
 for i in range(2):
  var poste:=asignadas[i]
  var foco:=focos[i]
  var valor:=0.
  if is_instance_valid(poste) and fx.luces_reales:
   valor=potencia(poste)*(1.-smoothstep(11.,RADIO,poste.global_position.distance_to(ojo)))
   foco.global_position=poste.luz.global_position-Vector3.UP*.48
  nivel[i]=move_toward(nivel[i],valor,delta*5.)
  if not is_instance_valid(poste):nivel[i]=0.
  foco.visible=nivel[i]>.005
  foco.shadow_enabled=fx.sombras_cercanas and atlas>512 and foco.visible
  foco.light_energy=7.0*nivel[i]
  var pos:=foco.global_position
  var dato:=Vector4(pos.x,pos.y,pos.z,clampf(nivel[i],0.,1.))
  for mat in materiales:
   mat.set_shader_parameter("foco_"+str(i),dato)
   mat.set_shader_parameter("humedad",fx.humedad_pavimento)
 if cambio:
  sombras(ojo)
  reflejos(cam)
