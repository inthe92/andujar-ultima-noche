@tool
extends Node3D
# All structural measurements are local to the front of the Ayuntamiento.
# A mission reads its own scene, including in the editor and in peer tests.
const ORIGINAL_HEIGHT=14.203125
var FRAME:Transform3D
var HEIGHT:float
var RAIL_TOP:float
var LEFT:float
var LADDER:float
var FRONT:float
var RUNG_Z:float
var HALF:float
var BASE:Vector3
var TOP:Vector3
var PLATFORM:Vector3
var PAD:Vector3
var CLIMB:float
var guards:Array[Vector3]=[]
var rear_depth:float
var rear_slope:float
var gate:MeshInstance3D
var _last_layout:Array=[]
var _preview_delay=0.

func _ready():
	# The glow belongs to this floor only, even when two maps are loaded.
	$Azotea.material_override=$Azotea.material_override.duplicate()
	refresh()
	set_process(Engine.is_editor_hint())

func _process(delta):
	if not Engine.is_editor_hint():return
	var layout=[transform,$Andamio.transform,$Andamio/Escalera.transform,$Andamio/Lateral.transform,
		$Azotea.transform,$Azotea/Helipuerto.transform,$Azotea/Policia01.position,$Azotea/Policia02.position]
	if layout!=_last_layout:
		# Refresh the opening after the drag, never on every mouse motion.
		if not _last_layout.is_empty() and layout.slice(0,5)!=_last_layout.slice(0,5):
			_preview_delay=.35
		_last_layout=layout
		refresh()
		update_configuration_warnings()
	if _preview_delay>0.:
		_preview_delay-=delta
		var layout_root=get_parent().get_parent()
		if _preview_delay<=0. and layout_root.has_method("preview"):
			layout_root.preview.call_deferred()

func _get_configuration_warnings():
	var issues=PackedStringArray()
	if not is_node_ready():return issues
	if not is_zero_approx($Andamio.position.z) or not is_zero_approx($Andamio.position.y) or not $Andamio.rotation.is_zero_approx():
		issues.append("Mueve Andamio por el eje X local. Usa escala Z para cambiar el fondo sin separarlo de la fachada.")
	if not is_zero_approx($Azotea.position.x) or not is_zero_approx($Azotea.position.z) or not $Azotea.rotation.is_zero_approx():
		issues.append("Mantén Azotea en X y Z locales a cero, alineada con la fachada. Ajusta la altura con Y.")
	if LEFT < -HALF or LADDER > HALF or LADDER-LEFT<1.6:
		issues.append("La plataforma debe caber dentro de la azotea y medir al menos 1,6 m de ancho.")
	if HEIGHT<2. or HEIGHT>16.8:
		issues.append("La cota de Azotea debe quedar bajo la cornisa del Ayuntamiento.")
	if not on_deck(PAD) or absf(PAD.y-HEIGHT)>.01:
		issues.append("Coloca Helipuerto dentro de Azotea, a ras de suelo.")
	for point in guards:
		if not on_deck(point) or absf(point.y-HEIGHT)>.01:issues.append("Coloca los dos marcadores de policía sobre la azotea.")
	return issues

func refresh():
	var scaffold:Node3D=$Andamio
	var deck:MeshInstance3D=$Azotea
	FRAME=transform
	HEIGHT=deck.position.y
	RAIL_TOP=HEIGHT+18.*25./384.
	CLIMB=HEIGHT+1.9
	var ratio=maxf(.01,HEIGHT/ORIGINAL_HEIGHT)
	if not is_equal_approx(scaffold.scale.y,ratio):scaffold.scale.y=ratio
	var ladder:Vector3=scaffold.transform*$Andamio/Escalera.position
	LEFT=(scaffold.transform*$Andamio/Lateral.position).x
	LADDER=ladder.x
	RUNG_Z=ladder.z
	FRONT=scaffold.position.z-2.75*scaffold.scale.z
	var landing=lerpf(LADDER,LEFT,1.6/5.05)
	BASE=FRAME*Vector3(LADDER+.72,0,RUNG_Z)
	TOP=FRAME*Vector3(landing,HEIGHT,.9)
	PLATFORM=FRAME*Vector3(landing,HEIGHT,RUNG_Z)
	HALF=19.7*deck.scale.x
	rear_depth=8.15*deck.scale.z
	rear_slope=.16624*deck.scale.z/deck.scale.x
	var pad:Vector3=$Azotea/Helipuerto.position
	PAD=FRAME*(deck.transform*pad)
	deck.material_override.set_shader_parameter("helipuerto",Vector2(pad.x,pad.z))
	gate=$Andamio/Barrera
	guards.clear()
	for marker in [$Azotea/Policia01,$Azotea/Policia02]:
		guards.append(FRAME*(deck.transform*marker.position))

func rear(x):
	return rear_depth-rear_slope*x

func climb(player,axis,dt):
	var direction=-1. if player.descending else 1.
	player.climb=clampf(player.climb-direction*axis*dt*4.25,0.,CLIMB)
	player.v=Vector3.ZERO
	var ledge=smoothstep(HEIGHT,CLIMB,player.climb)
	var point=BASE+Vector3.UP*minf(HEIGHT,player.climb)
	if ledge>0.:point=point.lerp(player.landing,ledge)
	if player.climb==CLIMB or player.climb==0.:
		player.on_ladder=false
		player.elevated=player.climb>0.
	return point

func move(player,delta,level,unlocked,axis,dt):
	if player.on_ladder:return climb(player,axis,dt)
	var p=player.p
	if not player.elevated and p.distance_squared_to(BASE)>pow(absf(LADDER-LEFT)+absf(FRONT)+2.,2.):
		return level.slide(p,delta)
	var local=FRAME.inverse()*p
	var q=local+FRAME.basis.inverse()*delta
	var at_side=absf(q.z-RUNG_Z)<1.
	if not player.elevated:
		var approaching=q.x<local.x or absf(q.z-RUNG_Z)<absf(local.z-RUNG_Z)
		if unlocked and at_side and approaching and q.x<=LADDER+.85 and local.x>LADDER and axis<-.05:
			player.elevated=true
			player.on_ladder=true
			player.descending=false
			player.landing=PLATFORM
			player.climb=0.
			return climb(player,axis,dt)
		if q.x>LEFT-.24 and q.x<LADDER+.3 and q.z>FRONT-.24 and q.z<.3:
			if local.z<=FRONT-.24:q.z=FRONT-.24
			else:q.x=local.x
			delta=FRAME.basis*(q-local)
		return level.slide(p,delta)
	if local.z<0.:
		if at_side and q.x>LADDER-.32 and q.x>local.x and axis<-.05:
			player.on_ladder=true
			player.descending=true
			player.landing=p
			player.climb=CLIMB
			return climb(player,axis,dt)
		q.x=clampf(q.x,LEFT+.3,LADDER-.32)
		q.z=maxf(q.z,FRONT+.3)
	else:
		q.x=clampf(q.x,-HALF+.42,HALF-.42)
		q.z=minf(q.z,rear(q.x)-.42)
		if q.x<LEFT+.3 or q.x>LADDER-.32:q.z=maxf(q.z,.32)
	q.y=HEIGHT
	return FRAME*q

func on_deck(p):
	var q=FRAME.inverse()*p
	return q.y>=HEIGHT-.05 and q.z>=0. and q.z<=rear(q.x) and absf(q.x)<HALF
