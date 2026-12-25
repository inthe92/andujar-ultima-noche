extends RefCounted
# All distances are in viewport coordinates, including the drag deltas. One
# finger owns each role from press to release, even when crossing a button.
const PROFILE="user://tactil.cfg"
const GAIN=[.6,.8,1.,1.25,1.55]
const ANGLE=Vector2(2.70,1.42)
var sensitivity=[2,2]
var invert=false
var ayuda_apuntado=true
var size=Vector2.ZERO
var unit=1.
var move_id=-1
var aim_id=-1
var fire_id=-1
var jump_id=-1
var origin=Vector2.ZERO
var origen_dedo=Vector2.ZERO
var stick=Vector2.ZERO
var anchor={}
var centers={}
var radii={}
var buttons={}
var menu={}
var shot=false
var arcade=false
var clasico=false
var seguro=12.
var limite_hud=69.
var limite_cabecera=49.
# Doble toque en la palanca: esquivar hacia donde empujas, sin otro botón.
const DOBLE_MS=300
var toque_ms=-9999
var doble=false
var ultimo_stick=Vector2.UP
var esquive=Vector2.ZERO


func _init():
	var cfg=ConfigFile.new()
	if cfg.load(PROFILE)==OK:
		for i in 2:sensitivity[i]=clampi(int(cfg.get_value("camara",str(i),2)),0,GAIN.size()-1)
		invert=bool(cfg.get_value("camara","invertir",false))
		ayuda_apuntado=bool(cfg.get_value("arcade","asistencia",true))

func save():
	var cfg=ConfigFile.new()
	for i in 2:cfg.set_value("camara",str(i),sensitivity[i])
	cfg.set_value("camara","invertir",invert)
	cfg.set_value("arcade","asistencia",ayuda_apuntado)
	cfg.save(PROFILE)

func clear():
	move_id=-1
	aim_id=-1
	fire_id=-1
	jump_id=-1
	origin=Vector2.ZERO
	origen_dedo=Vector2.ZERO
	stick=Vector2.ZERO
	anchor.clear()
	shot=false
	doble=false;esquive=Vector2.ZERO;toque_ms=-9999

func layout(view):
	if size==view or view.x<=0 or view.y<=0:return false
	clear()
	size=view
	unit=minf(size.x,size.y)
	var vertical=size.y>size.x
	var floor_y=size.y-(75. if vertical else 69.)
	var right=size.x-unit*(.143 if vertical else .18)
	var base=floor_y-unit*(.215 if vertical else .146)
	var trigger=Vector2(right,base)
	var offset=Vector2(-.045,-.218) if vertical else Vector2(-.218,.029)
	centers={"move":Vector2(size.x-right,base),"fire":trigger,"jump":trigger+unit*offset}
	radii={"move":.106*unit,"fire":.102*unit,"jump":.073*unit}
	var inset=8. if vertical else 44.
	buttons={"map":Rect2(inset,9,83,54),"pause":Rect2(size.x-inset-60,9,60,54),
		"level":Rect2(size.x*.5-29,23,58,50),"weapon":Rect2(size.x*.5,floor_y,size.x*.25,size.y-floor_y)}
	buttons.reload=Rect2(right-51.,base+unit*.12,102.,43.) if vertical else Rect2(right-52.,base-unit*.22,104.,48.)
	if arcade:layout_arcade()
	var cx=size.x*.5
	var cy=size.y*.5
	menu.clear()
	for i in 2:
		var y=cy-93+i*66
		menu[str(i)+"-"]=Rect2(cx+9,y,55,53)
		menu[str(i)+"+"]=Rect2(cx+149,y,55,53)
	menu["invert"]=Rect2(cx+10,cy+39,194,50)
	menu["resume"]=Rect2(cx-125,cy+114,250,57)
	if arcade:
		for i in 2:
			var y=cy-101+i*55
			menu[str(i)+"-"]=Rect2(cx+9,y,55,44)
			menu[str(i)+"+"]=Rect2(cx+149,y,55,44)
		menu["invert"]=Rect2(cx+10,cy+9,194,44)
		menu["assist"]=Rect2(cx+10,cy+57,194,44)
	return true

# Arcade: controles encima de una barra inferior compacta, con margen
# adicional para el notch en pantallas 19.5:9 y 20:9.
func layout_arcade():
	seguro=clampf((size.x/unit-1.72)*85.,14.,55.) if size.x>=size.y else 12.
	var vertical=size.y>size.x
	limite_hud=102. if vertical else 68.
	limite_cabecera=78. if vertical else 49.
	var abajo=size.y-limite_hud-8.
	var base=abajo-unit*.108
	var derecha=size.x-seguro-unit*.100
	centers={"move":Vector2(seguro+unit*.124,base),"fire":Vector2(derecha,base),"jump":Vector2(derecha-unit*.200,base)}
	radii={"move":unit*.108,"fire":unit*.097,"jump":unit*.067}
	var ancho=size.x-2.*seguro
	if vertical:
		# Dos filas: estado no interactivo encima, dos celdas grandes de arma debajo.
		# Pulgares descansan dentro de la vista, no encima de los indicadores.
		var altura=size.y-limite_hud
		centers.move=Vector2(seguro+unit*.144,altura-unit*.145)
		centers.fire=Vector2(size.x-seguro-unit*.125,altura-unit*.145)
		centers.jump=centers.fire+Vector2(-unit*.012,-unit*.235)
		radii={"move":unit*.123,"fire":unit*.112,"jump":unit*.081}
		buttons={
			"pause":Rect2(seguro+ancho*.72,39.,ancho*.28,39.),
			"reload":Rect2(seguro,altura+44.,ancho*.405,58.),
			"weapon":Rect2(seguro+ancho*.595,altura+44.,ancho*.405,58.)
		}
		return
	buttons={
		"pause":Rect2(size.x-seguro-unit*.135,54.,unit*.135,unit*.087),
		"reload":Rect2(seguro+ancho*.80,size.y-limite_hud,ancho*.20,limite_hud),
		"weapon":Rect2(seguro+ancho*.595,size.y-limite_hud,ancho*.205,limite_hud)
	}

func rect_fin(index:int)->Rect2:
	# Dos botones de final de partida suficientemente grandes para pulgares.
	var w=minf(size.x*.35,unit*.58);var h=unit*.104
	if size.y>size.x:
		w=size.x*.76;h=maxf(52.,unit*.12)
		return Rect2(size.x*.5-w*.5,size.y*.69+(float(index)* (h+12.) if index<2 else 0.),w,h)
	if index==2:return Rect2(size.x*.5-w*.5,size.y*.70,w,h)
	return Rect2(size.x*.5+(float(index)-1.)*w+(float(index)-.5)*16.,size.y*.70,w,h)

func press_arcade(id,p:Vector2,_cerca:bool)->String:
	for key in ["pause","reload","weapon"]:
		if buttons[key].has_point(p):
			return key
	if p.distance_to(centers.fire)<radii.fire*1.04:
		if fire_id<0:
			fire_id=id;shot=true;anchor[id]=p
		return ""
	if not clasico and p.distance_to(centers.jump)<radii.jump*1.06:
		if jump_id<0:
			jump_id=id;return "jump"
		return ""
	# Un toque en la barra inferior o el marcador no puede mover la cámara.
	if p.y>size.y-limite_hud or p.y<limite_cabecera:return ""
	if p.x<size.x*.42 and p.y>=size.y*.51:
		if move_id<0:
			move_id=id;origen_dedo=p;stick=Vector2.ZERO
			var ahora=Time.get_ticks_msec();doble=ahora-toque_ms<DOBLE_MS;toque_ms=ahora
			# La base flotante no pisa el HUD ni el margen del notch.
			origin=p.clamp(Vector2(seguro+radii.move,size.y*.51),Vector2(size.x*.42-radii.move*.28,size.y-limite_hud-radii.move-4.))
		return ""
	if p.x>=size.x*.40 and aim_id<0:
		aim_id=id;anchor[id]=p
	return ""

func menu_action(p):
	for key in menu:
		if not menu[key].has_point(p):continue
		if key=="resume":return true
		if key=="invert":invert=not invert
		elif key=="assist":ayuda_apuntado=not ayuda_apuntado
		else:
			var axis=key.left(1).to_int()
			sensitivity[axis]=clampi(sensitivity[axis]+(1 if key.ends_with("+") else -1),0,GAIN.size()-1)
		save()
	return false

func release(id):
	if id==move_id:
		if doble:esquive=ultimo_stick;doble=false
		move_id=-1
		stick=Vector2.ZERO
	if id==aim_id:aim_id=-1
	if id==fire_id:fire_id=-1
	if id==jump_id:jump_id=-1
	anchor.erase(id)

func press(id,p,showing_map):
	if arcade:return press_arcade(id,p,showing_map)
	if showing_map:return "map"
	for key in buttons:
		if buttons[key].has_point(p):return key
	if p.distance_to(centers.fire)<radii.fire*1.10:
		if fire_id<0:
			fire_id=id
			shot=true
			anchor[id]=p
		return ""
	if p.distance_to(centers.jump)<radii.jump*1.12:
		if jump_id<0:
			jump_id=id
			return "jump"
		return ""
	if p.x<size.x*.45:
		if move_id<0:
			move_id=id
			origin=p
			stick=Vector2.ZERO
	elif aim_id<0:
		aim_id=id
		anchor[id]=p
	return ""

func sprinting():
	return move_id!=-1 and stick.length_squared()>=.95*.95

func drag(id,p):
	if id==move_id:
		var delta=(p-(origen_dedo if arcade else origin))/radii.move
		stick=delta.normalized()*clampf((delta.length()-.10)/.9,0.,1.)
		if stick.length()>.3:
			ultimo_stick=stick.normalized()
			if doble:esquive=ultimo_stick;doble=false
		return Vector2.ZERO
	if not anchor.has(id):return Vector2.ZERO
	# The fire finger can aim on its own. If the player also swipes with a
	# dedicated aiming finger, track the trigger without adding a second turn.
	if id==fire_id and aim_id!=-1:
		anchor[id]=p
		return Vector2.ZERO
	var offset=p-anchor[id]
	var threshold=Vector2(.0016,.0032)*unit
	var travel=offset-offset.clamp(-threshold,threshold)
	anchor[id]+=travel
	var gain=Vector2(GAIN[sensitivity[0]],GAIN[sensitivity[1]]*(-1. if invert else 1.))
	return travel*gain*ANGLE/unit

func tomar_esquive()->Vector2:
	var v=esquive;esquive=Vector2.ZERO
	return v

func firing_now():
	var requested=shot or fire_id>=0
	shot=false
	return requested
