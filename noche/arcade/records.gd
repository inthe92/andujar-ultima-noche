extends RefCounted
## Récord personal local. No identificadores, red, ni envío de datos.
const ANTIGUO="user://arcade-record.txt"
const ARCHIVO="user://arcade-records.json"
const CLAVES=["puntos","oleada","racha","victoria_ms"]
var datos:Dictionary={"puntos":0,"oleada":0,"racha":0,"victoria_ms":0}
var nuevos:PackedStringArray=[]
var ruta:String

func _init(path:String=ARCHIVO,legacy:String=ANTIGUO):
 ruta=path
 if FileAccess.file_exists(path):
  var json=JSON.new()
  if json.parse(FileAccess.get_file_as_string(path))==OK and json.data is Dictionary:
   var leido:Dictionary=json.data
   for clave in CLAVES:
    var valor=leido.get(clave,0)
    if valor is int or (valor is float and is_finite(valor)):
     datos[clave]=int(clampf(float(valor),0.,9007199254740991.))
 # Si la escritura anterior falló, seguimos leyendo el récord histórico.
 if FileAccess.file_exists(legacy):
  var score=FileAccess.get_file_as_string(legacy).strip_edges()
  if score.is_valid_int() and score.to_int()>int(datos.puntos):
   datos.puntos=score.to_int()
   persistir()

func reiniciar():
 nuevos.clear()

func guardar(score:int,ola:int,combo:int,victoria_ms:int=0):
 nuevos.clear()
 var obtenidos={"puntos":score,"oleada":ola,"racha":combo}
 for clave in obtenidos:
  if obtenidos[clave]>datos[clave]:
   datos[clave]=obtenidos[clave]
   nuevos.append(clave)
 if victoria_ms>0 and (datos.victoria_ms==0 or victoria_ms<datos.victoria_ms):
  datos.victoria_ms=victoria_ms
  nuevos.append("victoria_ms")
 if not nuevos.is_empty():persistir()

func persistir():
 # Puede fallar (p. ej. almacenamiento bloqueado en web). La sesión conserva
 # los récords en memoria y el juego sigue funcionando.
 var temporal=ruta+".tmp"
 var f=FileAccess.open(temporal,FileAccess.WRITE)
 if f:
  f.store_string(JSON.stringify(datos))
  f.flush()
  var ok=f.get_error()==OK
  f.close()
  if ok:DirAccess.rename_absolute(temporal,ruta)
  if FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)

func tiempo(ms:int)->String:
 if ms<=0:return "--:--"
 var segundos=int(ms/1000)
 return "%02d:%02d.%02d"%[int(segundos/60),segundos%60,int(ms%1000/10)]

func resumen()->String:
 return "RÉCORD %d PTS · OLA %d · RACHA %d"%[datos.puntos,datos.oleada,datos.racha]

func resumen_victoria()->String:
 return "MEJOR VICTORIA 20 OLAS · "+tiempo(datos.victoria_ms)

func anuncio()->String:
 var nombres:PackedStringArray=[]
 for clave in nuevos:
  nombres.append({"puntos":"PUNTOS","oleada":"OLA","racha":"RACHA","victoria_ms":"TIEMPO"}[clave])
 return "¡NUEVO RÉCORD!  "+ " · ".join(nombres) if not nombres.is_empty() else ""
