extends SceneTree

const Clan=preload("res://noche/cofradia.gd")
const Behavior=preload("res://noche/conducta.gd")
const Sim=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
const DT=1./60.
var errors=0

func test(ok:bool,label:String):
	if not ok:errors+=1
	print("OK " if ok else "FALLO ",label)

func _initialize():
	var sim=Sim.new()
	var peer=Sim.new()
	sim.spawn(1)
	sim.enemies.clear()
	sim.summon(Vector3(40,0,55),Clan.POLICE)
	var e=sim.enemies.front()
	e.delay=0.
	var poses=[]
	var shots=0
	var last_rounds=e.rounds
	var reloading=0
	var locked=true
	var sync=true
	var flash=true
	# Let a full magazine run out and wait for the next shot.
	for frame in 1100:
		sim.step({},DT)
		var pose=Behavior.pose(e)
		if poses.is_empty() or pose!=poses.back():
			poses.append(pose)
			sync=sync and Packet.apply(peer,Packet.write(sim)) and Behavior.pose(peer.enemies.front())==pose
		if e.rounds<last_rounds:
			shots+=1
			flash=flash and pose==Clan.Pose.FIRE and sim.bolts.size()==1 and sim.bolts[0].kind==Clan.BALA
			if shots==4:break
		if e.reload_left>0.:
			reloading+=1
			locked=locked and e.rounds==0 and e.charge==0. and e.release==0. and e.stride==0.
		last_rounds=e.rounds
	test(shots==4 and e.rounds==2 and reloading>=98 and reloading<=101,"Tres disparos, recarga de 1,65 s y nuevo disparo")
	test(locked and reloading>0,"Sin movimiento ni disparos durante la recarga")
	test(flash and shots>0,"La bala sale durante el fogonazo")
	test(sync,"El cliente recibe cada cambio de pose")
	test(poses.count(Clan.Pose.MAG_OUT)==1 and poses.find(Clan.Pose.MAG_IN)==poses.find(Clan.Pose.MAG_OUT)+1 and poses.count(Clan.Pose.MAG_IN)==1,"Saca y coloca el cargador una vez")
	test(poses.slice(0,4)==[Clan.Pose.RAISE,Clan.Pose.AIM,Clan.Pose.FIRE,Clan.Pose.AIM],"Sube, apunta, dispara y recupera")
	var sp=Clan.icon()
	var cells=[]
	var stable=true
	for i in 6:
		Clan.dress(sp,Clan.POLICE,true,i)
		cells.append(sp.region_rect)
		stable=stable and not sp.flip_h and Rect2(Vector2.ZERO,sp.texture.get_size()).encloses(sp.region_rect)
		for j in i:stable=stable and not cells[i].intersects(cells[j])
	sp.free()
	test(stable,"Seis celdas independientes, sin invertir la mano")
	e.rounds=1
	e.charge=.2
	e.flash=.14
	Behavior.tick(e,DT)
	test(e.charge==0. and e.rounds==1,"Una herida interrumpe el apuntado sin gastar munición")
	sim.bolts.clear()
	for i in Clan.BOLT_CAP:sim.bolts.append({})
	sim.enemy_attack(e,null,10.)
	test(e.rounds==1 and e.release==0.,"Sin disparo ni consumo si se alcanza el límite de proyectiles")
	e.aim=e.p+Vector3(0,1.08,10)
	var bolt=Clan.aimed_shot(e,e.p)
	test(is_equal_approx(bolt.p.y,Clan.GUN_HEIGHT) and is_equal_approx(bolt.p.x,e.p.x-Clan.GUN_SIDE) and bolt.v.normalized().is_equal_approx(bolt.p.direction_to(e.aim)),"La bala nace en la mano derecha y sigue la dirección fijada")
	print("Fallos: ",errors)
	quit(int(errors>0))
