extends RefCounted
const Walk=preload("res://noche/marcha.gd")
# Simulation has no camera, OS input or drawing. All positions, pickups, shots,
# monster decisions and respawns originate here on the authority at 60 Hz.
var level
var players={}
var enemies=[]
var items=[]
const DROP_LIMIT=6
var drops=[]
var loot_rng=RandomNumberGenerator.new()
var bells=0
var rescue
var duel
var finished=false
var timer=0.
var tick=0
var next_id=0
var rng=RandomNumberGenerator.new()
var bolts=[]
var wave=0.
var online=false
var tour=false
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
const Behavior=preload("res://noche/conducta.gd")
const HEIGHT=Clan.HEIGHT
const SIZE=Clan.SIZE
const UP=Vector3.UP
# Punto de partida, tipo y radio de alerta. No hay generador durante la partida.
const ENCOUNTERS=[
 [Vector3(-8,0,-86),0,8.5], # Ollerías, tras el coche rojo.
 [Vector3(64,0,-17),4,10.], # Patrulla de Ollerías.
 [Vector3(90,0,10),5,7.], # Ambulancias del extremo este.
 [Vector3(40,0,30),8,8.], # Estrechamiento de Hoyo.
 [Vector3(50,0,96),6,9.], # Fondo de Truco.
 [Vector3(-51.5,0,92),1,7.5] # Ambulancia siniestrada junto al colegio.
]
var isolated=false
var empty_city=false

func _init(district=null,empty=false):
	empty_city=empty
	level=district if district!=null else preload("res://noche/barrio.gd").new()
	rng.seed=442
	for row in level.SUPPLIES:
		items.append({"p":Vector3(row[0],level.surface(row[0],row[1],4.),row[1]),"kind":row[2],"wait":0.})
	if empty_city:return
	var positions=level.enemies if district!=null else [[38,59,0],[42,57,1],[40,53,3],[8,60,8],[74,63,4],[9,39,5],[6,33,7],[11,44,2],[72,39,4],[76,43,6],[71,35,8],[40,40,2],[25,10,6],[36,9,7],[49,8,2],[57,33,5],[22,52,1],[34,27,0],[28,41,0],[50,41,1],[32,56,9],[50,55,5],[65,14,3],[34,13.8,8],[37.9,6,9],[40,6,10],[42.1,6,11],[20,5,4],[6,16,6],[39,31,2],[73,26,3]]
	for e in positions:
		summon(Vector3(e[0],level.surface(e[0],e[1],4.),e[1]),e[2])

func deathmatch():
	duel=preload("res://noche/duelo.gd").new()
	enemies.clear()
	online=true

func isolated_encounters(previous):
	isolated=true
	if previous and previous.isolated and not previous.enemies.any(func(e):return e.has("remote_pose")):
		enemies=previous.enemies.filter(func(e):return e.life>0)
		next_id=previous.next_id
		return
	for entry in ENCOUNTERS:
		add_enemy(entry[0],entry[1])

func summon(p,k):
	if empty_city:return
	add_enemy(p,k)

func add_enemy(p,k):
	if k==Clan.BIRD:p.y=1.55
	var enemy={
		"id":next_id,"p":p,"home":p,"patrol":next_id%4,"pause":0.,"k":k,
		"life":Clan.HP[k],"death":0,"flash":0.,"cut":false,"phase":rng.randf()*6.,"dead":0.,
		"delay":1.1+next_id%6*.28,"awake":false,"path":0.,"way":p,"goal":p,"last_seen":p,"vy":0.
	}
	Behavior.init(enemy)
	enemies.append(enemy)
	next_id+=1

func spawn(id):
	var best=-INF
	var at=level.STARTS[0]
	if players.size()>0 or timer>0:
		var candidates=level.STARTS
		if timer==0. and "reachable" in level and not level.reachable.is_empty():
			var origin=level.STARTS[0]
			candidates=level.reachable.filter(func(point):return point.distance_to(origin)<7. and level.visible(origin,point))
		for a in candidates:
			var score=100.
			var occupied=players.values().any(func(other):return other.hp>0 and other.p.distance_to(a)<2.)
			if occupied:continue
			for other in players.values():score=minf(score,a.distance_to(other.p))
			for e in enemies:
				if e.life>0:score=minf(score,a.distance_to(e.p)-(6. if level.visible(a+UP,e.p+UP) else 0.))
			if score>best:
				best=score
				at=a
	var kills=players[id].kills if id in players else 0
	players[id]={"p":at,"v":Vector3.ZERO,"vy":0.,"dir":Vector2.ZERO,"hp":100,"armour":0 if empty_city else 25,"gun":0 if rescue or empty_city else 1,"owned":players[id].owned if players.has(id) else (1 if rescue else 15),"ammo":16,"kills":kills,"cool":0.,"shot":0.,"hurt":0.,"shocked":false,"hit":0.,"angle":0.,"step":0.,"safe":2.,"respawn":3.,"collect":0,"shots":0,"leaps":0,"msg":"","note":0.}

	Arms.init(players[id])
	if empty_city and rescue:players[id].balas=45
	players[id].elevated=false
	players[id].on_ladder=false
	if duel:duel.spawn(players[id],id)
	if rescue and rescue.chapter:
		players[id].p=rescue.RACK-Vector3.BACK*2.
		if players[id].owned&rescue.RIFLE_BIT:rescue.equip(players[id])
	elif rescue:rescue.place_player(players[id],players.keys().find(id))

func step(inputs,dt):
	if finished:return
	tick+=1
	if rescue and online and not players.is_empty() and players.values().all(func(p):return p.hp<=0):
		var first=players.values()[0]
		first.respawn-=dt
		if first.respawn<=0.:rescue.retry(self)
		return
	if rescue and rescue.entrance>0.:
		rescue.advance(self,dt)
		return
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
		var underground=rescue and rescue.chapter and p.p.y<0.
		var ground=p.p.y if underground or p.elevated else level.surface(p.p.x,p.p.z,p.p.y)
		var landed=p.p.y<=ground+.025
		p.v=Walk.velocity(p.v,input.axes,p.dir.x,landed,dt,input.get("fast",false))
		var grabbed=false
		if empty_city and rescue:
			for e in enemies:
				if not e.has("mordisco") or e.life<=0:continue
				var away=p.p-e.p
				if absf(away.y)>.48 or away.length_squared()>1.:continue
				if e.mordisco.sujeta():
					grabbed=true
					p.v=p.v.limit_length(.24)
				# Impide que la cámara atraviese el cuerpo sin bloquear la retirada.
				away.y=0.
				if away.length_squared()<.68*.68 and p.v.dot(away)<0.:
					var normal=away.normalized()
					if not e.mordisco.sujeta():
						# Un roce de costado hace que el agente ceda el paso.
						var side=normal.cross(UP)
						if side.dot(p.v)>0.:side=-side
						e.p=level.slide(e.p,(side-normal*.45)*dt*2.35)
					p.v=p.v.slide(normal)
		if landed and input.jump and not underground and not p.elevated and not grabbed:
			p.vy=7.65
			p.leaps+=1
		var previous=p.p
		if rescue and rescue.chapter and (underground or p.p.distance_to(rescue.PIT)<5.):
			p.p=rescue.Shelter.move(p.p,p.v*dt,rescue.PIT,level)
		elif empty_city and level.has_roof:
			var climb_axis=0. if rescue and rescue.launched else input.axes.y
			p.p=level.Roof.move(p,p.v*dt,level,not rescue or rescue.held>=rescue.HOLD,climb_axis,dt)
			if rescue:p.p=rescue.guiar(previous,rescue.limit_move(previous,p.p),p)
		elif rescue:
			p.p=rescue.Roof.move(p,p.v*dt,level,rescue.held>=rescue.HOLD,input.axes.y,dt)
		else:p.p=level.slide(p.p,p.v*dt)
		if p.on_ladder:p.step+=absf(p.p.y-previous.y)*2.15
		elif landed:p.step+=Vector2(p.p.x-previous.x,p.p.z-previous.z).length()*Walk.STRIDE
		p.vy-=21.5*dt
		var y=p.p.y+p.vy*dt
		var floor_y=p.p.y if p.p.y<0. or p.elevated else level.surface(p.p.x,p.p.z,p.p.y)
		if p.elevated:
			y=floor_y
			p.vy=0.
		if level.BRIDGE.has_point(Vector2(p.p.x,p.p.z)) and p.p.y<2.6 and y>1.55:
			y=1.55
			p.vy=0
		if y<=floor_y:p.vy=0.
		p.p.y=maxf(floor_y,y)
		if tour:continue
		var want=int(input.gun)
		if want<0 or want>=Arms.COUNT or not p.owned&(1<<want):want=p.gun
		if p.owned!=0 and Arms.step(p,dt,want,input.fire and p.p.y>=0.,input.get("reload",false)) and p.p.y>=0.:shoot(p,front,right)
		if p.p.y<0.:continue
		if duel and finished:return
		if not empty_city and not rescue and not duel:
			for i in 3:
				if not (bells&(1<<i)) and level.GOALS[i].distance_to(p.p)<1.86:
					bells|=1<<i
					p.collect+=1
					p.msg="CAMPANA ACTIVADA"
					p.note=1.25
					p.hp=mini(100,p.hp+15)
					for j in 3:
						var loc=level.STARTS[(i*3+j)%level.STARTS.size()]
						var kind=(i*3+j+4)%12
						var group=Clan.Fauna.station(kind)
						if group>=0 and "stations" in level:
							var used=[p.p]
							for enemy in enemies:
								if enemy.life>0:used.append(enemy.p)
							loc=Clan.Fauna.nearby(level,level.stations[group],loc,used)
						if loc.distance_to(p.p)>8:summon(loc,kind)
			if bells==7 and p.p.distance_to(level.EXIT)<2.4:finished=true
		for item in items if drops.is_empty() else items+drops:
			if empty_city and rescue and item.kind in [0,1]:continue
			if item.wait>0 or item.p.distance_to(p.p)>1.35:continue
			if item.kind==0:
				if p.hp==100:continue
				p.hp=mini(100,p.hp+35)
			if item.kind==1:
				if p.ammo>=48:continue
				p.ammo=mini(48,p.ammo+9)
			if item.kind==2:
				if empty_city or p.armour==100:continue
				p.armour=mini(100,p.armour+40)
			if item.kind==Arms.HEAD_PICKUP and not Arms.collect_head(p):continue
			p.collect+=1
			p.msg=["BOTIQUÍN","CARTUCHOS","BLINDAJE","CABEZAL DE REPUESTO +1"][item.kind]
			p.note=.95
			if item.has("dropped"):
				drops.erase(item)
			else:
				item.wait=[22.,12.,31.,Arms.HEAD_RESPAWN][item.kind]
	for item in items:item.wait=maxf(0.,item.wait-dt)
	if duel:duel.advance(self,dt)
	elif isolated or not empty_city or rescue:monsters(dt)
	if rescue and not tour and players.values().any(func(p):return p.hp>0):rescue.advance(self,dt)

var cristal:Callable
func shoot(p,front,right):
	if rescue and rescue.entrance>0.:return
	if p.owned==0 or not Arms.consume(p):return
	var rows=[]
	var eye=p.p+UP*1.48
	if duel:
		duel.fire(self,p,eye,front,right)
		return
	if rescue and rescue.boss.life>0:
		for section in rescue.Pose.targets(rescue):
			var base=section[0]
			var delta=base-eye
			var d=delta.dot(front)
			if d<.04 or d>55:continue
			var aim=tan(p.dir.y)*d-delta.y
			var x=delta.dot(right)
			if not Arms.target_in_range(p.gun,d,x,aim,section[1],section[2]):continue
			if level.visible(eye,base+UP*clampf(aim,0.,section[2])):
				rows.append([d,x,aim,section[1],section[2],rescue.boss,section[3]])
	for e in enemies:
		if e.life<=0:continue
		var delta=e.p-eye
		var d=delta.dot(front)
		if d<.04 or d>55:continue
		var aim=tan(p.dir.y)*d-delta.y
		var x=delta.dot(right)
		var height=e.mordisco.altura() if e.has("mordisco") else HEIGHT[e.k]
		if e.has("reparto") and e.k==Clan.BIRD:height=.40
		var radius=SIZE[e.k]+minf(.42,.017*d)
		if not Arms.target_in_range(p.gun,d,x,aim,radius,height):continue
		if not level.visible(eye,e.p+UP*clampf(aim,.22,height-.05)):continue
		rows.append([d,x,aim,radius,height,e])
	if cristal.is_valid() and Arms.firearm(p.gun):
		var limit=40.
		for row in rows:limit=minf(limit,row[0])
		if cristal.call(eye,front+UP*tan(p.dir.y),limit):return
	for h in Arms.trace(rows,p):
		var e=h[0]
		# trace agrupa todos los perdigones de un cartucho por blanco.
		var corredor=e.has("mordisco") and e.mordisco.corredor
		e.life-=minf(h[1],e.mordisco.MAX_IMPACTO) if corredor else h[1]
		if corredor:
			e.last_seen=p.p
			e.memory=4.5
		e.flash=.24 if p.gun==Arms.SHAKER else .12
		e.cut=p.gun==Arms.BRUSH
		e.awake=true
		p.hit=.16
		if e.life<=0:
			e.death=Arms.death_kind(p.gun,h)
			e.dead=.66
			p.kills+=1
			if rescue:
				rescue.kills+=1
				if not empty_city and e.has("k"):drop_loot(e)
			Arms.mark_kill(p)

func drop_loot(enemy):
	var kind=Clan.loot_kind(enemy.k,loot_rng)
	if kind<0:return
	if drops.size()>=DROP_LIMIT:drops.pop_front()
	drops.append({"p":enemy.p,"kind":kind,"wait":0.,"dropped":true})

func wound(p,dmg,dir,shocked=false):
	if rescue and rescue.chapter and p.p.y<0.:return
	if empty_city and rescue and rescue.covered(p):return
	if p.safe>0 or (not duel and p.hurt>.14) or p.hp<=0:return
	if rescue:dmg=rescue.incoming(dmg,players.size())
	var soak=0 if empty_city else mini(ceili(dmg*.55),p.armour)
	p.armour-=soak
	p.hp=maxi(0,p.hp-dmg+soak)
	p.hurt=.41
	p.shocked=shocked
	p.angle=atan2(dir.x,-dir.z)

# Idle enemies follow short local routes. Once alerted, they seek a firing
# position in sight of a player, or investigate the last visible position.
func monsters(dt):
	for e in enemies.duplicate():
		Behavior.tick(e,dt)
		if e.life<=0:
			e.dead-=dt
			if e.dead<=0:enemies.erase(e)
			continue
		# Los corredores pueden abandonar su puesto y volver a detectar desde allí.
		var corredor=e.has("mordisco") and e.mordisco.corredor
		var origen=e.p if corredor else e.home
		if empty_city and rescue and not e.awake and players[1].p.distance_squared_to(origen)>32.*32.:
			continue
		if e.k==Clan.BIRD:
			fly(e,dt)
			continue
		var target=null
		var best=ENCOUNTERS[e.id][2] if isolated else 27.
		for player in players.values():
			if player.hp<=0 or player.p.y<0.:continue
			if empty_city and rescue:
				# Historia: patrullas locales y contacto limitado por la niebla.
				if player.p.distance_squared_to(origen)>18.*18.:continue
				if (corredor or e.has("reparto")) and rescue.closed() and rescue.separados(e.p,player.p):continue
				best=minf(best,15.)
			var distance=e.p.distance_to(player.p)
			if distance<best and level.visible(e.p+UP*1.12,player.p+UP*1.08):
				target=player
				best=distance
		e.awake=target!=null or e.memory>0.
		if e.has("mordisco"):
			e.mordisco.mover(self,e,target,best,dt)
			continue
		var action=Behavior.attack(e,best,target!=null,target.p+UP*1.08 if target!=null else Vector3.ZERO,dt)
		if action==2:enemy_attack(e,target,best)
		if e.get("sentry",false):continue
		var walk=Vector3.ZERO
		if action==0:
			if target!=null and (e.k!=Clan.HORSE or best<=6.):
				e.last_seen=target.p
				e.memory=3.0
				walk=combat_heading(e,target.p,best,dt)
			elif target==null and e.memory>0. and e.p.distance_to(e.last_seen)>.65:
				walk=seek(e,e.last_seen,dt)
			elif not isolated:
				walk=patrol_heading(e,dt)
			elif e.p.distance_to(e.home)>.65:
				walk=seek(e,e.home,dt)*.45
		move_enemy(e,walk,dt)
	step_bolts(dt)

func enemy_attack(e,target,distance):
	var kind=Clan.projectile(e.k)
	if kind<0:
		if target!=null and distance<1.8:
			wound(target,Clan.BITE[e.k],e.p-target.p)
	elif bolts.size()<Clan.BOLT_CAP:
		bolts.append(Clan.aimed_shot(e,e.p))
	else:
		e.release=0.
		e.delay=.27

func combat_heading(e,target,distance,dt):
	var flat=target-e.p
	flat.y=0.
	if distance>Behavior.HOLD[e.k]+1.5 and (absf(target.y-e.p.y)>.72 or level.blocked(e.p+flat.normalized()*.81,.38)):
		return seek(e,target,dt)
	var fore=flat.normalized()
	var side=fore.cross(UP)
	if e.maneuver<=0.:
		e.turn=-e.turn
		e.maneuver=1.1+.21*(e.id%5)
	var move=Behavior.velocity(e,distance)
	var direction=fore*move.x+side*move.y
	if level.blocked(e.p+direction.normalized()*.72,.41) and absf(move.y)>.01:
		direction=fore*move.x-side*move.y
		if level.blocked(e.p+direction.normalized()*.72,.41):
			return seek(e,target,dt) if move.x>0. else Vector3.ZERO
	return direction

func patrol_heading(e,dt):
	e.pause=maxf(0.,e.pause-dt)
	if e.pause>0.:return Vector3.ZERO
	var points=[Vector2(3.2,0.),Vector2(1.6,3.8),Vector2(-3.2,0.),Vector2(-1.6,-3.8)]
	var offset=points[e.patrol].rotated(e.id*1.91)
	var goal=e.home+Vector3(offset.x,0.,offset.y)
	goal.y=level.surface(goal.x,goal.z,e.home.y)
	if level.blocked(goal,.62) or absf(goal.y-e.home.y)>.65 or e.p.distance_to(goal)<.47:
		e.patrol=(e.patrol+1)%points.size()
		e.pause=.42+.17*(e.id%4)
		return Vector3.ZERO
	return seek(e,goal,dt)*.61

func seek(e,goal,dt):
	var flat=goal-e.p
	flat.y=0.
	var direct=absf(goal.y-e.p.y)<.64 and not level.blocked(e.p+flat.normalized()*.82,.41)
	direct=direct and level.visible(e.p+UP*.44,goal+UP*.44)
	if direct:return flat.normalized()
	e.path-=dt
	if e.path<=0. or e.goal.distance_squared_to(goal)>6.25:
		e.goal=goal
		e.way=level.waypoint(e.p,goal)
		e.path=.32+.025*(e.id%5)
	var waypoint=e.way-e.p
	waypoint.y=0.
	return waypoint.normalized()

func move_enemy(e,direction,dt,speed=0.):
	if direction.length_squared()>.002:
		for other in enemies:
			if other.id!=e.id and other.life>0 and e.p.distance_squared_to(other.p)<.71:
				var away=e.p-other.p
				away.y=0.
				direction+=away.normalized()*.52
		var before=e.p
		e.p=level.slide(e.p,direction.limit_length(1.)*dt*(speed if speed>0. else Clan.speed(e)))
		Behavior.walk_cycle(e,e.p.distance_to(before))
	else:
		Behavior.walk_cycle(e,0.)
	e.vy-=dt*21.5
	var base=level.surface(e.p.x,e.p.z,e.p.y)
	e.p.y=maxf(base,e.p.y+e.vy*dt)
	if e.p.y<=base:e.vy=0.

func step_bolts(dt):
	for b in bolts.duplicate():
		b.v.y-=b.g*dt
		var q=b.p+b.v*dt
		b.life-=dt
		var hit=null
		var hit_distance=INF
		if b.life>0.:
			for player in players.values():
				if player.hp<=0 or player.p.y<0.:continue
				var chest=player.p+UP*1.08
				var contact=Geometry3D.get_closest_point_to_segment(chest,b.p,q)
				if chest.distance_to(contact)>Clan.hit_radius(b.kind) or not level.visible(b.p,contact):continue
				var impact=b.p.distance_squared_to(contact)
				if impact<hit_distance:
					hit_distance=impact
					hit=player
		if hit!=null:
			wound(hit,Clan.PROJECTILE_DAMAGE[b.kind],-b.v,b.kind==Clan.DESCARGA)
			bolts.erase(b)
		elif b.life<=0. or not level.visible(b.p,q) or q.y<.10 or not level.BOUNDS.has_point(Vector2(q.x,q.z)):
			bolts.erase(b)
		else:
			b.p=q

# Circle above the street, dive toward the eyes, then break away.
func fly(e,dt):
	e.phase+=dt*13.
	var goal=e.home+Vector3(cos(e.phase*.067),0,sin(e.phase*.067))*2.3
	goal.y=1.9+.35*sin(e.phase*.12)
	var best=16.
	var victim=null
	for player in players.values():
		var eye=player.p+UP*1.32
		var distance=e.p.distance_to(eye)
		if player.hp>0 and distance<best and level.visible(e.p,eye):
			best=distance
			victim=player
	e.awake=victim!=null
	if victim!=null:
		if e.delay<=0.:
			goal=victim.p+UP*1.24
			if best<1.12:
				wound(victim,Clan.BITE[e.k],e.p-victim.p)
				e.delay=2.65
		else:
			goal=victim.p+Vector3(cos(e.phase*.07),2.65,sin(e.phase*.07))*4.7
	var next=e.p.move_toward(goal,dt*(Clan.speed(e) if e.awake else 2.2))
	if level.visible(e.p,next) and not level.blocked(next,.19):e.p=next
	else:
		e.p.y=move_toward(e.p.y,2.95,dt*2.)
		e.delay=maxf(e.delay,.36)
