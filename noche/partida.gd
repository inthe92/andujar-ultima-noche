extends RefCounted
# Simulation has no camera, OS input or drawing. All positions, pickups, shots,
# monster decisions and respawns originate here on the authority at 60 Hz.
var level=preload("res://noche/barrio.gd").new()
var players={}
var enemies=[]
var items=[]
var bells=0
var finished=false
var timer=0.
var tick=0
var next_id=0
var rng=RandomNumberGenerator.new()
var bolts=[]
var wave=0.
var online=false
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
const HEIGHT=Clan.HEIGHT
const SIZE=Clan.SIZE
const UP=Vector3.UP
func _init():
	rng.seed=442
	for row in level.SUPPLIES:
		items.append({"p":Vector3(row[0],level.surface(row[0],row[1],4.),row[1]),"kind":row[2],"wait":0.})
	for e in [[38,59,0],[42,57,1],[40,53,3],[8,60,8],[74,63,4],[9,39,5],[6,33,7],[11,44,2],[72,39,4],[76,43,6],[71,35,8],[40,40,2],[25,10,6],[36,9,7],[49,8,2],[57,33,5],[22,52,1],[34,27,0],[28,41,0],[50,41,1],[32,56,9],[50,55,5],[65,14,3],[34,13.8,8],[37.9,6,9],[40,6,10],[42.1,6,11],[20,5,4],[6,16,6],[39,31,2],[73,26,3]]:
		summon(Vector3(e[0],level.surface(e[0],e[1],4.),e[1]),e[2])

func summon(p,k):
	enemies.append({"id":next_id,"p":p,"k":k,"life":Clan.HP[k],"death":0,"flash":0.,"phase":rng.randf()*6.,"dead":0.,"delay":1.1+next_id%6*.28,"awake":false,"path":0.,"way":p,"vy":0.})
	next_id+=1

func spawn(id):
	var best=-INF
	var at=level.STARTS[0]
	if players.size()>0 or timer>0:
		for a in level.STARTS:
			var score=100.
			for other in players.values():score=minf(score,a.distance_to(other.p))
			for e in enemies:
				if e.life>0:score=minf(score,a.distance_to(e.p)-(6. if level.visible(a+UP,e.p+UP) else 0.))
			if score>best:
				best=score
				at=a
	var kills=players[id].kills if id in players else 0
	players[id]={"p":at,"v":Vector3.ZERO,"vy":0.,"dir":Vector2.ZERO,"hp":100,"armour":25,"gun":1,"ammo":16,"kills":kills,"cool":0.,"shot":0.,"hurt":0.,"hit":0.,"angle":0.,"step":0.,"safe":2.,"respawn":3.,"collect":0,"shots":0,"leaps":0,"msg":"","note":0.}

	Arms.init(players[id])

func step(inputs,dt):
	if finished:return
	tick+=1
	timer+=dt
	for id in players.keys():
		var p=players[id]
		if p.hp<=0:
			p.respawn-=dt
			if online and p.respawn<=0:spawn(id)
			continue
		var input=inputs.get(id,{})
		for name_ in ["hurt","hit","safe","note"]:p[name_]=maxf(0,p[name_]-dt)
		if input.is_empty():continue
		p.dir=input.dir
		var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
		var front=Vector3(right.z,0,-right.x)
		var wish=right*input.axes.x-front*input.axes.y
		var ground=level.surface(p.p.x,p.p.z,p.p.y)
		var landed=p.p.y<=ground+.025
		if landed and not input.jump:p.v=p.v.move_toward(Vector3.ZERO,dt*maxf(23.,p.v.length()*9.))
		if landed and input.jump:
			p.vy=7.65
			p.leaps+=1
		if wish.length()>.02:
			var u=wish.normalized()
			var accel=minf(wish.length(),1.)*(10.3 if input.fast else 8.45)-p.v.dot(u)
			if accel>0:p.v+=u*minf(accel,dt*(108. if landed else 23.))
		p.v=p.v.limit_length(12.7)
		p.p=level.slide(p.p,p.v*dt)
		p.step+=p.v.length()*dt*2.15
		p.vy-=21.5*dt
		var y=p.p.y+p.vy*dt
		var floor_y=level.surface(p.p.x,p.p.z,p.p.y)
		if level.BRIDGE.has_point(Vector2(p.p.x,p.p.z)) and p.p.y<2.6 and y>1.55:
			y=1.55
			p.vy=0
		if y<=floor_y:p.vy=0.
		p.p.y=maxf(floor_y,y)
		if Arms.step(p,dt,input.gun,input.fire,input.get("reload",false)):shoot(p,front,right)
		for i in 3:
			if not (bells&(1<<i)) and level.GOALS[i].distance_to(p.p)<1.86:
				bells|=1<<i
				p.collect+=1
				p.msg="CAMPANA ACTIVADA"
				p.note=1.25
				p.hp=mini(100,p.hp+15)
				for j in 3:
					var loc=level.STARTS[(i*3+j)%level.STARTS.size()]
					if loc.distance_to(p.p)>8:summon(loc,(i*3+j+4)%12)
		if bells==7 and p.p.distance_to(level.EXIT)<2.4:finished=true
		for item in items:
			if item.wait>0 or item.p.distance_to(p.p)>1.35:continue
			if item.kind==0:
				if p.hp==100:continue
				p.hp=mini(100,p.hp+35)
			if item.kind==1:
				if p.ammo>=48:continue
				p.ammo=mini(48,p.ammo+9)
			if item.kind==2:
				if p.armour==100:continue
				p.armour=mini(100,p.armour+40)
			p.collect+=1
			p.msg=["BOTIQUÍN","CARTUCHOS","BLINDAJE"][item.kind]
			p.note=.95
			item.wait=[22.,12.,31.][item.kind]
	for item in items:item.wait=maxf(0.,item.wait-dt)
	monsters(dt)

func shoot(p,front,right):
	if not Arms.consume(p):return
	var rows=[]
	var eye=p.p+UP*1.48
	for e in enemies:
		if e.life<=0:continue
		var delta=e.p-eye
		var d=delta.dot(front)
		if d<.04 or d>55:continue
		var aim=tan(p.dir.y)*d-delta.y
		var x=delta.dot(right)
		var radius=SIZE[e.k]+minf(.42,.017*d)
		if absf(x)>radius+.10*d or aim<-.05*d or aim>HEIGHT[e.k]+.05*d:continue
		if not level.visible(eye,e.p+UP*clampf(aim,.22,HEIGHT[e.k]-.05)):continue
		rows.append([d,x,aim,radius,HEIGHT[e.k],e])
	for h in Arms.trace(rows,p):
		var e=h[0]
		e.life-=h[1]
		e.flash=.12
		e.awake=true
		p.hit=.16
		if e.life<=0:
			e.death=2 if p.gun and h[4]<10 and h[3]>=6 else int(h[2]*2>=h[3])
			e.dead=.66
			p.kills+=1

func wound(p,dmg,dir):
	if p.safe>0 or p.hurt>.14 or p.hp<=0:return
	var soak=mini(ceili(dmg*.55),p.armour)
	p.armour-=soak
	p.hp=maxi(0,p.hp-dmg+soak)
	p.hurt=.41
	p.angle=atan2(dir.x,-dir.z)

func monsters(dt):
	for e in enemies.duplicate():
		e.flash=maxf(0,e.flash-dt)
		e.delay-=dt
		if e.life<=0:
			e.dead-=dt
			if e.dead<=0:enemies.erase(e)
			continue
		var best=INF
		var target=null
		for p in players.values():
			if p.hp==0:continue
			var dist=e.p.distance_to(p.p)
			if dist<best:
				best=dist
				target=p
		if not target:continue
		if not e.awake and best>25:continue
		var clear=level.visible(e.p+UP*1.2,target.p+UP*1.2)
		if not e.awake and not clear and best>7:continue
		e.awake=true
		var delta=target.p-e.p
		if best<1.53 and clear and e.delay<=0:
			wound(target,Clan.BITE[e.k],-delta)
			e.delay=1.12
		elif Clan.projectile(e.k)>=0 and best>4 and best<19 and clear and e.delay<=0 and bolts.size()<16:
			bolts.append(Clan.launch(e.k,e.p,delta))
			e.delay=3.6+e.id%5*.24
		if best>1.04:
			e.path-=dt
			var direct=clear and absf(delta.y)<.65 and not level.blocked(e.p+delta.normalized()*.76)
			if direct:e.way=target.p
			elif e.path<=0:
				e.way=level.waypoint(e.p,target.p)
				e.path=.19
			var dir=e.way-e.p
			dir.y=0
			dir=dir.normalized()
			for other in enemies:
				if other.id!=e.id and e.p.distance_squared_to(other.p)<.58:dir+=e.p.direction_to(other.p)*(-1.45)
			var speed=Clan.speed(e,best)
			e.p=level.slide(e.p,dir.limit_length(1.)*dt*speed)
			e.phase+=speed*dt*4.
		elif best<.82 and clear:
			var push=delta.normalized()
			push.y=0.
			target.v+=push*dt*24.
			e.p=level.slide(e.p,-push*dt)
		e.vy-=dt*21.5
		var base=level.surface(e.p.x,e.p.z,e.p.y)
		e.p.y=maxf(base,e.p.y+e.vy*dt)
		if e.p.y<=base:e.vy=0
	for b in bolts.duplicate():
		b.v.y-=b.g*dt
		var q=b.p+b.v*dt
		b.life-=dt
		if not level.visible(b.p,q) or b.life<=0:
			bolts.erase(b)
			continue
		b.p=q
		for p in players.values():
			if p.hp>0 and b.p.distance_to(p.p+UP*1.07)<.71:
				wound(p,10 if b.kind==Clan.RAMO else 12,-b.v)
				b.life=0
				break
		if b.life<=0:bolts.erase(b)
