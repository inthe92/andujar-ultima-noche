extends RefCounted
# FX puramente visual de Arcade: el mapa, colisiones y alcorques no se modifican.
const ROOT="res://noche/arcade/recursos_propios/"
const MAX_ACTIVOS=6
const REF=112.
const TAM=Vector2(128,224) # dimensiones lógicas del quad, independientes de la densidad del atlas
const COLUMNAS_ATLAS=3
const FILAS_ATLAS=4
const TAM_HD=Vector2i(192,336)
const TAM_ATLAS_HD=Vector2i(TAM_HD.x*COLUMNAS_ATLAS,TAM_HD.y*FILAS_ATLAS)
const ANCLA_Y=214.
const DURACION=[0.,2.2,2.7,2.9,3.8,0.]
# Familias de los modelos existentes: tres variantes de naranjo, plátano.
const ESPECIES={0:0,1:0,2:0,3:1}
var arboles:Array=[]
var estaticos:Array=[]
var raiz_estatica:MultiMeshInstance3D
var lote_estatico:MultiMesh
var activos:Array=[]
var mundo
var raiz:MultiMeshInstance3D
var lote:MultiMesh
var total_calcinados:=0

func montar(parent:Node3D,layout:Node3D,nivel):
 desmontar()
 mundo=nivel
 var textura:Texture2D
 # Arte importado normal en exportación; durante QA se permite cargar PNG
 # fuente por si todavía no se ha ejecutado la importación del editor.
 if ResourceLoader.exists(ROOT+"NaranjoIncendio.png","Texture2D"):
  textura=ResourceLoader.load(ROOT+"NaranjoIncendio.png","Texture2D")
 # La textura importada puede estar pendiente de actualizar en desarrollo.
 if (not textura or Vector2i(textura.get_size())!=TAM_ATLAS_HD) and not OS.has_feature("web"):
  var im=Image.load_from_file(ProjectSettings.globalize_path(ROOT+"NaranjoIncendio.png"))
  if im and not im.is_empty():textura=ImageTexture.create_from_image(im)
 if not textura or Vector2i(textura.get_size())!=TAM_ATLAS_HD:
  # Si el atlas no es íntegro, conservar los árboles 3D del mapa.
  push_warning("Atlas de árbol inválido; se conservan modelos 3D")
  return
 var familias_disponibles=FILAS_ATLAS/2
 var atlas_original:Texture2D=preload("res://andujar/atlas/arbolado_centro.png")
 var estaticos_validos=atlas_original and atlas_original.get_size()==Vector2(1536,1024)
 if parent.has_node("NaranjosIncendioArcade"):parent.get_node("NaranjosIncendioArcade").free()
 for item in layout.get_tree().get_nodes_in_group("modelo_3d_sustituto"):
  if not layout.get_parent().is_ancestor_of(item) or not item.has_method("medida_original"):continue
  if int(item.familia) in [5,6] and estaticos_validos and is_instance_valid(item.modelo):
   # Reutiliza el recorte original, incluida su escala y punto de anclaje,
   # sin sustituir el almez por un naranjo ni inventar fases de incendio.
   var medida_estatica:Vector2=item.medida_original()
   var escala_estatica:Vector3=item.global_transform.basis.get_scale().abs()
   var h_estatica=medida_estatica.y*escala_estatica.y
   if h_estatica<.3:continue
   estaticos.append({"n":item,"modelo":item.modelo,"visible_original":item.modelo.visible,
    "familia":int(item.familia),"p":item.global_position,"local":parent.to_local(item.global_position),
    "w":medida_estatica.x*escala_estatica.x,"h":h_estatica,
    "offset_y":item.offset.y*item.pixel_size*escala_estatica.y})
   item.modelo.hide()
   continue
  var especie:int=ESPECIES.get(int(item.familia),-1)
  if especie<0 or especie>=familias_disponibles or not is_instance_valid(item.modelo):continue
  var medida:Vector2=item.medida_original()
  var escala_original:Vector3=item.global_transform.basis.get_scale()
  var h:float=medida.y*escala_original.y
  if h<.3:continue
  # La sustitución es solo visual: no se elimina nodo, escala o colisión.
  var ancho=clampf((medida.x*escala_original.x/h)/.85,.75,1.30)
  var espejo=posmod(hash(str(item.name)),2)==1
  arboles.append({"especie":especie,"ancho":ancho,"espejo":espejo,"n":item,"modelo":item.modelo,"visible_original":item.modelo.visible,"p":item.global_position,"local":parent.to_local(item.global_position),"h":h,"estado":0,"t":0.})
  item.modelo.hide()
 raiz=MultiMeshInstance3D.new();raiz.name="NaranjosIncendioArcade"
 raiz.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/naranjo_incendio.gdshader");mat.set_shader_parameter("atlas",textura);mat.set_shader_parameter("filas",float(FILAS_ATLAS))
 var quad=QuadMesh.new();quad.size=TAM/REF;quad.material=mat
 lote=MultiMesh.new();lote.transform_format=MultiMesh.TRANSFORM_3D;lote.use_custom_data=true;lote.mesh=quad
 lote.instance_count=arboles.size();lote.visible_instance_count=0;raiz.multimesh=lote
 parent.add_child(raiz)
 refrescar_lote()
 montar_estaticos(parent,atlas_original)
 print("ÁRBOLES ARCADE · ",arboles.size()," sprites animables + ",estaticos.size()," sprites originales; máximo ",MAX_ACTIVOS," incendios activos")

func montar_estaticos(parent:Node3D,textura:Texture2D):
 if estaticos.is_empty():return
 raiz_estatica=MultiMeshInstance3D.new();raiz_estatica.name="ArbolesOriginalesArcade"
 raiz_estatica.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/arbol_original.gdshader");mat.set_shader_parameter("atlas",textura)
 var quad=QuadMesh.new();quad.size=Vector2.ONE;quad.material=mat
 lote_estatico=MultiMesh.new();lote_estatico.transform_format=MultiMesh.TRANSFORM_3D;lote_estatico.use_custom_data=true;lote_estatico.mesh=quad
 lote_estatico.instance_count=estaticos.size()
 for i in estaticos.size():
  var row:Dictionary=estaticos[i]
  var center:Vector3=row.local+Vector3.UP*row.offset_y
  var basis=Basis().scaled(Vector3(row.w,row.h,row.w))
  lote_estatico.set_instance_transform(i,Transform3D(basis,center))
  lote_estatico.set_instance_custom_data(i,Color(1. if row.familia==6 else 0.,0.,0.,0.))
 lote_estatico.visible_instance_count=estaticos.size()
 raiz_estatica.multimesh=lote_estatico
 parent.add_child(raiz_estatica)


func estado_visual(row:Dictionary,estado:int):
 # Cada fase utiliza su fila real del atlas; ni la malla original ni
 # la colisión del marcador se recrean durante cada cambio.
 row.estado=estado

func encender(indice:int)->bool:
 if not is_instance_valid(raiz) or indice<0 or indice>=arboles.size() or activos.size()>=MAX_ACTIVOS:return false
 var row=arboles[indice]
 if row.estado!=0:return false
 row.t=0.
 estado_visual(row,1)
 activos.append(indice)
 refrescar_lote()
 return true

func encender_area(at:Vector3,radio:float,impacto:float)->int:
 # Solo se activa por un pulso de daño ficticio suficientemente fuerte.
 # No hay propagación automática ni daño, colisión o iluminación añadidos.
 if impacto<35. or radio<=.05 or activos.size()>=MAX_ACTIVOS:return 0
 var candidatos=[]
 for i in arboles.size():
  var row=arboles[i]
  if row.estado!=0:continue
  var d=Vector2(at.x-row.p.x,at.z-row.p.z).length_squared()
  if d>radio*radio:continue
  if mundo and mundo.has_method("arcade_camino_abierto") and not mundo.arcade_camino_abierto(at,row.p):continue
  # Probar copa por encima del cilindro de tronco: edificios interpuestos
  # no provocan un incendio visual en la calle siguiente.
  if mundo and not mundo.visible(at+Vector3.UP*.7,row.p+Vector3.UP*maxf(2.85,row.h*.72)):continue
  candidatos.append({"i":i,"d":d})
 candidatos.sort_custom(func(a,b):return a.d<b.d)
 var n=0
 for c in candidatos:
  if activos.size()>=MAX_ACTIVOS:break
  if encender(c.i):n+=1
 return n

func avanzar(dt:float):
 if activos.is_empty():return
 var cambio=false
 for i in range(activos.size()-1,-1,-1):
  var row=arboles[activos[i]]
  row.t+=dt
  while row.estado<5 and row.t>=DURACION[row.estado]:
   row.t-=DURACION[row.estado]
   estado_visual(row,row.estado+1)
   cambio=true
  if row.estado==5:
   activos.remove_at(i)
   total_calcinados+=1
 if cambio:refrescar_lote()

func refrescar_lote():
 if not is_instance_valid(raiz) or not lote:return
 var i=0
 for row in arboles:
  # Mismo tamaño por escala del árbol sano; pie del dibujo sobre el
  # alcorque existente. No reposiciona ningún marcador ni collider.
  var center:Vector3=row.local+Vector3.UP*(ANCLA_Y-TAM.y*.5)*row.h/REF
  var basis=Basis().scaled(Vector3.ONE*row.h)
  lote.set_instance_transform(i,Transform3D(basis,center))
  lote.set_instance_custom_data(i,Color(float(row.estado)/5.,(row.ancho-.75)/.55,1. if row.espejo else 0.,float(row.especie)/3.))
  i+=1
 lote.visible_instance_count=i

func desmontar():
 for row in arboles:
  if is_instance_valid(row.modelo):row.modelo.visible=row.visible_original
 for row in estaticos:
  if is_instance_valid(row.modelo):row.modelo.visible=row.visible_original
 if is_instance_valid(raiz):raiz.free()
 if is_instance_valid(raiz_estatica):raiz_estatica.free()
 arboles.clear();estaticos.clear();activos.clear();total_calcinados=0
 lote=null;raiz=null;lote_estatico=null;raiz_estatica=null;mundo=null
