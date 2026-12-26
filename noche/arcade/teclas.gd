extends RefCounted
# Teclas a gusto de cada uno. El resto del juego sigue preguntando por la tecla de fábrica:
# aquí se traduce la que se ha pulsado de verdad. Los botones del ratón van en negativo.
const ACCIONES=[["ADELANTE",KEY_W],["ATRÁS",KEY_S],["IZQUIERDA",KEY_A],["DERECHA",KEY_D],["SALTAR",KEY_SPACE],["CORRER",KEY_SHIFT],["AGACHARSE",KEY_CTRL],["RECARGAR",KEY_R],["USAR Y ESCUDO",KEY_E],["PATADA",KEY_Q],["GRANADA",KEY_G],["BOMBA",KEY_B],["LINTERNA",KEY_F],["ESQUIVAR",KEY_X],["RODAR IZQUIERDA",KEY_Z],["RODAR DERECHA",KEY_C],["PROVOCAR",KEY_H]]
const RESERVADAS=[KEY_ESCAPE,KEY_P,KEY_F11,KEY_TAB,KEY_M,KEY_ENTER,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]
const RATON={-2:"RATÓN DERECHO",-3:"RUEDA PULSADA",-8:"RATÓN 4",-9:"RATÓN 5"}
var de:Dictionary={} # tecla de fábrica -> la elegida
var agachar_fijo:=false # una pulsación agacha y otra levanta
var apuntar_fijo:=false
var correr_siempre:=false
var agachado:=false
var apuntando:=false
func _init():restaurar()
func restaurar():
 de.clear()
 for a in ACCIONES:de[a[1]]=a[1]
func cambiadas()->bool:return ACCIONES.any(func(a):return de[a[1]]!=a[1])
static func nombre(k:int)->String:
 if k<0:return RATON.get(k,"RATÓN %d"%-k)
 return {KEY_SPACE:"ESPACIO",KEY_SHIFT:"MAYÚS",KEY_CTRL:"CONTROL",KEY_ALT:"ALT"}.get(k,OS.get_keycode_string(k).to_upper())
# Código de lo que se acaba de pulsar; 0 si no sirve para jugar.
static func codigo(e:InputEvent)->int:
 if e is InputEventKey:return 0 if e.keycode in RESERVADAS else int(e.keycode)
 if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_MIDDLE,MOUSE_BUTTON_XBUTTON1,MOUSE_BUTTON_XBUTTON2]:return -int(e.button_index)
 return 0
# Si otra acción ya la usaba, se cambian el sitio: nunca queda una acción sin tecla.
func poner(fabrica:int,k:int)->String:
 var otra=""
 for a in ACCIONES:
  if a[1]!=fabrica and de[a[1]]==k:de[a[1]]=de[fabrica];otra=a[0];break
 de[fabrica]=k;return otra
func pulsada(fabrica:int)->bool:
 var k:int=de.get(fabrica,fabrica)
 return Input.is_mouse_button_pressed(-k as MouseButton) if k<0 else Input.is_key_pressed(k as Key)
# El mismo aviso con la tecla de fábrica; null si esa tecla ya no hace nada.
func traducir(e:InputEvent)->InputEvent:
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and apuntar_fijo:apuntando=not apuntando
 var k:int=0
 if e is InputEventKey:k=int(e.keycode)
 elif e is InputEventMouseButton:k=-int(e.button_index)
 if k==0:return e
 for a in ACCIONES:
  if de[a[1]]!=k:continue
  if a[1]==KEY_CTRL and e.pressed and not e.is_echo() and agachar_fijo:agachado=not agachado
  if k==a[1]:return e
  var r:InputEventKey=e.duplicate() if e is InputEventKey else InputEventKey.new()
  r.keycode=a[1];r.pressed=e.pressed;return r
 return null if de.has(k) else e
func agacharse()->bool:return agachado if agachar_fijo else pulsada(KEY_CTRL)
func apuntar()->bool:return apuntando if apuntar_fijo else Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
func correr()->bool:return pulsada(KEY_SHIFT)!=correr_siempre
func soltar():agachado=false;apuntando=false
func leer(cfg:ConfigFile):
 for a in ACCIONES:de[a[1]]=int(cfg.get_value("teclas",a[0],a[1]))
 # Un archivo a medias o tocado a mano no puede dejar dos acciones en la misma tecla.
 var vistas={}
 for a in ACCIONES:
  if vistas.has(de[a[1]]) or de[a[1]] in RESERVADAS or de[a[1]]==0:restaurar();break
  vistas[de[a[1]]]=true
 for c in ["agachar_fijo","apuntar_fijo","correr_siempre"]:set(c,bool(cfg.get_value("teclas",c,false)))
func guardar(cfg:ConfigFile):
 for a in ACCIONES:
  if de[a[1]]!=a[1]:cfg.set_value("teclas",a[0],de[a[1]])
 for c in ["agachar_fijo","apuntar_fijo","correr_siempre"]:cfg.set_value("teclas",c,get(c))
