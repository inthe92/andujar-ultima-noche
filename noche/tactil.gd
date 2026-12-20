extends RefCounted
# All distances are in viewport coordinates, including the drag deltas. One
# finger owns each role from press to release, even when crossing a button.
const PROFILE="user://tactil.cfg"
const GAIN=[.6,.8,1.,1.25,1.55]
const ANGLE=Vector2(2.70,1.42)
var sensitivity=[2,2]
var invert=false
var size=Vector2.ZERO
var unit=1.
var move_id=-1
var aim_id=-1
var fire_id=-1
var jump_id=-1
var origin=Vector2.ZERO
var stick=Vector2.ZERO
var anchor={}
var centers={}
var radii={}
var buttons={}
var menu={}
var shot=false

func _init():
	var cfg=ConfigFile.new()
	if cfg.load(PROFILE)==OK:
		for i in 2:sensitivity[i]=clampi(int(cfg.get_value("camara",str(i),2)),0,GAIN.size()-1)
		invert=bool(cfg.get_value("camara","invertir",false))

func save():
	var cfg=ConfigFile.new()
	for i in 2:cfg.set_value("camara",str(i),sensitivity[i])
	cfg.set_value("camara","invertir",invert)
	cfg.save(PROFILE)

func clear():
	move_id=-1
	aim_id=-1
	fire_id=-1
	jump_id=-1
	origin=Vector2.ZERO
	stick=Vector2.ZERO
	anchor.clear()
	shot=false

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
	var cx=size.x*.5
	var cy=size.y*.5
	menu.clear()
	for i in 2:
		var y=cy-93+i*66
		menu[str(i)+"-"]=Rect2(cx+9,y,55,53)
		menu[str(i)+"+"]=Rect2(cx+149,y,55,53)
	menu["invert"]=Rect2(cx+10,cy+39,194,50)
	menu["resume"]=Rect2(cx-125,cy+114,250,57)
	return true

func menu_action(p):
	for key in menu:
		if not menu[key].has_point(p):continue
		if key=="resume":return true
		if key=="invert":invert=not invert
		else:
			var axis=key.left(1).to_int()
			sensitivity[axis]=clampi(sensitivity[axis]+(1 if key.ends_with("+") else -1),0,GAIN.size()-1)
		save()
	return false

func release(id):
	if id==move_id:
		move_id=-1
		stick=Vector2.ZERO
	if id==aim_id:aim_id=-1
	if id==fire_id:fire_id=-1
	if id==jump_id:jump_id=-1
	anchor.erase(id)

func press(id,p,showing_map):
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
		var delta=(p-origin)/radii.move
		stick=delta.normalized()*clampf((delta.length()-.10)/.9,0.,1.)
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

func firing_now():
	var requested=shot or fire_id>=0
	shot=false
	return requested
