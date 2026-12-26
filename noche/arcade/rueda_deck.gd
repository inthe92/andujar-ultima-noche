extends Control
const Idioma=preload("res://noche/idioma/idioma.gd")
# Ocho posiciones fijas. El mundo sigue al 20%, pero el stick, el ratón, el dedo
# y los botones se leen con tiempo real. No se generan objetos en combate.
const Arms=preload("res://noche/armas.gd")
const Haptica=preload("res://noche/arcade/haptica.gd")
const HOLD_MS=180
const LENTO=.20
const ORO=Color("#efb66a")
const PAPEL=Color("#f8e1c4")
const ORDEN=Arms.ARCADE_ACTIVAS
var g
var inicio:=-1
var abierta=false
var seleccionado=-1
var sector=-1
var anterior=1.
var requiere_soltar=false
var id_mando=-1
var fondo:ColorRect
var aro:ColorRect
var mat:ShaderMaterial
var abierta_en:=0
var antes_ms:=0
var puntero:=Vector2.ZERO
var raton:=Vector2.ZERO
var realce:=PackedFloat32Array()
var consejo:=-1
var contra:Array=[]
var tecla:=false # abierta con el teclado: manda el ratón
var fija:=false # abierta con el dedo: espera a que elijas
var usada:=false

func preparar(juego):
 g=juego
 name="RuedaArmasDeck"
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 fondo=ColorRect.new();fondo.name="DesenfoqueAccion"
 fondo.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/arcade/rueda_deck.gdshader")
 fondo.material=mat;fondo.show_behind_parent=true
 add_child(fondo)
 aro=ColorRect.new();aro.name="AroHierro";aro.mouse_filter=Control.MOUSE_FILTER_IGNORE
 self.mat=ShaderMaterial.new();self.mat.shader=preload("res://noche/arcade/rueda_armas.gdshader")
 aro.material=self.mat;aro.show_behind_parent=true;add_child(aro)
 realce.resize(ORDEN.size())
 hide()

func bloqueada()->bool:return inicio>=0 or abierta

func presionar(ahora:int,mando:int):
 if bloqueada():return
 inicio=ahora;id_mando=mando;seleccionado=-1;sector=-1
 requiere_soltar=true;raton=Vector2.ZERO;puntero=Vector2.ZERO;tecla=mando<0

func fijar(ahora:int):
 if bloqueada():return
 var pads=Input.get_connected_joypads()
 presionar(ahora-HOLD_MS,pads[0] if not pads.is_empty() else 0);fija=true;tecla=false

# Medidas del aro: las comparten el dibujo, el dedo y las capturas.
func centro()->Vector2:return Vector2(size.x*.5,size.y*.472)
func radio()->float:return minf(size.y*.330,size.x*.32)

# El ratón empuja una aguja que no se sale del aro: basta un gesto corto.
func apuntar(rel:Vector2):raton=(raton+rel*.011).limit_length(1.)

# Con el dedo se elige y se cierra de una vez; tocar fuera no cambia nada.
func tocar(p:Vector2)->bool:
 if not abierta:return false
 var d=p-centro();var r=radio()
 if d.length()<r*.40 or d.length()>r*1.25:cancelar();return true
 var i=indice(d.normalized())
 if not elegible(ORDEN[i]):return true
 sector=i;seleccionado=ORDEN[i];liberar();return true

# Qué llevas bien contra lo que tienes encima, para decidir de un vistazo.
func aconsejar():
 consejo=-1;contra.clear()
 var d=g.sim.arcade
 if d==null or d.get("debilidades")==null:return
 var cerca=null;var tope=30.*30.
 for e in g.sim.enemies:
  if e.life<=0. or not d.demonios.ESPECIES.has(e.get("brutal","")):continue
  var l:float=e.p.distance_squared_to(g.pos)
  if l<tope:tope=l;cerca=e
 if cerca!=null:
  var gana:int=d.debilidades.mejor(d.resaca,cerca.brutal,g.sim.players[g.me])
  consejo=ORDEN.find(gana) if gana>=0 else -1

func victimas(arma:int)->String:
 var d=g.sim.arcade
 if d==null:return ""
 var l:Array=[]
 for e in g.sim.enemies:
  if e.life<=0. or l.size()>=2 or not d.demonios.ESPECIES.has(e.get("brutal","")):continue
  var n:String=d.demonios.ESPECIES[e.brutal].nombre
  if n not in l and d.resaca.multiplicador({"brutal":e.brutal},arma)>=1.1:l.append(n)
 return " · ".join(l)

# Parte de la reserva que queda, para el arco del borde.
func queda(arma:int)->float:
 var p:Dictionary=g.weapon
 match arma:
  Arms.SIDEARM,Arms.BRUSH,Arms.DESBROZADORA:return 1.
  Arms.SHOTGUN:return clampf(float(p.get("ammo",0))/64.,0.,1.)
  Arms.RIFLE:return clampf(float(p.get("rifle",0)+p.get("reserve",0))/210.,0.,1.)
 if arma>=Arms.COUNT and Arms.firearm(arma):return clampf(float(p.arcade_cargas[arma]+p.arcade_reserva[arma])/(24. if arma==Arms.DOBLE else 14.),0.,1.)
 return 1.

func estado(arma:int)->float:
 if not bool(g.arsenal&(1<<arma)):
  var d=g.sim.arcade
  return 0. if d!=null and d.pickups.sellada(arma,d.superadas) else 1.
 return 3. if elegible(arma) else 2.

static func indice(d:Vector2)->int:
 if d.length()<.32:return -1
 return posmod(roundi(atan2(d.x,-d.y)/(TAU/ORDEN.size())),ORDEN.size())

func elegible(arma:int)->bool:
 return arma in ORDEN and bool(g.arsenal&(1<<arma)) and Arms.available(arma,g.shells,true) and not Arms.seca(g.weapon,arma)

func actualizar(ahora:int,d:Vector2):
 if inicio<0:return
 if not abierta:
  if ahora-inicio<HOLD_MS:return
  anterior=Engine.time_scale;Engine.time_scale=anterior*LENTO
  abierta=true;usada=true;abierta_en=ahora;antes_ms=ahora;realce.fill(0.);aconsejar();show()
 if tecla or raton!=Vector2.ZERO:d=raton if d.length()<.32 else d
 puntero=d.limit_length(1.)
 var sector_anterior=sector
 var nuevo=indice(d)
 # Soltar la palanca no borra lo elegido: el pulgar vuelve solo al centro.
 if nuevo>=0:
  sector=nuevo
  var arma:int=ORDEN[sector]
  seleccionado=arma if elegible(arma) else -1
  if seleccionado>=0 and sector!=sector_anterior:g.haptica_arcade.emitir(Haptica.SELECTOR,arma,Time.get_ticks_msec()/1000.)
 var paso=clampf((ahora-antes_ms)/1000.,0.,.1);antes_ms=ahora
 for i in ORDEN.size():realce[i]=move_toward(realce[i],1. if i==sector and seleccionado>=0 else 0.,paso*9.)
 colocar(clampf((ahora-abierta_en)/150.,0.,1.))
 queue_redraw()

func colocar(t:float):
 if not is_instance_valid(fondo):return
 fondo.position=Vector2.ZERO;fondo.size=size
 fondo.material.set_shader_parameter("abre",t)
 # Entra desde un poco más pequeña y se asienta.
 var esc=lerpf(.84,1.,1.-pow(1.-t,3.))
 var lado=radio()*1.32*esc
 aro.position=centro()-Vector2.ONE*lado;aro.size=Vector2.ONE*lado*2.
 var est=PackedFloat32Array();var car=PackedFloat32Array()
 for arma in ORDEN:est.append(estado(arma));car.append(queda(arma) if bool(g.arsenal&(1<<arma)) else 0.)
 mat.set_shader_parameter("estado",est);mat.set_shader_parameter("carga",car);mat.set_shader_parameter("realce",realce)
 mat.set_shader_parameter("equipada",ORDEN.find(g.selected_weapon()));mat.set_shader_parameter("consejo",consejo)
 mat.set_shader_parameter("abre",t);mat.set_shader_parameter("puntero",puntero)

func liberar():
 if not bloqueada():return
 var era_abierta=abierta
 var objetivo=seleccionado
 cancelar()
 if g.state!="play":return
 if era_abierta:
  if objetivo>=0 and elegible(objetivo):g.select_weapon(objetivo)
 else:g.swap(1)

func cancelar():
 if abierta:Engine.time_scale=anterior
 abierta=false;inicio=-1;sector=-1;seleccionado=-1;id_mando=-1;tecla=false;fija=false;raton=Vector2.ZERO
 hide()

func fuego_permitido(pulsado:bool)->bool:
 if bloqueada():return false
 if requiere_soltar:
  if not pulsado:requiere_soltar=false
  return false
 return true

func _exit_tree():
 if abierta:Engine.time_scale=anterior

static func direccion(i:int)->Vector2:
 return Vector2.UP.rotated(TAU*float(i)/ORDEN.size())

func texto(t:String,p:Vector2,ancho:float,letra:int,color:Color):
 t=Idioma.t(t);var f=g.arcade_hud.decor.font;var cuerpo=letra
 while cuerpo>9 and f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo).x>ancho:cuerpo-=1
 var en=Vector2(roundf(p.x-f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo).x*.5),roundf(p.y))
 draw_string_outline(f,en,t,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo,clampi(int(cuerpo*.28),3,8),Color("#0b0908"))
 draw_string(f,en,t,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo,color)

func municion(arma:int)->String:
 var p:Dictionary=g.weapon
 match arma:
  Arms.SIDEARM:return "%d / ∞"%p.get("mag",0)
  Arms.SHOTGUN:return "%d / %d"%[p.get("tube",0),maxi(0,p.get("ammo",0)-p.get("tube",0))]
  Arms.RIFLE:return "%d / %d"%[p.get("rifle",0),p.get("reserve",0)]
  Arms.BRUSH:return "%d%%"%roundi(100.*p.get("brush_left",0.)/Arms.BRUSH_LIFE)
  Arms.DESBROZADORA:return "∞"
 if arma>=Arms.COUNT and Arms.firearm(arma):return "%d / %d"%[p.arcade_cargas[arma],p.arcade_reserva[arma]]
 return ""

func sello(arma:int)->String:
 var d=g.sim.arcade
 return "OLEADA %d"%d.pickups.REQUISITO[arma] if d!=null and d.pickups.sellada(arma,d.superadas) else "EN LA CALLE"

func con_que()->String:
 if fija:return "TOCA UN ARMA · FUERA CIERRA"
 return "SUELTA TAB PARA EQUIPAR" if tecla else "SUELTA R1 PARA EQUIPAR · O TÓCALA"

func _draw():
 if not abierta or not is_instance_valid(g):return
 var c=centro();var r=radio()
 var e=r/240. # el cuerpo de letra acompaña al aro
 var hondo=Color(0.,0.,0.,.55)
 for i in ORDEN.size():
  var arma:int=ORDEN[i];var poseida=bool(g.arsenal&(1<<arma));var h=realce[i]
  var nodo=c+direccion(i)*r*(.735+.035*h)
  var tex:Texture2D=g.arcade_hud.decor.icono(g,arma)
  if tex:
   var dim=tex.get_size()
   var factor=minf(r*.47/dim.x,r*.36/dim.y)*(1.+.16*h)
   var tam=dim*factor;var caja=Rect2(nodo-Vector2(tam.x*.5,tam.y*.5+r*.060),tam)
   if poseida:
    draw_texture_rect(tex,Rect2(caja.position+Vector2(0.,3.*e),caja.size),false,hondo)
    draw_texture_rect(tex,caja,false,Color(1.12,1.08,1.02) if elegible(arma) else Color(.62,.40,.36))
   else:draw_texture_rect(tex,caja,false,Color(.38,.33,.31,.92))
  var pie=nodo+Vector2(0.,r*.195)
  if poseida:
   var seca=not elegible(arma)
   texto("SECA" if seca else municion(arma),pie,r*.40,int(20*e),Color("#ff715b") if seca or queda(arma)<.22 else (PAPEL if h>.5 else Color("#d8bf97")))
  else:texto(sello(arma),pie,r*.42,int(16*e),Color("#a3937f"))
  if tecla:texto(str(i+1),c+direccion(i)*r*1.135+Vector2(0.,5.*e),40.,int(14*e),Color("#b89a6c"))
 var arma=int(seleccionado if seleccionado>=0 else g.selected_weapon())
 var ancho=r*.68
 if sector>=0 and seleccionado<0:
  var cerrada:int=ORDEN[sector]
  texto(Arms.ARCADE_NAMES[cerrada],c+Vector2(0.,-10.*e),ancho,int(20*e),Color("#8f8274"))
  texto("SIN MUNICIÓN" if bool(g.arsenal&(1<<cerrada)) else ("SUPERA LA "+sello(cerrada) if estado(cerrada)<.5 else "RECÓGELA EN LA CALLE"),c+Vector2(0.,16.*e),ancho,int(14*e),Color("#ff715b"))
 elif arma>=0 and arma<Arms.ARCADE_NAMES.size():
  texto(Arms.ARCADE_NAMES[arma],c+Vector2(0.,-24.*e),ancho,int(23*e),PAPEL)
  texto(municion(arma),c+Vector2(0.,12.*e),ancho,int(32*e),ORO)
  var v=victimas(arma)
  if v!="":
   texto("VA BIEN CONTRA",c+Vector2(0.,35.*e),ancho,int(13*e),Color("#b89a6c"))
   texto(v,c+Vector2(0.,53.*e),ancho*.88,int(15*e),PAPEL)
  else:texto("EN LA MANO" if arma==g.selected_weapon() else "EQUIPAR",c+Vector2(0.,38.*e),ancho,int(13*e),Color("#b89a6c"))
 texto(con_que(),c+Vector2(0.,r*1.22),r*2.6,int(19*e),PAPEL)
