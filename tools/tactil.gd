extends SceneTree
const Arms=preload("res://noche/armas.gd")
var failures=0
var game
func _initialize():
 run.call_deferred()

func check(ok,label):
 if not ok:failures+=1
 print("OK " if ok else "FALLO ",label)

func finger(id,p,down=true,cancel=false):
 var e=InputEventScreenTouch.new()
 e.index=id
 e.position=p
 e.pressed=down
 e.canceled=cancel
 game._input(e)

func drag(id,p):
 var e=InputEventScreenDrag.new()
 e.index=id
 e.position=p
 game._input(e)

func run():
 var pad=preload("res://noche/tactil.gd").new()
 pad.sensitivity=[2,2]
 pad.invert=false
 var reference=Vector2.ZERO
 for view in [Vector2(486,1040),Vector2(1155,540),Vector2(960,540),Vector2(486,864)]:
  pad.layout(view)
  var start=view*Vector2(.6,.5)
  pad.press(13,start,false)
  var d=Vector2(.25,-.11)*pad.unit
  var total=Vector2.ZERO
  var steps=1 if reference==Vector2.ZERO else 36
  for i in steps:total+=pad.drag(13,start+d*((i+1.)/steps))
  if reference==Vector2.ZERO:reference=total
  check(total.is_equal_approx(reference) and total.x>.65 and total.y<-.14,"Giro estable "+str(view))
  check(pad.centers.fire.distance_to(pad.centers.jump)>1.12*(pad.radii.fire+pad.radii.jump),"Botones separados")
  pad.press(7,pad.centers.fire,false)
  pad.press(5,pad.centers.move,false)
  pad.drag(5,pad.origin+Vector2.UP*pad.radii.move*.75)
  check(not pad.sprinting(),"Caminar con el joystick parcial")
  pad.drag(5,pad.origin+Vector2.UP*pad.radii.move)
  check(pad.sprinting(),"Correr al llevar el joystick al borde")
 check(pad.layout(Vector2(1024,540)) and pad.anchor.is_empty() and not pad.firing_now() and pad.move_id<0,"Rotación limpia los contactos")
 for scene in ["arena","centro","noche"]:
  print(scene)
  game=load("res://noche/"+scene+".tscn").instantiate()
  # Estos gestos corresponden al HUD clásico. El móvil usa prueba_inventario.
  game.sin_npc=false
  root.add_child(game)
  game.set_process(false)
  game.set_physics_process(false)
  game.muted=true
  game.touch=true
  game.state="play"
  game.fit_window()
  pad=game.pad_input
  pad.sensitivity=[2,2]
  pad.invert=false
  var f=pad.centers.fire
  var a=pad.size*Vector2(.61,.44)
  var m=pad.centers.move
  game.yaw=0.
  game.pitch=0.
  finger(1,m)
  drag(1,m+Vector2.UP*pad.radii.move*1.1)
  finger(2,a)
  drag(2,a+Vector2(60,-28))
  finger(3,f)
  check(pad.stick.y<-.99 and game.yaw>0 and game.pitch>0 and pad.firing_now(),"Caminar, mirar y disparar")
  var angle=game.yaw
  drag(3,f+Vector2(41,-10))
  check(is_equal_approx(game.yaw,angle),"Fuego no suma giro")
  finger(2,a,false)
  drag(3,f+Vector2(38,-10))
  check(absf(game.yaw-angle)<.02 and game.yaw<angle,"Cambio de dedo sin salto")
  finger(1,m,false)
  check(pad.stick==Vector2.ZERO and not pad.sprinting() and pad.firing_now(),"Soltar movimiento conserva fuego")
  finger(3,f,false)
  check(not pad.firing_now(),"Se detiene el fuego")
  finger(4,f)
  finger(4,f,false)
  check(pad.firing_now() and not pad.firing_now(),"Toque rápido emite una sola petición")
  finger(4,f)
  finger(4,f,false,true)
  check(not pad.firing_now(),"Cancelar disparo")
  angle=game.yaw
  finger(0,pad.buttons.level.get_center())
  check(game.pitch==0 and game.yaw==angle,"Nivelar sin cambiar rumbo")
  finger(0,a)
  drag(0,f)
  check(not game.jump and not pad.firing_now(),"Arrastrar sobre botones no los activa")
  finger(0,f,false)
  finger(3,pad.centers.jump)
  check(game.jump and pad.aim_id<0 and not pad.firing_now(),"Salto independiente")
  game.flash=.11
  game.speed=Vector3(7,0,4)
  game.update_view()
  check(absf(game.camera.rotation.z)<.0001 and is_equal_approx(game.camera.rotation.x,game.pitch),"Sin balanceo ni retroceso en la mira")
  finger(5,pad.buttons.map.get_center())
  finger(6,f)
  check(not game.map and not game.jump and not pad.firing_now(),"Cerrar mapa sin disparar")
  finger(7,f)
  game.lost_focus()
  check(game.state=="pause" and not pad.firing_now(),"Pausa al perder foco")
  finger(9,pad.menu.resume.get_center())
  check(game.state=="play" and pad.aim_id<0,"Continuar sin giro")
  game.clear_input()
  game.select_weapon(Arms.SIDEARM)
  finger(10,pad.buttons.weapon.get_center())
  finger(10,pad.buttons.weapon.get_center(),false)
  check(game.selected_weapon()==Arms.SHOTGUN,"Cambiar a escopeta tocando el HUD")
  finger(11,pad.buttons.weapon.get_center())
  finger(11,pad.buttons.weapon.get_center(),false)
  check(game.selected_weapon()==Arms.BRUSH,"Tercera arma en el HUD táctil")
  finger(12,pad.buttons.reload.get_center())
  finger(12,pad.buttons.reload.get_center(),false)
  check(not game.reload_pressed,"Un cabezal útil no necesita cambio")
  game.select_weapon(Arms.SIDEARM)
  var three=InputEventKey.new()
  three.keycode=KEY_3
  three.pressed=true
  game._input(three)
  check(game.selected_weapon()==Arms.BRUSH,"Tecla 3 selecciona directamente")
  if scene=="noche":
   var spares=game.loot.filter(func(item):return item.kind==Arms.HEAD_PICKUP).size()
   var cartridge_count=game.loot.filter(func(item):return item.kind==1).size()
   check(spares>0 and spares<cartridge_count,"Recambios escasos a lo largo de Travesía")
   game.foes.clear()
   game.s=5.
   game.pos=game.at(game.s,0.)
   game.rise=0.
   game.spawn(game.s+1.5,0.,0)
   var enemy=game.foes[0]
   enemy.life=Arms.BRUSH_DAMAGE
   var delta=game.at(enemy.s,enemy.x)-game.pos
   game.yaw=atan2(delta.x,-delta.z)
   game.pitch=0.
   for i in 16:Arms.step(game.weapon,1./60.,Arms.BRUSH,false,false)
   game.fire()
   check(enemy.life<=0. and enemy.death==Arms.CUT_DEATH and game.weapon.brush_blood==1 and game.weapon.brush_left==9,"Travesía aplica corte, muerte, desgaste y textura ensangrentada")
  game.weapon.brush_left=0
  game.weapon.brush_spares=0
  finger(12,pad.buttons.reload.get_center())
  finger(12,pad.buttons.reload.get_center(),false)
  check(not game.reload_pressed,"Cabezal roto sin recambio")
  if scene=="noche":
   var spare={"s":game.s,"x":0.,"kind":Arms.HEAD_PICKUP}
   game.loot.append(spare)
   game.supplies()
   check(game.weapon.brush_spares==1 and not game.loot.has(spare),"Recoger recambio en Travesía")
  else:game.weapon.brush_spares=1
  finger(12,pad.buttons.reload.get_center())
  finger(12,pad.buttons.reload.get_center(),false)
  check(game.reload_pressed,"Cambiar el cabezal roto desde el botón táctil")
  game.reload_pressed=false
  var replace=InputEventKey.new()
  replace.keycode=KEY_R
  replace.pressed=true
  game._input(replace)
  check(game.reload_pressed,"R solicita montar el repuesto")
  game.reload_pressed=false
  finger(13,pad.buttons.weapon.get_center())
  finger(13,pad.buttons.weapon.get_center(),false)
  check(game.selected_weapon()==Arms.SHAKER,"Cuarta arma en el ciclo táctil")
  finger(14,pad.buttons.reload.get_center())
  finger(14,pad.buttons.reload.get_center(),false)
  check(not game.reload_pressed,"Batería del vareador sin recarga manual")
  game.select_weapon(Arms.SIDEARM)
  var four=InputEventKey.new()
  four.keycode=KEY_4
  four.pressed=true
  game._input(four)
  check(game.selected_weapon()==Arms.SHAKER,"Tecla 4 selecciona directamente")
  if scene=="noche":
   game.foes.clear()
   game.spawn(game.s+2.8,0.,0)
   var enemy=game.foes[0]
   enemy.life=Arms.SHAKER_DAMAGE
   var delta=game.at(enemy.s,enemy.x)-game.pos
   game.yaw=atan2(delta.x,-delta.z)
   game.pitch=0.
   for i in 16:Arms.step(game.weapon,1./60.,Arms.SHAKER,false,false)
   game.fire()
   check(enemy.life<=0. and game.weapon.shaker_blood==1 and game.weapon.shaker_battery==96.,"Travesía aplica el mayor alcance, batería y sangre del vareador")
  game.free()
 print("Fallos: ",failures)
 quit(1 if failures else 0)
