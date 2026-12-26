extends RefCounted
# Mejoras que se compran entre partidas con los créditos ganados jugando.
# Tope bajo a propósito: ayudan, no juegan por ti. Se puede devolver todo.
const ARCHIVO="user://arcade-taberna.json"
const TOPE=2000000000
const VERSION=2
const CAMBIO=25 # lo que valía un crédito de los de ahora antes de simplificarlos
const ARTICULOS=[
 {"id":"brazo","nombre":"BRAZO DE COSTALERO","icono":9,"texto":"+3 % de daño con todas las armas","precios":[150,300,550,900,1300]},
 {"id":"chaleco","nombre":"CHALECO","icono":4,"texto":"+15 de armadura al empezar","precios":[100,300,650]},
 {"id":"piernas","nombre":"PIERNAS DE ROMERO","icono":25,"texto":"Corres un 3 % más","precios":[150,400,800]},
 {"id":"botica","nombre":"BOTICA","icono":3,"texto":"Cada remate cura 2 más","precios":[150,400,800]},
 {"id":"mochila","nombre":"MOCHILA","icono":2,"texto":"Empiezas con un petardo más","precios":[200,500]},
 {"id":"cepillo","nombre":"CEPILLO","icono":7,"texto":"+7 % de créditos","precios":[250,600,1200]},
 {"id":"baraja","nombre":"RUEDA TRUCADA","icono":13,"texto":"Un cambio de mejoras gratis por partida","precios":[200,500,1000]},
 # Cada nivel mete una mejora concreta en el sorteo (bendiciones.gd: SUELTAS y TRATOS).
 {"id":"cartas","nombre":"MEJORAS NUEVAS","icono":27,"textos":["Entra en el sorteo CARGADOR SIN FIN","Entra en el sorteo SANGRE Y VINO","Entra en el sorteo BARRA LIBRE","Entra en el sorteo CAOS SANTO","Entra en el sorteo TOQUE A REBATO","Entra en el sorteo TALADRO","Entra en el sorteo CUENTA LARGA","Entra en el sorteo PLOMO PESADO"],"precios":[200,200,200,200,200,200,200,200]},
 {"id":"pactos","nombre":"PACTOS","icono":19,"textos":["Mucha fuerza con castigo: entra el PACTO DE SANGRE","Mucha fuerza con castigo: entra el PACTO DE SED","Mucha fuerza con castigo: entra el PACTO DEL CONDENADO","Mucha fuerza con castigo: entra el PACTO DE LA LUMBRE","Mucha fuerza con castigo: entra el PACTO DE LA MECHA","Mucha fuerza con castigo: entra el PACTO DEL AVARO","Mucha fuerza con castigo: entra el PACTO DEL SILENCIO","Mucha fuerza con castigo: entra el PACTO DEL SORDO"],"precios":[300,300,300,300,300,300,300,300]},
 {"id":"salida","nombre":"BENDICIÓN DE SALIDA","icono":15,"texto":"Eliges una mejora nada más empezar","precios":[1000]},
 {"id":"cuarta","nombre":"CUARTA MEJORA","icono":16,"texto":"Eliges entre cuatro, no tres","precios":[1400]},
 {"id":"angel","nombre":"ÁNGEL DE LA GUARDA","icono":29,"texto":"Una vez por partida, te levanta al morir","precios":[1800]},
 # La más cara. Sale una por partida, en los tejados; sin comprarla se lleva una sola oleada.
 {"id":"bomba","nombre":"BOMBA INFERNAL","icono":200,"textos":["Arrasa 2 oleadas enteras, con sus jefes","Dos hongos: arrasa 3 oleadas enteras, con sus jefes","El fin del mundo: ocho hongos y 4 oleadas enteras"],"precios":[2400,3600,5500]}
]
# Lo que abrían los paquetes de antes y lo que entonces era de salida: quien ya jugaba lo conserva.
const ANTES=["cera","vino","ojo"]
const PAQUETES=[["racimo","traca","barril"],["empujon","despensa"],["sinfin","locura","pisoton"]]
const PAQUETES_CR=[240,560,1040]
var viejas:Array=[] # mejoras que hay que respetar al pasar un guardado antiguo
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
 if entero(json.data.get("v"),99)<VERSION:pasar(entero(leidos.get("cartas"),3) if leidos is Dictionary else 0)
# Los créditos eran cien por demonio. Se dividen igual que los precios: se puede comprar lo
# mismo que antes, lo comprado se queda y los paquetes de mejoras se devuelven.
func pasar(paquetes:int):
 cr=ceili(float(cr)/CAMBIO);cobrado=ceili(float(cobrado)/CAMBIO)
 viejas=ANTES.duplicate()
 for i in paquetes:viejas.append_array(PAQUETES[i]);cr+=PAQUETES_CR[i]
 niveles.erase("cartas")
 if int(niveles.get("pactos",0))>0:niveles.pactos=3
 guardar()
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
 f.store_string(JSON.stringify({"v":VERSION,"cr":cr,"cobrado":cobrado,"niveles":niveles}));f.flush()
 var ok=f.get_error()==OK;f.close()
 if ok:DirAccess.rename_absolute(temporal,ruta)
 elif FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)
