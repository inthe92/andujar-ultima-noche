extends RefCounted
## Mapas del Arcade, en orden, y cuáles se han completado en este aparato. Cada
## mapa trae sus veinte oleadas; el último se abre al completar los tres primeros.
const ARCHIVO="user://arcade-mapas.json"
# Los huecos sin "id" son mapas anunciados que aún no se pueden jugar.
static var ORDEN=[
 {"id":"plaza","nombre":"PLAZA DE ESPAÑA","lema":"Calles, tejados y San Miguel","final":"¡ANDÚJAR CONQUISTADA!"},
 {"id":"puente","nombre":"EL PUENTE ROMANO","lema":"Por arriba, por debajo y sobre la lava","final":"¡EL PUENTE ES TUYO!"},
 {"id":"","nombre":"MAPA 3","lema":"Próximamente"},
 {"id":"santuario","nombre":"EL SANTUARIO","lema":"El cerro, la calzada y la iglesia en ruinas","previos":3,"final":"¡EL SANTUARIO ES TUYO!"},
]
# La cuesta hacia el Santuario, a medio hacer: sólo la ve quien entra a probarla, no
# se guarda y no cuenta como completada.
const PRUEBA={"id":"subida","nombre":"LA SUBIDA","lema":"En pruebas · Escolta la carreta","prueba":true,"final":"¡TRAMO SUPERADO!"}
static func abrir_pruebas():ORDEN[2]=PRUEBA
static func de_prueba(id:String)->bool:return id==PRUEBA.id
var hechos:Dictionary={}
var ruta:String
var todo_abierto:=false # sólo para probar: --mapas-abiertos

func _init(path:=""):
 ruta=path
 if ruta.is_empty() or not FileAccess.file_exists(ruta):return
 var json=JSON.new()
 if json.parse(FileAccess.get_file_as_string(ruta))!=OK or not json.data is Dictionary:return
 for fila in ORDEN:
  if not fila.id.is_empty() and json.data.get(fila.id) is bool and json.data[fila.id]:hechos[fila.id]=true
static func ficha(id:String)->Dictionary:
 for fila in ORDEN:
  if fila.id==id:return fila
 return ORDEN[0]
static func existe(id:String)->bool:return not id.is_empty() and ORDEN.any(func(f):return f.id==id)
# Cuántos de los anteriores exigidos están completados.
func llevas(i:int)->int:
 return ORDEN.slice(0,i).filter(func(f):return hechos.has(f.id)).size()
func abierto(i:int)->bool:
 var fila=ORDEN[i]
 return not fila.id.is_empty() and (todo_abierto or llevas(i)>=int(fila.get("previos",0)))
func abiertos()->Array:return range(ORDEN.size()).filter(func(i):return abierto(i) and not ORDEN[i].has("prueba")).map(func(i):return ORDEN[i].id)
func motivo(i:int)->String:
 if ORDEN[i].id.is_empty():return "Este mapa todavía no está listo."
 return "Bloqueado: completa los %d mapas anteriores. Llevas %d."%[ORDEN[i].previos,llevas(i)]
func completar(id:String):
 if not existe(id) or hechos.has(id) or de_prueba(id):return
 hechos[id]=true
 if ruta.is_empty():return
 # Como los récords: si no se puede escribir, vale para esta sesión.
 var temporal=ruta+".tmp";var f=FileAccess.open(temporal,FileAccess.WRITE)
 if not f:return
 f.store_string(JSON.stringify(hechos));f.flush();var ok=f.get_error()==OK;f.close()
 if not ok or DirAccess.rename_absolute(temporal,ruta)!=OK:
  if FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)
