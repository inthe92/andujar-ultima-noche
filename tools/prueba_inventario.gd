extends SceneTree
var errors=0
var g
var inv
func _initialize():run.call_deferred()
func check(ok,label):
 if not ok:
  errors+=1
  push_error(label)
func key(code):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=code
 g._input(e)
func tap(point):
 var e=InputEventScreenTouch.new()
 e.pressed=true
 e.position=point
 g._input(e)
 e.pressed=false
 g._input(e)
func press(id):
 if not inv.hit.has(id):
  check(false,"Falta botón "+str(id))
  return
 tap(inv.position+inv.hit[id].get_center()*inv.scale)
func draw_wait():
 for frame in 4:await RenderingServer.frame_post_draw
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.begin()
 g.update_music(.1)
 check(not g.music.playing and g.music.stream!=null and g.music.stream.loop and g.music.stream.get_length()>125.,"Música de fondo desactivada, recurso conservado")
 key(KEY_N)
 g.update_music(.1)
 check(not g.music.playing and AudioServer.is_bus_mute(0),"Silencio con N")
 key(KEY_N)
 g.update_music(.1)
 check(not g.music.playing and not AudioServer.is_bus_mute(0),"Restaurar sonido sin reactivar la música")
 g.muted=true
 inv=g.inventory
 var p=g.sim.players[1]
 check(p.armour==0,"Inicio sin protección")
 p.safe=0.
 g.sim.wound(p,10,Vector3.FORWARD)
 check(p.hp==90,"Daño directo a vida")
 for i in g.sim.items.size():
  if g.sim.items[i].kind==2:check(not g.crates[i].visible,"Sin blindajes en el mapa")
 key(KEY_I)
 var before=g.sim.tick
 for n in 10:await physics_frame
 check(g.map and inv.visible and not inv.phone and before==g.sim.tick,"Pausa local")
 key(KEY_2)
 check(g.next_gun==1 and not g.map and not g.firing,"Equipar")
 key(KEY_TAB)
 check(g.map and inv.phone,"Móvil")
 key(KEY_M)
 check(not g.map and g.muted,"M cierra el móvil sin cambiar el audio")
 key(KEY_I)
 key(KEY_M)
 check(g.map and inv.phone,"M desde inventario")
 key(KEY_M)
 key(KEY_M)
 check(g.map and inv.phone and g.muted,"M desde la calle")
 if DisplayServer.get_name()!="headless":
  await draw_wait()
  root.get_texture().get_image().save_png("res://revision/mapa-pc.png")
 key(KEY_PLUS)
 var start=inv.centre
 key(KEY_RIGHT)
 check(inv.centre.x>start.x,"Desplazar el plano con el teclado")
 key(KEY_HOME)
 check(inv.centre==inv.location,"Centrar el plano en PC")
 key(KEY_ESCAPE)
 check(not g.map and g.state=="play","Cerrar")
 if DisplayServer.get_name()!="headless":
  g.touch=true
  for res in [Vector2i(960,540),Vector2i(486,864)]:
   root.size=res
   await draw_wait()
   tap(g.pad_input.buttons.map.get_center())
   await draw_wait()
   press("phone")
   await draw_wait()
   press("+")
   check(inv.zoom>1. and inv.phone,"Zoom")
   press("locate")
   check(inv.centre==inv.location,"Ubicación")
   press("inventory")
   await draw_wait()
   press(0)
   check(not g.map and not g.firing and g.next_gun==0,"Arma táctil")
   tap(inv.phone_rect().get_center())
   await draw_wait()
   check(g.map and inv.phone,"Acceso táctil")
   press("close")
   check(not g.map and not inv.visible,"Cerrar móvil")
 print("INVENTARIO errores ",errors)
 g.queue_free()
 await process_frame
 await process_frame
 quit(int(errors>0))
