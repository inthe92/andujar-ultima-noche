extends SceneTree

var failed=false

func check(ok,label):
	if not ok:
		failed=true
		push_error(label)

func _initialize():
	run.call_deferred()

func run():
	var game=preload("res://noche/centro.tscn").instantiate()
	game.sin_npc=false
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.automatic=true
	game.state="play"
	var sim=game.sim
	var m=sim.rescue
	check(sim.items.filter(func(i):return i.kind==0).size()==3,"Botiquines fijos")
	check(sim.items.filter(func(i):return i.kind==1).size()==1,"Cartuchos fijos")
	sim.loot_rng.seed=321
	var counts=[0,0,0]
	for i in 12000:
		counts[sim.Clan.loot_kind(0,sim.loot_rng)+1]+=1
	print("Sin objeto, botiquín, cartuchos · ",counts)
	check(abs(counts[0]-8000)<200 and abs(counts[1]-2000)<150 and abs(counts[2]-2000)<150,"Distribución")
	for k in [sim.Clan.HORSE,sim.Clan.BIRD]:
		for i in 30:sim.drop_loot({"k":k,"p":Vector3.ZERO})
	check(sim.drops.is_empty(),"Animales")
	var a=sim.players[1]
	sim.enemies.clear()
	a.dir=Vector2.ZERO
	for i in 60:
		sim.enemies.clear()
		sim.summon(a.p+Vector3.FORWARD*3.,0)
		sim.enemies[0].life=1
		a.mag=15
		a.cool=0.
		sim.shoot(a,Vector3.FORWARD,Vector3.RIGHT)
		if sim.drops.any(func(d):return d.kind==0) and sim.drops.any(func(d):return d.kind==1):break
	check(sim.drops.size()>=2,"Botín tras bajas reales")
	if failed:
		quit(1)
		return
	sim.enemies.clear()
	sim.drops=[sim.drops.filter(func(d):return d.kind==0).front(),sim.drops.filter(func(d):return d.kind==1).front()]
	check(sim.drops[0].p.distance_to(a.p+Vector3.FORWARD*3.)<.01,"Posición de la baja")
	sim.drops[1].p.x+=1.2
	a.shot=0.
	a.cool=0.
	a.hit=0.
	game.yaw=0.
	game.pitch=-.31
	game.reflect()
	game.update_view()
	game.beacon.update(sim,0.,true)
	if DisplayServer.get_name()!="headless":
		for i in 3:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://revision/botin.png")
	sim.spawn(2)
	var b=sim.players[2]
	var input={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"gun":0,"fire":false,"jump":false}
	a.p=sim.drops[0].p
	b.p=a.p
	a.ammo=48
	b.ammo=48
	sim.step({1:input,2:input},.016)
	check(sim.drops.size()==2,"Inventario lleno")
	m.save_checkpoint(sim)
	a.hp=40
	b.hp=40
	b.ammo=10
	sim.step({1:input,2:input},.016)
	check(a.hp==75 and b.hp==40 and b.ammo==19 and sim.drops.is_empty(),"Recogida única compartida")
	m.retry(sim)
	check(sim.drops.size()==2,"Restauración de botín")
	print("Botín OK" if not failed else "Fallo de botín")
	game.queue_free()
	await process_frame
	await process_frame
	quit(int(failed))
