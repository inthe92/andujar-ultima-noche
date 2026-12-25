extends Control
# Ocho posiciones fijas. El mundo sigue al 20%, pero el stick y los
# botones se leen con tiempo real. No se generan objetos en combate.
const Arms=preload("res://noche/armas.gd")
const Haptica=preload("res://noche/arcade/haptica.gd")
const BallestaIcono=preload("res://noche/arcade/recursos_propios/armas/ballesta/pickup.png")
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
 hide()

func bloqueada()->bool:return inicio>=0 or abierta

func presionar(ahora:int,mando:int):
 if bloqueada():return
 inicio=ahora;id_mando=mando;seleccionado=-1;sector=-1
 requiere_soltar=true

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
  abierta=true;show()
 if is_instance_valid(fondo):
  fondo.position=Vector2(0.,size.y*.047)
  fondo.size=Vector2(size.x,maxf(0.,size.y-g.arcade_hud.decor.altura(size.x,size.y)-fondo.position.y))
 var sector_anterior=sector
 sector=indice(d)
 if sector>=0:
  var arma:int=ORDEN[sector]
  seleccionado=arma if elegible(arma) else -1
  if seleccionado>=0 and sector!=sector_anterior:g.haptica_arcade.emitir(Haptica.SELECTOR,arma,Time.get_ticks_msec()/1000.)
 queue_redraw()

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
 abierta=false;inicio=-1;sector=-1;seleccionado=-1;id_mando=-1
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
 draw_string(g.arcade_hud.decor.font,p-Vector2(ancho*.5,0.),t,HORIZONTAL_ALIGNMENT_CENTER,ancho,letra,color)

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
 return "OLEADA %d"%d.pickups.REQUISITO[arma] if d!=null and d.pickups.sellada(arma,d.superadas) else "—"

func _draw():
 if not abierta or not is_instance_valid(g):return
 var centro=Vector2(size.x*.5,size.y*.46)
 var radio=minf(size.y*.31,size.x*.3)
 var interior=radio*.37
 var paso=TAU/ORDEN.size()
 for i in ORDEN.size():
  var arma:int=ORDEN[i];var poseida=bool(g.arsenal&(1<<arma))
  var activa=i==sector and elegible(arma)
  var a=paso*float(i)-PI*.5-paso*.5+.025
  var b=a+paso-.05
  var puntos=PackedVector2Array()
  for j in 17:puntos.append(centro+Vector2.from_angle(lerpf(a,b,float(j)/16.))*radio)
  for j in range(16,-1,-1):puntos.append(centro+Vector2.from_angle(lerpf(a,b,float(j)/16.))*interior)
  draw_colored_polygon(puntos,Color("#8c3123ee") if activa else (Color("#22191bed") if poseida else Color("#211d205d")))
  draw_arc(centro,radio,a,b,24,ORO if activa else Color("#8e6046b6") if poseida else Color("#6a5a5255"),2.,true)
  var nodo=centro+direccion(i)*radio*.69
  var tex:Texture2D=BallestaIcono if arma==Arms.BALLESTA else g.arcade_hud.decor.icono(g,arma)
  if tex:
   var dim=tex.get_size()
   var factor=minf(radio*.43/dim.x,radio*.30/dim.y)
   var tam=dim*factor
   draw_texture_rect(tex,Rect2(nodo-tam*.5,tam),false,Color.WHITE if poseida else Color("#aaa0a045"))
  if not poseida:texto(sello(arma),nodo+Vector2(0.,radio*.17),radio*.4,13,Color("#aaa0a0a0"))
 draw_circle(centro,interior-3.,Color("#100b10ed"))
 draw_arc(centro,interior-2.,0.,TAU,64,ORO,2.,true)
 var arma=int(seleccionado if seleccionado>=0 else g.selected_weapon())
 if arma>=0 and arma<Arms.ARCADE_NAMES.size():
  texto(Arms.ARCADE_NAMES[arma],centro+Vector2(0.,-12.),interior*1.95,14,PAPEL)
  texto(municion(arma),centro+Vector2(0.,8.),interior*1.95,17,PAPEL)
  texto("EQUIPADA" if arma==g.selected_weapon() else "EQUIPAR",centro+Vector2(0.,28.),interior*1.95,11,ORO)
 texto("RB · SUELTA PARA EQUIPAR",centro+Vector2(0.,radio+26.),radio*2.35,16,PAPEL)
 texto("TIEMPO BALA",centro+Vector2(0.,-radio-13.),radio*2.1,13,ORO)
