extends RefCounted
# Qué mejoras pueden salir en el sorteo. Se empieza con doce; las demás se ganan
# llegando lejos en cada mapa, venciendo a las leyendas o en la taberna.
const Bendiciones=preload("res://noche/arcade/bendiciones.gd")
const ARCHIVO="user://arcade-mejoras.json"
const MAPAS={
 "plaza":{5:"badajo",10:"traca",15:"mecha",20:"campanero"},
 "puente":{5:"cera",10:"aceite",15:"fuelle",20:"pies"},
 "santuario":{5:"racimo",10:"luto",15:"procesion",20:"espejo"},
}
const LEYENDAS={"olivo":"ojo","bruja":"pisoton","nodriza":"despensa","atlante":"empujon","comediante":"metralla","compania":"vela","serpiente":"sangria","decapitado":"bala_sangre"}
var ruta:=""
var olas:Dictionary={} # mapa: la oleada más alta que se ha superado
var vencidas:Array=[]
var regaladas:Array=[] # las que ya se tenían antes de que hubiera que ganarlas

func _init(path:=""):
 ruta=path
 if ruta.is_empty() or not FileAccess.file_exists(ruta):return
 var json=JSON.new()
 if json.parse(FileAccess.get_file_as_string(ruta))!=OK or not json.data is Dictionary:return
 var o=json.data.get("olas")
 if o is Dictionary:
  for m in MAPAS:
   if o.get(m) is float and is_finite(o[m]):olas[m]=clampi(int(o[m]),0,999)
 var v=json.data.get("leyendas")
 if v is Array:
  for a in v:
   if a is String and a not in vencidas and vencidas.size()<16:vencidas.append(a)
 var r=json.data.get("regaladas")
 if r is Array:regaladas=r.filter(func(id):return id is String and Bendiciones.CARTAS.has(id))
func guardar():
 if ruta.is_empty():return
 var temporal=ruta+".tmp";var f=FileAccess.open(temporal,FileAccess.WRITE)
 if not f:return
 f.store_string(JSON.stringify({"olas":olas,"leyendas":vencidas,"regaladas":regaladas}));f.flush()
 var ok=f.get_error()==OK;f.close()
 if ok:DirAccess.rename_absolute(temporal,ruta)
 elif FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)
# Todo lo que puede salir ahora mismo, sin contar lo que se compra.
func ganadas()->Array:
 var r:Array=Bendiciones.INICIALES.duplicate()
 for m in MAPAS:
  for n in MAPAS[m]:
   if int(olas.get(m,0))>=n:r.append(MAPAS[m][n])
 for a in LEYENDAS:
  if a in vencidas:r.append(LEYENDAS[a])
 for id in regaladas:
  if id not in r:r.append(id)
 return r
func regalar(ids:Array):
 for id in ids:
  if Bendiciones.CARTAS.has(id) and id not in Bendiciones.INICIALES and id not in regaladas:regaladas.append(id)
 guardar()
# Apunta lo logrado y devuelve lo que se acaba de abrir.
func superar(mapa:String,n:int)->Array:
 if not MAPAS.has(mapa) or n<=int(olas.get(mapa,0)):return []
 var antes=ganadas();olas[mapa]=n;guardar()
 return ganadas().filter(func(id):return id not in antes)
func vencer(alias:String)->Array:
 if alias in vencidas or not LEYENDAS.has(alias):return []
 var antes=ganadas();vencidas.append(alias);guardar()
 return ganadas().filter(func(id):return id not in antes)
