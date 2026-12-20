extends SceneTree
# ./Jugar.command --headless --script res://tools/prueba_serpiente.gd -- --centro --vuelo --solo --desarrollador
var errors=0

func check(ok,label):
	if not ok:
		push_error(label)
		errors+=1

func _initialize():
	run.call_deferred()

func run():
	var g=preload("res://noche/centro.tscn").instantiate()
	g.sin_npc=false
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.automatic=true
	g.state="play"
	var s=g.sim
	var m=s.rescue
	for id in range(2,5):s.spawn(id)
	g.developer.selected=g.developer.Point.BOSS
	g.developer.setup(s)
	var snake=g.beacon.encounter.snake
	check(m.peak==5250,"Vida con cuatro jugadores")
	var deck=m.Roof.FRAME.inverse()
	var local_pad=deck*m.Roof.PAD
	var a=s.players[1]
	var peer=g.Match.new(g.district)
	for id in s.players:
		var p=s.players[id]
		p.elevated=true
		p.p=m.Roof.PAD+m.Roof.FRAME.basis.x*(id-1)*1.5
	snake.animate(m,1.)
	var crown=-INF
	var vertices=snake.skull.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in vertices:crown=maxf(crown,(snake.skull.global_transform*v).y)
	check(absf(crown-22.)<.02,"Altura en reposo")
	check(snake.global_position.distance_to(m.PIT)<.001,"Cola sobre el aljibe")
	var min_gap=INF
	var max_size=0
	for z in [local_pad.z,.32]:
		a.p=m.Roof.FRAME*Vector3(local_pad.x,local_pad.y,z)
		m.boss.life=float(m.peak) if z>.4 else m.peak*.4
		m.warning=0.
		m.impact=false
		m.serpent(s,.016)
		check(m.venom.distance_to(a.p)<.02,"Objetivo del ataque")
		for t in [.0,.54,.75,.76,.84,1.05,1.42]:
			m.warning=m.flight-t
			snake.animate(m,1.)
			for v in vertices:min_gap=minf(min_gap,-(deck*(snake.skull.global_transform*v)).z)
			if t==.76:
				check(m.muzzle.distance_to(snake.skull.global_transform*m.Pose.LIPS)<.01,"Origen del veneno")
			s.tick+=1
			var data=g.Packet.write(s)
			max_size=maxi(max_size,data.size())
			check(g.Packet.apply(peer,data),"Recepción de paquete")
			var copy=peer.rescue
			check(copy.muzzle.distance_to(m.muzzle)<.03,"Boca remota")
			check(copy.Pose.head(copy,copy.Pose.age(copy)).origin.distance_to(snake.skull.global_position)<.04,"Posición en cooperativo")
			var target=snake.skull.global_transform*Vector3(0,.5,2.38)
			var dir=target-(a.p+Vector3.UP*1.48)
			var front=Vector3(dir.x,0,dir.z).normalized()
			a.dir.y=atan2(dir.y,Vector2(dir.x,dir.z).length())
			a.gun=0
			a.cool=0.
			a.mag=15
			var life=m.boss.life
			s.shoot(a,front,front.cross(Vector3.UP))
			check(is_equal_approx(life-m.boss.life,46.25),"Impacto en cabeza a "+str(t))
	check(min_gap>1.,"El hocico debe permanecer fuera de la barandilla")
	check(max_size<=1200,"Tamaño de paquete")
	print("Altura ",crown," m, separación mínima en las muestras ",min_gap," m, paquete ",max_size," B, fallos ",errors)
	g.queue_free()
	await process_frame
	quit(int(errors>0))
