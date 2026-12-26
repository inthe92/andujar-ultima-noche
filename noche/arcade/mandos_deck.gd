extends RefCounted
const Idioma=preload("res://noche/idioma/idioma.gd")
# Qué hace cada botón de la Deck. La tabla manda en el juego, en los avisos de
# pantalla y en la lámina de MANDOS: no pueden contar cosas distintas.
const ESQUEMAS=["DOOM","CLÁSICOS"]
# Los de atrás sólo llegan sueltos si Steam no los traduce. Si los traduce, en
# Steam se les pone el botón que repiten y el juego no nota la diferencia.
const ATRAS={JOY_BUTTON_PADDLE1:"saltar",JOY_BUTTON_PADDLE2:"esquivar",JOY_BUTTON_PADDLE3:"rematar",JOY_BUTTON_PADDLE4:"motosierra"}
const TABLAS=[
 {JOY_BUTTON_A:"saltar",JOY_BUTTON_B:"esquivar",JOY_BUTTON_X:"recargar",JOY_BUTTON_Y:"usar",JOY_BUTTON_LEFT_SHOULDER:"petardo",JOY_BUTTON_RIGHT_STICK:"rematar",
  JOY_BUTTON_DPAD_UP:"bomba",JOY_BUTTON_DPAD_LEFT:"motosierra",JOY_BUTTON_DPAD_RIGHT:"anterior",JOY_BUTTON_DPAD_DOWN:"luz",JOY_BUTTON_BACK:"agacharse"},
 {JOY_BUTTON_A:"saltar",JOY_BUTTON_B:"rematar",JOY_BUTTON_X:"recargar",JOY_BUTTON_Y:"usar",JOY_BUTTON_LEFT_SHOULDER:"anterior",JOY_BUTTON_RIGHT_STICK:"bomba",
  JOY_BUTTON_DPAD_UP:"petardo",JOY_BUTTON_DPAD_LEFT:"esquivar_izq",JOY_BUTTON_DPAD_RIGHT:"esquivar_der",JOY_BUTTON_DPAD_DOWN:"luz",JOY_BUTTON_BACK:"agacharse"}]
const NOMBRES={"saltar":"SALTAR","esquivar":"ESQUIVAR HACIA DONDE VAS","esquivar_izq":"ESQUIVAR A LA IZQUIERDA","esquivar_der":"ESQUIVAR A LA DERECHA","recargar":"RECARGAR","usar":"ENTRAR · USAR ESCUDO","petardo":"PETARDO","rematar":"PATADA · REMATAR","bomba":"BOMBA INFERNAL","motosierra":"MOTOSIERRA Y VUELTA","anterior":"ARMA ANTERIOR","luz":"LINTERNA","agacharse":"AGACHARSE"}
# Los rótulos son los que lleva escritos la consola: R1 y L1, no RB y LB.
const ROTULOS={JOY_BUTTON_A:"A",JOY_BUTTON_B:"B",JOY_BUTTON_X:"X",JOY_BUTTON_Y:"Y",JOY_BUTTON_LEFT_SHOULDER:"L1",JOY_BUTTON_RIGHT_SHOULDER:"R1",JOY_BUTTON_LEFT_STICK:"L3",JOY_BUTTON_RIGHT_STICK:"R3",
 JOY_BUTTON_DPAD_UP:"+arriba",JOY_BUTTON_DPAD_DOWN:"+abajo",JOY_BUTTON_DPAD_LEFT:"+izquierda",JOY_BUTTON_DPAD_RIGHT:"+derecha",JOY_BUTTON_BACK:"VISTA",JOY_BUTTON_START:"MENÚ",
 JOY_BUTTON_PADDLE1:"R4",JOY_BUTTON_PADDLE2:"L4",JOY_BUTTON_PADDLE3:"R5",JOY_BUTTON_PADDLE4:"L5"}
const BRONCE=Color("#8c6844")
const ALMA=Color("#f4dbad")
const ORO=Color("#ffd079")
const TENUE=Color("#a8957a")
var esquema:=0
var arma_previa:=-1
var cajas:={}

func accion(boton:int)->String:
 return ATRAS.get(boton,TABLAS[esquema].get(boton,""))
func rotulo(que:String)->String:
 for b in TABLAS[esquema]:
  if TABLAS[esquema][b]==que:return ROTULOS[b]
 return "B"
func nombre(boton:int)->String:return NOMBRES.get(accion(boton),"")

# Hacia dónde se esquiva: a donde empuja la palanca; quieto, hacia delante.
static func esquive(palanca:Vector2)->Vector2:
 return palanca.normalized() if palanca.length()>.28 else Vector2.UP

func caja(relleno:Color,borde:Color,radio:int)->StyleBoxFlat:
 var clave=[relleno,borde,radio]
 if not cajas.has(clave):
  var c=StyleBoxFlat.new();c.bg_color=relleno;c.border_color=borde;c.set_border_width_all(2);c.set_corner_radius_all(radio);c.anti_aliasing=true
  cajas[clave]=c
 return cajas[clave]

# Dibuja el botón centrado en un punto y devuelve lo que ocupa a lo ancho.
func glifo(g,cual:String,p:Vector2,alto:float,encendido:=false)->float:
 var decor=g.arcade_hud.decor;var filo=ORO if encendido else BRONCE.lightened(.15);var fondo=Color("#1b1410f2")
 if cual.begins_with("+"):
  var u=alto*.31;var lado=cual.substr(1)
  for d in [["arriba",Vector2.UP],["abajo",Vector2.DOWN],["izquierda",Vector2.LEFT],["derecha",Vector2.RIGHT]]:
   var r=Rect2(p+d[1]*u*1.02-Vector2.ONE*u*.5,Vector2.ONE*u)
   decor.mancha(r.grow(2.),Color("#0b0908"));decor.mancha(r,ORO if d[0]==lado else Color("#4b3b2c"))
  decor.mancha(Rect2(p-Vector2.ONE*u*.5,Vector2.ONE*u),Color("#4b3b2c"))
  return alto
 if cual=="":return 0.
 var redondo=cual in ["A","B","X","Y","L3","R3","L","R"]
 var ancho=alto if redondo else maxf(alto*1.25,cual.length()*alto*.31+alto*.5)
 var r=Rect2(p-Vector2(ancho,alto)*.5,Vector2(ancho,alto))
 caja(fondo,filo,int(alto*.5) if redondo else int(alto*.26)).draw(decor.capa,r)
 decor.rotulo(g,cual,r.grow_individual(-alto*.10,0.,-alto*.10,0.),int(alto*(.62 if cual.length()<2 else .50)),ALMA)
 return ancho

# Botón y explicación en una línea, centrados donde se pida.
func aviso(g,cual:String,texto:String,c:Vector2,alto:float,encendido:=false):
 texto=Idioma.t(texto);var letra=int(alto*.60);var f=g.arcade_hud.decor.font
 var tw=f.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,letra).x
 var gw=alto if cual.begins_with("+") or cual.length()<2 or cual in ["L3","R3"] else maxf(alto*1.25,cual.length()*alto*.31+alto*.5)
 var x=c.x-(gw+alto*.34+tw)*.5
 glifo(g,cual,Vector2(x+gw*.5,c.y),alto,encendido)
 g.arcade_hud.decor.titulo(g,texto,x+gw+alto*.34+tw*.5,c.y+letra*.32,tw+20.,letra,ORO if encendido else ALMA)

# Lámina de mandos: lo que queda a la izquierda, a la derecha y detrás.
func lamina(g,w:float,h:float):
 var decor=g.arcade_hud.decor
 var izq=[["L2","APUNTAR"],["L1",nombre(JOY_BUTTON_LEFT_SHOULDER)],["L","MOVERSE"],["L3","CORRER"],["+arriba",nombre(JOY_BUTTON_DPAD_UP)],["+izquierda",nombre(JOY_BUTTON_DPAD_LEFT)],["+derecha",nombre(JOY_BUTTON_DPAD_RIGHT)],["+abajo",nombre(JOY_BUTTON_DPAD_DOWN)],["VISTA",nombre(JOY_BUTTON_BACK)]]
 var der=[["R2","DISPARAR"],["R1","TOCA: ARMA SIGUIENTE"],["R1","MANTÉN: RUEDA DE ARMAS"],["Y",nombre(JOY_BUTTON_Y)],["X",nombre(JOY_BUTTON_X)],["B",nombre(JOY_BUTTON_B)],["A",nombre(JOY_BUTTON_A)],["R","MIRAR"],["R3",nombre(JOY_BUTTON_RIGHT_STICK)]]
 var arriba=h*.165;var alto=h*.50;var ancho=w*.455;var paso=alto/9.
 for lado in 2:
  var x=w*.5+(8. if lado==1 else -ancho-8.)
  decor.panel(g,Rect2(x,arriba,ancho,alto+26.),false)
  var filas=der if lado==1 else izq
  for i in filas.size():
   var y=arriba+13.+paso*(i+.5)
   if i>0:decor.linea(Vector2(x+24.,y-paso*.5),Vector2(x+ancho-24.,y-paso*.5),Color(BRONCE,.28),1.)
   glifo(g,filas[i][0],Vector2(x+66.,y),minf(34.,paso*.80))
   decor.rotulo(g,filas[i][1],Rect2(x+122.,y-paso*.5,ancho-150.,paso),20,ALMA,-1)
 var y0=arriba+alto+38.;var alto2=h*.16
 var r2=Rect2(w*.5-ancho-8.,y0,ancho*2.+16.,alto2)
 decor.panel(g,r2,false)
 var cols=[["L4","ESQUIVAR","B" if esquema==0 else "+izquierda"],["L5","MOTOSIERRA","+izquierda" if esquema==0 else ""],["R4","SALTAR","A"],["R5","REMATAR",rotulo("rematar")]]
 for i in 4:
  var x=r2.position.x+r2.size.x*(i+.5)/4.
  aviso(g,cols[i][0],cols[i][1],Vector2(x,y0+alto2*.32),32.)
  if cols[i][2]!="":aviso(g,cols[i][2],"asígnalo en Steam",Vector2(x,y0+alto2*.70),22.)
