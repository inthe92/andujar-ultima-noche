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
	g.beacon.update(g.sim,g.clock,false)
	g.update_view()
	g.hud.queue_redraw()
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://revision/dev-"+label+".png")

func run():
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
