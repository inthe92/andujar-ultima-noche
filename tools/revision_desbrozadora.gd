extends SceneTree
# First-person screenshots of the brushcutter, a live kill and both touch layouts.
const Arms=preload("res://noche/armas.gd")
const DT=1./60.
var game

func _initialize():
	record.call_deferred()

func capture(name):
	game.reflect()
	game.update_view()
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var error=frame.save_png("res://revision/"+name+".png")
	print(name," · ",frame.get_size()," · ",error)
	return error==OK

func advance(frames,down):
	var player=game.sim.players[1]
	for i in frames:
		player.hit=maxf(0.,player.hit-DT)
		if Arms.step(player,DT,Arms.BRUSH,down,false):
			game.sim.shoot(player,Vector3.FORWARD,Vector3.RIGHT)
		game.clock+=DT
		game.carnage.advance(DT,game)

func record():
	game=load("res://noche/arena.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.state="play"
	game.muted=true
	game.msg_time=0.
	game.sim.enemies.clear()
	var player=game.sim.players[1]
	player.p=Vector3(40,0,66)
	player.dir=Vector2.ZERO
	game.yaw=0.
	game.pitch=0.
	game.touch=false
	game.request_weapon(Arms.BRUSH)
	Arms.change(player,Arms.BRUSH)
	advance(16,false)
	var ok=await capture("desbrozadora_reposo")

	game.sim.summon(Vector3(40,0,64.25),0)
	game.sim.summon(Vector3(42.4,0,61.8),2)
	var target=game.sim.enemies[0]
	target.life=Arms.BRUSH_DAMAGE*2.
	advance(1,true)
	ok=(await capture("desbrozadora_giro")) and ok
	advance(10,true)
	ok=(await capture("desbrozadora_impacto")) and ok
	ok=ok and player.brush_blood==1 and target.death==Arms.CUT_DEATH and game.carnage.remains.size()>=7
	var n=game.carnage.pieces.size()
	advance(28,false)
	game.pitch=-.27
	ok=(await capture("desbrozadora_mancha")) and ok

	game.pitch=0.
	game.touch=true
	root.size=Vector2i(540,960)
	await process_frame
	game.fit_window()
	await process_frame
	ok=(await capture("desbrozadora_vertical")) and ok
	root.size=Vector2i(960,540)
	await process_frame
	game.fit_window()
	await process_frame
	ok=(await capture("desbrozadora_horizontal")) and ok
	game.touch=false
	advance(180,false)
	game.pitch=-.45
	ok=(await capture("desbrozadora_restos")) and ok
	ok=ok and game.carnage.settling.is_empty() and game.carnage.remains.all(func(piece):return piece.rest and piece.node.visible)
	print("Restos: ",game.carnage.remains.size()," · gotas en reserva: ",n," · verificación ",ok and n<=game.carnage.CAP)
	quit(int(not ok or n>game.carnage.CAP))
