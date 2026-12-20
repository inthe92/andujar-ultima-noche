extends RefCounted

const ZONE=Vector3(-36,0,96)
const RADIUS=6.
const HOLD=180.
var Roof
const INTRO=6.8
const CRASH=5.1
const WAIT=2.
const Pose=preload("res://noche/pose_serpiente.gd")
const SNAKE_HEIGHT=Pose.HEIGHT
const JAW=Pose.JAW
const PIT=Vector3(-36,0,108)
const Shelter=preload("res://noche/refugio.gd")
const RIFLE_BIT=16
const STAIRS=PIT+Vector3(0,0,-3.3)
const RACK=PIT+Vector3(0,-3.6,9)
const PICKUP=RACK+Vector3.LEFT*1.22
const EXIT=PIT+Vector3(0,-3.6,17.4)
const SYNC_BYTES=38
enum Stage { RESCUE, FLARES, DEFENSE, ROOF, BOSS, SHELTER }
const STAGES=["RESCATES","BENGALAS","DEFENSA","AZOTEA","SERPIENTE","REFUGIO"]
var checkpoint={}
var retries=0
var guards_spawned=false
var waiting=0.
var elapsed=0.
var kills=0
var total=0
var secrets=0
var resumed=false
var chapter=0
var entrance=0.
var flight=0.
var muzzle=PIT
var impact=false
const AID=1.6
const REWARDS=["SALUD","BLINDAJE","CARTUCHOS","SALUD","BLINDAJE"]
const PADS=[Vector3(-4,0,0),Vector3(0,0,-4),Vector3(4,0,0),Vector3(0,0,4)]
const GUNS=[2,3]
const SHOTGUN_BIT=1<<preload("res://noche/armas.gd").SHOTGUN
const LOCK_SECONDS=4.
const SIREN=preload("res://noche/alarma_coche.mp3")
var car:Node3D
var lock_time=0.
var alarm=0.
var alarm_target=0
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

static func partners(size):
	return clampi(size-1,0,3)

static func boss_health(size):
	return 2100+1050*partners(size)

static func incoming(damage,size):
	return roundi(damage*(1.+.1*partners(size)))

func setup(level):
	Roof=level.Roof
	civilians=level.GOALS.duplicate()
	for p in [Vector3(-19,0,38),Vector3(10,0,-55)]:civilians.append(nearby(level,p))
	car=level.patrol_car
	for p in [Vector3(44,0,-19),Vector3(16,0,68)]:caches.append(nearby(level,p))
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

func stage():
	if chapter:return Stage.SHELTER
	if peak:return Stage.BOSS
	if held>=HOLD:return Stage.ROOF
	if launched==15:return Stage.DEFENSE
	if aid.min()>=AID:return Stage.FLARES
	return Stage.RESCUE

# Only the authority keeps the rewind state. Reuse the network representation
# for mission flags, but keep the full AI state needed to resume simulation.
func save_checkpoint(sim,preview=false):
	var buf=StreamPeerBuffer.new()
	write(buf)
	checkpoint={"mission":buf.data_array,"preview":preview,"bells":sim.bells,"players":sim.players.duplicate(true),
		"enemies":sim.enemies.duplicate(true),"items":sim.items.duplicate(true),"next_id":sim.next_id,
		"drops":sim.drops.duplicate(true),"loot_state":sim.loot_rng.state}

func retry(sim):
	var serial=(retries+1)%16
	var buf=StreamPeerBuffer.new()
	buf.data_array=checkpoint.mission
	read(buf)
	if lock_time<LOCK_SECONDS:lock_time=0.
	alarm=0.
	retries=serial
	phase=0.
	entrance=0.
	sim.bells=checkpoint.bells
	sim.enemies=checkpoint.enemies.duplicate(true)
	sim.items=checkpoint.items.duplicate(true)
	sim.drops=checkpoint.drops.duplicate(true)
	sim.loot_rng.state=checkpoint.loot_state
	sim.next_id=checkpoint.next_id
	sim.bolts.clear()
	for id in sim.players.keys():
		sim.spawn(id)
		var p=sim.players[id]
		if not checkpoint.players.has(id):
			p.kills=0
			p.owned=1
			continue
		var old=checkpoint.players[id]
		for key in ["owned","kills","brush_spares","brush_left","brush_blood","shaker_blood","ammo","tube","gun","mag"]:
			p[key]=old[key]
		p.swap_from=p.gun
		if checkpoint.preview:
			p.p=old.p
			p.dir=old.dir
			p.elevated=old.elevated
		elif stage()<=Stage.FLARES:
			p.p=old.p
			p.dir=old.dir
			p.p.y=sim.level.surface(p.p.x,p.p.z,p.p.y)

func place_player(p,index):
	var offset=Vector3.RIGHT*(index%2*2-1)*.86+Vector3.BACK*(index/2)*1.6
	if peak:
		p.p=Roof.PAD+offset
		p.elevated=true
		p.dir=Pose.look_from(self,p.p+Vector3.UP*1.48)
	elif held>=HOLD:
		p.p=Roof.BASE+Roof.FRAME.basis*Vector3(2.+index/2*1.6,0,offset.x*.7)
		p.dir=Vector2(-PI*.5+.165,.35)
	elif launched==15:
		p.p=ZONE+offset

func refuge(sim):
	chapter=1
	total=sim.next_id+1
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
	resumed=true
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
			if p.owned&RIFLE_BIT and p.p.distance_to(PICKUP)<1.67:p.reserve=25
			if p.p.distance_to(PICKUP)<1.67 and not p.owned&RIFLE_BIT:equip(p)
			if p.p.distance_to(PIT+Vector3(1.21,-3.6,8.15))<.86:secrets|=4
			if p.p.z>=EXIT.z:sim.finished=true

func beside_car(point):
	if not car or chapter or held>=HOLD:return false
	var local=car.transform.affine_inverse()*point
	var edge=Vector2(absf(local.x)-2.225,absf(local.z)-.89).max(Vector2.ZERO)
	return absf(local.y)<1. and edge.length_squared()<1.6*1.6

func patrol_pickup(sim,dt):
	alarm=maxf(0.,alarm-dt)
	var attended=false
	for id in sim.players:
		var p=sim.players[id]
		if p.hp<=0 or p.owned&SHOTGUN_BIT or not beside_car(p.p):continue
		# One lock for the team. Extra players cannot speed it up.
		if not attended and lock_time<LOCK_SECONDS:
			attended=true
			lock_time+=dt
			if lock_time>=LOCK_SECONDS-.00001:
				lock_time=LOCK_SECONDS
				alarm=SIREN.get_length()
				alarm_target=id
				send_group(sim,p.p,[1,7,0,8],4)
		if lock_time>=LOCK_SECONDS:
			p.owned|=SHOTGUN_BIT
			p.collect+=1
	if not attended and lock_time<LOCK_SECONDS:lock_time=0.
	if alarm<=0. or held>=HOLD:return
	var victim=sim.players.get(alarm_target)
	var goal=victim.p if victim and victim.hp>0 else car.position
	for e in sim.enemies:
		if e.life>0 and e.k not in [sim.Clan.BIRD,sim.Clan.HORSE] and e.p.distance_to(car.position)<36.:
			e.memory=5.
			e.last_seen=goal
			e.awake=true

func advance(sim,dt):
	if sim.finished:return
	elapsed+=dt
	if chapter:
		after_boss(sim)
		return
	patrol_pickup(sim,dt)
	for p in sim.players.values():
		if p.hp<=0:continue
		for i in caches.size():
			var bit=1<<GUNS[i]
			if p.owned&bit:continue
			if p.p.distance_to(caches[i])<1.8 and sim.level.visible(p.p+Vector3.UP,caches[i]+Vector3.UP):
				p.owned|=bit
				secrets|=1<<i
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
	if checkpoint.is_empty() or checkpoint.bells!=31:save_checkpoint(sim)
	for i in 4:
		if not found&(1<<i) and occupied(sim,hidden[i],1.65):found|=1<<i
	if found!=15:return
	if launched!=15:
		for i in 4:
			if occupied(sim,ZONE+PADS[i],1.45):launched|=1<<i
		if launched!=15:return
		save_checkpoint(sim)
	if peak>0:
		serpent(sim,dt)
		return
	if held>=HOLD:
		rooftop(sim,dt)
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
		defending=false
		sim.enemies.clear()
		sim.bolts.clear()
		save_checkpoint(sim)

func rooftop(sim,dt):
	if not guards_spawned:
		if not sim.players.values().any(func(p):return p.hp>0 and Roof.on_deck(p.p)):return
		guards_spawned=true
		for point in Roof.guards:
			sim.summon(point,sim.Clan.POLICE)
			sim.enemies.back().sentry=true
	if sim.enemies.any(func(e):return e.life>0):return
	waiting=minf(WAIT,waiting+dt) if occupied(sim,Roof.PAD,3.55) else 0.
	if waiting<WAIT:return
	peak=boss_health(sim.players.size())
	boss.life=float(peak)
	entrance=INTRO
	sim.bolts.clear()
	save_checkpoint(sim)

func serpent(sim,dt):
	if boss.life<=0:
		refuge(sim)
		return
	if entrance>0.:
		entrance=maxf(0.,entrance-dt)
		return
	var rage=boss.life<peak*.5
	boss.flash=maxf(0.,boss.flash-dt)
	if warning>0.:
		# Lock the target through the wind-up, strike and projectile flight.
		warning=maxf(0.,warning-dt)
		if warning>0.:return
		impact=true
		for p in sim.players.values():
			if p.p.distance_to(venom)<2.7 and sim.level.visible(venom+Vector3.UP,p.p+Vector3.UP):
				sim.wound(p,30,muzzle-p.p)
		return
	phase+=dt*(1.6 if rage else 1.)
	boss.p.x=ZONE.x+sin(phase)*3.2
	warning-=dt
	if impact and warning> -1.25:return
	var distance=INF
	var origin=Pose.anchor(self)
	for p in sim.players.values():
		var d=p.p.distance_to(origin)
		if p.hp>0 and d<distance and (p.elevated or sim.level.visible(origin+Vector3.UP*JAW,p.p+Vector3.UP)):
			distance=d
			venom=p.p
			if not p.elevated:venom.y=sim.level.surface(p.p.x,p.p.z,p.p.y)
	if distance<INF:
		flight=1.48 if rage else 1.82
		muzzle=Pose.head(self,Pose.RELEASE)*Pose.LIPS
		warning=flight
		impact=false

func reinforce(sim):
	var types=[1,7,0,8,6,2] if wave%2==1 else [3,12,1,7,12,6]
	send_group(sim,ZONE,types,4+2*partners(sim.players.size()))

func send_group(sim,goal,types,budget):
	# Vary the approach each match. Keep the centre clear and respect the sprite budget.
	var pool=sim.level.reachable.filter(func(p):
		var d=goal.distance_to(p)
		return d>12. and d<20. and sim.level.visible(p+Vector3.UP,goal+Vector3.UP))
	pool.shuffle()
	var remaining=mini(budget,45-sim.enemies.size())
	for p in pool:
		if remaining<=0:break
		if sim.players.values().any(func(a):return a.p.distance_to(p)<8.):continue
		if sim.enemies.any(func(e):return e.p.distance_to(p)<2.5):continue
		sim.summon(p,types[(budget-remaining)%types.size()])
		var e=sim.enemies.back()
		e.memory=8.
		e.last_seen=goal
		remaining-=1

func write(buf):
	# The lock and siren never run together. Use spare bits in wave (12
	# waves) and secrets (3 flags) to keep the 4-player packet at 1200 B.
	var patrol=floori(lock_time*64./LOCK_SECONDS)+ceili(alarm*16.)
	for t in aid:buf.put_u8(roundi(t/AID*255))
	buf.put_u16(floori(held*100))
	buf.put_u8(wave*2+int(defending)|((patrol>>5)<<5))
	buf.put_u8(found|(launched<<4))
	buf.put_u16(peak)
	buf.put_u16(maxi(0,ceili(boss.life)))
	buf.put_16(roundi(boss.p.x*100))
	buf.put_u8(roundi(boss.flash*255))
	buf.put_16(roundi(venom.x*100))
	buf.put_16(roundi(venom.y*100))
	buf.put_16(roundi(venom.z*100))
	buf.put_16(roundi(maxf(-2.,warning)*1000))
	buf.put_u16(ceili(entrance*1000))
	buf.put_u8(roundi(flight*100))
	buf.put_16(roundi(muzzle.x*100))
	buf.put_u8(int(impact)|(chapter<<1)|(int(resumed)<<2)|(int(guards_spawned)<<3)|(retries<<4))
	buf.put_u8(roundi(waiting*100))
	buf.put_u32(roundi(elapsed*100))
	buf.put_u8(kills)
	buf.put_u8(total)
	buf.put_u8(secrets|((patrol&31)<<3))

func read(buf):
	for i in 5:aid[i]=buf.get_u8()*AID/255.
	held=buf.get_u16()/100.
	var flags=buf.get_u8()
	defending=bool(flags&1)
	wave=(flags&31)>>1
	var mask=buf.get_u8()
	found=mask&15
	launched=mask>>4
	peak=buf.get_u16()
	boss.life=float(buf.get_u16())
	boss.p.x=buf.get_16()/100.
	boss.flash=buf.get_u8()/255.
	venom=Vector3(buf.get_16()/100.,buf.get_16()/100.,buf.get_16()/100.)
	warning=buf.get_16()/1000.
	entrance=buf.get_u16()/1000.
	flight=buf.get_u8()/100.
	muzzle=Pose.head(self,Pose.RELEASE)*Pose.LIPS if flight>0. else PIT
	muzzle.x=buf.get_16()/100.
	var state=buf.get_u8()
	impact=bool(state&1)
	chapter=(state>>1)&1
	resumed=bool(state&4)
	guards_spawned=bool(state&8)
	retries=state>>4
	waiting=buf.get_u8()/100.
	elapsed=buf.get_u32()/100.
	kills=buf.get_u8()
	total=buf.get_u8()
	var loot=buf.get_u8()
	secrets=loot&7
	var patrol=(flags&224)|(loot>>3)
	lock_time=mini(64,patrol)*LOCK_SECONDS/64.
	alarm=maxi(0,patrol-64)/16.
