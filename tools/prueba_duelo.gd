extends SceneTree
const Match=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
func _initialize():
	var s=Match.new()
	s.deathmatch()
	s.spawn(1)
	s.spawn(2)
	var a=s.players[1]
	var b=s.players[2]
	assert(s.enemies.is_empty() and a.owned==1 and a.gun==0)
	a.p=Vector3(40,0,67)
	b.p=Vector3(40,0,64)
	s.shoot(a,Vector3.FORWARD,Vector3.RIGHT)
	assert(b.hp==100 and a.safe==0.)
	b.safe=0.
	for i in 5:
		a.cool=0.
		s.shoot(a,Vector3.FORWARD,Vector3.RIGHT)
	assert(b.hp==0 and a.kills==1 and s.duel.deaths[2]==1)
	for i in 160:s.step({},1./60)
	assert(s.players[2].hp==100 and s.players[2].owned==1)
	a.p=s.level.GOALS[1]
	s.step({},.02)
	assert(a.owned==17 and a.rifle==5 and s.bells==0)
	var copy=Match.new()
	copy.deathmatch()
	assert(Packet.apply(copy,Packet.write(s)))
	assert(copy.duel.deaths[2]==1 and copy.duel.cooldown[1]>0 and copy.players[1].kills==1)
	a.kills=9
	a.p=Vector3(40,0,67)
	b=s.players[2]
	b.p=Vector3(40,0,64)
	b.hp=1
	b.safe=0.
	a.cool=0.
	s.shoot(a,Vector3.FORWARD,Vector3.RIGHT)
	assert(s.finished and a.kills==10)
	print("DUELO OK")
	quit()
