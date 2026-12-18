extends SceneTree
# First-person review of both comb positions, contact, battery and touch HUD.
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
	var p=game.sim.players[1]
	for i in frames:
		p.hit=maxf(0.,p.hit-DT)
		for enemy in game.sim.enemies:enemy.flash=maxf(0.,enemy.flash-DT)
		if Arms.step(p,DT,Arms.SHAKER,down,false):
			game.sim.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
		game.clock+=DT
		game.msg_time=maxf(0.,game.msg_time-DT)
		game.carnage.advance(DT,game)
		game.update_tool_motors(DT)

func record():
	game=load("res://noche/arena.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.state="play"
	game.muted=true
	game.msg_time=0.
	game.sim.enemies.clear()
	var p=game.sim.players[1]
	p.p=Vector3(40,0,66)
	p.dir=Vector2.ZERO
	game.yaw=0.
	game.pitch=0.
	game.touch=false
	game.request_weapon(Arms.SHAKER)
	Arms.change(p,Arms.SHAKER)
	advance(16,false)
	var ok=await capture("vareador_reposo")

	game.sim.summon(Vector3(39.45,0,63.),0)
	game.sim.summon(Vector3(40.55,0,63.),1)
	var left=game.sim.enemies[0]
	var right=game.sim.enemies[1]
	left.life=Arms.SHAKER_DAMAGE*2.
	right.life=Arms.SHAKER_DAMAGE*2.
	advance(1,true)
	ok=(await capture("vareador_movimiento_1")) and ok
	var first_frame=Arms.frame(p,Arms.SHAKER,game.clock)
	for i in 4:
		advance(1,true)
		if Arms.frame(p,Arms.SHAKER,game.clock)!=first_frame:break
	ok=(await capture("vareador_movimiento_2")) and ok
	ok=ok and Arms.frame(p,Arms.SHAKER,game.clock)!=first_frame
	for i in 10:
		if p.kills==2:break
		advance(1,true)
	ok=(await capture("vareador_sangre")) and ok
	ok=ok and p.kills==2 and p.shaker_blood==1

	game.sim.enemies.clear()
	advance(320,true)
	ok=(await capture("vareador_sin_bateria")) and ok
	ok=ok and p.shaker_battery<Arms.SHAKER_COST and not Arms.shaking(p)
	advance(120,false)
	game.touch=true
	root.size=Vector2i(540,960)
	await process_frame
	game.fit_window()
	await process_frame
	ok=(await capture("vareador_vertical")) and ok
	root.size=Vector2i(960,540)
	await process_frame
	game.fit_window()
	await process_frame
	ok=(await capture("vareador_horizontal")) and ok
	game.touch=false
	advance(400,false)
	ok=(await capture("vareador_recargado")) and ok
	ok=ok and p.shaker_battery==Arms.SHAKER_BATTERY and p.shaker_blood==1 and p.brush_left==10
	print("Vareador: ",p.kills," bajas · batería ",p.shaker_battery," · verificación ",ok)
	quit(int(not ok))
