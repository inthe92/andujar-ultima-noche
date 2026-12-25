extends RefCounted
# Simulation is shared by the host and the campaign. Ammo includes loaded shells.
const PISTOL=15
const TUBE=8
const SIDEARM=0
const SHOTGUN=1
const BRUSH=2
const SHAKER=3
const RIFLE=4
const COUNT=5
# Ranuras exclusivas de Arcade, la campaña conserva su contrato de 5.
const ARCADE_COUNT=12
const BALLESTA=5 # Sólo Arcade: identificador reservado antes para revólver.
const REVOLVER=5 # alias legado de archivos no equipables
const DOBLE=6
const MINIGUN=7
const PLASMA=8
const BFG=9
const DESBROZADORA=10
const LANZACOHETES=11
# Sólo conjuntos propios aprobados; identificadores antiguos se conservan
# para recursos y compatibilidad interna, pero no son equipables en Arcade.
const ARCADE_ACTIVAS=[SIDEARM,SHOTGUN,BRUSH,RIFLE,DOBLE,DESBROZADORA,LANZACOHETES,BALLESTA]
const ARCADE_MASCARA=(1<<SIDEARM)|(1<<SHOTGUN)|(1<<BRUSH)|(1<<RIFLE)|(1<<DOBLE)|(1<<DESBROZADORA)|(1<<LANZACOHETES)|(1<<BALLESTA)
const ARCADE_NAMES=["PISTOLA","ESCOPETA","MOTOSIERRA","PUÑOS BERSERK","FUSIL","BALLESTA","ESCOPETA DOBLE","MINIGUN","PLASMA","BFG","DESBROZADORA","LANZACOHETES"]
const ARCADE_CARGA=[0,0,0,0,0,1,2,40,25,3,0,1]
const ARCADE_RES_MAX=[0,0,0,0,0,8,28,150,90,9,0,3]
const ARCADE_RES_INI=[0,0,0,0,0,3,8,50,24,3,0,1]
# Reservas máximas en Arcade. Botín, recogidas y guardado usan éstas.
const ARCADE_MAX_CARTUCHOS=96
const ARCADE_MAX_BALAS=210
const ARCADE_CAD=[.24,.44,.12,.42,.105,.92,.83,.075,.16,1.35,.32,1.10]
const ARCADE_DANO_PISTOLA=12.
const ARCADE_DANO_ESCOPETA_PERDIGON=10.
# De cerca, todo su daño; más allá cede el sitio al fusil y la ballesta.
const ESCOPETA_PLENO=7.
const ESCOPETA_LEJOS=20.
const ESCOPETA_RESTO=.45
const ARCADE_DANO_FUSIL=27.
const ARCADE_DANO_EXTRA=[0,0,0,0,0,145,190,23,52,180,48,115]
const ARCADE_ALCANCE=[30.,22.,2.2,3.35,45.,36.,24.,35.,38.,48.,3.2,20.]
const CLIP=5
const NAMES=["PISTOLA","ESCOPETA","DESBROZADORA","VAREADOR","MÁUSER 1893"]
const RATE=[.18333,.70,.16,.14,.95]
# Pausa de asentamiento de la pistola en el survival horror individual.
const RATE_PISTOLA_HISTORIA=.42
const BRUSH_REACH=2.2
const BRUSH_DAMAGE=20.
const BRUSH_LIFE=10
const MAX_HEADS=2
const HEAD_PICKUP=3
const HEAD_RESPAWN=60.
const SHAKER_REACH=3.35
const SHAKER_DAMAGE=12.
const SHAKER_BATTERY=100.
const SHAKER_COST=4.
const SHAKER_REST=1.35
const SHAKER_RECOVERY=16.
const CUT_DEATH=3
const IDLE=0
const MAG=1
const OPEN=2
const INSERT=3
const CLOSE=4
const HEAD_SWAP=5
const HEAD_MOUNT_AT=.82
const TIMES=[0.,1.02,.21,.30,.24,1.35]
const FIRE=["ABBCDE","ABCDEWABCDEFGHIJKLMNOPQRGFEDCB"]
const CHANGE="ABCDEFGGHIJKKLLLMNOPQRSTTUVWDCBA"
const DRY="ABCDEFGGHIJKKLLLMNOPQRSSTUV"
const ACTION=["",CHANGE,"BCDEFST","UUUVWXYZ[]","TSFEDCBA"]
const Frames=preload("res://noche/fotogramas.gd")

static func init(p):
	p.rifle=0
	p.reserve=0
	p.mag=PISTOL
	p.tube=mini(TUBE,p.ammo)
	p.stage_r=0
	p.progress=0.
	p.queued=false
	p.buffer=0.
	p.swap_time=0.
	p.swap_from=p.gun
	p.brush_blood=0
	p.brush_left=BRUSH_LIFE
	p.brush_spares=0
	p.shaker_blood=0
	p.shaker_battery=SHAKER_BATTERY
	p.shaker_recover=0.
	p.dry=false
	p.was_down=false
	p.arcade_ciclo=0.
	p.arcade_anim_sierra=0. # sólo reloj visual del bucle de la motosierra Arcade
	p.stop_load=false

static func loaded(p):
	if p.get("arcade",false) and p.gun in [DESBROZADORA,SHAKER]:return 1 # ataque ilimitado
	if p.get("arcade",false) and p.gun>=COUNT:return p.arcade_cargas[p.gun]
	match p.gun:
		RIFLE:return p.rifle
		SHOTGUN:return p.tube
		BRUSH:return p.brush_left
		SHAKER:return floori(p.shaker_battery/SHAKER_COST)
		_:return p.mag

static func can_load(p):
	if p.get("arcade",false) and p.gun==DESBROZADORA:return false
	if p.get("arcade",false) and p.gun>=COUNT:return p.arcade_cargas[p.gun]<ARCADE_CARGA[p.gun] and p.arcade_reserva[p.gun]>0
	match p.gun:
		RIFLE:return p.rifle<(30 if p.get("arcade",false) else CLIP) and p.reserve>0
		SHOTGUN:return p.tube<mini(TUBE,p.ammo)
		BRUSH:return p.brush_left==0 and p.brush_spares>0
		SHAKER:return false
		_:return p.mag<PISTOL and p.get("balas",1)>0

static func firearm(gun):
	return gun in [SIDEARM,SHOTGUN,RIFLE,LANZACOHETES] or (gun>=COUNT and gun<DESBROZADORA)

static func collect_head(p):
	if p.brush_spares>=MAX_HEADS:return false
	p.brush_spares+=1
	return true

static func available(gun,ammo,arcade=false):
	return (gun in ARCADE_ACTIVAS if arcade else gun>=0 and gun<COUNT) and (gun!=SHOTGUN or ammo>0)

# Arcade: ni en el cargador ni en la reserva. La pistola y el cuerpo a cuerpo nunca se secan.
static func seca(p,gun)->bool:
	match gun:
		SIDEARM:return false
		SHOTGUN:return p.ammo<=0
		RIFLE:return p.rifle+p.reserve<=0
	return firearm(gun) and p.arcade_cargas[gun]+p.arcade_reserva[gun]<=0

const RELEVO=[RIFLE,SHOTGUN,DOBLE,BALLESTA,LANZACOHETES]
static func relevo(p)->int:
	for gun in RELEVO:
		if p.owned&(1<<gun) and not seca(p,gun):return gun
	return SIDEARM

static func next_weapon(gun,ammo,direction=1):
	var desired=posmod(gun+direction,RIFLE)
	if not available(desired,ammo):
		desired=posmod(desired+direction,RIFLE)
	return desired

static func berserk_activo(p)->bool:
	return p.get("arcade",false) and p.get("arcade_berserk",0.)>0. and p.get("arcade_arma_preberserk",-1)>=0

static func change(p,desired):
	var temporal=desired==SHAKER and berserk_activo(p)
	if desired==p.gun or (not temporal and not available(desired,p.ammo,p.get("arcade",false))):return
	p.swap_from=p.gun
	p.gun=desired
	p.stage_r=IDLE
	p.progress=0.
	p.queued=false
	p.buffer=0.
	p.stop_load=false
	p.swap_time=.21
	p.arcade_ciclo=0.
	p.arcade_anim_sierra=0.
	p.shot=0.
	p.cool=.21

static func iniciar_berserk(p):
	if p.get("arcade_arma_preberserk",-1)<0:
		p.arcade_arma_preberserk=p.gun
		p.arcade_berserk_pedida=-1
	change(p,SHAKER)

static func terminar_berserk(p):
	var anterior:int=p.get("arcade_arma_preberserk",-1)
	if anterior<0:return
	p.arcade_arma_preberserk=-1
	p.arcade_berserk_pedida=-1
	change(p,anterior if available(anterior,p.ammo,true) and p.owned&(1<<anterior) else SIDEARM)

static func step(p,dt,want,down,request):
	p.cool=maxf(0.,p.cool-dt)
	p.shot=maxf(0.,p.shot-dt)
	if p.get("arcade",false) and p.gun==BRUSH:
		p.arcade_anim_sierra=float(p.get("arcade_anim_sierra",0.))+dt if p.shot>0. else 0.
	p.swap_time=maxf(0.,p.swap_time-dt)
	p.buffer=maxf(0.,p.buffer-dt)
	p.shaker_recover=maxf(0.,p.shaker_recover-dt)
	var pressed=down and not p.was_down
	p.was_down=down
	if berserk_activo(p):
		# Pedir otra arma suelta los puños. Se compara con la que ya estaba
		# pedida al empezar, porque los controles repiten la orden cada tic.
		if p.get("arcade_berserk_pedida",-1)<0:p.arcade_berserk_pedida=want
		if want!=p.arcade_berserk_pedida and want!=SHAKER and available(want,p.ammo,true) and p.owned&(1<<want):
			p.arcade_berserk=0.
			p.arcade_arma_preberserk=want
			terminar_berserk(p)
		else:
			want=SHAKER
			request=false
	var semi=p.get("arcade",false) and semiautomatica(p.gun)
	# Sin una bala más, el arma se cambia sola al acabar su último disparo.
	if p.get("arcade",false) and want==p.gun and p.stage_r==IDLE and p.cool<=.0001 and seca(p,p.gun):
		want=relevo(p)
		p.arcade_relevo=want
		p.msg="CARGADOR VACÍO · "+ARCADE_NAMES[want]
		p.note=1.1
	if p.ammo<=0 and p.gun==SHOTGUN and want==SHOTGUN and p.cool<=.0001:want=SIDEARM
	change(p,want)
	semi=p.get("arcade",false) and semiautomatica(p.gun)
	# The battery recovers only after resting, including while another weapon is equipped.
	if not p.has("balas") and p.shaker_recover<=0. and (p.gun!=SHAKER or not down):
		p.shaker_battery=minf(SHAKER_BATTERY,p.shaker_battery+SHAKER_RECOVERY*dt)
	if request and p.stage_r==IDLE and can_load(p):p.queued=true
	if pressed and not semi:p.buffer=.125
	if semi:p.buffer=0.
	if p.stage_r!=IDLE:
		var stage=p.stage_r
		if p.gun==SHOTGUN and (down or pressed) and stage!=CLOSE:p.stop_load=true
		if pressed and p.gun==SHOTGUN and not semi:p.buffer=.82
		var old=p.progress
		p.progress+=dt*(1.7*p.get("arcade_recarga",1.) if p.get("arcade",false) and stage!=HEAD_SWAP else 1.)
		if stage==MAG and old<.64 and p.progress>=.64:
			if p.get("arcade",false) and p.gun>=COUNT:
				var take=mini(ARCADE_CARGA[p.gun]-p.arcade_cargas[p.gun],p.arcade_reserva[p.gun])
				p.arcade_cargas[p.gun]+=take
				p.arcade_reserva[p.gun]-=take
			elif p.gun==RIFLE:
				var take=mini((30 if p.get("arcade",false) else CLIP)-p.rifle,p.reserve)
				p.rifle+=take
				p.reserve-=take
			elif p.has("balas"):
				var balas=mini(PISTOL-p.mag,p.balas)
				p.mag+=balas
				p.balas-=balas
			else:p.mag=PISTOL
		if stage==INSERT and old<.195 and p.progress>=.195:p.tube+=1
		if stage==HEAD_SWAP and old<HEAD_MOUNT_AT and p.progress>=HEAD_MOUNT_AT:
			# Consume the reserve only when the replacement clicks into place.
			if can_load(p):
				p.brush_spares-=1
				p.brush_left=BRUSH_LIFE
				p.brush_blood=0
		if p.progress+.00001>=TIMES[stage]:
			p.progress=0.
			if stage in [OPEN,INSERT]:
				p.stage_r=CLOSE if (p.stop_load and p.tube>0) or not can_load(p) else INSERT
			else:
				p.stage_r=IDLE
				p.stop_load=false
		return false
	if p.cool>.0001:return false
	if (firearm(p.gun) and loaded(p)==0) or p.queued:
		p.queued=false
		if can_load(p):
			p.dry=loaded(p)==0
			match p.gun:
				SHOTGUN:p.stage_r=OPEN
				BRUSH:p.stage_r=HEAD_SWAP
				_:p.stage_r=MAG
			p.progress=0.
			p.stop_load=false
			return false
	# Historia: la pistola sólo dispara al pulsar, no al mantener el gatillo.
	# La cola breve conserva las pulsaciones durante la recuperación.
	if p.gun==SIDEARM and p.has("balas"):return p.buffer>0. and loaded(p)>0
	# Cada toque semiautomático inicia un ciclo completo. Las pulsaciones
	# durante el retroceso o la recarga no quedan en cola.
	if semi:return pressed and loaded(p)>0
	return (down or p.buffer>0.) and loaded(p)>0

static func semiautomatica(gun:int)->bool:
	return gun in [SIDEARM,SHOTGUN,DOBLE,LANZACOHETES,BALLESTA]

static func cadencia(p,gun):
	if p.get("arcade",false):
		var ciclo=ARCADE_CAD[gun]*(.72 if p.get("arcade_caos",false) else 1.)
		return (maxf(ARCADE_CAD[gun],ciclo) if semiautomatica(gun) else ciclo)*p.get("arcade_cadencia",1.)
	return RATE_PISTOLA_HISTORIA if gun==SIDEARM and p.has("balas") else RATE[gun]

static func consume(p):
	if loaded(p)<=0 or p.stage_r!=IDLE or p.cool>.0001:return false
	p.cool=cadencia(p,p.gun)
	if p.get("arcade",false):p.arcade_ciclo=p.cool
	if p.get("arcade",false) and p.gun==BRUSH and p.shot<=0.:p.arcade_anim_sierra=0.
	p.shot=.115 if firearm(p.gun) else cadencia(p,p.gun)+.025
	p.buffer=0.
	p.shots+=1
	if p.get("arcade",false) and p.gun==DESBROZADORA:return true
	if p.get("arcade_caos",false) and firearm(p.gun) and not semiautomatica(p.gun):return true
	if p.get("arcade_ahorro",0.)>0. and firearm(p.gun) and randf()<p.arcade_ahorro:return true
	if p.get("arcade",false) and p.gun>=COUNT:
		p.arcade_cargas[p.gun]-=1
	elif p.gun==SHOTGUN:
		p.ammo-=1
		p.tube-=1
	elif p.gun==RIFLE:p.rifle-=1
	elif p.gun==SIDEARM:p.mag-=1
	elif p.gun==SHAKER and not p.get("arcade",false):
		p.shaker_battery=maxf(0.,p.shaker_battery-SHAKER_COST)
		p.shaker_recover=SHAKER_REST
	return true

static func cutting(p):
	return p.get("gun",SIDEARM)==BRUSH and p.get("brush_left",0)>0 and p.get("shot",0.)>0. and p.get("swap_time",0.)<=0.

static func shaking(p):
	return p.get("gun",SIDEARM)==SHAKER and p.get("shot",0.)>0. and p.get("swap_time",0.)<=0.

static func mark_kill(p):
	if p.get("arcade",false):return
	if p.gun==BRUSH:
		p.brush_blood=1
		p.brush_left=maxi(0,p.brush_left-1)
		if p.brush_left==0:
			p.shot=0.
			p.buffer=0.
	elif p.gun==SHAKER:p.shaker_blood=1

static func desbrozando(p):
	return p.get("arcade",false) and p.get("gun",SIDEARM)==DESBROZADORA and p.get("shot",0.)>0. and p.get("swap_time",0.)<=0.

static func death_kind(gun,hit):
	if gun in [BRUSH,DESBROZADORA]:return CUT_DEATH
	if gun==SHOTGUN and hit[4]<10 and hit[3]>=6:return 2
	return int(hit[2]*2>=hit[3])

static func displayed(p,gun):
	# El lanzallamas se dibuja sobre el hueco del lanzacohetes: ver alias_para.
	if p.get("arcade_llamas",0.)>0.:return LANZACOHETES
	return p.swap_from if p.swap_time>.105 else gun

static func frame(p,gun,clock=-1.):
	if gun==RIFLE:return 0
	if gun==BRUSH:
		if p.brush_left==0:return 4
		return p.brush_blood*2+int(cutting(p))
	if gun==SHAKER:
		var base=3*p.shaker_blood
		if not shaking(p):return base
		var phase=int(clock*24.) if clock>=0. else p.shots+int((RATE[SHAKER]-p.cool)*24.)
		return base+1+posmod(phase,2)
	var name_="SHTNA" if gun==SHOTGUN else "PISTE"
	if p.stage_r:
		var seq=ACTION[p.stage_r]
		var prefix="SHTN" if gun==SHOTGUN else "PISR"
		if p.stage_r==MAG and p.dry:seq=DRY+"TTUVWDCBA"
		var i=mini(seq.length()-1,int(seq.length()*p.progress/TIMES[p.stage_r]))
		if p.stage_r==MAG and p.dry and i<DRY.length():prefix="2ISR"
		name_=prefix+seq[i]
	elif p.cool>.0001 and p.swap_time<=0 and p.shots>0:
		var seq=FIRE[gun]
		# Los fotogramas de disparo empiezan de inmediato y terminan
		# en reposo antes del siguiente tiro; la espera extra no alarga
		# el destello ni congela el primer fotograma de la animación.
		var transcurrido=maxf(0.,cadencia(p,gun)-p.cool)
		var i=clampi(int(seq.length()*transcurrido/RATE[gun]),0,seq.length()-1)
		name_=(("SHTA" if i<6 else "SHTN") if gun==SHOTGUN else "PIST")+seq[i]
	return Frames.NAMES.find(name_)

static func target_in_range(gun,d,x,aim,radius,height):
	if gun==DESBROZADORA:
		return Vector2(d,x).length()<=ARCADE_ALCANCE[DESBROZADORA] and d>.04 and absf(x)<=radius+.95 and aim>=-.25 and aim<=height+.35
	if gun==BRUSH:
		return Vector2(d,x).length()<=BRUSH_REACH and d>0.04 and absf(x)<=radius+.48 and aim>=-.25 and aim<=height+.25
	if gun==SHAKER:
		return Vector2(d,x).length()<=SHAKER_REACH and d>0.04 and absf(x)<=radius+.60 and aim>=-.25 and aim<=height+.35
	return absf(x)<=radius+.1*d and aim>=-.05*d and aim<=height+.05*d

static func dano_perdigon(d:float)->float:
	return ARCADE_DANO_ESCOPETA_PERDIGON*lerpf(1.,ESCOPETA_RESTO,clampf((d-ESCOPETA_PLENO)/(ESCOPETA_LEJOS-ESCOPETA_PLENO),0.,1.))

# Four inner and ten outer rays. A pellet stops at the closest visible body.
const PATTERN=[Vector2(0,0),Vector2(.014,.012),Vector2(-.017,.006),Vector2(.008,-.015),
	Vector2(-.035,-.021),Vector2(.043,.027),Vector2(-.056,.016),Vector2(.069,-.033),Vector2(-.083,-.008),
	Vector2(.093,.016),Vector2(.023,.043),Vector2(-.03,.04),Vector2(-.016,-.046),Vector2(.055,.003)]
static func trace(rows,p):
	rows.sort_custom(func(a,b):return a[0]<b[0])
	if p.get("arcade",false) and p.gun==DESBROZADORA:
		# Barrido de juego: cubre hasta tres enemigos cercanos, más amplio
		# y lento que la motosierra, sin proyectiles ni munición.
		var contactos=[]
		for row in rows:
			if not target_in_range(DESBROZADORA,row[0],row[1],row[2],row[3],row[4]):continue
			if contactos.any(func(h):return h[0].id==row[5].id):continue
			contactos.append([row[5],float(ARCADE_DANO_EXTRA[DESBROZADORA]),0,1,row[0]])
			if contactos.size()==3:break
		return contactos
	if p.get("arcade",false) and p.gun>=COUNT:
		var resultados=[]
		for row in rows:
			if absf(row[1])>row[3]+(.8 if p.gun==DOBLE else .13) or row[2]<-.3 or row[2]>row[4]+.3:continue
			resultados.append([row[5],float(ARCADE_DANO_EXTRA[p.gun]),0,1,row[0]])
			if resultados.size()>=(3 if p.gun==DOBLE else 1):break
		return resultados
	if p.gun==BRUSH:
		# The cutting head reaches one nearby target; scenery already occludes
		# candidates in both the arena and the route.
		for row in rows:
			if target_in_range(BRUSH,row[0],row[1],row[2],row[3],row[4]):
				return [[row[5],35. if p.get("arcade",false) else BRUSH_DAMAGE,0,1,row[0]]]
		return []
	if p.gun==SHAKER:
		if p.get("arcade",false):
			for row in rows:
				if row[0]<2.25 and target_in_range(SHAKER,row[0],row[1],row[2],row[3],row[4]):return [[row[5],95.,0,1,row[0]]]
			return []
		# Each oscillating comb can strike one visible body beside the other.
		# Bodies directly behind the first one cannot be hit by the second comb.
		var contacts=[]
		var first_offset=0.
		for row in rows:
			if not target_in_range(SHAKER,row[0],row[1],row[2],row[3],row[4]):continue
			if not contacts.is_empty() and (row[5].id==contacts[0][0].id or absf(row[1]-first_offset)<.40):continue
			contacts.append([row[5],SHAKER_DAMAGE,0,1,row[0]])
			if contacts.size()==2:break
			first_offset=row[1]
		return contacts
	var result={}
	for i in (PATTERN.size() if p.gun==SHOTGUN else 1):
		var ray=PATTERN[i]
		if p.get("arcade_ads",false):ray*=.58
		if p.gun==SHOTGUN:
			ray.x*=1 if p.shots%2 else -1
			ray.y*=1 if (p.shots/2)%2 else -1
		for row in rows:
			var d=row[0]
			var offset=absf(row[1]-ray.x*d)
			var aim=row[2]+ray.y*d
			if offset>row[3] or aim<0 or aim>row[4]:continue
			var e=row[5]
			var head=row[6] if row.size()>6 else (aim>row[4]*.79 and offset<row[3]*.76)
			if not result.has(e.id):result[e.id]=[e,0.,0,0,d,0.,0.]
			var hit=result[e.id]
			var base_dano=25.
			if p.get("arcade",false):
				base_dano=dano_perdigon(d) if p.gun==SHOTGUN else (ARCADE_DANO_FUSIL if p.gun==RIFLE else ARCADE_DANO_PISTOLA)
			else:base_dano=10. if p.gun==SHOTGUN else (105. if p.gun==RIFLE else 25.)
			hit[1]+=base_dano*(1.85 if head else 1.)
			hit[2]+=int(head)
			hit[3]+=1
			hit[5]+=aim
			hit[6]+=ray.x*d-row[1]
			break
	return result.values()
