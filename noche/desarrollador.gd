extends RefCounted

const Mission=preload("res://noche/evacuacion.gd")
const Roof=Mission.Roof
const Arms=preload("res://noche/armas.gd")
enum Point { RESCUE, CAR, FLARES, LAUNCH, DEFENSE, LADDER, GUARDS, FLIGHT, BOSS, DESCENT, SHELTER }
const CHAPTERS=["Último vuelo","Refugio"]
const POINTS=[
	[Point.RESCUE,Point.CAR,Point.FLARES,Point.LAUNCH,Point.DEFENSE,Point.LADDER,Point.GUARDS,Point.FLIGHT,Point.BOSS],
	[Point.DESCENT,Point.SHELTER]
]
const LABELS=["Rescatar civiles","Coche de policía","Buscar bengalas","Lanzar bengalas","Defender la plaza",
	"Subir al andamio","Policías en la azotea","Helicóptero","Serpiente","Bajada al refugio","Galería y Máuser"]
var chapter=0
var cursor=0
var selected=-1
var opened=false

# Called only on a fresh solo simulation. Use normal mission transitions for
# guards, the helicopter sequence, the boss and the underground gallery.
func setup(sim):
	var m=sim.rescue
	var p=sim.players[1]
	if selected==Point.RESCUE:return
	if selected==Point.CAR:
		p.p=m.car.position+Vector3.BACK*3.4
		p.dir=Vector2.ZERO
		return
	sim.bells=31
	m.aid.fill(Mission.AID)
	if selected==Point.FLARES:return
	m.found=15
	p.p=Mission.ZONE
	p.dir=Vector2(PI,0.)
	if selected==Point.LAUNCH:return
	m.launched=15
	p.owned=15
	p.ammo=48
	p.gun=Arms.SHOTGUN
	p.swap_from=p.gun
	m.lock_time=Mission.LOCK_SECONDS
	if selected==Point.DEFENSE:return
	m.held=Mission.HOLD
	m.wave=int(Mission.HOLD/15.)
	sim.enemies.clear()
	if selected==Point.LADDER:
		m.place_player(p,0)
		return
	if selected==Point.GUARDS:
		p.p=Roof.TOP
		p.elevated=true
		var aim=Roof.PAD-p.p
		p.dir=Vector2(atan2(aim.x,-aim.z),0.)
		m.rooftop(sim,0.)
		return
	m.guards_spawned=true
	if selected==Point.SHELTER:
		m.resume_at_shelter(sim)
	elif selected==Point.DESCENT:
		m.refuge(sim)
	else:
		p.p=Roof.PAD
		m.rooftop(sim,Mission.WAIT)
		m.place_player(p,0)
		if selected==Point.BOSS:m.entrance=0.

func shortcut(g):
	return Rect2(g.hud.size*.5+Vector2(-128,-253 if g.touch else 86),Vector2(256,46))

func draw_shortcut(g):
	var box=shortcut(g)
	g.hud.draw_rect(box,Color("221c25"))
	g.hud.draw_rect(box,g.GOLD,false,1.)
	g.txt("DESARROLLADOR" if g.touch else "DESARROLLADOR  ·  F8",box.get_center().x,box.get_center().y+6,17,g.GOLD)

func layout(size):
	var portrait=size.y>size.x
	var width=444 if portrait else 692
	var columns=1 if portrait else 3
	var step=56 if portrait else 68
	var rows=ceili(float(POINTS[chapter].size())/columns)
	var height=246+rows*step
	var corner=((size-Vector2(width,height))*.5).round()
	var tabs=[]
	var cells=[]
	var tab_width=(width-48)*.5
	for i in CHAPTERS.size():
		tabs.append(Rect2(corner+Vector2(20+i*(tab_width+8),87),Vector2(tab_width,48)))
	var cell_width=(width-40-(columns-1)*8)/columns
	for i in POINTS[chapter].size():
		cells.append(Rect2(corner+Vector2(20+(i%columns)*(cell_width+8),174+(i/columns)*step),Vector2(cell_width,step-8)))
	return {"panel":Rect2(corner,Vector2(width,height)),"tabs":tabs,"cells":cells,"columns":columns,
		"back":Rect2(corner+Vector2(20,height-60),Vector2(134,44))}

func draw(g):
	var size=g.hud.size
	var ui=layout(size)
	var cx=size.x*.5
	var top=ui.panel.position.y
	g.hud.draw_rect(Rect2(Vector2.ZERO,size),Color("100c18bb"))
	g.hud.draw_rect(ui.panel,Color("1c1520fa"))
	g.hud.draw_rect(ui.panel,Color("aa7245"),false,2.)
	g.txt("DESARROLLADOR",cx,top+39,26,g.GOLD)
	g.txt("CAPÍTULO",cx,top+72,15,g.CYAN)
	for i in CHAPTERS.size():
		var tab=ui.tabs[i]
		g.hud.draw_rect(tab,Color("812f24" if i==chapter else "302532"))
		if i==chapter:g.hud.draw_rect(tab,g.GOLD,false,2.)
		g.txt("%02d   %s"%[i+1,CHAPTERS[i]],tab.get_center().x,tab.get_center().y+6,19,g.IVORY)
	g.txt("PUNTO DE CONTROL",cx,top+160,15,g.CYAN)
	for i in ui.cells.size():
		var cell=ui.cells[i]
		var point=POINTS[chapter][i]
		g.hud.draw_rect(cell,Color("583136" if cursor==i else "342634"))
		if cursor==i:g.hud.draw_rect(cell,g.GOLD,false,2.)
		g.txt(LABELS[point],cell.get_center().x,cell.get_center().y+6,18,g.IVORY)
	g.hud.draw_rect(ui.back,Color("926443"),false,1.)
	g.txt("Volver",ui.back.get_center().x,ui.back.get_center().y+6,18,g.GOLD)
	g.txt("Solo  ·  Sin guardar progreso",ui.panel.end.x-158,ui.back.get_center().y+5,16,g.IVORY)

func input(g,e):
	var ui=layout(g.hud.size)
	var click=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	var tap=e is InputEventScreenTouch and e.pressed
	if click or tap:
		if ui.back.has_point(e.position):
			g.close_developer()
			return
		for i in ui.tabs.size():
			if ui.tabs[i].has_point(e.position):
				chapter=i
				cursor=0
				return
	if click or tap or e is InputEventMouseMotion:
		for i in ui.cells.size():
			if ui.cells[i].has_point(e.position):
				cursor=i
				if click or tap:g.start_preview(POINTS[chapter][i])
				return
	if e is InputEventKey and e.pressed and not e.echo:
		var count=POINTS[chapter].size()
		match e.keycode:
			KEY_ESCAPE,KEY_F8:g.close_developer()
			KEY_TAB:
				chapter=1-chapter
				cursor=0
			KEY_LEFT:cursor=posmod(cursor-1,count)
			KEY_RIGHT:cursor=(cursor+1)%count
			KEY_UP:cursor=posmod(cursor-ui.columns,count)
			KEY_DOWN:cursor=(cursor+ui.columns)%count
			KEY_ENTER,KEY_SPACE:g.start_preview(POINTS[chapter][cursor])
