extends SceneTree
func _initialize():run.call_deferred()
func key(g,k):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=k
 g._input(e)
func pad(g,button):
 var e=InputEventJoypadButton.new()
 e.pressed=true
 e.button_index=button
 g._input(e)
func run():
 change_scene_to_file("res://noche/centro.tscn")
 await scene_changed
 var g=current_scene
 g.set_process(false)
 g.set_physics_process(false)
 g.muted=true
 var archivo=g.portada.archivo
 archivo.carpeta="user://ensayo_ui_"+str(Time.get_ticks_usec())+"/"
 DirAccess.make_dir_absolute(archivo.carpeta)
 g.portada.iniciar(-1)
 var p=g.sim.players[1]
 var m=g.sim.rescue
 m.change(m.RELOJ)
 p.owned=15
 p.gun=3
 p.swap_from=2
 p.shaker_battery=68.
 p.brush_spares=2
 p.hp=72
 p.tube=5
 p.mag=4
 p.balas=17
 p.ammo=11
 archivo.registrar(g.sim,true,true)
 var saved=archivo.leer(g.sim)[0]
 g.prepare()
 archivo.restaurar(g,saved)
 p=g.sim.players[1]
 print("Carga ",p.owned," ",p.gun," ",p.mag," ",p.balas," ",p.hp," ",p.shaker_battery," ",p.brush_spares," objetivo ",g.sim.rescue.step_id)
 assert(p.owned==3 and p.gun==0 and p.shaker_battery==0 and p.brush_spares==0 and p.hp==72 and p.mag==4 and p.balas==17 and p.tube==5 and p.ammo==11 and g.sim.rescue.step_id==m.RELOJ)
 g.begin()
 key(g,KEY_3)
 key(g,KEY_4)
 key(g,KEY_5)
 assert(g.next_gun==0)
 key(g,KEY_I)
 key(g,KEY_DOWN)
 key(g,KEY_DOWN)
 key(g,KEY_ENTER)
 assert(g.next_gun==1 and not g.map)
 key(g,KEY_M)
 assert(g.map and g.inventory.phone)
 key(g,KEY_ESCAPE)
 key(g,KEY_ESCAPE)
 assert(g.portada.visible)
 key(g,KEY_ESCAPE)
 assert(not g.portada.visible and g.state=="play")
 pad(g,JOY_BUTTON_Y)
 assert(g.map and not g.inventory.phone and g.UI.mando)
 pad(g,JOY_BUTTON_RIGHT_SHOULDER)
 assert(g.inventory.tab==1)
 pad(g,JOY_BUTTON_B)
 assert(not g.map)
 for file in DirAccess.get_files_at(archivo.carpeta):
  DirAccess.remove_absolute(archivo.carpeta+file)
 DirAccess.remove_absolute(archivo.carpeta)
 print("INTERFAZ OK")
 g.queue_free()
 await process_frame
 await process_frame
 quit()
