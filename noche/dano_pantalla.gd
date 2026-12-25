extends RefCounted

const STAIN_LIMIT=14
const FLASH_TIME=.28
const MARK_TIME=.54
const DROPS=preload("res://noche/gotas_pantalla.png")
const VIGNETTE=preload("res://noche/borde_dano.png")

var rng=RandomNumberGenerator.new()
var stains: Array[Dictionary]=[]
var age=MARK_TIME
var strength=0.
var bearing=0.
var last_direction=Vector2.ZERO
var absorbed=0.
var electric=false

func clear():
	stains.clear()
	age=MARK_TIME
	strength=0.
	last_direction=Vector2.ZERO
	absorbed=0.
	electric=false

func advance(dt: float):
	age=minf(MARK_TIME,age+dt)
	for i in range(stains.size()-1,-1,-1):
		var stain=stains[i]
		stain.age+=dt
		if stain.age>=stain.life:
			stains.remove_at(i)

func impact(damage: int, armour_loss: int, angle: float, yaw: float, shocked=false):
	if damage+armour_loss<=0:
		return
	strength=clampf(float(damage+armour_loss)/20.,.25,1.)
	absorbed=float(armour_loss)/float(damage+armour_loss)
	bearing=angle
	electric=shocked
	age=0.
	last_direction=Vector2.UP.rotated(angle-yaw)
	if damage<=0 or electric:
		return
	var edge_distance=.43/maxf(absf(last_direction.x),absf(last_direction.y))
	var tangent=last_direction.orthogonal()
	var count=3+roundi(strength*4.)
	for i in count:
		if stains.size()>=STAIN_LIMIT:
			stains.pop_front()
		var large=i<2
		var point=Vector2(.5,.46)+last_direction*(edge_distance-rng.randf_range(.006,.12))
		point+=tangent*rng.randf_range(-.21,.21)
		var radius=rng.randf_range(.12,.22) if large else rng.randf_range(.030,.069)
		stains.append({
			"point":point,
			"width":radius*(.68+strength*.42),
			"rotation":rng.randf_range(-PI,PI),
			"drift":rng.randf_range(.025,.073) if large else rng.randf_range(.034,.12),
			"alpha":rng.randf_range(.63,.91),
			"life":rng.randf_range(.99,1.48)+strength*.45,
			"age":0.,
			"variant":rng.randi_range(0,3),
		})

func weapon_offset(unit: float) -> Vector2:
	# Leave the camera and its aim untouched. Only the weapon dips.
	var impulse=1.-smoothstep(0.,.24,age)
	return (Vector2.DOWN*8.-last_direction*3.)*strength*impulse*(unit/540.)

# velo: cuánto pesa el lavado rojo. El Arcade lo baja porque ya dibuja su marco de sangre.
func veil(canvas: CanvasItem, size: Vector2, health: int, clock: float, velo:=1.):
	var pulse=1.-smoothstep(0.,FLASH_TIME,age)
	var critical=0.
	if health>0 and health<=25:
		critical=(.072+.035*sin(clock*TAU*.86))*(1.-float(health)/28.)
	if pulse>0.:
		var tint=Color("e32719").lerp(Color("f0a36d"),absorbed*.56)
		if electric:tint=Color("69cfff")
		tint.a=pulse*(.047+.137*strength)*velo
		canvas.draw_rect(Rect2(Vector2.ZERO,size),tint)
	var edge_opacity=(pulse*(.20+.47*strength)+critical)*velo
	if edge_opacity>0.:
		var edge=Color(.64,.032,.082,edge_opacity)
		if electric and pulse>0.:edge=edge.lerp(Color(.05,.56,1.,edge_opacity),smoothstep(0.,.26,pulse))
		canvas.draw_texture_rect(VIGNETTE,Rect2(Vector2.ZERO,size),false,edge)
	var unit=minf(size.x,size.y)
	for stain in stains:
		var life_ratio=stain.age/stain.life
		var a=stain.alpha*(1.-smoothstep(.20,1.,life_ratio))
		var growth=.82+.18*smoothstep(0.,.13,stain.age)
		var span=stain.width*unit*growth
		var centre=stain.point*size+Vector2.DOWN*unit*stain.drift*pow(life_ratio,1.38)
		canvas.draw_set_transform(centre.round(),stain.rotation,Vector2(1.,1.+.26*life_ratio))
		var frame=Rect2(stain.variant*56,0,56,56)
		var bounds=Rect2(Vector2.ONE*(-span*.5),Vector2.ONE*span)
		canvas.draw_texture_rect_region(DROPS,bounds,frame,Color(1.,1.,1.,a))
	canvas.draw_set_transform(Vector2.ZERO)

func indicator(canvas: CanvasItem, center: Vector2, unit: float, yaw: float):
	if age>=MARK_TIME:
		return
	var a=(1.-smoothstep(.07,MARK_TIME,age))*(.67+strength*.33)
	var heading=bearing-yaw-PI*.5
	var radius=clampf(unit*.119,41.,70.)
	var tint=Color("ff5548").lerp(Color("ffc192"),absorbed*.57)
	if electric:tint=Color("78faff")
	tint.a=a
	canvas.draw_arc(center,radius,heading-.37,heading+.37,12,Color(.075,.006,.02,a*.95),7.)
	canvas.draw_arc(center,radius,heading-.33,heading+.33,12,tint,3.)
	var direction=Vector2.RIGHT.rotated(heading)
	var tip=center+direction*(radius+10.)
	var wings=center+direction*(radius+3.)
	var lateral=direction.orthogonal()*5.
	canvas.draw_colored_polygon(PackedVector2Array([tip,wings+lateral,wings-lateral]),tint)
