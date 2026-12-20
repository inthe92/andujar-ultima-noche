extends RefCounted
# Interfaz contextual. El diario y el teléfono siguen siendo los únicos menús permanentes.
const M=preload("res://noche/historia.gd")
const PAPER=Color("f1e9d8")
const GOLD=Color("efc07a")
const INK=Color("091019ed")
const TEAL=Color("97d5ce")

func action_rect(size):
 var w=minf(size.x*.55,256.)
 return Rect2((size.x-w)*.5,size.y*.64,w,49.)

func key_rect(size,n):
 var w=minf(size.x*.164,65.)
 var h=minf(size.y*.136,57.)
 return Rect2(size.x*.5+(n%5-2.5)*w+2,size.y*.46+floor(n/5.)*h,w-4,h-4)

func breaker_rect(size,n):
 var w=minf(size.x*.25,102.)
 return Rect2(size.x*.5+(n-2.5)*w+3,size.y*.5,w-6,64.)

func handle(g,e):
 var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
 var tap=e is InputEventScreenTouch and e.pressed and not e.canceled
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 var use=key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]
 var m=g.sim.rescue
 if g.state in ["dead","won"]:
  if use or tap or click or key==KEY_R:
   if g.state=="won":
    if g.clock-g.ending_at<3.:return true
    g.start_over()
   else:
    g.retry_mission()
    var p=g.sim.players[1]
    g.yaw=p.dir.x
    g.pitch=p.dir.y
    g.next_gun=p.gun
   g.begin()
  return true
 if g.state!="play":return false
 if m.entrance>0.:return true
 if m.puzzle:
  if key==KEY_ESCAPE:
   m.puzzle=false
  elif key>=KEY_0 and key<=KEY_9:m.enter_digit(key-KEY_0)
  elif key>=KEY_KP_0 and key<=KEY_KP_9:m.enter_digit(key-KEY_KP_0)
  elif tap or click:
   var selected=false
   var panel_power=m.step_id==M.CUADRO
   for n in ([1,2,3] if panel_power else range(10)):
    var target=breaker_rect(g.hud.size,n) if panel_power else key_rect(g.hud.size,n)
    if target.has_point(e.position):
     m.enter_digit(n)
     selected=true
     break
   if not selected:m.puzzle=false
  if not m.puzzle and not g.touch and not g.automatic:
   if OS.has_feature("web"):JavaScriptBridge.eval("window.andujarMenu=false")
   else:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  return true
 if m.reading:
  if use or key in [KEY_ESCAPE,KEY_SPACE] or tap or click:m.use(g.sim)
  return true
 if (use or (tap and action_rect(g.hud.size).has_point(e.position))) and m.prompt(g.sim)!="":
  if tap:g.touch=true
  g.clear_input()
  m.use(g.sim)
  if m.puzzle and not g.touch and not g.automatic:
   if OS.has_feature("web"):JavaScriptBridge.eval("window.andujarMenu=true;if(document.pointerLockElement)document.exitPointerLock()")
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  g.reflect()
  return true
 return false

func panel(g,rect):
 g.hud.draw_rect(rect,INK)
 g.hud.draw_rect(rect,Color("897458"),false,1.)
 g.hud.draw_rect(Rect2(rect.position.x,rect.position.y,3,rect.size.y),GOLD)

func fit(g,line,x,y,px,limit,tint):
 var width=g.hud_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
 g.txt(line,x,y,mini(px,int(px*limit/maxf(width,1.))),tint)

func talk(g,m,size):
 var width=minf(size.x-32.,610.)
 var px=clampi(int(size.x/26),16,21)
 var rows=PackedStringArray()
 var line=""
 for word in m.text.split(" "):
  var value=word if line=="" else line+" "+word
  if g.hud_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width-36:
   rows.append(line)
   line=word
  else:line=value
 rows.append(line)
 var h=89.+rows.size()*(px+5)
 var y=minf(size.y*.55,size.y-h-18.)
 var x=size.x*.5
 panel(g,Rect2(x-width*.5,y,width,h))
 fit(g,m.voice,x,y+26,15,width-32,GOLD)
 for i in rows.size():g.txt(rows[i],x,y+56+i*(px+5),px,PAPER)
 g.txt("Toca para continuar" if g.touch else "E   ·   Continuar",x,y+h-15,14,TEAL)

func power(g,m,size):
 var mid=size*.5
 var width=minf(445.,size.x-28.)
 panel(g,Rect2(mid.x-width*.5,mid.y-113,width,222))
 fit(g,"CONSTITUCIÓN   /   ALIMENTACIÓN",mid.x,mid.y-84,16,width-32,GOLD)
 fit(g,"Enciende solo los dos pilotos exteriores.",mid.x,mid.y-51,18,width-32,PAPER)
 fit(g,"Cada interruptor cambia también los contiguos.",mid.x,mid.y-25,15,width-32,TEAL)
 for i in [1,2,3]:
  var r=breaker_rect(size,i)
  var on=m.circuits&(1<<(i-1))
  g.hud.draw_rect(r,Color("224840" if on else "29303a"))
  g.hud.draw_circle(r.get_center()-Vector2(0,14),6.,TEAL if on else Color("10151d"))
  g.txt(str(i),r.get_center().x,r.get_center().y+19,19,PAPER)
 g.txt("Toca fuera para volver" if g.touch else "1 – 3   ·   Esc para volver",mid.x,mid.y+91,14,GOLD)

func keypad(g,m,size):
 var mid=size.x*.5
 var y=size.y*.46
 var start=key_rect(size,0)
 var end=key_rect(size,9)
 var width=end.end.x-start.position.x+22.
 panel(g,Rect2(mid-width*.5,y-94,width,end.end.y-y+141))
 fit(g,"TRUCO   /   CIERRE ELÉCTRICO",mid,y-68,15,width-18,GOLD)
 g.txt(m.digits.rpad(3,"_"),mid,y-34,26,PAPER)
 g.txt("Código incorrecto" if m.error else "Últimas tres cifras de la hora",mid,y-12,13,TEAL)
 for n in 10:
  var btn=key_rect(size,n)
  g.hud.draw_rect(btn,Color("26343d"))
  g.txt(str(n),btn.get_center().x,btn.get_center().y+7,20,PAPER)
 g.txt("Toca fuera para volver" if g.touch else "Esc   ·   Volver",mid,end.end.y+26,13,GOLD)

func paint(g):
 var m=g.sim.rescue
 var size=g.hud.size
 var x=size.x*.5
 if m.puzzle:
  if m.step_id==M.CUADRO:power(g,m,size)
  else:keypad(g,m,size)
  return
 if m.reading:
  talk(g,m,size)
  return
 var prompt=m.prompt(g.sim)
 if m.step_id==M.SUBIR and g.pos.distance_to(m.Roof.BASE)<4.:
  fit(g,"Acércate de frente y avanza para subir",x,size.y*.6,16,size.x*.85,GOLD)
 if prompt!="":
  var r=action_rect(size)
  panel(g,r)
  fit(g,("" if g.touch else "E   ·   ")+prompt,x,r.get_center().y+6,17,r.size.x-12,GOLD)
 if m.step_id==M.RESISTIR:
  var sec=ceili(m.evacuation)
  var y=89. if g.touch else 29.
  g.txt("EVACUACIÓN    %02d:%02d"%[sec/60,sec%60],x,y,17,GOLD)
  var w=minf(340.,size.x*.62)
  g.bar(x-w*.5,y+10,w,4,INK)
  g.bar(x-w*.5,y+10,w*maxf(0.,m.boss.life)/m.peak,4,Color("c14a42"))
  if m.warning>0. and g.pos.distance_to(m.venom)<2.7:g.txt("VENENO   ·   MUÉVETE",x,y+39,16,Color("ceef8c"))
  return
 if m.step_id==M.VOCES and m.elapsed_act<2.1:
  fit(g,"La música sigue sonando… ¿Y la gente?",x,size.y*.72,19,size.x*.9,PAPER)
  return
 if m.banner<=0 and m.step_id!=M.SALIR:return
 var top=77. if g.touch else 22.
 var w=minf(size.x-28.,520.)
 var label="MISIÓN %d   /   %s"%[m.act,m.TITLES[m.act-1].to_upper()]
 var hint=m.OBJECTIVES[m.step_id]
 if m.step_id==M.COCHES:hint+="  ·  %d/2"%m.count(m.found)
 var intro=m.step_id==M.FIESTA
 panel(g,Rect2(x-w*.5,top,w,89 if intro else 67))
 fit(g,label,x,top+24,15,w-22,GOLD)
 fit(g,hint,x,top+50,20,w-22,PAPER)
 if intro:fit(g,"Consulta la ruta en el móvil" if g.touch else "Tab   ·   Ruta en el móvil      I   ·   Inventario",x,top+73,14,w-22,TEAL)

func ending(g):
 var m=g.sim.rescue
 var win=g.state=="won"
 var size=g.hud.size
 var age=g.clock-g.ending_at
 var mid=size*.5
 g.bar(0,0,size.x,size.y,Color(0.018,.027,.039,smoothstep(0.,1.6,age) if win else .84))
 if win and age<1.6:return
 g.txt("ANDÚJAR    /    ÚLTIMA NOCHE",mid.x,mid.y-82,15,GOLD)
 fit(g,"Evacuación completada" if win else "Has muerto",mid.x,mid.y-30,31,size.x-26,PAPER)
 if win:
  g.txt("4 testimonios   ·   2 bengalas   ·   %d bajas"%m.kills,mid.x,mid.y+13,16,TEAL)
  g.txt("%02d min %02d s   ·   %d reintentos"%[int(m.elapsed)/60,int(m.elapsed)%60,m.retries],mid.x,mid.y+43,15,PAPER)
  if age<3.:return
 else:fit(g,m.TITLES[m.act-1],mid.x,mid.y+14,21,size.x-20,PAPER)
 var retry="Nueva partida" if win else "Reintentar desde el último control"
 fit(g,("Toca   ·   " if g.touch else "Enter   ·   ")+retry,mid.x,mid.y+93,16,size.x-28,GOLD)
