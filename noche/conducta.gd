extends RefCounted

const Clan=preload("res://noche/cofradia.gd")
const HOLD=[7.8,6.6,8.5,1.30,11.,4.7,7.8,6.8,6.4,8.8,9.2,8.4]
const RANGE=[17.,14.,18.,1.66,22.,8.,17.,15.,14.,18.,19.,18.]
const WINDUP=[.44,.50,.53,.42,.66,.73,.47,.44,.49,.52,.56,.47]
const COOLDOWN=[2.92,2.77,3.54,1.25,2.95,3.53,3.22,2.95,3.11,3.38,3.65,3.14]

const POLICE_CLIP=3
const RELOAD_TIME=1.65

# Enemy snapshots carry the pose in the unused high bits of the flags byte.
static func pose(e):
	if e.k!=Clan.POLICE:return Clan.Pose.DOWN
	if e.has("remote_pose"):return e.remote_pose
	if e.charge>0.:
		return Clan.Pose.RAISE if e.charge>.45 else Clan.Pose.AIM
	if e.release>.13:return Clan.Pose.FIRE
	if e.release>0.:return Clan.Pose.AIM
	if e.reload_left>1.45:return Clan.Pose.RAISE
	if e.reload_left>.82:return Clan.Pose.MAG_OUT
	if e.reload_left>.23:return Clan.Pose.MAG_IN
	if e.reload_left>0.:return Clan.Pose.RAISE
	return Clan.Pose.DOWN

static func init(e):
	if e.k==Clan.POLICE:
		e.rounds=POLICE_CLIP
		e.reload_left=0.
	e.charge=0.
	e.release=0.
	e.aim=Vector3.ZERO
	e.memory=0.
	e.maneuver=0.
	e.turn=1. if e.id%2==0 else -1.
	e.stride=0.0

# Arcade: recibir fuego seguido frena un ataque, pero no todos. Tras perder uno,
# o tras FUEGO_SEGUIDO bajo impactos, el demonio aguanta firme y puede terminar
# el siguiente, siempre con su aviso completo. Mientras acusa los golpes tampoco
# prepara otro: disparar lo retrasa, no lo anula. Los jefes ya eran firmes.
const FIRMEZA=1.2
const FUEGO_SEGUIDO=1.5
static func firme(e)->bool:
	return e.get("jefe_arcade",false) or e.get("firmeza",0.)>0.
static func aguantar(e,dt):
	if e.charge<=0.:e.firmeza=maxf(0.,e.get("firmeza",0.)-dt)
	if e.get("firmeza",0.)>0.:return
	e.fuego_recibido=e.get("fuego_recibido",0.)+dt if e.flash>0. else maxf(0.,e.get("fuego_recibido",0.)-dt)
	if e.fuego_recibido>=FUEGO_SEGUIDO:
		e.firmeza=FIRMEZA
		e.fuego_recibido=0.

static func tick(e,dt):
	e.flash=maxf(0.,e.flash-dt)
	if e.flash<=0. or not e.has("brutal") or firme(e):e.delay=maxf(0.,e.delay-dt)
	e.release=maxf(0.,e.release-dt)
	if e.k==Clan.POLICE and e.rounds==0 and e.release<=0.:
		if e.reload_left<=0.:
			e.reload_left=RELOAD_TIME
		else:
			e.reload_left=maxf(0.,e.reload_left-dt)
			if e.reload_left<=0.:e.rounds=POLICE_CLIP
	e.memory=maxf(0.,e.memory-dt)
	e.maneuver-=dt
	# A fresh hit interrupts the wind-up. The enemy has to telegraph again.
	if e.flash>.072 and e.charge>0. and not firme(e):
		e.charge=0.
		e.delay=maxf(e.delay,.53)
		if e.has("brutal"):
			e.firmeza=.53+FIRMEZA
			e.fuego_recibido=0.
	if e.has("brutal") and not e.get("jefe_arcade",false):aguantar(e,dt)

# 0 means the enemy can move, 1 means wind-up/recovery, and 2 means release.
# Aim locks when the wind-up begins, so moving to cover during it matters.
static func attack(e,distance,clear,aim,dt):
	if e.k==Clan.POLICE and e.rounds==0:return 1
	if e.charge>0.:
		e.charge=maxf(0.,e.charge-dt)
		if e.charge>0.:return 1
		e.delay=e.get("brutal_cd",COOLDOWN[e.k])+.18*(e.id%5)
		e.release=e.get("brutal_release",.23) if e.get("arcade_especial",false) else .23
		return 2
	if e.delay<=0. and (e.flash<=0. or firme(e)) and clear and distance<=e.get("brutal_alcance",RANGE[e.k]):
		e.aim=aim
		e.charge=e.get("brutal_windup",WINDUP[e.k]) if e.get("arcade_especial",false) else WINDUP[e.k]
		if e.has("brutal_proyectil"):
			e.especial_alt=int(e.get("especial_secuencia",0))%2==1
			if e.get("brutal","")=="borracha_infernal":e.especial_alt=distance<=2.3
			e.especial_secuencia=int(e.get("especial_secuencia",0))+1
		return 1
	if e.release>0.:
		return 1
	return 0

static func velocity(e,difference):
	if e.k==3:
		return Vector2.RIGHT if difference>1.3 and (difference<6.2 or e.has("brutal")) else Vector2.ZERO
	var hold=e.get("brutal_hold",HOLD[e.k])
	if difference>hold+1.5:
		return Vector2(1.,.24*e.turn)
	if difference<hold-1.7:
		return Vector2(-.62,.58*e.turn)
	return Vector2(0.,.39*e.turn)

static func walk_cycle(e,meters):
	e.stride=meters
	e.phase+=meters*4.2
