extends RefCounted
# Paleta de lectura del arcade, sin filtro de pantalla ni luces adicionales.
# Los materiales originales no se modifican: importa si se vuelve a Historia.
const NORMAL=Color(1.19,1.10,1.02)
const SUMINISTRO=Color(.56,1.52,1.55)
const JEFE=Color(1.29,1.03,.86)
# Las leyendas visten de negro y pardo: sin esto se pierden en la calle de noche.
const LEYENDA=Color(1.48,1.32,1.18)
const LEYENDA_OSCURA=Color(1.92,1.72,1.60)
const OSCURAS=["bruja","comediante","compania","serpiente","decapitado"]
const FURIA=Color(1.62,.86,.62)
const IMPACTO=Color(1.60,1.10,.91)
var materiales:Array[ShaderMaterial]=[]
var ambiente:Environment
var color_original:Color
var activo=true

func preparar(g):
 var copias={}
 var shaders={}
 var ciudad=g.city
 for mat in ciudad.material.values():
  # Los lotes de ciudad se construyen para esta partida; aquí se ajustan
  # también los suelos ya sustituidos por el shader ligero.
  if mat is ShaderMaterial and admite(mat,shaders):
   materiales.append(mat)
   copias[mat.get_instance_id()]=mat
 for raiz in [ciudad,g.get_node("Centro")]:
  for n in raiz.find_children("*","GeometryInstance3D",true,false):
   if n.material_override is ShaderMaterial and admite(n.material_override,shaders):
    n.material_override=copia(n.material_override,copias)
   elif n is MeshInstance3D and n.mesh:
    for i in n.mesh.get_surface_count():
     var mat=n.get_active_material(i)
     if mat is ShaderMaterial and admite(mat,shaders):n.set_surface_override_material(i,copia(mat,copias))
   elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh and n.multimesh.mesh.get_surface_count()==1:
    var mat=n.multimesh.mesh.surface_get_material(0)
    if mat is ShaderMaterial and admite(mat,shaders):n.material_override=copia(mat,copias)
 # Se modifica una copia de la atmósfera de la cámara sólo en Arcade;
 # los valores de brillo compensados por el exportador WebGL se conservan.
 var origen=g.get_node("Atmosfera").environment
 ambiente=origen.duplicate()
 color_original=ambiente.ambient_light_color
 ciudad.cam.environment=ambiente
 aplicar(true)

func admite(mat:ShaderMaterial,cache:Dictionary)->bool:
 if mat.shader==null:return false
 var id=mat.shader.get_instance_id()
 if not cache.has(id):
  cache[id]=mat.shader.get_shader_uniform_list().any(func(u):return u.name=="paleta_arcade")
 return cache[id]

func copia(mat:ShaderMaterial,copias:Dictionary)->ShaderMaterial:
 var id=mat.get_instance_id()
 if not copias.has(id):
  var nueva=mat.duplicate() as ShaderMaterial
  copias[id]=nueva
  materiales.append(nueva)
 return copias[id]

func aplicar(on:bool):
 activo=on
 for m in materiales:m.set_shader_parameter("paleta_arcade",1. if on else 0.)
 if ambiente:ambiente.ambient_light_color=Color(.43,.51,.64) if on else color_original

func enemigo(e)->Color:
 if e.flash>0. and e.life>0:return IMPACTO
 if e.get("enfurecido",false):return FURIA
 if e.has("ley"):return LEYENDA_OSCURA if e.get("brutal","") in OSCURAS else LEYENDA
 if e.get("jefe_arcade",false):return JEFE
 if e.get("municion_arcade",false) and e.life>0:return SUMINISTRO
 if (e.get("brutal","")=="cofrade" or e.get("brutal_maza",false)) and e.get("release",0.)>0.:return Color(1.48,1.22,.63)
 return NORMAL
