extends RefCounted
# Mejoras que se compran entre partidas con los créditos ganados jugando.
# Tope bajo a propósito: ayudan, no juegan por ti. Se puede devolver todo.
const ARCHIVO="user://arcade-taberna.json"
const TOPE=2000000000
const ARTICULOS=[
 {"id":"brazo","nombre":"BRAZO DE COSTALERO","icono":9,"texto":"+4 % de daño con todas las armas","precios":[4000,8000,14000,22000,32000]},
 {"id":"chaleco","nombre":"CHALECO","icono":4,"texto":"+15 de armadura al empezar","precios":[3000,8000,16000]},
 {"id":"piernas","nombre":"PIERNAS DE ROMERO","icono":25,"texto":"Corres un 3 % más","precios":[4000,10000,20000]},
 {"id":"botica","nombre":"BOTICA","icono":3,"texto":"Cada remate cura 2 más","precios":[4000,10000,20000]},
 {"id":"mochila","nombre":"MOCHILA","icono":2,"texto":"Empiezas con un petardo más","precios":[5000,12000]},
 {"id":"cepillo","nombre":"CEPILLO","icono":7,"texto":"+10 % de créditos","precios":[6000,15000,30000]},
 {"id":"baraja","nombre":"RUEDA TRUCADA","icono":13,"texto":"Un cambio de reliquias gratis por partida","precios":[5000,12000,25000]},
 {"id":"cartas","nombre":"RELIQUIAS NUEVAS","icono":27,"texto":"Mejoras nuevas entran en el sorteo","precios":[6000,14000,26000]},
 {"id":"pactos","nombre":"PACTOS","icono":19,"texto":"Mejoras muy fuertes con castigo entran en el sorteo","precios":[15000]},
 {"id":"salida","nombre":"BENDICIÓN DE SALIDA","icono":15,"texto":"Eliges una reliquia nada más empezar","precios":[25000]},
 {"id":"cuarta","nombre":"CUARTA RELIQUIA","icono":16,"texto":"Eliges entre cuatro, no tres","precios":[35000]},
 {"id":"angel","nombre":"ÁNGEL DE LA GUARDA","icono":29,"texto":"Una vez por partida, te levanta al morir","precios":[45000]},
 # La más cara. Sin comprarla sale una sola por noche, en los tejados.
 {"id":"bomba","nombre":"BOMBA INFERNAL","icono":200,"textos":["Sale en los tejados cada 6 oleadas y arrasa toda la calle","Dos hongos: arrasa 3 oleadas enteras, con sus jefes","El fin del mundo: ocho hongos y 10 oleadas enteras"],"precios":[60000,90000,140000]},
]
var ruta:=""
var cr:=0
var niveles:Dictionary={}
# Créditos de la partida en curso que ya están en la cartera. Continuar un
# guardado y volver a ganarlos no los paga dos veces.
var cobrado:=0

func _init(path:=""):
 ruta=path
 if ruta.is_empty() or not FileAccess.file_exists(ruta):return
 var json=JSON.new()
 if json.parse(FileAccess.get_file_as_string(ruta))!=OK or not json.data is Dictionary:return
 cr=entero(json.data.get("cr"),TOPE);cobrado=entero(json.data.get("cobrado"),TOPE)
 var leidos=json.data.get("niveles")
 if leidos is Dictionary:
  for a in ARTICULOS:
   var n=entero(leidos.get(a.id),a.precios.size())
   if n>0:niveles[a.id]=n
static func entero(v,tope:int)->int:
 return int(clampf(float(v),0.,float(tope))) if (v is float or v is int) and is_finite(float(v)) else 0
static func articulo(id:String)->Dictionary:
 for a in ARTICULOS:
  if a.id==id:return a
 return {}
func nivel(id:String)->int:return int(niveles.get(id,0))
# Lo que da el siguiente nivel, o el último si ya está completo.
func texto(id:String)->String:
 var a=articulo(id)
 return a.textos[mini(nivel(id),a.textos.size()-1)] if a.has("textos") else a.texto
func completo(id:String)->bool:return nivel(id)>=articulo(id).precios.size()
func precio(id:String)->int:return 0 if completo(id) else int(articulo(id).precios[nivel(id)])
func comprar(id:String)->bool:
 if articulo(id).is_empty() or completo(id) or cr<precio(id):return false
 cr-=precio(id);niveles[id]=nivel(id)+1;guardar();return true
func gastado()->int:
 var n=0
 for a in ARTICULOS:
  for i in nivel(a.id):n+=int(a.precios[i])
 return n
# Lo más barato que falta: el motivo para otra ronda.
func siguiente()->String:
 var mejor={}
 for a in ARTICULOS:
  if not completo(a.id) and (mejor.is_empty() or precio(a.id)<precio(mejor.id)):mejor=a
 if mejor.is_empty():return "TABERNA COMPLETA"
 var falta:int=precio(mejor.id)-cr
 return "YA PUEDES COMPRAR "+mejor.nombre if falta<=0 else "TE FALTAN %d CR PARA %s"%[falta,mejor.nombre]
func devolver():
 cr=mini(TOPE,cr+gastado());niveles.clear();guardar()
func nueva_partida():cobrado=0;guardar()
func cobrar(total:int)->int:
 var ganado=maxi(0,total-cobrado)
 if ganado>0:cobrado=total;cr=mini(TOPE,cr+ganado);guardar()
 return ganado
func guardar():
 if ruta.is_empty():return
 var temporal=ruta+".tmp";var f=FileAccess.open(temporal,FileAccess.WRITE)
 if not f:return
 f.store_string(JSON.stringify({"cr":cr,"cobrado":cobrado,"niveles":niveles}));f.flush()
 var ok=f.get_error()==OK;f.close()
 if ok:DirAccess.rename_absolute(temporal,ruta)
 elif FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)
