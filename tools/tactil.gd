extends SceneTree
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
 check(pad.layout(Vector2(1024,540)) and pad.anchor.is_empty() and not pad.firing_now() and pad.move_id<0,"Rotación limpia los contactos")
 for scene in ["arena","noche"]:
  print(scene)
  game=load("res://noche/"+scene+".tscn").instantiate()
  root.add_child(game)
  game.set_process(false)
  game.set_physics_process(false)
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
  check(pad.stick==Vector2.ZERO and pad.firing_now(),"Soltar movimiento conserva fuego")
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
  game.free()
 print("Fallos: ",failures)
 quit(1 if failures else 0)
