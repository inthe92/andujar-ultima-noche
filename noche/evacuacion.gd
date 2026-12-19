extends RefCounted

const ZONE=Vector3(-36,0,96)
const RADIUS=6.
const HOLD=16.
const AID=1.6
const REWARDS=["SALUD","BLINDAJE","CARTUCHOS"]
var aid=[0.,0.,0.]
var held=0.
var defending=false
var wave=0

static func count(mask):
	return int(bool(mask&1))+int(bool(mask&2))+int(bool(mask&4))

func occupied(sim,point,r):
	for p in sim.players.values():
		if p.hp>0 and p.p.distance_to(point)<r and sim.level.visible(p.p+Vector3.UP,point+Vector3.UP):return true
	return false

func advance(sim,dt):
	for i in 3:
		if sim.bells&(1<<i):continue
		if not occupied(sim,sim.level.GOALS[i],2.65):
			aid[i]=maxf(0.,aid[i]-dt*.5)
			continue
		aid[i]=minf(AID,aid[i]+dt)
		if aid[i]<AID:continue
		sim.bells|=1<<i
		for p in sim.players.values():
			if p.hp<=0:continue
			match i:
				0:p.hp=mini(p.hp+45,100)
				1:p.armour=mini(p.armour+45,100)
				2:p.ammo=mini(p.ammo+16,48)
	defending=count(sim.bells)>=2 and occupied(sim,ZONE,RADIUS)
	if not defending:return
	if wave==0 or (wave==1 and held>=HOLD*.5):
		wave+=1
		reinforce(sim)
	held=minf(HOLD,held+dt)
	if held>=HOLD:sim.finished=true

func reinforce(sim):
	# Vary the approach each match. Keep the centre clear and respect the sprite budget.
	var pool=sim.level.reachable.filter(func(p):
		var d=ZONE.distance_to(p)
		return d>12. and d<20. and sim.level.visible(p+Vector3.UP,ZONE+Vector3.UP))
	pool.shuffle()
	var types=[1,7,0,8,6,2] if wave==1 else [3,12,1,7,12,6]
	var remaining=mini(3+sim.players.size(),45-sim.enemies.size())
	for p in pool:
		if remaining<=0:break
		if sim.players.values().any(func(a):return a.p.distance_to(p)<8.):continue
		if sim.enemies.any(func(e):return e.p.distance_to(p)<2.5):continue
		sim.summon(p,types[(3+sim.players.size()-remaining)%types.size()])
		var e=sim.enemies.back()
		e.memory=8.
		e.last_seen=ZONE
		remaining-=1

func write(buf):
	for t in aid:buf.put_u8(roundi(t/AID*255))
	buf.put_u16(roundi(held*100))
	buf.put_u8(wave*2+int(defending))

func read(buf):
	for i in 3:aid[i]=buf.get_u8()*AID/255.
	held=buf.get_u16()/100.
	var flags=buf.get_u8()
	defending=bool(flags&1)
	wave=flags>>1
