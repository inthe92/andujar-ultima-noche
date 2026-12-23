extends SceneTree

const Dev=preload("res://noche/desarrollador.gd")
const Mission=Dev.Mission
var failures=0

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	run.call_deferred()

func tap(g,box):
	var e=InputEventScreenTouch.new()
	e.pressed=true
	e.position=box.get_center()
	g._input(e)

func capture(g,label):
	if DisplayServer.get_name()=="headless":return
	if g.beacon:g.beacon.update(g.sim,g.clock,false)
	g.update_view()
	g.hud.queue_redraw()
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://revision/dev-"+label+".png")

func test_story():
	var g=preload("res://noche/centro.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var d=g.developer
	check(d.opened and d.chapters.size()==6,"Seis misiones")
	for size in [Vector2i(486,864),Vector2i(960,540)]:
		root.size=size
		await process_frame
		g.fit_window()
		await process_frame
		for i in d.chapters.size():
			tap(g,d.layout(g.hud.size).tabs[i])
			var ui=d.layout(g.hud.size)
			check(Rect2(Vector2.ZERO,g.hud.size).encloses(ui.panel),"Menú de misiones")
			if i==2:await capture(g,"historia-"+str(size.x))
			for j in ui.cells.size():
				tap(g,ui.cells[j])
				g._process(.05)
				var m=g.sim.rescue
				var p=g.sim.players[1]
				var step=d.points[i][j]
				var name_=d.labels[step]
				check(g.state=="play" and m.act==i+1 and m.step_id==step and not m.reading,name_)
				check(not g.district.blocked(p.p),"Posición "+name_)
				check(p.elevated==(step>=m.SENAL),"Cubierta "+name_)
				check(not g.music.playing,"Sin banda sonora "+name_)
				if m.act>=3:check(not g.story_view.music.playing,"Sin canción en acto tardío "+name_)
				if step in [m.RESISTIR,m.SALIR]:
					check(m.launched==3 and m.found==3 and (m.boss.life>0)==(step==m.RESISTIR),"Final "+name_)
				if step==m.SALIR:check(m.prompt(g.sim)=="Embarcar","Salida")
				g.open_developer()
	print("Historia · ",d.labels.size()," puntos de prueba en dos orientaciones · ",failures," fallos")
	g.queue_free()
	await process_frame
	await process_frame

func test_exploration():
	var g=preload("res://noche/centro.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var d=g.developer
	check(d and d.opened and not g.beacon,"Acceso al menú de exploración")
	for size in [Vector2i(486,864),Vector2i(960,540)]:
		root.size=size
		await process_frame
		g.fit_window()
		await process_frame
		var ui=d.layout(g.hud.size)
		check(Rect2(Vector2.ZERO,g.hud.size).encloses(ui.panel),"Panel de exploración")
		await capture(g,"libre-"+str(size.x))
		for i in ui.cells.size():
			tap(g,ui.cells[i])
			var p=g.sim.players[1]
			var label=d.labels[i]
			check(g.district.district(p.p).contains(label.to_upper()),"Zona equivocada "+label)
			check(not g.sim.rescue and g.state=="play" and not d.opened,label)
			check(not g.district.blocked(p.p),"Punto bloqueado "+label)
			check(p.elevated==(label=="Azotea"),"Altura "+label)
			var key=InputEventKey.new()
			key.pressed=true
			key.keycode=KEY_F8
			g._input(key)
			check(d.opened and g.state=="pause","Reabrir con F8")
	d.register_mission("Prueba",{"Llegada":d.street.bind(3,0.)})
	tap(g,d.layout(g.hud.size).tabs[1])
	tap(g,d.layout(g.hud.size).cells[0])
	check(g.pos==g.district.STARTS[3] and g.state=="play","Nueva misión y punto de control")
	g.queue_free()
	await process_frame
	await process_frame

func run():
	if "--historia" in OS.get_cmdline_user_args():
		await test_story()
		quit(int(failures>0))
		return
	await test_exploration()
	var g=preload("res://noche/centro.tscn").instantiate()
	g.sin_npc=false
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.touch=true
	var d=g.developer
	if not d or not d.opened:
		push_error("Usa -- --centro --vuelo --solo --desarrollador")
		quit(1)
		return
	var stages=[0,0,1,1,2,3,3,4,4,5,5]
	for size in [Vector2i(486,864),Vector2i(960,540)]:
		root.size=size
		await process_frame
		g.fit_window()
		await process_frame
		tap(g,d.layout(g.hud.size).tabs[0])
		await capture(g,str(size.x))
		for chapter in Dev.CHAPTERS.size():
			tap(g,d.layout(g.hud.size).tabs[chapter])
			var ui=d.layout(g.hud.size)
			check(d.chapter==chapter and Rect2(Vector2.ZERO,g.hud.size).encloses(ui.panel),"Panel fuera de pantalla")
			for i in ui.cells.size():
				var point=Dev.POINTS[chapter][i]
				var label=Dev.LABELS[point]
				tap(g,ui.cells[i])
				var sim=g.sim
				var m=sim.rescue
				var p=sim.players[1]
				check(g.state=="play" and not d.opened and m.stage()==stages[point],label)
				var start=p.p
				var aim=p.dir
				check(aim==Vector2(g.yaw,g.pitch),"Vista "+label)
				match point:
					Dev.Point.RESCUE:check(sim.bells==0 and p.owned==1,label)
					Dev.Point.CAR:check(not m.beside_car(p.p) and m.beside_car(p.p+Vector3.FORWARD*1.4),label)
					Dev.Point.FLARES:check(sim.bells==31 and m.found==0,label)
					Dev.Point.LAUNCH:check(m.found==15 and m.launched==0,label)
					Dev.Point.DEFENSE:
						m.advance(sim,.1)
						check(m.defending and m.wave==1 and m.held>0.,label)
					Dev.Point.LADDER:check(not p.elevated and p.p.distance_to(m.Roof.BASE)<3.,label)
					Dev.Point.GUARDS:check(m.Roof.on_deck(p.p) and sim.enemies.size()==2 and m.guards_spawned,label)
					Dev.Point.FLIGHT:check(m.entrance==Mission.INTRO and m.boss.life>0,label)
					Dev.Point.BOSS:check(p.elevated and m.entrance==0. and m.boss.life==m.boss_health(1),label)
					Dev.Point.DESCENT:check(p.p==Mission.ZONE and not p.elevated,label)
					Dev.Point.SHELTER:check(p.p.y<0. and not g.shelter_saved,label)
				if size.x==960 and point in [Dev.Point.GUARDS,Dev.Point.BOSS,Dev.Point.SHELTER]:await capture(g,str(point))
				p.hp=0
				g.reflect()
				g.retry_mission()
				g.begin()
				check(sim.players[1].p==start and sim.players[1].hp==100 and m.stage()==stages[point],"Reintento "+label)
				g.stop("pause")
				tap(g,d.shortcut(g))
				check(d.opened,"Pausa "+label)
		tap(g,d.layout(g.hud.size).back)
		check(not d.opened and g.state=="pause","Volver")
		g.open_developer()
	print("Desarrollador · ",Dev.LABELS.size()," destinos en dos orientaciones · ",failures," fallos")
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
