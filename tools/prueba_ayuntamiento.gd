extends SceneTree

var failures=0

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	run.call_deferred()

func run():
	# Round-trip a copy of the real scene without saving over the artist's map.
	var source=preload("res://noche/centro.tscn").instantiate()
	var roof=source.get_node("Centro/Ayuntamiento/Cubierta")
	var tower=roof.get_node("Andamio")
	var deck=roof.get_node("Azotea")
	tower.position.x+=4.
	deck.position.y+=.25
	deck.get_node("Helipuerto").position.x+=1.
	deck.get_node("Policia01").position.x+=.7
	var saved=PackedScene.new()
	check(saved.pack(source)==OK,"Empaquetado")
	# The source is intentionally never added to the tree. Release the loose
	# nodes that the game would normally adopt during _ready.
	for node in [source.carnage,source.city.cam,source.city,source.hud]:node.free()
	source.free()
	var path="user://cubierta_test_%d.tscn"%OS.get_process_id()
	check(ResourceSaver.save(saved,path)==OK,"Guardado")
	var game=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE).instantiate()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.sin_npc=false
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var level=game.district
	var sim=game.sim
	if not sim.rescue:
		push_error("Usa -- --vuelo")
		quit(1)
		return
	var m=sim.rescue
	var r=m.Roof
	var p=sim.players[1]
	check(r==level.Roof and game.beacon.roof==r,"Vínculo de la misión")
	check(absf(r.LADDER+9.65)<.001 and absf(r.HEIGHT-14.453125)<.001,"Escalera desplazada")
	check(r.PAD.distance_to(r.FRAME*Vector3(-5.,r.HEIGHT,4.35))<.001,"Helipuerto desplazado")
	check(game.beacon.pad_sign.position.is_equal_approx(r.PAD),"Señal de aterrizaje")
	check(absf(r.get_node("Andamio/Desembarco").global_position.y-r.HEIGHT)<.001,"Altura de la plataforma")
	m.held=m.HOLD
	m.place_player(p,0)
	var direction=-r.FRAME.basis.x*.12
	for i in 300:
		p.p=r.move(p,direction,level,true,-1.,1./60)
		if p.elevated and not p.on_ladder:break
	check(p.p.distance_to(r.PLATFORM)<.01,"Subida a la nueva plataforma")
	check(level.visible(r.PLATFORM+Vector3.UP*.8,r.TOP+Vector3.UP*.8),"Hueco de la fachada")
	var old=r.FRAME.basis.x*4.
	check(not level.visible(r.PLATFORM-old+Vector3.UP*.8,r.TOP-old+Vector3.UP*.8),"Antiguo hueco cerrado")
	for i in 20:p.p=r.move(p,r.FRAME.basis.z*.12,level,true,-1.,1./60)
	check(r.on_deck(p.p),"Piso de la cubierta")
	sim.enemies.clear()
	sim.bells=31
	m.launched=15
	m.found=15
	m.advance(sim,.02)
	check(sim.enemies.size()==2 and sim.enemies[0].p.distance_to(r.FRAME*Vector3(-8.3,r.HEIGHT,6.8))<.01,"Guardias desplazados")
	print("Edición de Ayuntamiento · ",failures," fallos")
	quit(int(failures>0))
