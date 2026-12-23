extends RefCounted
# Especies exclusivas del arcade. k conserva el contrato de la IA original;
# las propiedades separadas describen su tamaño y comportamiento ficticios.
const ROOT_LOCAL="res://noche/arcade/recursos_brutal/"
const ROOT_LIBRE="res://noche/arcade/recursos_freedoom/"
const NOMBRES_LIBRES={
 "zombi":"POSEÍDO", "imp":"ARTRÓPODO ÍGNEO", "pinky":"LARVA CARMESÍ",
 "escopetero":"ESCOPETERO CORRUPTO", "caco":"ORBE TENTACULAR",
 "revenant":"ESPECTRO MECÁNICO", "baron":"COLOSO BLINDADO", "cyber":"TITÁN ARACNOIDE"
}
const ESPECIES={
 "zombi":{"nombre":"ZOMBI BRUTAL","ola":1,"k":4,"hp":42,"alto":1.85,"radio":.35,"vel":2.5,"lanz":true,"alcance":16.,"hold":8.,"cd":2.65,"bolt":2,"dmg":8},
 "imp":{"nombre":"IMP","ola":2,"k":0,"hp":60,"alto":1.92,"radio":.43,"vel":2.8,"lanz":true,"alcance":15.,"hold":7.,"cd":2.7,"bolt":4,"dmg":10},
 "pinky":{"nombre":"PINKY","ola":3,"k":3,"hp":105,"alto":1.85,"radio":.60,"vel":4.5,"lanz":false,"alcance":1.95,"hold":1.3,"cd":1.10,"bolt":-1,"dmg":17},
 "escopetero":{"nombre":"ESCOPETERO BRUTAL","ola":4,"k":4,"hp":78,"alto":1.97,"radio":.40,"vel":2.3,"lanz":true,"alcance":12.,"hold":6.,"cd":3.1,"bolt":2,"dmg":13},
 "caco":{"nombre":"CACODEMON","ola":5,"k":0,"hp":135,"alto":1.72,"radio":.78,"vel":2.45,"lanz":true,"alcance":17.,"hold":9.,"cd":2.6,"bolt":5,"dmg":14,"flota":.68},
 "revenant":{"nombre":"REVENANT","ola":7,"k":6,"hp":145,"alto":2.3,"radio":.50,"vel":3.25,"lanz":true,"alcance":19.,"hold":9.,"cd":2.3,"bolt":6,"dmg":16},
 "baron":{"nombre":"BARÓN DEL INFIERNO","ola":9,"k":10,"hp":285,"alto":2.8,"radio":.78,"vel":2.18,"lanz":true,"alcance":18.,"hold":8.,"cd":2.8,"bolt":5,"dmg":18},
 "cyber":{"nombre":"CYBERDEMON","ola":15,"k":10,"hp":820,"alto":3.6,"radio":.94,"vel":1.85,"lanz":true,"alcance":24.,"hold":12.,"cd":2.4,"bolt":6,"dmg":23}
}
const MAX_CADAVERES=16
var manifest:Dictionary={}
var raiz_recursos:=ROOT_LIBRE
var es_libre:=true
static var cache:Dictionary={}
var vistos:Dictionary={}
var ultimo_cyber:=-1
var cadaveres:Array[Sprite3D]=[]
var cursor:=0
var raiz:Node3D
func cargar():
 manifest.clear();vistos.clear()
 # Los recursos del mod del usuario son locales, sin importación/exportación.
 # Web y cualquier instalación sin ellos usan el conjunto BSD de Freedoom.
 var rutas=[ROOT_LIBRE]
 if not OS.has_feature("web") and not OS.get_cmdline_user_args().has("--freedoom"):
  rutas.push_front(ROOT_LOCAL)
 for carpeta in rutas:
  var local=carpeta==ROOT_LOCAL
  var path=ProjectSettings.globalize_path(carpeta+"monstruos.json") if local else carpeta+"monstruos.json"
  if not FileAccess.file_exists(path):continue
  var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
  if not raw is Dictionary or not ESPECIES.keys().all(func(k):return raw.has(k)):continue
  manifest=raw;raiz_recursos=carpeta;es_libre=not local
  return

func nombre(alias:String)->String:
 return NOMBRES_LIBRES.get(alias,alias) if es_libre else ESPECIES[alias].nombre

func elegir(ronda:int,pendientes:int,rng:RandomNumberGenerator,elite:bool)->String:
 if manifest.is_empty():return ""
 if elite:
  if ronda>=15 and manifest.has("cyber"):ultimo_cyber=ronda;return "cyber"
  return "" # Conserva el Rey de la Romería de olas 5 y 10.
 var opciones:Array=[]
 for alias in ESPECIES:
  if not manifest.has(alias) or ESPECIES[alias].ola>ronda:continue
  if alias=="cyber":continue # reservado a los élites
  if not vistos.has(alias):
   vistos[alias]=true
   return alias
  opciones.append(alias)
 # Como mínimo los portadores garantizados de flores y medallas permanecen.
 if pendientes%7==0 or pendientes%9==0:return ""
 if opciones.is_empty() or rng.randf()>=minf(.63,.30+.022*ronda):return ""
 return opciones[rng.randi_range(0,opciones.size()-1)]
func configurar(e,alias:String,ronda:int):
 var row=ESPECIES[alias]
 e.brutal=alias
 e.brutal_altura=row.alto
 e.brutal_radio=row.radio
 e.brutal_velocidad=row.vel
 e.brutal_alcance=row.alcance
 e.brutal_hold=row.hold
 e.brutal_cd=row.cd
 e.brutal_bolt=row.bolt
 e.brutal_dmg=row.dmg
 e.brutal_flota=row.get("flota",0.)
 e.brutal_rumbo=Vector3.BACK
 e.brutal_cadaver=false
 e.lanzador_arcade=row.lanz
 e.life=roundi(row.hp*minf(1.7,.70+.045*ronda))
func textura(alias:String,nombre:String)->Texture2D:
 # La fuente forma parte de la clave: alternar entre las dos instalaciones
 # no reutiliza por error texturas privadas al probar las libres.
 var k=raiz_recursos+alias+"/"+nombre
 if cache.has(k):return cache[k]
 var item:Dictionary=manifest[alias].files[nombre]
 var tex:Texture2D
 if es_libre:
  var path=raiz_recursos+str(item.file)
  if ResourceLoader.exists(path,"Texture2D"):tex=ResourceLoader.load(path,"Texture2D")
 else:
  var path=ProjectSettings.globalize_path(raiz_recursos+str(item.file))
  var im=Image.load_from_file(path)
  if im!=null and not im.is_empty():tex=ImageTexture.create_from_image(im)
 if tex!=null:cache[k]=tex
 return tex
func precargar():
 # PNG pequeños originales, una sola vez; nunca se lee disco en cada frame.
 for alias in manifest:
  for frame in manifest[alias].files:textura(alias,frame)
func info_frame(e,cam:Vector3,reloj:float,final=false)->Dictionary:
 var alias:String=e.get("brutal","")
 if not manifest.has(alias):return {}
 var data:Dictionary=manifest[alias]
 var estado="walk"
 var fase=0.
 if final or e.life<=0:
  estado="death";fase=1. if final else clampf(1.-e.dead/1.05,0.,.999)
 elif e.flash>0.:
  estado="pain";fase=0.
 elif e.charge>0. or e.release>0.:
  estado="attack";fase=.85 if e.release>0. else clampf(1.-e.charge/.58,0.,.65)
 elif e.stride>.001:fase=fposmod(e.phase*.37,1.)
 elif alias=="caco":fase=fposmod(reloj*.7,1.)
 var sec:Array=data.states.get(estado,[])
 if sec.is_empty():sec=data.states.walk
 var frame:String=sec[clampi(int(fase*sec.size()),0,sec.size()-1)]
 var ang=1
 if estado!="death":
  var rumbo:Vector3=e.get("brutal_rumbo",Vector3.BACK)
  var hacia=cam-e.p
  var a=Vector2(rumbo.x,rumbo.z);var b=Vector2(hacia.x,hacia.z)
  if a.length_squared()>.001 and b.length_squared()>.001:ang=1+posmod(roundi(a.angle_to(b)/(TAU/8.)),8)
 var opciones:Dictionary=data.frames[frame]
 var elegido=opciones.get("0",opciones.get(str(ang),opciones.get("1",opciones.values()[0])))
 var item:Dictionary=data.files[elegido.name]
 var tex=textura(alias,elegido.name)
 if tex==null:return {}
 return {"tex":tex,"item":item,"flip":elegido.flip,"escala":float(e.brutal_altura)/float(data.ref),"frame":frame,"angulo":ang}
func dibujar(sp:Sprite3D,e,cam:Vector3,reloj:float,final=false):
 var info=info_frame(e,cam,reloj,final)
 if info.is_empty():return false
 var data:Dictionary=info.item
 sp.texture=info.tex
 sp.region_enabled=true;sp.region_rect=Rect2(0,0,data.w,data.h)
 sp.pixel_size=info.escala;sp.flip_h=info.flip
 sp.alpha_scissor_threshold=.4
 sp.offset=Vector2((data.w*.5-data.ox)*(-1. if info.flip else 1.),0.)
 sp.position=e.p+Vector3.UP*(data.oy-data.h*.5)*info.escala
 sp.visible=true
 return true
func montar(parent:Node3D):
 if parent.has_node("CadaveresBrutal"):parent.get_node("CadaveresBrutal").free()
 raiz=Node3D.new();raiz.name="CadaveresBrutal";parent.add_child(raiz)
 for i in MAX_CADAVERES:
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  raiz.add_child(s);s.hide();cadaveres.append(s)
func cadaver(e,cam:Vector3,reloj:float,nivel):
 if e.brutal_cadaver or cadaveres.is_empty():return
 e.brutal_cadaver=true
 var s=cadaveres[cursor];cursor=(cursor+1)%MAX_CADAVERES
 if dibujar(s,e,cam,reloj,true):
  s.position.y=nivel.surface(e.p.x,e.p.z,e.p.y)+(s.position.y-e.p.y)
  s.modulate=Color.WHITE
