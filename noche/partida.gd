extends RefCounted
const Walk=preload("res://noche/marcha.gd")
# Simulation has no camera, OS input or drawing. All positions, pickups, shots,
# monster decisions and respawns originate here on the authority at 60 Hz.
var level
var players={}
var enemies=[]
var parasitos=preload("res://noche/infectados/enjambre/parasitos.gd").new()
var trafico_infectados=preload("res://noche/infectados/trafico.gd").new()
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
var arcade
var visita_iglesia=false
var impulsos

func activar_arcade(restringir=true):
	arcade=preload("res://noche/arcade/director.gd").new()
	arcade.preparar(self)
	impulsos=preload("res://noche/arcade/impulsos.gd").new()
	impulsos.preparar(level,arcade.puntos,arcade.natal,arcade.pickups.objetos)
	arcade.preparar_subidas(self)
	if restringir:arcade.zonas.aplicar(arcade)
	empty_city=false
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
# Estado de presentación/control de Historia, no necesita alterar el formato de guardado/red.
var energia_sprint=1.
var sprint_agotado=false
var retroceso_historia=0.
# Inestabilidad de apuntado exclusivamente del personaje ficticio en Historia.
var inquietud_apuntado:=.25
var fase_apuntado:=0.
var desvio_apuntado:=Vector2.ZERO

func actualizar_apuntado_historia(p,dt:float,en_suelo:bool,giro:float)->void:
	if not es_historia() or p.owned==0 or not Arms.firearm(p.gun):
		desvio_apuntado=Vector2.ZERO
		inquietud_apuntado=.25
		return
	fase_apuntado+=dt
	var marcha=clampf(p.v.length()/Walk.RUN,0.,1.)
	var fatiga=(1.-energia_sprint)*.60
	var herida=clampf(float(p.hurt)*1.6,0.,1.)
	var salud=(1.-clampf(float(p.hp)/100.,0.,1.))*.32
	var giro_inquieto=clampf(giro/2.5,0.,1.)*.70
	var objetivo=maxf(maxf(marcha,fatiga),maxf(maxf(herida,salud),giro_inquieto))
	if not en_suelo:objetivo=1.
	# La estabilidad se pierde enseguida y tarda más en recuperarse.
	inquietud_apuntado=move_toward(inquietud_apuntado,objetivo,dt*(3.8 if objetivo>inquietud_apuntado else .62))
	var amplitud=lerpf(.008,.088,inquietud_apuntado)
	if p.gun==Arms.SHOTGUN:amplitud*=.82
	if p.gun==Arms.RIFLE:amplitud*=.72
	# Deriva continua que se ve en pantalla; no se sortea un fallo aleatorio.
	desvio_apuntado=Vector2(sin(fase_apuntado*3.1)*.70+sin(fase_apuntado*5.7+.8)*.30,cos(fase_apuntado*2.7+.4)*.68+sin(fase_apuntado*5.1)*.32)*amplitud

func direccion_apuntado_historia(base:Vector2,kind:int)->Vector2:
	if not es_historia() or not Arms.firearm(kind):return base
	return Vector2(base.x+desvio_apuntado.x,clampf(base.y+retroceso_historia+desvio_apuntado.y,-1.19,1.19))

func es_historia()->bool:return empty_city and rescue!=null and rescue.has_method("desarmar") and not online

func sprint_historia(input,landed,dt)->bool:
	var solicita=input.get("fast",false)
	if not es_historia():return solicita
	var activo=solicita and landed and input.axes.y<-.12 and not sprint_agotado
	if activo:
		energia_sprint=maxf(0.,energia_sprint-dt*.24)
		if energia_sprint<=0.001:sprint_agotado=true
	else:
		energia_sprint=minf(1.,energia_sprint+dt*.19)
		if not solicita and energia_sprint>=.30:sprint_agotado=false
	return activo and not sprint_agotado

func oir_disparo(p):
	if not es_historia():return
	var radio=22. if p.gun==Arms.SIDEARM else 28.
	for e in enemies:
		if e.life<=0 or e.k==Clan.BIRD or not e.has("mordisco"):continue
		if e.p.distance_squared_to(p.p)>radio*radio:continue
		if rescue.closed() and rescue.separados(e.p,p.p):continue
		if not level.visible(e.p+UP*.9,p.p+UP*.9) and e.p.distance_squared_to(p.p)>12.*12.:continue
		e.last_seen=p.p
		e.memory=maxf(e.memory,4.2)
		e.awake=true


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
	if arcade:arcade.equipar(players[id])
	if id==1:
		energia_sprint=1.
		sprint_agotado=false
		retroceso_historia=0.
		inquietud_apuntado=.25
		fase_apuntado=0.
		desvio_apuntado=Vector2.ZERO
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
	# Visita libre antes de la misa final: congelar el combate exterior,
	# incluidos proyectiles, tiempos, botín y reservas. Sólo navegar.
	if visita_iglesia:
		var p=players[1]
		var input=inputs.get(1,{})
		if input.is_empty():return
		p.dir=input.dir
		var floor_y=level.surface(p.p.x,p.p.z,p.p.y)
		var landed=p.p.y<=floor_y+.025
		p.v=Walk.velocity(p.v,input.axes,p.dir.x,landed,dt,true,true)
		var anterior=p.p
		p.p=level.slide(p.p,p.v*dt)
		if landed:
			p.step+=Vector2(p.p.x-anterior.x,p.p.z-anterior.z).length()*Walk.STRIDE
			if input.jump:p.vy=8.75
		p.vy-=21.5*dt
		floor_y=level.surface(p.p.x,p.p.z,p.p.y)
		p.p.y=maxf(floor_y,p.p.y+p.vy*dt)
		if p.p.y<=floor_y:p.vy=0.
		return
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
			if arcade and online:
				arcade.Coop.caido(self,p,dt)
				continue
			p.respawn-=dt
			if online and p.respawn<=0:spawn(id)
			continue
		var input=inputs.get(id,{})
		for name_ in ["hurt","hit","safe","note"]:p[name_]=maxf(0,p[name_]-dt)
		if input.is_empty():continue
		if arcade:input=arcade.presentacion.entrada(p,arcade.bomba.entrada(self,arcade,p,input,dt),dt)
		var dir_previa:Vector2=p.dir
		p.dir=input.dir
		var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
		var front=Vector3(right.z,0,-right.x)
		var underground=rescue and rescue.chapter and p.p.y<0.
		var ground=p.p.y if underground or p.elevated else level.surface(p.p.x,p.p.z,p.p.y)
		var landed=p.p.y<=ground+.025
		var salto_impulso=false
		if impulsos:salto_impulso=impulsos.activar(p,landed,dt,input.axes,p.dir.x)
		if impulsos and p.get("impulso_aire",false):
			if not salto_impulso:impulsos.control(p,input.axes,p.dir.x,dt)
		else:p.v=Walk.velocity(p.v,input.axes,p.dir.x,landed,dt,sprint_historia(input,landed,dt) or arcade!=null,arcade!=null)
		if arcade:arcade.acciones.entrada(self,arcade,p,input,dt,landed,front,right)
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
					if not e.mordisco.sujeta() and e.mordisco.estado!=e.mordisco.LEVANTAR:
						# Un roce de costado hace que el agente ceda el paso.
						var side=normal.cross(UP)
						if side.dot(p.v)>0.:side=-side
						e.p=desplazar_infectado(e,(side-normal*.45)*dt*2.35)
					p.v=p.v.slide(normal)
		if landed and not salto_impulso and input.jump and not underground and not p.elevated and not grabbed:
			p.vy=8.75 if arcade else 7.65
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
		else:p.p=level.slide(p.p,p.v*dt*(p.get("arcade_velocidad",1.)*p.get("arcade_marcha",1.) if arcade and not p.get("impulso_aire",false) else 1.))
		if p.on_ladder:p.step+=absf(p.p.y-previous.y)*2.15
		elif landed:p.step+=Vector2(p.p.x-previous.x,p.p.z-previous.z).length()*Walk.STRIDE
		p.vy-=21.5*dt
		var y=p.p.y+p.vy*dt
		var floor_y=p.p.y if p.p.y<0. or p.elevated else level.surface(p.p.x,p.p.z,p.p.y)
		if p.elevated:
			y=floor_y
			p.vy=0.
		# Bajar una rampa es andar, no ir dando saltitos.
		if arcade and landed and p.vy<=0. and (y>7. or arcade.al_aire) and y-floor_y<(.45 if arcade.al_aire else .3):y=floor_y
		if level.BRIDGE.has_point(Vector2(p.p.x,p.p.z)) and p.p.y<2.6 and y>1.55:
			y=1.55
			p.vy=0
		if y<=floor_y:p.vy=0.
		p.p.y=maxf(floor_y,y)
		if tour:continue
		var want=int(input.gun)
		if want<0 or want>=(Arms.ARCADE_COUNT if arcade else Arms.COUNT) or not p.owned&(1<<want) or (arcade and not want in Arms.ARCADE_ACTIVAS):want=p.gun
		if es_historia():retroceso_historia=move_toward(retroceso_historia,0.,dt*.38)
		var llamas:bool=arcade!=null and float(p.get("arcade_llamas",0.))>0.
		if llamas:arcade.lanzallamas.disparar(self,arcade,p,dt,input.fire and p.p.y>=0.)
		var preparado=p.owned!=0 and Arms.step(p,dt,want,input.fire and p.p.y>=0. and not llamas,input.get("reload",false)) and p.p.y>=0.
		if es_historia():
			var giro=Vector2(angle_difference(dir_previa.x,p.dir.x),p.dir.y-dir_previa.y).length()/maxf(dt,.001)
			actualizar_apuntado_historia(p,dt,landed,giro)
		if preparado:
			var direccion_base:Vector2=p.dir
			if es_historia() and Arms.firearm(p.gun):
				p.dir=direccion_apuntado_historia(direccion_base,p.gun)
				right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
				front=Vector3(right.z,0,-right.x)
			elif arcade and input.get("clasico",false):
				p.dir=preload("res://noche/arcade/clasico.gd").direccion_disparo(self,p,direccion_base)
			shoot(p,front,right)
			p.dir=direccion_base
		if p.p.y<0.:continue
		if duel and finished:return
		if not empty_city and not rescue and not duel and not arcade:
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
			if arcade and item.kind==1:continue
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
	if arcade:
		arcade.actualizar(self,dt)
		if finished:return
	if duel:duel.advance(self,dt)
	elif isolated or not empty_city or rescue:monsters(dt)
	if arcade:arcade.tras_tick(self)
	if rescue and not tour and players.values().any(func(p):return p.hp>0):rescue.advance(self,dt)

var cristal:Callable
func shoot(p,front,right):
	if arcade and not p.gun in Arms.ARCADE_ACTIVAS and not (p.gun==Arms.SHAKER and Arms.berserk_activo(p)):return
	if rescue and rescue.entrance>0.:return
	if arcade and p.gun==Arms.LANZACOHETES and not arcade.cohetes.puede_lanzar():return
	if p.owned==0 or not Arms.consume(p):return
	if es_historia() and Arms.firearm(p.gun):
		oir_disparo(p)
		retroceso_historia=minf(.17,retroceso_historia+(.095 if p.gun==Arms.SHOTGUN else .058))
	var eye=p.p+UP*p.get("arcade_eye",1.48)
	if arcade:arcade.bendiciones.tiro(p)
	descarga(p,front,right,eye)
	if arcade and arcade.bendiciones.activa:
		var bajas:int=p.kills
		for giro in arcade.bendiciones.abanico(p.gun):descarga(p,front.rotated(UP,giro),right.rotated(UP,giro),eye)
		# La última bala del abanico no puede borrar la marca de una baja anterior.
		if p.kills>bajas:p.arcade_confirm_kind=3
		arcade.bendiciones.balas.disparo(arcade.bendiciones,eye,(front+UP*tan(p.dir.y)).normalized(),p.gun)

# Una bala, o un cartucho entero, en una dirección. La munición ya está gastada.
func descarga(p,front,right,eye):
	var rows=[]
	if arcade and p.gun==Arms.LANZACOHETES:
		arcade.cohetes.lanzar(eye,front+UP*tan(p.dir.y))
		return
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
		if e.life<=0 or e.get("arcade_held",false):continue
		var base:Vector3=e.p
		if e.has("mordisco") and e.mordisco.estado==e.mordisco.LEVANTAR:
			# La esfera de contacto sigue el torso que aún está junto a la puerta.
			base-=e.mordisco.rumbo*lerpf(.39,0.,smoothstep(.14,.91,e.mordisco.fraccion()))
		elif e.has("mordisco") and e.mordisco.estado==e.mordisco.DERRIBADO:
			base+=e.mordisco.desplazamiento_caido()
		var delta=base-eye
		var d=delta.dot(front)
		if d<.04 or d>(Arms.ARCADE_ALCANCE[p.gun]*p.get("arcade_alcance",1.) if arcade and Arms.firearm(p.gun) else 55.):continue
		var aim=tan(p.dir.y)*d-delta.y
		var x=delta.dot(right)
		var height=e.mordisco.altura() if e.has("mordisco") else e.get("brutal_altura",HEIGHT[e.k])
		if e.has("reparto") and e.k==Clan.BIRD:height=.40
		var factor= e.mordisco.ESCALA_COFRADE if es_historia() and e.has("mordisco") and e.mordisco.cofrade else 1.
		var radius=e.get("brutal_radio",SIZE[e.k])*factor+minf(.42,.017*d)
		if e.has("mordisco") and e.mordisco.estado==e.mordisco.DERRIBADO:radius=lerpf(radius,maxf(radius,.76*factor),e.mordisco.caida_viva())
		if not Arms.target_in_range(p.gun,d,x,aim,radius,height):continue
		if not level.visible(eye,base+UP*clampf(aim,.22,height-.05)):continue
		rows.append([d,x,aim,radius,height,e])
	if cristal.is_valid() and Arms.firearm(p.gun):
		var limit=40.
		for row in rows:limit=minf(limit,row[0])
		if cristal.call(eye,front+UP*tan(p.dir.y),limit):return
	if arcade:arcade.cofres.disparar(self,arcade,p,eye,front,rows);arcade.infierno.disparar(self,arcade,p,eye,front,rows)
	if arcade and arcade.acciones.disparar_barril(self,arcade,p,eye,front,rows):return
	var impactos=Arms.trace(rows,p)
	if arcade:impactos=arcade.bendiciones.atravesar(rows,impactos,p)
	var prev_kills:int=p.kills
	var critico=false
	var efectos_golpe=[]
	for h in impactos:
		var e=h[0]
		# trace agrupa todos los perdigones de un cartucho por blanco.
		var corredor=e.has("mordisco") and e.mordisco.corredor
		# El infectado de Historia acusa el impacto completo; no absorbe
		# arbitrariamente un cartucho de escopeta como si fuera una bala.
		if arcade:
			# Un rebote del blanco anterior ha podido matarlo y contarlo ya.
			if e.life<=0:continue
			var dano:float=h[1]*p.get("arcade_dano",1.)
			if p.get("arcade_berserk",0.)>0. and p.gun in [Arms.BRUSH,Arms.DESBROZADORA]:dano+=h[1]*.70
			var efecto:int=arcade.debilidades.medir(arcade.resaca,e,p.gun)
			efectos_golpe.append(efecto)
			arcade.debilidades.golpe(arcade.resaca,arcade.demonios,p,e,p.gun,efecto)
			var m:float=arcade.resaca.multiplicador(e,p.gun)
			arcade.resaca.reducir_vida(e,dano*m*arcade.bendiciones.golpe(m)*arcade.bendiciones.directo())
			arcade.bendiciones.empujar(self,e,p.gun,front)
			if arcade.bendiciones.activa:arcade.bendiciones.balas.impacto(self,arcade,p,arcade.bendiciones,e,h[1]*arcade.bendiciones.tiro_x,p.gun)
		else:e.life-=h[1] if es_historia() else (minf(h[1],e.mordisco.MAX_IMPACTO) if corredor else h[1])
		if es_historia() and e.has("mordisco"):
			var alto=e.mordisco.altura()
			var y=clampf(h[5]/maxi(1,h[3]),.08,alto-.04) if h.size()>5 else alto*.63
			var x=h[6]/maxi(1,h[3]) if h.size()>6 else 0.
			var origen:Vector3=e.p+e.mordisco.desplazamiento_caido()
			e.impacto=origen+UP*y+right*x-front*.25
			e.golpes=e.get("golpes",0)+1
			if e.life>0:
				var zona=e.mordisco.zona_contacto(e.impacto,origen) if Arms.firearm(p.gun) else e.mordisco.Zona.TRONCO
				e.mordisco.reaccionar(h[1],h[2]>0,p.gun==Arms.SHOTGUN,e,zona,front if Arms.firearm(p.gun) else Vector3.ZERO)
		if corredor:
			e.last_seen=p.p
			e.memory=4.5
		e.flash=.24 if p.gun==Arms.SHAKER else .12
		if arcade:
			e.golpes=int(e.get("golpes",0))+1
			e.impacto=e.p+UP*clampf(float(h[5])/maxi(1,h[3]) if h.size()>5 else e.get("brutal_altura",HEIGHT[e.k])*.60,.18,e.get("brutal_altura",HEIGHT[e.k]))-front*.12
			critico=critico or h[2]>0
			if Arms.firearm(p.gun):arcade.resaca.chispa(e.impacto)
		e.cut=p.gun in [Arms.BRUSH,Arms.DESBROZADORA]
		e.awake=true
		p.hit=.16
		if e.life<=0:
			e.death=Arms.death_kind(p.gun,h)
			e.dead=1.05 if e.has("brutal") else (1.15 if es_historia() and e.has("mordisco") else .66)
			p.kills+=1
			if arcade:
				e.arcade_baja_arma=p.gun
				arcade.baja(p,e)
				if h[2]>0:arcade.puntuacion+=100;arcade.anuncio="¡CRÍTICO! +100";arcade.aviso=1.1
			if rescue:
				rescue.kills+=1
				# En Arcade no se dibujan: curarse sale de lo que se ve.
				if not empty_city and not arcade and e.has("k"):drop_loot(e)
			Arms.mark_kill(p)
	if arcade and not impactos.is_empty():
		preload("res://noche/arcade/feedback.gd").registrar(p,3 if p.kills>prev_kills else (2 if critico else 1),impactos.size(),arcade.debilidades.resumir(efectos_golpe))
		arcade.resaca.impacto_arma(self,arcade,p,impactos[0][0])

func drop_loot(enemy):
	var kind=Clan.loot_kind(enemy.k,loot_rng)
	if kind<0:return
	if drops.size()>=DROP_LIMIT:drops.pop_front()
	drops.append({"p":enemy.p,"kind":kind,"wait":0.,"dropped":true})

func wound(p,dmg,dir,shocked=false):
	if rescue and rescue.chapter and p.p.y<0.:return
	if empty_city and rescue and rescue.covered(p):return
	if p.safe>0 or (not duel and p.hurt>.14) or p.hp<=0:return
	if arcade:
		dmg=arcade.acciones.absorber(self,arcade,p,dmg)
		if dmg<=0:return
	if rescue:dmg=rescue.incoming(dmg,players.size())
	var soak=0 if empty_city else mini(ceili(dmg*.55),p.armour)
	p.armour-=soak
	p.hp=maxi(0,p.hp-dmg+soak)
	if arcade and p.hp<=0:arcade.bendiciones.salvar(arcade,p)
	p.hurt=.41
	p.shocked=shocked
	p.angle=atan2(dir.x,-dir.z)

# Idle enemies follow short local routes. Once alerted, they seek a firing
# position in sight of a player, or investigate the last visible position.
# Parejas que pueden llegar a rozarse en este tic. La separación comprueba
# después la distancia real: el margen cubre de sobra lo que avanza un cuerpo.
var vecinos:Dictionary={}
var vecinos_ultimo=null
func preparar_vecinos(dt:float):
	var radio=(3.+12.*dt)*(3.+12.*dt)
	vecinos.clear()
	var n=enemies.size()
	vecinos_ultimo=enemies.back() if n>0 else null
	var lugares=PackedVector3Array()
	lugares.resize(n)
	var listas:Array[Array]=[]
	for i in n:
		lugares[i]=enemies[i].p
		listas.append([])
		vecinos[enemies[i].id]=listas[i]
	for i in n:
		var aqui:Vector3=lugares[i]
		for j in range(i+1,n):
			if aqui.distance_squared_to(lugares[j])<radio:
				listas[i].append(enemies[j]);listas[j].append(enemies[i])

func monsters(dt):
	if es_historia():parasitos.tick(self,dt)
	preparar_vecinos(dt)
	for e in enemies.duplicate():
		if e.get("arcade_held",false) and e.life>0 and not e.get("enterrado",false):continue
		if e.get("presenta",false) and e.life>0:continue
		Behavior.tick(e,dt)
		if e.life<=0:
			if e.has("brote"):arcade.caldera.caer(self,e)
			if arcade and e.get("brutal_flota",0.)>0.:
				# La criatura aérea pierde altura durante su animación de caída.
				e.vy-=dt*21.5
				var base=level.surface(e.p.x,e.p.z,e.p.y)
				e.p.y=maxf(base,e.p.y+e.vy*dt)
				e.brutal_flota=maxf(0.,e.p.y-base)
			# La duración de la baja termina para todos, incluso si la criatura
			# aérea ya tocó suelo. El pool visual Arcade tiene su propio reloj.
			e.dead-=dt
			if e.dead<=0:
				if e.get("parasitos",false):parasitos.liberar(self,e)
				enemies.erase(e)
			continue
		# Saliendo de la lava: ni piensa ni pisa hasta caer en tierra.
		if e.has("brote"):
			arcade.caldera.mover(self,e)
			continue
		if e.has("carro"):
			arcade.cuesta.rivales.mover(self,e,dt)
			continue
		if arcade and e.get("jefe_stun",0.)>0.:
			e.jefe_stun=maxf(0.,e.jefe_stun-dt)
			e.charge=0.;e.release=0.;e.stride=0.
			if e.jefe_stun<=0.:
				e.delay=maxf(e.delay,.3)
				if e.get("jefe_fase",0)==3:
					e.life=maxf(e.life,e.jefe_vida*.23)
					e.jefe_fase=2
			continue
		# Plantado mientras suelta su lluvia de balas.
		if e.get("canta",false):
			move_enemy(e,Vector3.ZERO,dt)
			continue
		if arcade and e.has("ley"):
			arcade.leyendas.mover(self,arcade,e,dt)
			continue
		if e.has("gremio") and arcade.cuadrilla.mover(self,arcade,e,dt):continue
		if e.has("mordisco") and e.mordisco.estado==e.mordisco.LEVANTAR:
			e.mordisco.mover(self,e,players.get(1),INF,dt)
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
		var best=ENCOUNTERS[e.id][2] if isolated else (40. if arcade else 27.)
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
		if arcade and players.has(1):
			var presa=arcade.Coop.cerca(self,e.p,players[1])
			if presa.hp>0:
				e.last_seen=presa.p
				e.memory=60.
		if arcade and e.get("arcade_rival",-1)>=0:
			for rival in enemies:
				if rival.id!=e.arcade_rival or rival.life<=0 or rival.get("arcade_held",false):continue
				var dist=e.p.distance_to(rival.p)
				if dist<14. and level.visible(e.p+UP*.8,rival.p+UP*.8):target=rival;best=dist
				break
		e.awake=target!=null or e.memory>0.
		if e.has("brutal") and target!=null and (not e.get("brutal_maza",false) or (e.charge<=0. and e.release<=0.)):
			var rumbo=target.p-e.p;rumbo.y=0.
			if rumbo.length_squared()>.01:e.brutal_rumbo=rumbo.normalized()
		if e.has("mordisco"):
			e.mordisco.mover(self,e,target,best,dt)
			continue
		var pesado=arcade and e.get("brutal_maza",false)
		var carga_antes:float=e.charge
		var action=arcade.demonios.preparar_maza(e,target if target!=null else {},dt) if pesado else Behavior.attack(e,best,target!=null and (not arcade or e.get("lanzador_arcade",false) or best<2.1),target.p+UP*1.08 if target!=null else Vector3.ZERO,dt)
		if pesado and action==1 and carga_antes<=0. and e.charge>0. and e.get("maza_tipo",0)==0:
			# No se ejecuta daño radial sin haber podido reservar un aviso.
			if not arcade.resaca.area.iniciar(e.id,e.p,arcade.demonios.radio_maza(e),e.charge):
				e.charge=0.;e.delay=.20;e.maza_secuencia=maxi(0,e.maza_secuencia-1)
		if action==2:
			if pesado:arcade.demonios.golpe_maza(self,arcade,e,target)
			else:enemy_attack(e,target,best)
		if e.get("sentry",false):continue
		var walk=Vector3.ZERO
		if action==0:
			if target!=null and (arcade or e.k!=Clan.HORSE or best<=6.):
				e.last_seen=target.p
				e.memory=3.0
				walk=seek(e,target.p,dt) if arcade and (not e.get("lanzador_arcade",false) or (e.has("carril") and e.get("brutal","")!="tonelero")) and best>1.45 else combat_heading(e,target.p,best,dt)
			elif target==null and e.memory>0. and e.p.distance_to(e.last_seen)>.65:
				walk=seek(e,e.last_seen,dt)
			elif not isolated:
				walk=patrol_heading(e,dt)
			elif e.p.distance_to(e.home)>.65:
				walk=seek(e,e.home,dt)*.45
		move_enemy(e,walk,dt)
		# Sin nadie a la vista mira hacia donde anda, no hacia donde te vio.
		if arcade and target==null and e.has("brutal") and e.stride>.001 and walk.length_squared()>.01:
			var hacia=Vector3(walk.x,0.,walk.z)
			if hacia.length_squared()>.01:e.brutal_rumbo=e.brutal_rumbo.rotated(UP,clampf(e.brutal_rumbo.signed_angle_to(hacia,UP),-7.*dt,7.*dt))
	step_bolts(dt)

func enemy_attack(e,target,distance):
	if arcade and e.has("brutal"):
		if e.brutal=="tonelero" and arcade.cuesta:arcade.cuadrilla.tirar(self,arcade,e,target);return
		if e.get("brutal","")=="borracha_infernal" and e.get("especial_alt",false):
			if target!=null and distance<2.3 and level.visible(e.p+UP*.75,target.p+UP*.75):
				if target.has("life"):arcade.resaca.dano(self,arcade,players[1],target,e.brutal_dmg,-1,false,true)
				else:wound(target,e.brutal_dmg,e.p-target.p)
			return
		if e.brutal_bolt<0:
			if target!=null and distance<2.1:
				if target.has("life"):arcade.resaca.dano(self,arcade,players[1],target,e.brutal_dmg,-1,false,true)
				else:wound(target,e.brutal_dmg,e.p-target.p)
		elif bolts.size()<Clan.BOLT_CAP:
			var at:Vector3=e.p+UP*e.brutal_altura*.60
			var hacia:Vector3=e.aim-at
			var kind:int=maxi(4,e.brutal_bolt)
			var arte:int=e.get("brutal_proyectil",0)
			if e.get("especial_alt",false):
				if e.get("brutal","")=="virgen_noche":arte=4
				elif e.get("brutal","")=="cantora_saetas":arte=5
				elif e.get("brutal","")=="demonio_alada":arte=9
				elif e.get("brutal","")=="tamborilero_animas":arte=9
				elif e.get("brutal","")=="paloma":arte=11
				elif e.get("brutal","")=="caballo":arte=10
				elif e.get("brutal","")=="romera":arte=3
			# Las criaturas de área lanzan abanicos legibles y acotados, sin
			# aumentar el presupuesto global de proyectiles del juego.
			var rafaga:int=e.get("brutal_rafaga",1)
			if e.get("especial_alt",false) and rafaga>1:rafaga=maxi(1,rafaga-2)
			for i in rafaga:
				if bolts.size()>=Clan.BOLT_CAP:break
				var offset=(float(i)-float(rafaga-1)*.5)*.17
				var rumbo=hacia.normalized().rotated(UP,offset)
				bolts.append({"kind":kind,"p":at,"v":rumbo*Clan.PROJECTILE_SPEED[kind],"g":0.,"life":minf(4.,hacia.length()/Clan.PROJECTILE_SPEED[kind]+.45),"dmg":e.brutal_dmg,"owner":e.id,"familia":e.get("brutal",""),"arte_proyectil":arte})
			if e.k==Clan.POLICE:e.rounds=maxi(0,e.rounds-1)
		return
	if arcade and not e.get("lanzador_arcade",false):
		if target!=null and distance<2.1:
			if target.has("life"):arcade.resaca.dano(self,arcade,players[1],target,Clan.BITE[e.k],-1,false,true)
			else:wound(target,Clan.BITE[e.k],e.p-target.p)
		return
	var kind=Clan.projectile(e.k)
	if kind<0:
		if target!=null and distance<1.8:
			wound(target,Clan.BITE[e.k],e.p-target.p)
	elif bolts.size()<Clan.BOLT_CAP:
		var bolt=Clan.aimed_shot(e,e.p)
		if arcade:
			bolt.owner=e.id;bolt.familia=e.get("brutal","")
			# Sólo la campaña conserva sus ofrendas. El fallback legado de
			# Arcade tampoco puede lanzar un ramo/medalla.
			if bolt.kind<4:
				bolt.kind=4;bolt.v=bolt.v.normalized()*Clan.PROJECTILE_SPEED[4];bolt.g=0.
			bolt.arte_proyectil=0
		bolts.append(bolt)
	else:
		e.release=0.
		e.delay=.27

func combat_heading(e,target,distance,dt):
	var flat=target-e.p
	flat.y=0.
	if distance>e.get("brutal_hold",Behavior.HOLD[e.k])+1.5 and (absf(target.y-e.p.y)>.72 or level.blocked(e.p+flat.normalized()*.81,.38)):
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

func buscar_hueco(e,direction,dt):
	if es_historia() and trafico_infectados.valido(e):
		return trafico_infectados.direccion(self,e,direction,dt)
	return direction

func despejado_infectado(e,objetivo):
	return not es_historia() or not trafico_infectados.valido(e) or trafico_infectados.linea(self,e,objetivo)

func desplazar_infectado(e,delta):
	if es_historia() and trafico_infectados.valido(e):
		return trafico_infectados.mover(self,e,delta)
	return level.slide(e.p,delta)

func seek(e,goal,dt):
	if arcade and arcade.cuesta:goal=level.marcha(e,goal)
	var flat=goal-e.p
	flat.y=0.
	# En cuesta la cota no dice si se llega: se pregunta al terreno, de tarde en tarde.
	if arcade!=null and arcade.al_aire:
		e.path-=dt
		arcade.caldera.brincar(self,e)
		if e.has("brote"):return Vector3.ZERO
		if e.path<=0. or e.goal.distance_squared_to(goal)>6.25 or (e.way-e.p).slide(UP).length_squared()<.09:
			e.goal=goal
			e.way=goal if flat.length()<13. and level.recto(e.p,goal) else (level.waypoint_brincos(e.p,goal) if "brincos" in level and not e.get("jefe_arcade",false) else level.waypoint(e.p,goal))
			e.path=.30+.025*(e.id%5)
		var hacia:Vector3=(goal if e.way==e.goal else e.way)-e.p
		hacia.y=0.
		return hacia.normalized()
	var radio=.61 if es_historia() and e.has("mordisco") and e.mordisco.cofrade else .41
	var direct=absf(goal.y-e.p.y)<.64 and not level.blocked(e.p+flat.normalized()*.82,radio)
	direct=direct and level.visible(e.p+UP*.44,goal+UP*.44)
	if direct:return buscar_hueco(e,flat.normalized(),dt)
	e.path-=dt
	if e.path<=0. or e.goal.distance_squared_to(goal)>6.25:
		e.goal=goal
		e.way=level.waypoint(e.p,goal)
		e.path=.32+.025*(e.id%5)
	var waypoint=e.way-e.p
	waypoint.y=0.
	return buscar_hueco(e,waypoint.normalized(),dt)

func move_enemy(e,direction,dt,speed=0.):
	if direction.length_squared()>.002:
		if not (es_historia() and trafico_infectados.valido(e)):
			# Primero la distancia: descarta casi todas las parejas de la horda.
			var aqui:Vector3=e.p
			var cerca:Array=enemies
			if vecinos.has(e.id) and not enemies.is_empty() and is_same(enemies.back(),vecinos_ultimo):cerca=vecinos[e.id]
			for other:Dictionary in cerca:
				if aqui.distance_squared_to(other.p)<.71 and other.id!=e.id and other.life>0:
					var away=aqui-other.p
					away.y=0.
					direction+=away.normalized()*.52
		var before=e.p
		e.p=desplazar_infectado(e,direction.limit_length(1.)*dt*(speed if speed>0. else Clan.speed(e)))
		Behavior.walk_cycle(e,e.p.distance_to(before))
	else:
		Behavior.walk_cycle(e,0.)
	e.vy-=dt*21.5
	var base=level.surface(e.p.x,e.p.z,e.p.y)
	e.p.y=maxf(base,e.p.y+e.vy*dt)
	if e.p.y<=base:e.vy=0.
	if e.get("brutal_flota",0.)>0.:
		e.p.y=base+e.brutal_flota+.12*sin(timer*2.5+e.id);e.vy=0.
		# La orilla sube y el puente no: quien vuela baja para no meterse en la piedra.
		if level.get("doble")==true and level.blocked(e.p,.1):
			for k in [.6,.25,0.]:
				var q=Vector3(e.p.x,base+e.brutal_flota*k,e.p.z)
				if not level.blocked(q,.1):e.p.y=q.y;break

func step_bolts(dt):
	for b in bolts.duplicate():
		b.v.y-=b.g*dt
		var q=b.p+b.v*dt
		b.life-=dt
		var hit=null
		var hit_distance=INF
		var impacto_en:Vector3=b.p
		if b.life>0.:
			for player in players.values():
				if player.hp<=0 or player.p.y<0.:continue
				# Rodando se atraviesan los disparos.
				if arcade and player.get("arcade_roll",0.)>0.:continue
				var chest=player.p+UP*(player.get("arcade_eye",1.48)*.73)
				var contact=Geometry3D.get_closest_point_to_segment(chest,b.p,q)
				if chest.distance_to(contact)>Clan.hit_radius(b.kind) or not level.visible(b.p,contact):continue
				var impact=b.p.distance_squared_to(contact)
				if impact<hit_distance:
					hit_distance=impact
					impacto_en=contact
					hit=player
		if arcade and b.has("owner") and b.life>0.:
			var otro=null
			for foe in enemies:
				if foe.life<=0 or foe.id==b.owner or foe.get("arcade_held",false) or foe.get("brutal","")==b.familia:continue
				# Ni el tramo entero del proyectil llega hasta su cuerpo.
				var alcance:float=foe.get("brutal_radio",SIZE[foe.k])+.17
				if Vector2(foe.p.x-b.p.x,foe.p.z-b.p.z).length()>alcance+b.p.distance_to(q)+.01:continue
				var centro:Vector3=foe.p+UP*foe.get("brutal_altura",HEIGHT[foe.k])*.52
				var contact=Geometry3D.get_closest_point_to_segment(centro,b.p,q)
				if centro.distance_to(contact)>alcance or not level.visible(b.p,contact):continue
				if b.p.distance_squared_to(contact)<hit_distance:otro=foe;hit_distance=b.p.distance_squared_to(contact);impacto_en=contact
			if otro!=null:
				otro.arcade_rival=b.owner
				arcade.acciones.infighting+=1
				arcade.resaca.dano(self,arcade,players[1],otro,b.get("dmg",Clan.PROJECTILE_DAMAGE[b.kind]),-1,false,true)
				if b.has("arte_proyectil"):arcade.resaca.proyectiles.impacto(impacto_en,b.arte_proyectil)
				bolts.erase(b)
				continue
		if hit!=null:
			wound(hit,b.get("dmg",Clan.PROJECTILE_DAMAGE[b.kind]),-b.v,b.kind==Clan.DESCARGA)
			if arcade and b.has("arte_proyectil"):arcade.resaca.proyectiles.impacto(impacto_en,b.arte_proyectil)
			bolts.erase(b)
		elif b.life<=0. or not level.visible(b.p,q) or q.y<.10 or not level.BOUNDS.has_point(Vector2(q.x,q.z)):
			if arcade and b.life>0. and b.has("arte_proyectil"):arcade.resaca.proyectiles.impacto(b.p,b.arte_proyectil)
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
