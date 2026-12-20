extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game=preload("res://noche/centro.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	# Keep the introductory voice from lowering the music on its own.
	game.lines.started=true
	var normal_db=game.music.volume_db
	var sim=game.sim
	var mission=sim.rescue
	var siren=game.beacon.siren
	AudioServer.add_bus()
	var bus=AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"Prueba alarma")
	var capture=AudioEffectCapture.new()
	capture.buffer_length=2.
	AudioServer.add_bus_effect(bus,capture)
	siren.bus=AudioServer.get_bus_name(bus)
	sim.players[1].p=mission.car.position+Vector3.BACK*2.15
	for tick in 239:mission.advance(sim,1./60)
	await create_timer(.15).timeout
	var early=siren.playing
	capture.clear_buffer()
	mission.advance(sim,1./60)
	game.reflect()
	await create_timer(1.35).timeout
	var samples=capture.get_buffer(capture.get_frames_available())
	var peak=0.
	var energy=0.
	for sample in samples:
		peak=maxf(peak,absf(sample.x))
		energy+=sample.x*sample.x
	var rms=linear_to_db(sqrt(energy/maxi(1,samples.size())))
	print("Alarma · ",samples.size()," muestras · pico ",linear_to_db(peak)," dB · RMS ",rms," dB · posición ",siren.get_playback_position())
	var ok=not early and rms>-24. and peak<1. and siren.get_playback_position()>1.
	ok=ok and game.music.volume_db<=normal_db-9.
	game.map=true
	await process_frame
	await process_frame
	ok=ok and not siren.playing
	mission.advance(sim,2.)
	game.map=false
	await create_timer(.2).timeout
	ok=ok and siren.get_playback_position()>2.
	mission.advance(sim,12.)
	await create_timer(.9).timeout
	ok=ok and not siren.playing and is_equal_approx(game.music.volume_db,normal_db)
	print("Inicio, pausa, reanudación y mezcla: ",ok)
	siren.bus="Master"
	AudioServer.remove_bus(bus)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if ok else 1)
