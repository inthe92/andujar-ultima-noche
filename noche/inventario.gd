extends Control
const UI=preload("res://noche/interfaz.gd")
# El menú solo consulta la simulación. La selección usa el mismo canal que Q y 1–5.
const Arms=preload("res://noche/armas.gd")
const TEXT=UI.PAPER
const DIM=UI.ASH
const GOLD=UI.BRASS
const GREEN=UI.MOSS
const BLUE=UI.MOSS
var game
var phone=false
var portrait=false
var hit={}
var focus_id=0
var tab=0
var selected=0
const TABS=["Armas y munición","Objetos clave","Consumibles","Archivos"]

var zoom=1.
var centre=Vector2.ZERO
var drag=-2
var screen=Control.new()
var styles={}
var scale_map=1.
var location=Vector2.ZERO
var clock_text=""
var last_view=Vector2.ZERO
var refresh_at=0

var sonido=AudioStreamPlayer.new()
func sonar(metal=false):
 if not game.story_view or game.muted or DisplayServer.get_name()=="headless":return
 sonido.stream=preload("res://noche/medalla/plata.wav") if metal else preload("res://noche/medalla/papel.wav")
 sonido.volume_db=-20. if metal else -11.
 sonido.play()

func setup(owner_game):
 add_child(sonido)
 game=owner_game
 mouse_filter=MOUSE_FILTER_IGNORE
 screen.mouse_filter=MOUSE_FILTER_IGNORE
 screen.clip_contents=true
 screen.draw.connect(draw_streets)
 add_child(screen)
 game.hud.add_child(self)
 hide()

func layout():
 var view=game.hud.size
 portrait=view.y>view.x
 size=Vector2(486,864) if portrait else Vector2(960,540)
 scale=Vector2.ONE*minf(view.x/size.x,view.y/size.y)
 position=(view-size*scale)*.5
 var frame=mobile_rect()
 if not portrait and not game.touch:
  screen.position=frame.position+Vector2(11,10)
  screen.size=frame.size-Vector2(22,20)
 else:
  screen.position=frame.position+Vector2(0,31)
  screen.size=frame.size-Vector2(0,139)
 scale_map=minf((screen.size.x-28.)/168.,(screen.size.y-36.)/225.)*zoom

func sync():
 if not game.map:
  if visible:
   hide()
  return
 # El plano en solitario permanece estático mientras se consulta.
 var now=Time.get_ticks_msec()
 if phone and last_view==game.hud.size and now<refresh_at:return
 refresh_at=now+(125 if game.net else 1000)
 last_view=game.hud.size
 if phone:
  var t=Time.get_time_dict_from_system()
  clock_text="%02d:%02d"%[t.hour,t.minute]
 layout()
 location=game.district.xy(game.pos)
 screen.visible=phone
 queue_redraw()
 if phone:screen.queue_redraw()

func open(show_phone):
 sonar()
 if not visible:
  focus_id=game.selected_weapon()
  selected=0
  zoom=1.
  centre=game.district.BOUNDS.get_center()
  # Separar el inicio y el objetivo, que solo distan unos metros.
  if game.story_view and game.sim.rescue.act==1:
   zoom=3.25
   centre=game.district.xy(game.pos.lerp(game.sim.rescue.targets[0],.5))
  game.clear_input()
  game.map=true
  show()
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 refresh_at=0
 phone=show_phone
 drag=-2
 hit.clear()
 sync()

func close():
 game.clear_input()
 sync()
 if not game.touch:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func equip(i):
 if not game.arsenal&(1<<i):return
 focus_id=i
 if Arms.available(i,game.shells):
  game.select_weapon(i)
  close()

func pan(delta):
 var bounds=game.district.BOUNDS
 centre=(centre-delta/scale_map).clamp(bounds.position,bounds.end)
 screen.queue_redraw()

func magnify(factor):
 zoom=clampf(zoom*factor,1.,4.)
 if zoom==1.:centre=game.district.BOUNDS.get_center()
 layout()
 screen.queue_redraw()

func entries():
 var items=[]
 var m=game.sim.rescue
 if tab==1:
  items.append(["Móvil","Consultar mapa","Abre el plano de Andújar y localiza tu próximo destino.","phone"])
  if game.story_view:
   if m.step_id==m.CUADRO:
    items.append(["Fusible","Telefónica","Lucía me lo dio en Caldereros. Tengo que alcanzar el cuadro eléctrico.",""])
    if m.ladder==m.LLEVAR:items.append(["Escalera","Portátil","Puedo apoyarla en la fachada de Telefónica.",""])
   if m.llave():items.append(["Llaves","Agente Ruiz","Abren los maleteros. Las patrullas de Constitución y Ollerías llevan las bengalas.",""])
   var count_=m.count(m.found & ~m.launched)
   if count_>0:items.append(["Bengalas","%d / 2"%count_,"Señales de emergencia. Hay que encender las dos en la H de la azotea del Ayuntamiento.",""])
 elif tab==2:
  if game.story_view and m.botiquines>0:
   items.append(["Botiquín","× %d  ·  "%m.botiquines+("Usar" if game.hp<100 else "Salud completa"),"Recupera hasta 35 puntos de salud. Puedes llevar tres botiquines.","heal"])
  if not game.story_view and game.arsenal&4 and game.weapon.brush_spares>0:items.append(["Cabezal","× %d"%game.weapon.brush_spares,"Recambio para el cepillo. Se utiliza al recargar el arma.",""])
 elif tab==3 and game.story_view:
  for i in [1,2,0,3,4]:
   var record=m.ARCHIVOS[i]
   if m.step_id>=record[2]:
    var parts=record[0].split("  ·  ")
    items.append([parts[0].capitalize(),parts[1],record[1],""])
 return items

func choose(i):
 var list=entries()
 if i<0 or i>=list.size():return
 selected=i
 match list[i][3]:
  "phone":open(true)
  "heal":
   var p=game.sim.players[1]
   if p.hp>=100 or p.hp<=0:return
   p.hp=mini(100,p.hp+35)
   game.sim.rescue.botiquines-=1
   game.reflect()
   game.audio("recoge",-12.,.9)
   if game.portada and not game.previewing():game.portada.archivo.registrar(game.sim)
   selected=0
   hit.clear()
 queue_redraw()

func select_tab(index):
 if tab!=posmod(index,4):sonar()
 tab=posmod(index,4)
 selected=0
 hit.clear()
 queue_redraw()

func action(key):
 if key is int and key>=50:
  selected=key-50
  if tab!=0:choose(selected)
  else:
   focus_id=selected/2
   if selected%2==0:equip(focus_id)
   else:queue_redraw()
  return
 if key is int and key>=20:
  if key==40:choose(selected)
  elif key>=30:choose(key-30)
  else:select_tab(key-20)
  return
 match key:
  "close":close()
  "phone":open(true)
  "inventory":open(false)
  "+":magnify(1.45)
  "−":magnify(1./1.45)
  "locate":
   centre=location
   magnify(maxf(1.,2./zoom))
  _:equip(int(key)%10)

func handle(e):
 var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
 var map_key=key in [KEY_M,KEY_TAB]
 if key==KEY_N:return false
 var tap=e is InputEventScreenTouch and e.pressed and not e.canceled
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 if game.map and (key!=KEY_NONE or tap or click):queue_redraw()
 if not game.map:
  if tap:
   game.pad_input.layout(game.hud.size)
   if phone_rect().has_point(e.position):
    game.touch=true
    open(true)
    return true
   if game.pad_input.buttons.map.has_point(e.position):
    game.touch=true
    open(false)
    return true
  if key!=KEY_I and not map_key:return false
  open(map_key)
  return true
 if key in [KEY_ESCAPE,KEY_P] or (map_key and phone) or (key==KEY_I and not phone):
  close()
 elif key==KEY_I or map_key:open(map_key)
 elif phone:
  if key in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]:magnify(1.45)
  if key in [KEY_MINUS,KEY_KP_SUBTRACT]:magnify(1./1.45)
  if key==KEY_HOME:action("locate")
  if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]:
   pan(Vector2.RIGHT.rotated((e.keycode-KEY_LEFT)*PI*.5)*48.)
  if e is InputEventMouseButton and e.pressed:
   if e.button_index==MOUSE_BUTTON_WHEEL_UP:magnify(1.25)
   if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:magnify(.8)
  if e is InputEventScreenDrag and e.index==drag:pan(e.relative/scale)
  if e is InputEventMouseMotion and drag==-1:pan(e.relative/scale)
  if (e is InputEventScreenTouch and e.index==drag or e is InputEventMouseButton and drag==-1) and not e.pressed:drag=-2
 else:
  if key>=KEY_1 and key<=KEY_5:equip(key-KEY_1)
  if key in [KEY_LEFT,KEY_MINUS,KEY_RIGHT,KEY_EQUAL,KEY_Q,KEY_E]:
   select_tab(tab+(-1 if key in [KEY_LEFT,KEY_MINUS,KEY_Q] else 1))
   return true
  if tab!=0:
   if key in [KEY_UP,KEY_DOWN]:selected=posmod(selected+(1 if key==KEY_DOWN else -1),maxi(1,entries().size()))
   if key in [KEY_ENTER,KEY_SPACE]:choose(selected)
  elif key==KEY_ENTER:equip(focus_id)
  if tab==0 and key in [KEY_UP,KEY_DOWN]:
   if game.story_view:
    selected=posmod(selected+(1 if key==KEY_DOWN else -1),4 if game.arsenal&2 else 2)
    focus_id=selected/2
    return true
   for step in Arms.COUNT:
    focus_id=posmod(focus_id+(1 if key==KEY_DOWN else -1),Arms.COUNT)
    if game.arsenal&(1<<focus_id):break
 if e is InputEventMouseMotion and not phone:
  for id in hit:
   if id is int and hit[id].has_point((e.position-position)/scale):
    if id>=50:
     selected=id-50
     if tab==0:focus_id=selected/2
    if id<10:focus_id=id
    if id>=30 and id<40:selected=id-30
    queue_redraw()
 if tap or click:
  var p=(e.position-position)/scale
  for id in hit:
   if hit[id].has_point(p):
    action(id)
    return true
  if phone and screen.get_rect().has_point(p):drag=e.index if tap else -1
 return true

func box(r,c,radius=0):
 if radius==0:
  draw_rect(r,c)
  return
 var key=Vector2i(c.to_rgba32(),radius)
 if not styles.has(key):
  var style=StyleBoxFlat.new()
  style.bg_color=c
  style.set_corner_radius_all(radius)
  styles[key]=style
 draw_style_box(styles[key],r)

func label(s,x,y,px,c=TEXT,target=self):
 target.draw_string(game.hud_font,Vector2(x,y).round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func button(id,s,r,tint):
 hit[id]=r
 box(r,Color("1c2525"),2)
 draw_rect(r,UI.RULE,false,1.)
 var width=game.hud_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
 label(s,r.get_center().x-width*.5,r.get_center().y+5,14,tint)

const SERIF=preload("res://noche/tipos/cormorantgaramond.ttf")
const MONO=preload("res://noche/tipos/ibmplexmono.ttf")
const ALTAR=preload("res://noche/intro/07.webp")
const ART=preload("res://noche/equipo_inventario.png")
const TITLES=["Pistola","Escopeta","Desbrozadora","Vareador","Máuser 1893"]
const INFO=["Cargador   /   Reserva","Recámara   /   Reserva","Estado del cabezal","Carga de batería","Cargador   /   Reserva"]
const RULE=UI.RULE
const BONE=TEXT
func typeface(font,s,x,y,px,c=TEXT):
 draw_string(font,Vector2(x,y).round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func art(i,r):
 var src=Rect2(53,2,68,54) if i==0 else Rect2(0,i*56,160,56)
 var dims=src.size*minf(r.size.x/src.size.x,r.size.y/src.size.y)
 var dst=Rect2(-dims*.5,dims)
 draw_set_transform(r.get_center(),-.15 if r.size.x>100 else 0.)
 draw_texture_rect_region(ART,Rect2(dst.position+Vector2(3,4),dims),src,Color("000000aa"))
 draw_texture_rect_region(ART,dst,src)
 draw_set_transform(Vector2.ZERO)

func _draw():
 hit.clear()
 if phone:
  draw_mobile()
  return
 if game.story_view:
  maleta()
  return
 var x=24 if portrait else 46
 var end=size.x-x
 var bg=ALTAR.get_size()
 var dims=bg*maxf(size.x/bg.x,size.y/bg.y)
 draw_texture_rect(ALTAR,Rect2(Vector2.ZERO,dims),false,Color("526061"))
 box(Rect2(Vector2.ZERO,size),Color("080e10bb"))
 var a=game.weapon
 var ammo=[("%02d / %02d"%[a.mag,a.balas] if a.has("balas") else "%02d / ∞"%a.mag),"%02d / %02d"%[a.tube,maxi(0,game.shells-a.tube)],"%02d / 10"%a.brush_left,"%d %%"%int(a.shaker_battery),"%02d / %02d"%[a.rifle,a.reserve]]
 typeface(MONO,"P E R T E N E N C I A S",x+3,24,10,GOLD)
 typeface(SERIF,"Inventario",x,71,51,BONE)
 var back=Rect2(end-90,23,90,48)
 hit.close=back
 draw_rect(back.grow(-5),RULE,false,1.)
 typeface(MONO,"VOLVER",back.position.x+22,52,13,BONE)
 var hp=game.hp
 var tint=UI.salud(hp)
 var hx=x if portrait else 386
 var hy=115 if portrait else 44
 typeface(MONO,"ESTABLE" if hp>=65 else ("HERIDO" if hp>=30 else "CRÍTICO"),hx,hy,14,tint)
 typeface(MONO,"%d / 100"%hp,hx,hy+20,14,BONE)
 var wave=PackedVector2Array()
 var origin=Vector2(hx+88,hy+5)
 for i in 145:
  var t=fposmod(i-game.clock*(76. if hp>30 else 126.),96.)
  var v=sin(i*.18)*.9+5.*maxf(0.,1.-absf(t-19.)/5.)-7.*maxf(0.,1.-absf(t-34.)/3.)+22.*maxf(0.,1.-absf(t-39.)/4.)-13.*maxf(0.,1.-absf(t-45.)/4.)+6.*maxf(0.,1.-absf(t-62.)/9.)
  wave.append(origin+Vector2(i,-v))
 draw_polyline(wave,Color(tint,.16),5.)
 draw_polyline(wave,tint,1.4,true)
 draw_line(Vector2(x,89),Vector2(end,89),RULE)
 var ty=155 if portrait else 100
 var tw=(end-x)/(2 if portrait else 4)
 for i in 4:
  var rect=Rect2(x+(i%2 if portrait else i)*tw,ty+(floori(i/2.)*38 if portrait else 0),tw-3,36)
  hit[20+i]=rect
  box(rect,Color("363630c9") if tab==i else Color("10161888"))
  if tab==i:draw_line(rect.position+Vector2(0,35),rect.end,GOLD,1.4)
  draw_string(SERIF,rect.position+Vector2(0,25),TABS[i],HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,22,BONE if i==tab else DIM)
 var top=460 if portrait else 166
 var hero=Rect2(x,244,438,192) if portrait else Rect2(501,166,413,287)
 var fy=786 if portrait else 486
 typeface(MONO,game.sim.rescue.note() if game.story_view else game.district.district(game.pos),x,fy,13,GOLD)
 typeface(MONO,"← →   Sección     ↑ ↓   Selección     Intro   Aceptar" if not UI.mando else "LB / RB   Sección     A   Aceptar     B   Volver",x,fy+24,12,DIM)
 if not portrait:
  hit.phone=Rect2(735,470,180,44)
  draw_rect(hit.phone,RULE,false,1)
  UI.texto(self,("VISTA" if UI.mando else "M")+"  ·  MAPA",Vector2(825,497),14,GOLD)
 if tab!=0:
  var list=entries()
  if list.is_empty():
   typeface(SERIF,"Sin archivos" if tab==3 else "Sin consumibles",x,top+45,31,DIM)
   return
  selected=clampi(selected,0,list.size()-1)
  for i in list.size():
   var r=Rect2(x,top+i*58,438 if portrait else 418,55)
   hit[30+i]=r
   box(r,Color("473b30cd") if selected==i else Color("0d1415ac"))
   if selected==i:box(Rect2(x,r.position.y,3,55),UI.RUST)
   typeface(SERIF,list[i][0],x+18,r.position.y+35,25,BONE)
   draw_string(MONO,r.position+Vector2(177,33),list[i][1],HORIZONTAL_ALIGNMENT_RIGHT,r.size.x-195,13,GOLD)
  var item=list[selected]
  box(hero,Color("0b1214df"))
  UI.regla(self,Vector2(hero.get_center().x,hero.end.y-18),65)
  typeface(MONO,item[1].to_upper(),hero.position.x+22,hero.position.y+32,14,GOLD)
  draw_line(hero.position+Vector2(22,46),hero.position+Vector2(75,46),RULE,2)
  draw_multiline_string(ThemeDB.fallback_font,hero.position+Vector2(22,75),item[2],HORIZONTAL_ALIGNMENT_LEFT,hero.size.x-44,16 if portrait else 18,-1,BONE)
  if item[3]!="":hit[40]=hero
  return
 if game.arsenal==0:
  UI.regla(self,Vector2(size.x*.5,top+60),94)
  UI.texto(self,"Sin armas",Vector2(size.x*.5,top+116),38,DIM,SERIF)
  return
 typeface(MONO,"EQUIPO",x,top-9,12,GOLD)
 typeface(MONO,"CARGA / RESERVA",x+295,top-9,12,GOLD)
 var row=0
 for i in Arms.COUNT:
  if not game.arsenal&(1<<i):continue
  var r=Rect2(x,top+row*58,438 if portrait else 418,55)
  hit[i]=r
  var mid=r.get_center().y
  box(r,Color("473b30cd") if focus_id==i else Color("0d1415ac"))
  if i==focus_id:
   draw_rect(r,RULE,false,1)
   box(Rect2(x,r.position.y,3,55),UI.RUST)
  typeface(MONO,"%02d"%(i+1),x+14,mid+5,13,GOLD)
  art(i,Rect2(x+39,mid-22,68,43))
  typeface(SERIF,TITLES[i],x+119,mid+8,26,BONE)
  if game.selected_weapon()==i:
   draw_circle(Vector2(x+109,mid),3,GREEN)
  typeface(MONO,ammo[i],x+297,mid+6,17,TEXT)
  row+=1
 box(hero,Color("0b1214c0"))
 UI.regla(self,Vector2(hero.get_center().x,hero.position.y),95)
 var id=focus_id
 var left=hero.position.x+18
 var base=hero.end.y
 var preview=Rect2(hero.end.x-181,hero.position.y+18,166,122) if portrait else Rect2(hero.position.x+42,hero.position.y+8,hero.size.x-84,130)
 art(id,preview)
 draw_line(Vector2(left,base-116),Vector2(left+36,base-116),GOLD,2.)
 typeface(MONO,"EQUIPADA" if game.selected_weapon()==id else ("EQUIPAR" if Arms.available(id,game.shells) else "SIN CARTUCHOS"),left+47,base-111,13,GOLD)
 typeface(SERIF,TITLES[id],left,base-66,37 if portrait else 44,BONE)
 typeface(MONO,INFO[id],left,base-42,13,DIM)
 typeface(MONO,ammo[id],left,base-15,22,TEXT)
 hit[id+10]=hero

func mobile_rect():
 if not game.touch and not portrait:return Rect2(295,48,625,407)
 var frame=Rect2(66,46,333,664) if portrait else Rect2(81,36,205,410)
 frame.position+=Vector2(-position.x,position.y)/scale
 return frame

func draw_mobile():
 var frame=mobile_rect()
 if not portrait and not game.touch:
  draw_texture_rect(UI.MESA,Rect2(Vector2.ZERO,size),false,Color("999999"))
 # Carcasa independiente de la pantalla interactiva.
 var rim=9 if portrait else 6
 box(frame.grow(rim+3),Color("00000055"),23+rim)
 box(frame.grow(rim),Color("a59889"),20+rim)
 box(frame.grow(rim-1),Color("45434a"),19+rim)
 box(frame.grow(rim-2),Color("050609"),18+rim)
 if not portrait and not game.touch:
  atlas(frame)
  return
 var x=frame.position.x
 var y=frame.position.y
 var right=frame.end.x
 var bottom=frame.end.y
 var mid=frame.get_center().x
 box(frame,Color("101819"),20)
 label(clock_text,x+18,y+23,13)
 for i in 4:box(Rect2(right-65+i*4,y+19-i*2,3,4+i*2),TEXT,1)
 box(Rect2(right-41,y+12,21,11),DIM,3)
 box(Rect2(right-39,y+14,17,7),Color("9e8d73"),1)
 box(Rect2(right-38,y+15,13,5),TEXT,1)
 box(Rect2(right-19,y+15,2,5),DIM,1)
 for n in 2:
  var btn=screen.position+screen.size+Vector2(-24,38*n-75)
  hit["+" if n==0 else "−"]=Rect2(btn-Vector2(20,19),Vector2(40,38))
 var top=screen.position.y+screen.size.y
 box(Rect2(mid-17,top+5,34,3),Color("647586"),2)
 label("Objetivo" if game.story_view else "Andújar",x+12,top+29,19,TEXT)
 var street=game.district.district(game.pos).capitalize().replace(" De La "," de la ").replace(" De "," de ").replace("Plaza","Pza.").replace("Jardines","Jard.")
 if game.story_view:street=game.sim.rescue.NOTES[game.sim.rescue.step_id]
 label(street,x+12,top+47,13,GOLD if game.story_view else BLUE)
 var bx=right-48
 button("locate","",Rect2(bx,top+11,37,37),BLUE)
 var pin=Vector2(bx+18,top+29)
 draw_colored_polygon(PackedVector2Array([pin+Vector2(-11,0),pin+Vector2(10,-10),pin+Vector2(0,11),pin+Vector2(-2,2)]),BLUE)
 var w=(frame.size.x-26)*.5
 button("inventory","Inventario",Rect2(x+10,top+55,w,38),BLUE)
 button("close","Cerrar",Rect2(mid+3,top+55,w,38),TEXT)
 box(Rect2(mid-40,bottom-10,80,3),TEXT,2)
 if not game.touch and not portrait:
  var hint="Arrastrar  Mover     Rueda  Zoom     Inicio  Centrar     M / Esc  Cerrar"
  var width=MONO.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
  box(Rect2(mid-width*.5-14,501,width+28,31),Color("08101fe6"),8)
  typeface(MONO,hint,mid-width*.5,521,13,TEXT)

func atlas(frame):
 box(frame,UI.INK,16)
 var x=34
 typeface(MONO,"A N D Ú J A R",x,69,13,GOLD)
 typeface(SERIF,"Mapa",x,130,68)
 UI.trazo(self,Rect2(x,139,145,7))
 typeface(MONO,"O B J E T I V O" if game.story_view else "UBICACIÓN",x,187,13,Color("e17b61"))
 var titulo=game.sim.rescue.objetivo(game.weapon) if game.story_view else game.district.district(game.pos)
 draw_multiline_string(SERIF,Vector2(x,222),titulo,HORIZONTAL_ALIGNMENT_LEFT,238,25,3,TEXT)
 UI.medalla(self,Vector2(109,386),55,-1,false)
 button("locate","Centrar",Rect2(184,359,88,37),GOLD)
 button("inventory","Inventario",Rect2(x,466,118,36),TEXT)
 button("close","Cerrar",Rect2(x+126,466,98,36),TEXT)
 for n in 2:
  var btn=screen.position+screen.size+Vector2(-24,38*n-75)
  hit["+" if n==0 else "−"]=Rect2(btn-Vector2(20,19),Vector2(40,38))
 var hint="Cruceta   Mover       LB / RB   Zoom       Y   Inventario       B   Cerrar" if UI.mando else "Arrastrar   Mover      Rueda   Zoom      Inicio   Centrar      M / Esc   Cerrar"
 UI.texto(self,hint,Vector2(605,498),11,DIM)

func draw_streets():
 var l=game.district
 var mid=screen.size*.5
 var tr=Transform2D(0.,mid-centre*scale_map).scaled_local(Vector2.ONE*scale_map)
 screen.draw_rect(Rect2(Vector2.ZERO,screen.size),Color("9e8d73"))
 for i in range(-int(screen.size.y),int(screen.size.x),6):
  screen.draw_line(Vector2(i,0),Vector2(i+screen.size.y,screen.size.y),Color("49372552"),1.)
 for line in l.edges:
  if line[3]=="corte":continue
  var start=tr*l.xy(line[0])
  var end=tr*l.xy(line[1])
  var normal=(end-start).normalized().orthogonal()*scale_map*11.
  if l.inside(tr.affine_inverse()*((start+end)*.5+normal*.15)):normal=-normal
  var quad=PackedVector2Array([start,end,end+normal,start+normal,start])
  screen.draw_colored_polygon(quad,Color("847862"))
  screen.draw_polyline(quad,Color("534a3b"),1.)
 for r in l.rings.size():
  var ring=tr*l.rings[r]
  screen.draw_colored_polygon(ring,Color("deceab") if r==0 else Color("9e8d73"))
  ring.append(ring[0])
  screen.draw_polyline(ring,Color("504538"),1.4,true)
 for tree in l.trees:screen.draw_circle(tr*l.xy(tree[0]),scale_map*2.,Color("827658"))
 for cut in l.cuts:screen.draw_line(tr*cut[0],tr*cut[1],Color("c05848"),3.)
 var ollerias=[37,-41,"Ollerías",.79] if game.story_view and game.sim.rescue.act==1 else [9,-68,"Ollerías",.79]
 for info in [ollerias,[96,6,"Caldereros",-1.1],[53,-38,"Juego Pelotas",-1.07],[-6,15,"Constitución",-.79],[40,29,"Hoyo",.76],[37,62,"Valenciana",-1.05],[50,89,"Truco",.4],[-44,51,"Correos",-.95],[-37,82,"Pza. de España",-1.43],[3,105,"San Miguel",0],[-38,132,"Ayuntamiento",0]]:
  var pt=tr*Vector2(info[0],info[1])
  if info[2]=="Juego Pelotas":pt+=Vector2(24,12)
  if info[2]=="Constitución":pt+=Vector2(-13,-13)
  if info[2]=="Ayuntamiento":pt.y-=10
  if info[2] in ["Correos","Juego Pelotas"] and scale_map<1.6:continue
  var px=clampi(int(scale_map*6.),11,16)
  var width=game.hud_font.get_string_size(info[2],HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
  screen.draw_set_transform(pt,info[3])
  screen.draw_string_outline(game.hud_font,Vector2(-width*.5,4),info[2],HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color("e4d4b8"))
  label(info[2],-width*.5,4,px,Color("271f18"),screen)
 screen.draw_set_transform(Vector2.ZERO)
 for id in game.sim.players:
  if id!=game.me:screen.draw_circle(tr*l.xy(game.sim.players[id].p),5,BLUE)
 if game.story_view:
  var story=game.sim.rescue
  var player=game.sim.players[1]
  var start_id=l.nodes.get_closest_point(player.p)
  for point in story.destinations(player):
   var marker=tr*l.xy(point)
   if not player.elevated:
    var path=PackedVector2Array()
    for v in l.nodes.get_point_path(start_id,l.nodes.get_closest_point(point)):path.append(tr*l.xy(v))
    if path.size()>1:screen.draw_polyline(path,Color("8c2b21ff"),2.4,true)
   screen.draw_arc(marker,12,0,TAU,32,Color("84291f"),2.,true)
   UI.rombo(screen,marker,7,Color("84291f"))
   UI.rombo(screen,marker,3,UI.INK)
 var here=tr*location
 var dir=Vector2.UP.rotated(game.yaw)
 screen.draw_circle(here,21,Color("a7c7b231"))
 screen.draw_colored_polygon(PackedVector2Array([here,here+dir.rotated(-.45)*31,here+dir.rotated(.45)*31]),Color("adf3d9aa"))
 screen.draw_circle(here,9,Color.WHITE)
 screen.draw_colored_polygon(PackedVector2Array([here+dir*11,here-dir*6+dir.orthogonal()*6,here-dir*6-dir.orthogonal()*6]),UI.INK)
 var adjust=Vector2(screen.size.x-24,screen.size.y-56)
 for n in 2:
  var id="+" if n==0 else "−"
  var centre_btn=adjust+Vector2(0,38*n-19)

  screen.draw_circle(centre_btn,18,Color("0c1415f5"))
  screen.draw_line(centre_btn-Vector2(7,0),centre_btn+Vector2(7,0),BLUE,2)
  if n==0:screen.draw_line(centre_btn-Vector2(0,7),centre_btn+Vector2(0,7),BLUE,2)
 var north=Vector2(screen.size.x-24,26)
 screen.draw_circle(north,21,Color("101819"))
 label("N",north.x-5,north.y+12,14,TEXT,screen)
 screen.draw_colored_polygon(PackedVector2Array([north+Vector2(0,-16),north+Vector2(-6,-4),north+Vector2(6,-4)]),Color("cb6455"))
 var meters=5 if scale_map>9 else (10 if scale_map>4 else 25)
 screen.draw_line(Vector2(15,35),Vector2(15+meters*scale_map,35),TEXT,2)
 label("%d m"%meters,15,28,12,TEXT,screen)

func phone_rect():
 return Rect2(game.pad_input.buttons.map.end.x+2,9,55,54)

func draw_touch():
 var pad=game.pad_input
 pad.layout(game.hud.size)
 var hud=game.hud
 var white=Color(.97,.96,.89,.64)
 var mobile=phone_rect().get_center()
 hud.draw_circle(mobile,24,Color("10131666"))
 hud.draw_rect(Rect2(mobile-Vector2(8,13),Vector2(16,26)),white,false,2)
 hud.draw_line(mobile+Vector2(-3,9),mobile+Vector2(3,9),white,2)
 for id in ["map","pause","reload"]:
  if id=="reload" and game.arsenal==0:continue
  var at=pad.buttons[id].get_center()
  hud.draw_circle(at,24,Color("10131666"))
  if id=="map":
   hud.draw_rect(Rect2(at-Vector2(12,9),Vector2(24,18)),white,false,2)
   hud.draw_rect(Rect2(at-Vector2(5,13),Vector2(10,4)),white,false,2)
   hud.draw_line(at-Vector2(11,2),at+Vector2(11,-2),white,2)
  elif id=="pause":
   for i in [-5,5]:hud.draw_line(at+Vector2(i,-8),at+Vector2(i,8),white,3)
  else:
   hud.draw_arc(at,11,-PI*.4,PI*1.25,24,white,2)
   hud.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-14),at+Vector2(10,-11),at+Vector2(3,-5)]),white)
 for id in ["fire","jump","move"]:
  if id=="fire" and game.arsenal==0:continue
  var p=pad.origin if id=="move" and pad.move_id!=-1 else pad.centers[id]
  var r=pad.radii[id]
  hud.draw_circle(p,r,Color("11182045"))
  hud.draw_arc(p,r,0,TAU,40,GOLD if id=="move" and pad.sprinting() else Color("ebe7dc61"),1.5)
  if id=="move":hud.draw_circle(p+pad.stick*r*.71,r*.38,Color("ebe7dc60"))
  elif id=="fire":
   hud.draw_arc(p,12,0,TAU,20,white,2)
   hud.draw_circle(p,3,white)
  else:hud.draw_polyline(PackedVector2Array([p+Vector2(-12,5),p+Vector2(0,-7),p+Vector2(12,5)]),white,2)

func maleta():
 draw_texture_rect(UI.MESA,Rect2(Vector2.ZERO,size),false)
 var end=size.x-32
 var p=game.weapon
 var props={"Móvil":2,"Fusible":3,"Escalera":4,"Llaves":1,"Bengalas":5,"Botiquín":0}
 var list=entries()
 var data=[]
 if tab==0:
  if game.arsenal&1:
   data.append(["Pistola de servicio",9,"%02d"%p.mag,0])
   data.append(["Balas de 9 mm",11,"%02d"%p.balas,0])
  if game.arsenal&2:
   data.append(["Escopeta",10,"%02d"%p.tube,1])
   data.append(["Cartuchos",12,"%02d"%maxi(0,game.shells-p.tube),1])
 else:
  for i in list.size():
   var entry=list[i]
   data.append([entry[0],props.get(entry[0],[7,8,6][i%3]),"",i])
 typeface(SERIF,"Inventario",29,66,68)
 hit.close=Rect2(end-86,23,86,33)
 box(hit.close,UI.INK)
 typeface(MONO,"VOLVER",end-66,44,12,TEXT)
 var x=32
 for i in 4:
  var y=83+((i/2)*35 if portrait else 0)
  if portrait:x=32+(i%2)*212
  var w=206 if portrait else [194,165,164,108][i]
  var rect=Rect2(x,y-6,w,33)
  hit[20+i]=rect
  if i==tab:UI.trazo(self,Rect2(x,y+17,w-21,8))
  UI.texto(self,TABS[i].to_upper(),Vector2(x+(w-22)*.5,y+11),14,TEXT if i==tab else DIM)
  x+=w
 var top=162 if portrait else 137
 var left=32 if portrait else 390
 var wide=422 if portrait else 538
 var offset=328 if portrait else 0
 if tab==0:
  if focus_id>1 or not game.arsenal&(1<<focus_id):focus_id=0
  selected=clampi(selected,0,maxi(0,data.size()-1))
  if data.size() and data[selected][3]!=focus_id:selected=focus_id*2
 if data.is_empty():
  typeface(SERIF,["Sin armas","","Sin consumibles","Sin archivos"][tab],32,top+45,30,DIM)
 else:
  selected=clampi(selected,0,data.size()-1)
  for i in data.size():
   var row=data[i]
   var r=Rect2(30,top+i*40,331,38)
   hit[50+i]=r
   if i==selected:
    UI.trazo(self,r.grow(6))
    UI.rombo(self,r.position+Vector2(5,21),4,TEXT)
   UI.pieza(self,row[1],Rect2(r.position+Vector2(17,4),Vector2(60,33)))
   typeface(SERIF,row[0],115,r.position.y+28,22,TEXT if i==selected else DIM)
   typeface(MONO,row[2],318,r.position.y+26,15,TEXT)
   draw_line(Vector2(36,r.end.y),r.end,RULE)
  var item=data[selected]
  if tab==0:
   var hero=Rect2(left,117+offset,wide,240)
   hit[10+focus_id]=hero
   draw_set_transform(hero.get_center(),.115)
   UI.pieza(self,item[1],Rect2(-hero.size*.5,hero.size))
   draw_set_transform(Vector2.ZERO)
   var status="EQUIPADA" if focus_id==game.selected_weapon() else "EQUIPAR"
   if selected%2:status="RESERVA"
   elif focus_id==1 and not game.shells:status="SIN CARTUCHOS"
   typeface(MONO,status,left,390+offset,14,Color("ef705b"))
   typeface(SERIF,item[0],left,441+offset,45,TEXT)
   var ammo="9 mm     /     %02d + %02d"%[p.mag,p.balas] if focus_id==0 else "Calibre 12     /     %02d + %02d"%[p.tube,maxi(0,game.shells-p.tube)]
   typeface(MONO,ammo,left,468+offset,16,TEXT)
  else:
   var item_info=list[selected]
   var content=Rect2(left,113+offset,wide,355)
   if item_info[3]!="":hit[40]=content
   UI.pieza(self,item[1],Rect2(left+60,113+offset,wide-120,151))
   box(Rect2(left,272+offset,wide,192),Color("060709bc"))
   typeface(MONO,item_info[1],left+13,300+offset,14,GOLD)
   draw_multiline_string(SERIF,Vector2(left+13,333+offset),item_info[2],HORIZONTAL_ALIGNMENT_LEFT,wide-26,20,6,TEXT)
 var center=Vector2(106,424)
 draw_set_transform(center,-.36)
 UI.medalla(self,Vector2.ZERO,48,game.hp,false)
 draw_set_transform(Vector2.ZERO)
 typeface(SERIF,str(game.hp),177,423,34,TEXT)
 typeface(SERIF,"Estable" if game.hp>=65 else ("Herido" if game.hp>=30 else "Crítico"),177,449,23,UI.salud(game.hp))
 var bottom=size.y-46
 draw_line(Vector2(32,bottom),Vector2(end,bottom),RULE)
 typeface(MONO,("LB RB  Sección    A  Aceptar" if UI.mando else "Q E  Sección    Intro  Aceptar"),32,bottom+26,12,TEXT)
 hit.phone=Rect2(end-94,bottom,94,42)
 typeface(MONO,"VISTA  Mapa" if UI.mando else "M   Mapa",end-87,bottom+26,12,TEXT)
