extends RefCounted
## Atlas original aportado por el usuario. Recortes transparentes sin texto.
## Las instancias conservan el presupuesto anterior y una sola textura/lote.
const OBJETOS="res://noche/arcade/recursos_propios/objetos_romeros.png"
const BARRILES="res://noche/arcade/recursos_propios/barriles_romeros.png"
const RELIQUIAS="res://noche/arcade/recursos_propios/reliquias.png"
const HOJAS=[RELIQUIAS,"res://noche/arcade/recursos_propios/reliquias_2.png","res://noche/arcade/recursos_propios/reliquias_3.png","res://noche/arcade/recursos_propios/reliquias_4.png"] # doce por hoja, desde la 100
# Los iconos a partir de éste salen del atlas de reliquias, cuatro por fila.
const BOMBA=200
const RELIQUIA=100
const C_RELIQUIA=144
const C=192
const COLS=6
const FILAS=5
const CARTUCHOS=0
const BALAS=1
const CELULAS=2 # alias heredado, ahora caja de cohetes
const COHETES=2
const BOTIQUIN=3
const BOTA=4 # antigua celda, ahora chaleco
const CHALECO=4
const CALIZ=5
const SELLO=6 # antigua celda, ahora bidón de caos
const COMBUSTIBLE=6
const MEDALLA=7
const CRUZ=16
const CALAVERA=17
const LLAVE=20
const FUEGO=24
const ROMERO=25
const DEMONIO=26
const BAUL=27
const ARMADURA=28
const ESCUDO=29
static var cache:Dictionary={}
static var iconos:Dictionary={}
static func textura(path:String)->Texture2D:
 if cache.has(path):return cache[path]
 var t:Texture2D
 if ResourceLoader.exists(path):t=load(path)
 elif FileAccess.file_exists(path):
  # Sólo desarrollo local si aún no llegó el importador. El PCK usaría load().
  var i=Image.load_from_file(path)
  if i and not i.is_empty():t=ImageTexture.create_from_image(i)
 if t:cache[path]=t
 return t
static func region(celda:int)->Rect2:
 return Rect2((celda%COLS)*C,floori(float(celda)/COLS)*C,C,C)
static func icono(celda:int)->Texture2D:
 if iconos.has(celda):return iconos[celda]
 if celda==BOMBA:
  var b=AtlasTexture.new();b.atlas=preload("res://noche/arcade/recursos_propios/bomba_infernal.png");b.region=Rect2(0,0,96,96);iconos[celda]=b;return b
 var reliquia:bool=celda>=RELIQUIA
 var t=textura(HOJAS[mini(HOJAS.size()-1,floori((celda-RELIQUIA)/12.))] if reliquia else OBJETOS)
 if not t:return null
 var r=AtlasTexture.new();r.atlas=t
 if reliquia:
  var n=(celda-RELIQUIA)%12
  r.region=Rect2((n%4)*C_RELIQUIA,floori(n/4.)*C_RELIQUIA,C_RELIQUIA,C_RELIQUIA);r.filter_clip=true
  iconos[celda]=r;return r
 r.region=region(celda);r.filter_clip=true
 # Los iconos pequeños provienen de una franja original de ~128 píxeles.
 # Mostrar su región nativa sin reducir su tamaño visual en el nuevo atlas.
 if celda>=17 and celda<=26:r.region=Rect2(r.region.position+Vector2(24,24),Vector2(144,144))
 iconos[celda]=r
 return r
static func lote(parent:Node3D,path:String,cols:int,rows:int,maximo:int)->MultiMeshInstance3D:
 var t=textura(path)
 if not t:return null
 var q=QuadMesh.new();q.size=Vector2.ONE
 var material=ShaderMaterial.new();material.shader=preload("res://noche/arcade/recursos_propios/atlas_sprite.gdshader")
 material.set_shader_parameter("atlas",t)
 material.set_shader_parameter("cuadricula",Vector2(cols,rows))
 q.material=material
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=q
 mm.instance_count=maximo;mm.visible_instance_count=0
 var n=MultiMeshInstance3D.new();n.multimesh=mm;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n);return n
static func poner(lote_:MultiMeshInstance3D,i:int,celda:int,at:Vector3,tam:Vector2,cam:Camera3D,apagado:=0.):
 var raiz=lote_.get_parent() as Node3D
 var hacia=raiz.to_local(cam.global_position)-at if is_instance_valid(cam) else Vector3.BACK
 var b=Basis(Vector3.UP,atan2(hacia.x,hacia.z)).scaled_local(Vector3(tam.x,tam.y,1.))
 lote_.multimesh.set_instance_transform(i,Transform3D(b,at))
 lote_.multimesh.set_instance_custom_data(i,Color(float(celda)/255.,apagado,0.,1.))
