extends RefCounted
# Simulation runs on the host. Four armouries replace the bell triggers.
const Arms=preload("res://noche/armas.gd")
const LIMIT=10
const LENGTH=480.
const LOADOUT=[Arms.SHOTGUN,Arms.RIFLE,Arms.SHAKER,Arms.BRUSH]
var cooldown=[0.,0.,0.,0.]
var deaths={}
var remaining=LENGTH

func spawn(p,id):
	p.owned=1
	p.gun=Arms.SIDEARM
	p.armour=0
	p.safe=1.5
	p.respawn=2.5
	if not deaths.has(id):deaths[id]=0

func advance(sim,dt):
	if sim.players.size()<2:return
	remaining=maxf(0.,remaining-dt)
	if remaining<=0.:sim.finished=true
	for i in 4:
		cooldown[i]=maxf(0.,cooldown[i]-dt)
		if cooldown[i]>0.:continue
		var point=sim.level.GOALS[i] if i<3 else sim.level.EXIT
		for p in sim.players.values():
			if p.hp<=0 or p.p.distance_to(point)>1.65:continue
			var gun=LOADOUT[i]
			if p.owned&(1<<gun):
				if gun!=Arms.RIFLE or p.reserve>=25:continue
			p.owned|=1<<gun
			if gun==Arms.RIFLE:
				p.rifle=5
				p.reserve=25
			p.collect+=1
			p.msg=Arms.NAMES[gun]
			cooldown[i]=12.
			break

func fire(sim,p,eye,front,right):
	p.safe=0.
	var rows=[]
	for id in sim.players:
		var other=sim.players[id]
		if is_same(other,p) or other.hp<=0:continue
		var delta=other.p-eye
		var d=delta.dot(front)
		if d<.04 or d>70.:continue
		var aim=tan(p.dir.y)*d-delta.y
		var x=delta.dot(right)
		if not Arms.target_in_range(p.gun,d,x,aim,.39,1.85):continue
		if not sim.level.visible(eye,other.p+Vector3.UP*clampf(aim,.15,1.8)):continue
		rows.append([d,x,aim,.39,1.85,{"id":id}])
	for hit in Arms.trace(rows,p):
		var id=hit[0].id
		var victim=sim.players[id]
		if victim.safe>0.:continue
		p.hit=.16
		sim.wound(victim,ceili(hit[1]),p.p-victim.p,p.gun==Arms.SHAKER)
		if victim.hp==0:
			deaths[id]+=1
			p.kills+=1
			Arms.mark_kill(p)
			if p.kills>=LIMIT:
				sim.finished=true
				return

func order(players):
	var ids=players.keys()
	ids.sort_custom(func(a,b):
		if players[a].kills!=players[b].kills:return players[a].kills>players[b].kills
		return deaths.get(a,0)<deaths.get(b,0))
	return ids

func write(buf,players):
	buf.put_u16(ceili(remaining*100))
	for t in cooldown:buf.put_u8(ceili(t))
	for id in players:buf.put_u16(deaths[id])

func read(buf,players):
	remaining=buf.get_u16()/100.
	for i in 4:cooldown[i]=float(buf.get_u8())
	for id in players:deaths[id]=buf.get_u16()
