extends RefCounted
## Traduce lo que se dibuja. El juego se escribe en español y sigue guardando y
## comparando en español: sólo cambia al llegar a la pantalla, así que en el
## cooperativo cada uno lo lee en su idioma. La tabla está en ingles.gd.
const MODOS=["AUTOMÁTICO","ESPAÑOL","ENGLISH"]
const CASA=["es","ca","gl","eu","ast"] # con el aparato en estas lenguas, español
static var modo:=0
static var ingles:=false
static var tabla:Dictionary={}
static var moldes:Array=[] # claves con *, ya compiladas
static var memoria:Dictionary={} # texto con los números quitados → traducción
static var vigilar:=false # las pruebas apuntan en faltan lo que no tiene traducción
static var faltan:Dictionary={}
static var cifras:RegEx

static func aparato()->String:
 # La web puede haber elegido idioma en la portada.
 if OS.has_feature("web"):
  var w=JavaScriptBridge.eval("(window.idioma||'')",true)
  if w is String and w in ["es","en"]:return w
 return "es" if OS.get_locale_language() in CASA else "en"
# Las pruebas y capturas arrancan con su propio guion: siempre en español, salvo que pidan otro.
static func pedido()->bool:return "--idioma=en" in OS.get_cmdline_user_args() or "--idioma=es" in OS.get_cmdline_user_args()
static func empezar():
 if pedido():elegir(2 if "--idioma=en" in OS.get_cmdline_user_args() else 1);return
 var bucle=Engine.get_main_loop()
 if bucle and bucle.get_script()!=null:elegir(1);return
 var cfg=ConfigFile.new()
 elegir(clampi(int(cfg.get_value("juego","idioma",0)),0,2) if cfg.load("user://arcade-ajustes.cfg")==OK else 0)
static func elegir(m:int):
 modo=posmod(m,MODOS.size());ingles=modo==2 or (modo==0 and aparato()=="en")
 if ingles and tabla.is_empty():cargar()
# Fila de Ajustes. El nombre va en los dos idiomas: hay que encontrarla sin entender el otro.
static func fila()->Dictionary:return {"id":"idioma","txt":"IDIOMA / LANGUAGE · "+MODOS[modo],"ajuste":true}
static func cargar():
 cifras=RegEx.create_from_string("\\d+(?:[.,]\\d{3}(?!\\d))*")
 var t:Dictionary=load("res://noche/idioma/ingles.gd").TEXTOS
 for k:String in t:
  if not k.contains("*"):tabla[k]=t[k];continue
  var partes:Array=Array(k.split("*")).map(func(p):return escapar(p))
  moldes.append([RegEx.create_from_string("^"+"(.+?)".join(PackedStringArray(partes))+"$"),t[k],k.length()])
 moldes.sort_custom(func(a,b):return a[2]>b[2]) # primero la frase más concreta
static func escapar(s:String)->String:
 var r=""
 for c in s:r+=("\\"+c) if c in "\\.^$|?+()[]{}*" else c
 return r

static func lengua()->String:return "en" if ingles else "es"
static func t(s:String)->String:
 if not ingles or s.length()<2:return s
 var hay=cifras.search_all(s);var limpio=s if hay.is_empty() else cifras.sub(s,"#",true)
 var v=memoria.get(limpio)
 if v==null:
  v=traducir(limpio)
  if v==null:
   v=limpio
   if vigilar:faltan[limpio]=true
  if memoria.size()>4096:memoria.clear()
  memoria[limpio]=v
 if hay.is_empty():return v
 # Los números vuelven a su sitio, en el mismo orden.
 var trozos:PackedStringArray=String(v).split("#")
 if trozos.size()!=hay.size()+1:return s
 var r=trozos[0]
 for i in hay.size():r+=hay[i].get_string()+trozos[i+1]
 return r
# null si no hay forma de traducirlo.
static func traducir(s:String):
 if tabla.has(s):return tabla[s]
 # En minúsculas dentro de una frase: vale la entrada en mayúsculas.
 if s==s.to_lower() and tabla.has(s.to_upper()):return String(tabla[s.to_upper()]).to_lower()
 if not letras(s):return s
 # Espacios de los lados: se quitan y se devuelven.
 var n=s.strip_edges()
 if n!=s:
  var x=traducir(n)
  return null if x==null else s.replace(n,x)
 for m in moldes:
  var c=m[0].search(s)
  if c==null:continue
  var r="";var trozos:PackedStringArray=String(m[1]).split("*")
  for i in trozos.size():
   r+=trozos[i]
   if i<trozos.size()-1:
    var dentro=traducir(c.get_string(i+1));r+=dentro if dentro!=null else c.get_string(i+1)
  return r
 for sep in [" · ","  "," Y "]:
  if not s.contains(sep):continue
  var alguno=false;var r=PackedStringArray()
  for p in s.split(sep):
   var x=traducir(p);alguno=alguno or (x!=null and letras(p))
   if x==null and vigilar and letras(p):faltan[p]=true
   r.append(x if x!=null else p)
  if alguno:return (" AND " if sep==" Y " else sep).join(r)
 if s.ends_with("!"):
  var x=traducir(s.trim_suffix("!"));return null if x==null else x+"!"
 return null
static func letras(s:String)->bool:
 var n=0
 for c in s:
  if c.to_lower()!=c.to_upper():
   n+=1
   if n>1:return true
 return false
