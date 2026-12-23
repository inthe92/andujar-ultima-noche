extends Control
const UI=preload("res://noche/interfaz.gd")
const SERIF=preload("res://noche/tipos/cormorantgaramond.ttf")
const INK=Color("e4ddcb")
const ASH=Color("aaa9a1")
const RED=Color("9d3d35")
const MAIN=["Nueva partida","Continuar","Cargar partida","Ajustes","Salir"]
var archivo=preload("res://noche/portada/archivo.gd").new()
var prefs=preload("res://noche/portada/ajustes.gd").new()
var g
var saves=[]
var pause_menu=false
var message=""
var page=0
var cursor=0
var rows=[]
var elapsed=0.
var sounds=[]
var stick=false
var bell=9.
var wind=0.
var old_env
var old_fov
var pad=preload("res://noche/portada/mando.gd").new()

var tex=GradientTexture1D.new()
func abrir(game):
 var grad=Gradient.new()
 grad.offsets=PackedFloat32Array([0.,.31,.68,1.])
 grad.colors=PackedColorArray([Color("060808fc"),Color("060808ce"),Color("06080832"),Color("06080855")])
 tex.gradient=grad

 g=game
 g.hud.add_child(self)
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 prefs.aplicar(g,true)
 saves=archivo.leer(g.sim)
 for clip in [preload("aire.wav"),preload("campana.wav"),preload("paso.wav")]:
  var a=AudioStreamPlayer.new()
  a.stream=clip
  a.volume_db=[-19.,-23.,-25.][sounds.size()]
  add_child(a)
  sounds.append(a)
 old_env=g.get_node("Atmosfera").environment
 old_fov=g.camera.fov
 var env=old_env.duplicate()
 env.fog_depth_end=70.
 env.adjustment_saturation=.16
 g.camera.environment=env
 g.story_view.hide()
 g.cajas.hide()
 g.update_view()
 tick(0.)

func pausar():
 g.inventory.sonar(true)
 g.stop("pause")
 pause_menu=true
 page=0
 cursor=0
 message=""
 rows.clear()
 show()
 queue_redraw()
 g.hud.queue_redraw()

func reanudar():
 pause_menu=false
 hide()
 g.clear_input()
 g.state="play"
 if not g.touch:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 g.hud.queue_redraw()

func tick(dt):
 elapsed+=dt
 if pause_menu:
  queue_redraw()
  return
 if elapsed>=wind and DisplayServer.get_name()!="headless":
  sounds[0].play()
  wind=elapsed+randf_range(24.,38.)
 if elapsed>=bell and DisplayServer.get_name()!="headless":
  sounds[1].play()
  bell=elapsed+randf_range(38.,64.)
 g.camera.position=Vector3(-31.+sin(elapsed*.056)*.48,2.1,79.)
 g.camera.look_at(Vector3(-31.,7.5,110.))
 g.camera.fov=49.
 queue_redraw()

func opciones():
 if page==1:
  var choices=[]
  for i in saves.size():
   var step=saves[i][1].step_id
   choices.append(archivo.etiquetas[i]+"    "+g.sim.rescue.NOTES[step])
  return choices+["Volver"]
 if page==2:return prefs.LABEL+["Volver"]
 if page==3:return ["Cancelar","Salir del juego"]
 if page==4:return ["Cancelar","Sobrescribir partida manual"]
 if pause_menu:return ["Continuar","Guardar","Cargar","Salir"]
 return MAIN

func bloqueado(i):
 return not pause_menu and page==0 and i==1 and saves.is_empty()

func elegir(i):
 if i!=cursor and not bloqueado(i):
  cursor=i
  if DisplayServer.get_name()!="headless":sounds[2].play()

func iniciar(slot):
 for a in sounds:a.stop()
 g.camera.environment=null
 g.camera.fov=old_fov
 g.story_view.show()
 g.cajas.show()
 hide()
 if slot>=0:archivo.restaurar(g,saves[slot])
 else:g.sim.players[1].dir=Vector2(g.facing,0.)
 saves.clear()
 g.begin()
 g.update_view()
 if slot<0:archivo.registrar(g.sim,true)

func guardar():
 var ok=archivo.registrar(g.sim,true,true)
 message="Partida guardada" if ok else "No se pudo guardar"
 page=0
 cursor=0

func activar(d=1):
 if pause_menu:
  message=""
  if page==0:
   match cursor:
    0:reanudar()
    1:
     if archivo.listar(true).is_empty():guardar()
     else:page=4
    2:
     saves=archivo.leer(g.sim)
     page=1
    3:page=3
   cursor=0
   rows.clear()
   return
  if page==4 and cursor==1:
   guardar()
   return
  if page==1 and cursor<saves.size():
   g.prepare()
   archivo.restaurar(g,saves[cursor])
   saves.clear()
   g.cajas.update(g,0.)
   g.update_view()
   reanudar()
   return
 if bloqueado(cursor):return
 if page==0:
  if cursor<2:
   iniciar(cursor-1)
   return
  page=cursor-1
 elif page==1 and cursor<saves.size():
  iniciar(cursor)
  return
 elif page==2 and cursor<prefs.v.size():
  prefs.cambiar(g,cursor,d)
  return
 elif page==3 and cursor==1:
  for a in sounds:a.stop()
  g.clean_end()
  return
 else:page=0
 cursor=0

func evento(e):
 queue_redraw()
 var k=KEY_NONE
 if e is InputEventMouseMotion or e is InputEventMouseButton or e is InputEventScreenTouch:
  for i in mini(rows.size(),opciones().size()):
   if rows[i].has_point(e.position) and not bloqueado(i):
    elegir(i)
    if (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1)) and e.pressed:activar()
    return
 elif e is InputEventKey and e.pressed and not e.echo:k=e.keycode
 elif e is InputEventJoypadButton and e.pressed:k=pad.tecla(e.button_index)
 elif e is InputEventJoypadMotion and e.axis==JOY_AXIS_LEFT_Y:
  if absf(e.axis_value)<.35:stick=false
  if absf(e.axis_value)>.65 and not stick:
   stick=true
   k=KEY_DOWN if e.axis_value>0 else KEY_UP
 if pause_menu and k in [KEY_ESCAPE,KEY_P] and page==0:
  reanudar()
  return
 match k:
  KEY_UP,KEY_DOWN,KEY_W,KEY_S:
   var d=1 if k in [KEY_DOWN,KEY_S] else -1
   var i=posmod(cursor+d,opciones().size())
   elegir(posmod(i+d,opciones().size()) if bloqueado(i) else i)
  KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:activar()
  KEY_ESCAPE:
   page=3 if page==0 else 0
   cursor=0
  KEY_LEFT,KEY_RIGHT:
   if page==2 and cursor<prefs.v.size():activar(-1 if k==KEY_LEFT else 1)

func line_text(t,x,y,px,spacing,col,font=SERIF):
 var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+(t.length()-1)*spacing
 var left=x-w*.5
 for ch in t:
  draw_string(font,Vector2(roundf(left),y),ch,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)
  left+=font.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+spacing

func _draw():
 var w=size.x
 var h=size.y
 var sc=minf(w/920.,h/540.)
 var cx=w*.265
 var cy=h*.5
 if w<h:
  cx=w*.5
  sc=minf(w/466.,h/540.)
 var ui=ThemeDB.fallback_font

 if not pause_menu:
  var dims=UI.MESA.get_size()
  var k=maxf(w/dims.x,h/dims.y)
  draw_texture_rect(UI.MESA,Rect2(Vector2(w-dims.x*k,0),dims*k),false)
  if w>h:
   # Copias fotográficas y carta, sin hornear el menú en el fondo.
   draw_set_transform(Vector2(w*.815,h*.47),.13+sin(elapsed*.28)*.003,Vector2.ONE*sc)
   UI.pieza(self,8,Rect2(-119,-119,238,238))
   draw_set_transform(Vector2(w*.707,h*.706),-.11,Vector2.ONE*sc)
   UI.pieza(self,7,Rect2(-144,-144,288,288))
   draw_set_transform(Vector2.ZERO)
 draw_texture_rect(tex,Rect2(Vector2.ZERO,size),false)
 var glitch=exp(-pow((fmod(elapsed,27.)-16.)*9.,2.))
 draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.015,.018,.1+glitch*.12))
 if pause_menu and w>=h:
  var r=minf(h*.222,w*.15)
  draw_set_transform(Vector2(w*.75,-4),sin(elapsed*.71)*.016,Vector2.ONE)
  UI.medalla(self,Vector2(0,2.68*r),r,g.hp if pause_menu else -1)
 draw_set_transform(Vector2(cx,cy),0,Vector2.ONE*sc)
 if pause_menu:
  draw_rect(Rect2(-w/sc,-h/sc,2*w/sc,2*h/sc),Color("04060840"))
  line_text("THE LAST PILGRIMAGE",0,-164,15,4,ASH)
  line_text(["Pausa","Cargar","","Salir","Guardar"][page],0,-70,67,2,INK)
  UI.regla(self,Vector2(0,-42),148)
  var status=message if message!="" else g.district.district(g.pos)
  if page==3:status="Se perderá el progreso sin guardar."
  line_text(status,0,192,18,1,INK)
 else:
  titulo()
 lista(cx,cy,sc,ui)

func titulo():
 var origin=Vector2(0,-205)
 for i in 8:
  var v=Vector2.UP.rotated(i*PI/4.)
  draw_line(origin+v*12,origin+v*(25 if i%2==0 else 17),RED,1.,true)
 draw_arc(origin,13,0,TAU,48,RED,1.,true)
 draw_arc(origin,9,-1.34,3.98,32,INK,1.,true)
 draw_line(origin+Vector2(0,-9),origin+Vector2(0,20),RED,1.,true)
 draw_line(origin+Vector2(-5,-3),origin+Vector2(5,-3),RED,1.,true)
 line_text("MOUNTAINS OF THE",0,-148,22,6,INK)
 line_text("DAMNED",0,-73,89,6,INK)
 # Pequeños desgastes fijos, sin ruido temporal sobre las letras.
 var rng=RandomNumberGenerator.new()
 rng.seed=1227
 for i in 540:
  draw_rect(Rect2(rng.randf_range(-191.,191.),rng.randf_range(-130.,-73.),rng.randf_range(.45,1.6),.85),Color(.04,.04,.04,.50))
 line_text("THE LAST PILGRIMAGE",0,-38,15,4,ASH)
 for side in [-1,1]:draw_line(Vector2(143*side,-43),Vector2(186*side,-43),RED)

func lista(cx,cy,sc,ui):
 var choices=opciones()
 var gap=22 if page==2 else 37
 var first=-3 if page==2 or pause_menu else 25
 rows.clear()
 if page==1 and saves.is_empty():line_text("No hay partidas guardadas",0,4,14,0,ASH,ui)
 for i in choices.size():
  var y=first+i*gap
  var c=INK if i==cursor else (Color("666560") if bloqueado(i) else ASH)
  var t=choices[i]
  var x=-158 if page==1 else -112
  if page==2 and i<prefs.v.size():
   t+="     ‹ "+prefs.OPTIONS[i][prefs.v[i]]+" ›"
   x=-153
  var pos=Vector2(x,y)
  rows.append(Rect2(Vector2(cx,cy)+(pos-Vector2(30,gap*.75))*sc,Vector2(370,gap)*sc))
  if cursor==i:
   UI.trazo(self,Rect2(x-43,y-gap*.82,355,gap*1.14))
   UI.rombo(self,pos+Vector2(-16,-7),4,INK)
  var big=page in [0,3,4]
  draw_string(SERIF if big else ui,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,26 if big else 15,c)
 if not pause_menu and page!=2:line_text("Eight centuries of faith. Eight centuries of lies.",0,231,16,1,ASH)
