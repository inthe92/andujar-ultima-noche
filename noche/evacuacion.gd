extends RefCounted

const ZONE=Vector3(-36,0,96)
const RADIUS=6.
const HOLD=180.
const INTRO=4.2
const PIT=Vector3(-36,0,108)
const Shelter=preload("res://noche/refugio.gd")
const RIFLE_BIT=16
const STAIRS=PIT+Vector3(0,0,-3.3)
const RACK=PIT+Vector3(0,-3.6,9)
const RADIO=PIT+Vector3(0,-3.6,17)
# 0 siege, 1 shelter open, 2 retrieve the battery, 3 return to the radio.
var chapter=0
var entrance=0.
var flight=0.
var muzzle=PIT
var impact=false
const AID=1.6
const REWARDS=["SALUD","BLINDAJE","CARTUCHOS","SALUD","BLINDAJE"]
const PADS=[Vector3(-4,0,0),Vector3(0,0,-4),Vector3(4,0,0),Vector3(0,0,4)]
const GUNS=[1,2,3,1]
var civilians=[]
var caches=[]
var hidden=[]
var aid=[0.,0.,0.,0.,0.]
var found=0
var launched=0
var held=0.
var defending=false
var wave=0
var boss={"id":255,"p":PIT,"life":0.,"flash":0.}
var peak=0
var phase=0.
var venom=Vector3.ZERO
var warning=0.

func setup(level):
	civilians=level.GOALS.duplicate()
	for p in [Vector3(-19,0,38),Vector3(10,0,-55)]:civilians.append(nearby(level,p))
	for p in [Vector3(-8,0,30),Vector3(44,0,-19),Vector3(16,0,68),Vector3(-30,0,68)]:caches.append(nearby(level,p))
	for p in [Vector3(1,0,-74),Vector3(78,0,29),Vector3(8,0,84),Vector3(-48,0,101)]:hidden.append(nearby(level,p))

static func nearby(level,target):
	var best=level.reachable[0]
	for p in level.reachable:
		if p.distance_squared_to(target)<best.distance_squared_to(target):best=p
	return best

static func count(mask):
	var total=0
	for i in 5:total+=int(bool(mask&(1<<i)))
	return total

func occupied(sim,point,r):
	for p in sim.players.values():
		if p.hp>0 and p.p.distance_to(point)<r and sim.level.visible(p.p+Vector3.UP,point+Vector3.UP):return true
	return false

func refuge(sim):
	chapter=1
	sim.bells=31
	found=15
	launched=15
	peak=maxi(1,peak)
	boss.life=0.
	entrance=0.
	warning=0.
	sim.enemies.clear()
	sim.bolts.clear()

func equip(p):
	p.owned|=RIFLE_BIT
	p.rifle=5
	p.reserve=25
	p.collect+=1

func resume_at_shelter(sim):
	refuge(sim)
	var i=0
	for p in sim.players.values():
		p.p=RACK+Vector3(0,0,-2.-i)
		p.v=Vector3.ZERO
		p.vy=0.
		i+=1

func after_boss(sim):
	for p in sim.players.values():
		if p.hp<=0:continue
		if p.p.y< -2.:
			p.hp=100
			p.armour=100
			p.hurt=0.
			p.safe=1.
			if p.owned&RIFLE_BIT and p.p.distance_to(RACK)<1.9:p.reserve=25
			if p.p.distance_to(RACK)<1.9 and not p.owned&RIFLE_BIT:equip(p)
			if p.p.distance_to(RADIO)<1.55:
				if chapter==1:
					chapter=2
					for i in 15:
						var point=sim.level.reachable[(i*137+34)%sim.level.reachable.size()]
						if point.distance_to(PIT)>15.:sim.summon(point,[0,1,6,7,8][i%5])
					for i in 4:
						var point=nearby(sim.level,civilians[1]+Vector3(-5+i*3,0,4))
						if not sim.enemies.any(func(e):return point.distance_to(e.p)<1.5):sim.summon(point,i)
				elif chapter==3:sim.finished=true
		elif chapter==2 and p.p.distance_to(civilians[1])<2.1:chapter=3

func advance(sim,dt):
	if chapter:
		after_boss(sim)
		return
	for p in sim.players.values():
		if p.hp<=0:continue
		for i in caches.size():
			var bit=1<<GUNS[i]
			if p.owned&bit:continue
			if p.p.distance_to(caches[i])<1.8 and sim.level.visible(p.p+Vector3.UP,caches[i]+Vector3.UP):
				p.owned|=bit
				p.collect+=1
	for i in 5:
		if sim.bells&(1<<i):continue
		if not occupied(sim,civilians[i],2.65):
			aid[i]=maxf(0.,aid[i]-dt*.5)
			continue
		aid[i]=minf(AID,aid[i]+dt)
		if aid[i]<AID:continue
		sim.bells|=1<<i
		for p in sim.players.values():
			if p.hp<=0:continue
			match i:
				0,3:p.hp=mini(p.hp+45,100)
				1,4:p.armour=mini(p.armour+45,100)
				2:p.ammo=mini(p.ammo+16,48)
	if sim.bells!=31:return
	for i in 4:
		if not found&(1<<i) and occupied(sim,hidden[i],1.65):found|=1<<i
	if found!=15:return
	for i in 4:
		if occupied(sim,ZONE+PADS[i],1.45):launched|=1<<i
	if launched!=15:return
	if peak>0:
		serpent(sim,dt)
		return
	defending=occupied(sim,ZONE,RADIUS)
	if not defending:return
	if held>=wave*15.:
		wave+=1
		reinforce(sim)
		if wave%3==0:
			for p in sim.players.values():
				if p.hp>0 and p.p.distance_to(ZONE)<RADIUS:
					p.hp=mini(100,p.hp+25)
					p.ammo=mini(48,p.ammo+8)
	held=minf(HOLD,held+dt)
	if held>=HOLD-.00001:
		held=HOLD
		peak=900+500*sim.players.size()
		boss.life=float(peak)
		entrance=INTRO
		defending=false

func serpent(sim,dt):
	if boss.life<=0:
		refuge(sim)
		return
	if entrance>0.:
		entrance=maxf(0.,entrance-dt)
		return
	var rage=boss.life<peak*.5
	phase+=dt*(1.6 if rage else 1.)
	boss.flash=maxf(0.,boss.flash-dt)
	if warning>0.:
		# Keep the jaw at the point of emission while the stream leaves it.
		warning=maxf(0.,warning-dt)
		if warning>0.:return
		impact=true
		for p in sim.players.values():
			if p.p.distance_to(venom)<2.7 and sim.level.visible(venom+Vector3.UP,p.p+Vector3.UP):
				sim.wound(p,30,boss.p-p.p)
		return
	boss.p.x=ZONE.x+sin(phase)*3.2
	warning-=dt
	if impact and warning> -1.25:return
	var distance=INF
	for p in sim.players.values():
		var d=p.p.distance_to(boss.p)
		if p.hp>0 and d<distance and sim.level.visible(boss.p+Vector3.UP*4.,p.p+Vector3.UP):
			distance=d
			venom=Vector3(p.p.x,0,p.p.z)
	if distance<INF:
		muzzle=boss.p+Vector3.UP*4.12
		flight=1.05 if rage else 1.4
		warning=flight
		impact=false

func reinforce(sim):
	# Vary the approach each match. Keep the centre clear and respect the sprite budget.
	var pool=sim.level.reachable.filter(func(p):
		var d=ZONE.distance_to(p)
		return d>12. and d<20. and sim.level.visible(p+Vector3.UP,ZONE+Vector3.UP))
	pool.shuffle()
	var types=[1,7,0,8,6,2] if wave%2==1 else [3,12,1,7,12,6]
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
	buf.put_u8(found|(launched<<4))
	buf.put_u16(peak)
	buf.put_u16(maxi(0,ceili(boss.life)))
	buf.put_16(roundi(boss.p.x*100))
	buf.put_u8(roundi(boss.flash*255))
	buf.put_16(roundi(venom.x*100))
	buf.put_16(roundi(venom.z*100))
	buf.put_16(roundi(maxf(-2.,warning)*1000))
	buf.put_u16(ceili(entrance*1000))
	buf.put_u8(roundi(flight*100))
	buf.put_16(roundi(muzzle.x*100))
	buf.put_u8(int(impact)|(chapter<<1))

func read(buf):
	for i in 5:aid[i]=buf.get_u8()*AID/255.
	held=buf.get_u16()/100.
	var flags=buf.get_u8()
	defending=bool(flags&1)
	wave=flags>>1
	var mask=buf.get_u8()
	found=mask&15
	launched=mask>>4
	peak=buf.get_u16()
	boss.life=float(buf.get_u16())
	boss.p.x=buf.get_16()/100.
	boss.flash=buf.get_u8()/255.
	venom=Vector3(buf.get_16()/100.,0,buf.get_16()/100.)
	warning=buf.get_16()/1000.
	entrance=buf.get_u16()/1000.
	flight=buf.get_u8()/100.
	muzzle=Vector3(buf.get_16()/100.,4.12,PIT.z)
	var state=buf.get_u8()
	impact=bool(state&1)
	chapter=state>>1
