extends SceneTree
var errors=0
func check(ok,label):
 if not ok:
  errors+=1
  push_error(label)
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 g.encuentros_aislados=false
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 var horses=0
 for sprite in g.find_children("*","Sprite3D",true,false):
  var asset=sprite.scene_file_path.get_file()
  check(not asset.begins_with("Cadaver"),"Restos humanos "+asset)
  if asset.begins_with("Caballo"):horses+=1
 check(horses==8,"Caballos del mapa")
 for size in [1,4]:
  g.start_over()
  g.begin()
  var s=g.sim
  s.online=size>1
  for i in range(2,size+1):s.spawn(i)
  check(s.players.size()==size,"Jugadores")
  check(not s.rescue and not g.beacon and not g.previewing(),"Misión activa")
  check(s.enemies.is_empty() and g.crowd.people.is_empty(),"Personajes al comenzar")
  var cmd={"dir":Vector2.ZERO,"axes":Vector2.ZERO,"jump":false,"fire":false,"gun":0}
  for point in s.level.GOALS:
   s.players[1].p=point
   for tick in 60:s.step({1:cmd},1./60)
  s.summon(s.level.STARTS[0],s.Clan.HORSE)
  g.siege.advance(200.,g.pos,g.yaw,true)
  check(s.enemies.is_empty() and s.bells==0 and not s.finished,"Refuerzos")
  check(g.siege.aircraft.all(func(h):return not h.visible),"Helicóptero activo")
  print("Jugadores ",size," · enemigos ",s.enemies.size()," · civiles ",g.crowd.people.size()," · caballos caídos ",horses)
 g.queue_free()
 await process_frame
 await process_frame
 quit(errors)
