extends SceneTree
const Clan=preload("res://noche/cofradia.gd")
const Sim=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
const DT=1./60.
var errors=0

func test(ok:bool,label:String):
	if not ok:errors+=1
	print("OK " if ok else "FALLO ",label)

func _initialize():
	var sim=Sim.new()
	sim.spawn(1)
	for k in 12:
		var group=sim.enemies.filter(func(e):return e.k==k)
		test(group.size()>0 and group.all(func(e):return not sim.level.blocked(e.p,.20)),"Aparición válida "+str(k))

	var player=sim.players[1]
	var eye=Vector3(40,0,66)
	var start=Vector3(40,0,54)
	var expected=[1,0,1,-1,2,3,1,0,0,1,1,1]
	for k in 12:
		sim.enemies.clear()
		sim.bolts.clear()
		player.p=eye
		player.hp=100
		player.hurt=0.
		player.safe=0.
		var at=start
		if k==Clan.RESCUE:at=Vector3(40,0,59)
		if k==Clan.HORSE:at=Vector3(40,0,64.6)
		sim.summon(at,k)
		var enemy=sim.enemies[0]
		enemy.delay=0.
		sim.monsters(DT)
		test(enemy.charge>0. and sim.bolts.is_empty() and player.hp==100,"Aviso antes del ataque "+str(k))
		for tick in 50:
			sim.monsters(DT)
			if enemy.release>0.:break
		if k==Clan.HORSE:
			test(sim.bolts.is_empty() and player.hp<100,"El caballo golpea de cerca")
			continue
		var correct=sim.bolts.size()==1 and sim.bolts[0].kind==expected[k]
		test(correct,"Proyectil exclusivo "+str(k))
		sim.enemies.clear()
		for tick in 145:sim.monsters(DT)
		test(player.hp<100,"Impacto "+str(k))
		test(player.shocked==(k==Clan.RESCUE),"Daño eléctrico exclusivo "+str(k))

	# El origen está entre las palas. Un paso lateral durante la carga evita el golpe.
	player.p=eye
	player.hp=100
	player.hurt=0.
	var source=Vector3(40,0,59)
	sim.summon(source,Clan.RESCUE)
	var medic=sim.enemies[0]
	medic.delay=0.
	sim.monsters(DT)
	player.p.x+=2.
	for tick in 110:sim.monsters(DT)
	test(player.hp==100 and sim.bolts.is_empty(),"Se puede esquivar la descarga")
	player.p=eye
	medic.delay=0.
	medic.p=source
	sim.monsters(DT)
	medic.flash=.15
	sim.monsters(DT)
	test(medic.charge==0. and medic.delay>0. and sim.bolts.is_empty(),"Una herida interrumpe la carga")
	var bolt=Clan.launch(Clan.RESCUE,source,eye-source)
	test(is_equal_approx(bolt.p.y,Clan.HEIGHT[Clan.RESCUE]*(1.-500./1536.)),"Disparo a la altura de las palas")

	sim.enemies.clear()
	sim.bolts.clear()
	player.p=Vector3(8,0,8)
	sim.summon(start,Clan.HORSE)
	for tick in 120:sim.monsters(DT)
	var walk=sim.enemies[0].p.distance_to(start)
	test(walk>1. and walk<5. and sim.bolts.is_empty(),"El caballo patrulla alrededor de su origen")
	sim.enemies.clear()
	player.p=eye
	sim.summon(start,Clan.POLICE)
	sim.enemies[0].delay=10.
	for tick in 180:sim.monsters(DT)
	test(sim.enemies[0].p.distance_to(eye)>8.,"La policía conserva distancia al maniobrar")
	sim.enemies.clear()
	player.p=Vector3(69,0,37)
	sim.summon(Vector3(61,0,37),Clan.POLICE)
	sim.enemies[0].delay=0.
	for tick in 40:sim.monsters(DT)
	test(sim.bolts.is_empty() and sim.enemies[0].charge<=0.,"Una fachada bloquea los disparos")

	sim=Sim.new()
	for id in range(1,5):sim.spawn(id)
	for i in 9:sim.summon(start,i)
	for i in 16:sim.bolts.append(Clan.launch([1,0,4,5][i%4],start,eye-start))
	sim.tick=1
	sim.enemies[-1].death=2
	sim.enemies[-1].charge=.41
	sim.enemies[-1].release=.17
	sim.enemies[-1].stride=.03
	sim.players[2].shocked=true
	sim.players[3].dry=true
	var bytes=Packet.write(sim)
	var peer=Sim.new()
	var received=Packet.apply(peer,bytes)
	test(peer.players[2].shocked and not peer.players[2].dry and not peer.players[3].shocked and peer.players[3].dry,"La descarga se replica sin alterar la recarga")
	var types=peer.bolts.slice(0,4).map(func(b):return b.kind)
	test(received and peer.enemies[-1].death==2 and peer.enemies[-1].k==8 and types==[0,1,2,3],"Red replica los cuatro proyectiles")
	test(received and peer.enemies[-1].charge>0. and peer.enemies[-1].release>0. and peer.enemies[-1].stride>0. and bytes.size()<1200,"Red a máxima carga · "+str(bytes.size())+" bytes")
	test(sim.level.surface(6.,55.,1.4)>1.,"Aterrizaje sobre murete")
	print("Fallos: ",errors)
	quit(int(errors>0))
