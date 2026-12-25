extends Node
## Primer script del juego: si hay una actualización descargada, la carga encima
## antes de abrir nada. Conviene no crecer: es lo único que una actualización no
## puede cambiar. La descarga y los avisos están en actualizador.gd.
const CARPETA="user://actualizacion/"
var base:=int(ProjectSettings.get_setting("andoomjar/numero",0)) # la instalada
var activa:={} # la que se ha cargado encima, si la hay

func _init():
 if not OS.has_feature("template") or OS.has_feature("web"):return
 var e:=leer()
 if not e.has("archivo"):limpiar("");return
 var ruta:String=CARPETA+str(e.archivo).get_file()
 # Tres arranques seguidos sin llegar a la portada: se vuelve a la instalada.
 if int(e.get("intentos",0))>=3:escribir({"mala":int(e.get("numero",0))});limpiar("");return
 var f:=FileAccess.open(ruta,FileAccess.READ)
 if int(e.get("numero",0))<=base or str(e.get("motor",""))!=motor() or f==null or f.get_length()!=int(e.get("bytes",-1)):
  escribir({});limpiar("");return
 f.close();e.intentos=int(e.get("intentos",0))+1;escribir(e)
 if ProjectSettings.load_resource_pack(ruta,true):activa=e;limpiar(ruta.get_file());print("ACTUALIZACIÓN · ",e.get("nombre",""))
 else:escribir({"mala":int(e.numero)})

func numero()->int:return int(activa.get("numero",base))
func nombre()->String:return str(activa.get("nombre",ProjectSettings.get_setting("application/config/version","")))
func mala()->int:return int(leer().get("mala",0))
static func motor()->String:
 var v:=Engine.get_version_info()
 return "%d.%d.%d"%[v.major,v.minor,v.patch]

# Se ha llegado a la portada: la actualización funciona.
func confirmar():
 var e:=leer()
 if not activa.is_empty() and int(e.get("numero",0))==numero() and int(e.get("intentos",0))>0:e.intentos=0;escribir(e)

func leer()->Dictionary:
 var t:=FileAccess.get_file_as_string(CARPETA+"estado.json") if FileAccess.file_exists(CARPETA+"estado.json") else ""
 var e=JSON.parse_string(t) if t!="" else null
 return e if e is Dictionary else {}
func escribir(e:Dictionary)->bool:
 DirAccess.make_dir_recursive_absolute(CARPETA)
 var f:=FileAccess.open(CARPETA+"estado.nuevo",FileAccess.WRITE)
 if f==null:return false
 f.store_string(JSON.stringify(e));f.close()
 return DirAccess.rename_absolute(CARPETA+"estado.nuevo",CARPETA+"estado.json")==OK
# Paquetes que ya no se usan. Una descarga a medias se respeta.
func limpiar(vale:String):
 if not DirAccess.dir_exists_absolute(CARPETA):return
 for a in DirAccess.get_files_at(CARPETA):
  if a.ends_with(".pck") and a!=vale:DirAccess.remove_absolute(CARPETA+a)
