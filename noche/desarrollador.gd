extends RefCounted

const Mission=preload("res://noche/evacuacion.gd")
const Story=preload("res://noche/historia.gd")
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
var chapters=CHAPTERS
var points=POINTS
var labels=LABELS
var checkpoints:Array[Callable]=[]

func story():
	chapters=[]
	points=[]
	labels=[]
	for i in Story.TITLES.size():
		var starts={}
		for step in Story.ACTS.size():
			if Story.ACTS[step]==i+1:
				starts[Story.NOTES[step]]=story_start.bind(step)
		register_mission(Story.TITLES[i],starts)

func story_start(sim,step):
	var m=sim.rescue
	var p=sim.players[1]
	if step==Story.FIESTA:return
	# Reproduce el apagón y el primer testimonio para generar los enemigos reales.
	p.p=m.targets[Story.FIESTA]
	m.advance(sim,0.)
	if step==Story.VOCES:return
	p.p=m.pistola
	m.use(sim)
	p.p=m.targets[Story.VOCES]
	m.use(sim)
	m.use(sim)
	# Las vistas de desarrollo saltan la recogida física de equipo.
	p.owned|=2
	p.balas=15
	p.ammo=10
	p.tube=4
	if step>=Story.CORTE:
		m.powered=true
		m.ladder=Story.APOYADA
	if step>=Story.SUBIR:
		m.found=3
		m.held=m.HOLD
		m.change(Story.SUBIR)
		m.place_player(p,0)
		if step==Story.SUBIR:return
		p.p=m.Roof.PAD
		p.elevated=true
		p.dir=m.Pose.look_from(m,p.p+Vector3.UP*1.48)
		m.advance(sim,0.)
		if step==Story.SENAL:return
		m.use(sim)
		if step==Story.SALIR:
			m.entrance=0.
			m.evacuation=0.
			m.boss.life=0.
			m.advance(sim,0.)
		return
	m.change(step)
	var target=m.nearest(p)
	var start=target
	var best=INF
	for at in sim.level.reachable:
		var distance=at.distance_to(target)
		if distance<1.4 or distance>2.6 or absf(distance-2.)>=best:continue
		if step==Story.CORTE and (at-m.GATE).dot(m.NORMAL)>0.:continue
		if not sim.level.visible(at+Vector3.UP,target+Vector3.UP):continue
		start=at
		best=absf(distance-2.)
	p.p=start
	m.safe_at=start
	var aim=(m.ladder_at if step==Story.CUADRO else target)-start
	p.dir=Vector2(atan2(aim.x,-aim.z),0.)

func exploration():
	chapters=[]
	points=[]
	labels=[]
	register_mission("Exploración libre",{
		"Constitución":street.bind(0,-2.56),
		"Ollerías":street.bind(1,2.44),
		"Valenciana":street.bind(4,-2.65),
		"Plaza de España":street.bind(3,-2.98),
		"Truco":street.bind(7,2.1),
		"Azotea":rooftop_start
	})

# Cada punto de una misión nueva recibe la simulación recién creada.
func register_mission(title,starts:Dictionary):
	var ids=[]
	for label in starts:
		ids.append(checkpoints.size())
		labels.append(label)
		checkpoints.append(starts[label])
	chapters.append(title)
	points.append(ids)

func street(sim,index,angle):
	var p=sim.players[1]
	p.p=sim.level.STARTS[index]
	p.dir=Vector2(angle,0)

func rooftop_start(sim):
	var roof=sim.level.Roof
	var p=sim.players[1]
	p.p=roof.PAD
	p.elevated=true
	var aim=roof.TOP-p.p
	p.dir=Vector2(atan2(aim.x,-aim.z),0.)

# Called only on a fresh solo simulation. Use normal mission transitions for
# guards, the helicopter sequence, the boss and the underground gallery.
func setup(sim):
	if not checkpoints.is_empty():
		checkpoints[selected].call(sim)
		return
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
		p.p=m.Roof.TOP
		p.elevated=true
		var aim=m.Roof.PAD-p.p
		p.dir=Vector2(atan2(aim.x,-aim.z),0.)
		m.rooftop(sim,0.)
		return
	m.guards_spawned=true
	if selected==Point.SHELTER:
		m.resume_at_shelter(sim)
	elif selected==Point.DESCENT:
		m.refuge(sim)
	else:
		p.p=m.Roof.PAD
		m.rooftop(sim,Mission.WAIT)
		if selected==Point.BOSS:m.entrance=0.
		m.place_player(p,0)

func shortcut(g):
	if g.state=="title":
		return Rect2((g.hud.size.x-256)*.5 if g.hud.size.y>g.hud.size.x else g.hud.size.x-269,12,256,46)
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
	var rows=0
	for group in points:rows=maxi(rows,ceili(float(group.size())/columns))
	var tab_columns=1 if portrait else mini(2,chapters.size())
	var extra=(ceili(float(chapters.size())/tab_columns)-1)*50
	var height=246+rows*step+extra
	var corner=((size-Vector2(width,height))*.5).round()
	var tabs=[]
	var cells=[]
	var tab_width=(width-32.)/tab_columns-8
	for i in chapters.size():
		tabs.append(Rect2(corner+Vector2(20+(i%tab_columns)*(tab_width+8),87+(i/tab_columns)*50),Vector2(tab_width,44)))
	var cell_width=(width-40-(columns-1)*8)/columns
	var row_count=ceili(float(points[chapter].size())/columns)
	var row_step=rows*step/row_count
	for i in points[chapter].size():
		var count=mini(columns,points[chapter].size()-i/columns*columns)
		var w=cell_width if count==columns else (width-40-(count-1)*8)/count
		var h=mini(row_step-8,80)
		var y=174+extra+(i/columns)*row_step+(row_step-8-h)*.5
		cells.append(Rect2(corner+Vector2(20+(i%columns)*(w+8),y),Vector2(w,h)))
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
	g.txt("OBJETIVO" if not checkpoints.is_empty() else "CAPÍTULO",cx,top+72,15,g.CYAN)
	for i in chapters.size():
		var tab=ui.tabs[i]
		g.hud.draw_rect(tab,Color("812f24" if i==chapter else "302532"))
		if i==chapter:g.hud.draw_rect(tab,g.GOLD,false,2.)
		var title=chapters[i] if chapters.size()==1 else "%02d   %s"%[i+1,chapters[i]]
		var px=19
		while px>12 and g.hud_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>tab.size.x-20:px-=1
		g.txt(title,tab.get_center().x,tab.get_center().y+6,px,g.IVORY)
	g.txt("PUNTO DE CONTROL",cx,ui.tabs[-1].end.y+29,15,g.CYAN)
	for i in ui.cells.size():
		var cell=ui.cells[i]
		var point=points[chapter][i]
		g.hud.draw_rect(cell,Color("583136" if cursor==i else "342634"))
		if cursor==i:g.hud.draw_rect(cell,g.GOLD,false,2.)
		g.txt(labels[point],cell.get_center().x,cell.get_center().y+6,18,g.IVORY)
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
				if click or tap:g.start_preview(points[chapter][i])
				return
	if e is InputEventKey and e.pressed and not e.echo:
		var count=points[chapter].size()
		match e.keycode:
			KEY_ESCAPE,KEY_F8:g.close_developer()
			KEY_TAB:
				chapter=(chapter+1)%chapters.size()
				cursor=0
			KEY_LEFT:cursor=posmod(cursor-1,count)
			KEY_RIGHT:cursor=(cursor+1)%count
			KEY_UP:cursor=posmod(cursor-ui.columns,count)
			KEY_DOWN:cursor=(cursor+ui.columns)%count
			KEY_ENTER,KEY_SPACE:g.start_preview(points[chapter][cursor])
