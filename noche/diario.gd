extends RefCounted
const UI=preload("res://noche/interfaz.gd")
# Interfaz contextual. El diario y el teléfono siguen siendo los únicos menús permanentes.
const M=preload("res://noche/historia.gd")
const PAPER=UI.PAPER
const GOLD=UI.BRASS
const INK=UI.INK
const TEAL=UI.MOSS

func action_rect(size):
 var w=minf(size.x*.55,256.)
 return Rect2((size.x-w)*.5,size.y*.64,w,49.)

func key_rect(size,n):
 var w=minf(size.x*.164,65.)
 var h=minf(size.y*.136,57.)
 return Rect2(size.x*.5+(n%5-2.5)*w+2,size.y*.46+floor(n/5.)*h,w-4,h-4)

func breaker_rect(size,n):
 var tile=floorf(minf(84.,minf((size.y-177.)/3.,(size.x-162.)/3.)))
 return Rect2((size*.5+Vector2(((n-1)%3-1.5)*tile,((n-1)/3-1.5)*tile+8)).round(),Vector2.ONE*tile)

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
   if panel_power and m.climb<1.:return true
   for n in (range(1,10) if panel_power else range(10)):
    var target=breaker_rect(g.hud.size,n) if panel_power else key_rect(g.hud.size,n)
    if target.has_point(e.position):
     m.enter_digit(n)
     selected=true
     break
   if not selected and (not panel_power or exit_rect(g.hud.size).has_point(e.position)):m.puzzle=false
  if not m.puzzle and not g.touch and not g.automatic:
   Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  return true
 if m.reading:
  if use or key in [KEY_ESCAPE,KEY_SPACE] or tap or click:
   var entrega=m.step_id==M.RELOJ and m.voice==M.ARCHIVOS[1][0]
   m.use(g.sim)
   if entrega:
    g.cajas.amount=16
    g.cajas.show_item(5)
  return true
 if (use or (tap and action_rect(g.hud.size).has_point(e.position))) and m.prompt(g.sim)!="":
  if tap:g.touch=true
  g.clear_input()
  var before=m.found
  var sin_arma=g.sim.players[1].owned==0
  m.use(g.sim)
  if sin_arma and g.sim.players[1].owned==1:
   g.cajas.amount=M.CARGA_INICIAL
   g.cajas.show_item(4)
   g.audio("recoge",-12.,.82)
   if g.portada and not g.previewing():g.portada.archivo.registrar(g.sim)
  if before!=m.found:
   g.cajas.amount=1
   g.cajas.show_item(3)
   g.audio("recoge",-12.,.82)
  if m.puzzle and not g.touch and not g.automatic:
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  g.reflect()
  return true
 return false

func panel(g,rect):
 g.hud.draw_rect(rect,INK)
 for y in [rect.position.y,rect.end.y]:
  g.hud.draw_line(Vector2(rect.position.x,y),Vector2(rect.end.x,y),UI.RULE)
 UI.rombo(g.hud,Vector2(rect.get_center().x,rect.position.y),3,GOLD)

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
 g.txt("Toca para continuar" if g.touch else ("A" if UI.mando else "E")+"   ·   Continuar",x,y+h-15,14,TEAL)

func exit_rect(size):
 var y=breaker_rect(size,9).end.y+12
 return Rect2(size.x*.5-88,y,176,42)

func power(g,m,size):
 if m.climb<1.:return
 var first=breaker_rect(size,1)
 var top=first.position.y
 var x=size.x*.5
 var width=minf(size.x-18.,442.)
 var close=exit_rect(size)
 panel(g,Rect2(x-width*.5,top-83,width,close.end.y-top+117))
 fit(g,"TELEFÓNICA   /   LÍNEA  03",x,top-54,17,width-24,GOLD)
 fit(g,"Gira los cables para dar corriente a Truco",x,top-25,17,width-20,PAPER)
 for n in range(1,10):
  var r=breaker_rect(size,n)
  var c=r.get_center()
  var on=m.live&(1<<(n-1))
  var copper=Color("f7be60") if on else Color("9ba9ad")
  g.hud.draw_rect(r.grow(-1),Color("504234") if on else Color("23323a"))
  g.hud.draw_rect(r.grow(-3),Color("9e774f") if on else Color("485359"),false,1)
  for d in 4:
   if not (m.wires[n-1]&(1<<d)):continue
   var dir=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][d]
   var tip=c+dir*r.size.x*.5
   g.hud.draw_line(c,tip,Color("10181e"),14)
   g.hud.draw_line(c,tip,copper,8)
   g.hud.draw_line(c,tip,Color("fff2ab") if on else Color("556570"),3)
  g.bar(c.x-8,c.y-8,16,16,Color("151d23"))
  g.bar(c.x-5,c.y-5,10,10,copper)
  g.bar(c.x-3,c.y-1,6,2,INK)
  if g.portada and g.portada.pad.num==n:g.hud.draw_rect(r,GOLD,false,2.)
  g.txt(str(n),r.position.x+12,r.position.y+18,13,PAPER)
 for side in [-1,1]:
  var pin=breaker_rect(size,5).get_center()+Vector2(side*first.size.x*1.5,0)
  var color=GOLD if side<0 else TEAL
  g.hud.draw_line(pin,pin+Vector2(side*23,0),color,7)
  g.txt("RED" if side<0 else "TRUCO",pin.x+side*35,pin.y-16,13,color)
 g.hud.draw_rect(close,Color("283d47"))
 g.txt("Bajar" if g.touch else "Esc   ·   Bajar",x,close.position.y+27,16,PAPER)
 if not g.touch:g.txt("Pulsa 1–9 para girar una pieza",x,close.end.y+21,13,TEAL)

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
  if g.portada and g.portada.pad.num==n:g.hud.draw_rect(btn,GOLD,false,2.)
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
 if g.cajas.showing>=0:return
 UI.estado(g)
 var prompt=m.prompt(g.sim)
 if m.step_id==M.SUBIR and g.pos.distance_to(m.Roof.BASE)<4.:
  fit(g,"Acércate de frente y avanza para subir",x,size.y*.6,16,size.x*.85,GOLD)
 if prompt!="":
  UI.tecla(g)
  if not prompt.begins_with("Recoger") and not prompt.begins_with("Coger"):
   fit(g,prompt,x,action_rect(size).get_center().y+clampf(size.y/720.,.88,1.8)*43,15,size.x*.8,PAPER)
 if m.step_id==M.RESISTIR:
  var sec=ceili(m.evacuation)
  var y=89. if g.touch else 29.
  g.txt("EVACUACIÓN    %02d:%02d"%[sec/60,sec%60],x,y,17,GOLD)
  var w=minf(340.,size.x*.62)
  g.bar(x-w*.5,y+10,w,4,INK)
  g.bar(x-w*.5,y+10,w*maxf(0.,m.boss.life)/m.peak,4,Color("c14a42"))
  if m.warning>0. and g.pos.distance_to(m.venom)<2.7:g.txt("VENENO   ·   MUÉVETE",x,y+39,16,Color("ceef8c"))
  return
 if m.step_id==M.VOCES and m.elapsed_act<M.FIN_FRASE and prompt.is_empty():
  fit(g,"La música sigue sonando… ¿Y la gente?",x,size.y*.72,19,size.x*.9,PAPER)
  return
 if m.step_id==M.VOCES and m.elapsed<m.aviso_hasta and prompt.is_empty():
  fit(g,m.aviso,x,size.y*.72,19,size.x*.92,PAPER)
  return
 if m.banner<=0 and m.step_id!=M.SALIR:return
 var top=77. if g.touch else 22.
 var w=minf(size.x-28.,520.)
 var label="O B J E T I V O"
 var hint=m.objetivo(g.sim.players[1])
 var intro=m.step_id==M.FIESTA
 UI.texto(g.hud,label,Vector2(x,top+20),13,GOLD)
 UI.trazo(g.hud,Rect2(x-54,top+22,108,6))
 var px=minf(26.,(size.x-32.)*26./UI.SERIF.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x)
 UI.texto(g.hud,hint,Vector2(x,top+54),int(px),PAPER,UI.SERIF)
 if intro:fit(g,"Consulta la ruta en el móvil" if g.touch else ("Vista   ·   Mapa       Y   ·   Inventario" if UI.mando else "M   ·   Mapa       I   ·   Inventario"),x,top+73,14,w-22,TEAL)

func ending(g):
 var m=g.sim.rescue
 var win=g.state=="won"
 var size=g.hud.size
 var age=g.clock-g.ending_at
 var mid=size*.5
 g.bar(0,0,size.x,size.y,Color(0.018,.027,.039,smoothstep(0.,1.6,age) if win else .84))
 if win and age<1.6:return
 g.txt("MOUNTAINS OF THE DAMNED",mid.x,mid.y-82,15,GOLD)
 fit(g,"Evacuación completada" if win else "Has muerto",mid.x,mid.y-30,31,size.x-26,PAPER)
 if win:
  g.txt("4 testimonios   ·   2 bengalas   ·   %d bajas"%m.kills,mid.x,mid.y+13,16,TEAL)
  g.txt("%02d min %02d s   ·   %d reintentos"%[int(m.elapsed)/60,int(m.elapsed)%60,m.retries],mid.x,mid.y+43,15,PAPER)
  if age<3.:return
 else:fit(g,m.TITLES[m.act-1],mid.x,mid.y+14,21,size.x-20,PAPER)
 var retry="Nueva partida" if win else "Reintentar desde el último control"
 fit(g,("Toca   ·   " if g.touch else "Enter   ·   ")+retry,mid.x,mid.y+93,16,size.x-28,GOLD)
