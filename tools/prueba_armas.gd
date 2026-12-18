extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Sim=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
const Clan=preload("res://noche/cofradia.gd")
var failures=0
var used={}
func test(ok,label):
	if not ok:failures+=1
	print("OK " if ok else "FALLO ",label)

func take(p):
	var idx=Arms.frame(p,p.gun)
	if idx<0:failures+=1
	used[idx]=true

func tick(p,down=false,request=false):
	var ready=Arms.step(p,1./60.,p.gun,down,request)
	if ready:Arms.consume(p)
	take(p)

# Check source pixels so the test also runs with the dummy display driver.
func check_grip():
	var sheet=Image.new()
	if sheet.load_png_from_buffer(FileAccess.get_file_as_bytes("res://noche/arsenal.png"))!=OK:
		test(false,"Lectura del atlas")
		return
	var seated=true
	var single=true
	for i in Arms.Frames.NAMES.size():
		var id=Arms.Frames.NAMES[i]
		if id.left(4) not in ["PIST","PISR","2ISR"]:continue
		var cell=sheet.get_region(Rect2i(i%6*320,i/6*176,320,176))
		var bounds=cell.get_used_rect()
		seated=seated and bounds.end.y==176 and bounds.position.y>0
		if not id.begins_with("PIST"):continue
		# Only the shooting wrist reaches the lower edge during recoil.
		var spans=0
		var skin=0
		var inside=false
		for x in 320:
			var c=cell.get_pixel(x,175)
			if not inside and c.a>.5:spans+=1
			inside=c.a>.5
			if inside and c.r>c.b*1.35:skin+=1
		single=single and spans==1 and skin>10
	test(seated,"Las poses de pistola llegan al borde inferior sin cortar la punta")
	test(single,"Una sola muñeca visible en reposo y durante el retroceso")

func check_brush_atlas():
	var sheet=Image.new()
	if sheet.load_png_from_buffer(FileAccess.get_file_as_bytes("res://noche/desbrozadora.png"))!=OK or sheet.get_size()!=Vector2i(1600,176):
		test(false,"Atlas de cinco poses de desbrozadora")
		return
	var reds=[]
	var transparent=true
	for i in 5:
		var pose=sheet.get_region(Rect2i(i*320,0,320,176))
		transparent=transparent and pose.get_pixel(0,0).a==0. and pose.get_used_rect().end.y==176
		var red_pixels=0
		for x in range(90,230):
			for y in range(28,78):
				var c=pose.get_pixel(x,y)
				if c.a>.5 and c.r>.35 and c.r>c.g*1.55 and c.r>c.b*1.4:red_pixels+=1
		reds.append(red_pixels)
	test(transparent,"Cinco poses transparentes, con las manos ancladas abajo")
	test(reds[2]>reds[0]+15 and reds[3]>reds[1]+35,"El hilo y cabezal manchados cambian de textura")
	var broken=sheet.get_region(Rect2i(4*320,0,320,176))
	test(broken.get_data()!=sheet.get_region(Rect2i(2*320,0,320,176)).get_data(),"El cabezal roto tiene una pose propia")
	var spare=Image.new()
	test(spare.load_png_from_buffer(FileAccess.get_file_as_bytes("res://noche/cabezal_repuesto.png"))==OK and spare.get_size()==Vector2i(96,96) and spare.get_used_rect().size.x>60,"Sprite de recogida del cabezal de repuesto")

func check_brush():
	check_brush_atlas()
	test(Arms.next_weapon(0,16)==1 and Arms.next_weapon(1,16)==2 and Arms.next_weapon(2,16)==0,"Ciclo de las tres armas")
	test(Arms.next_weapon(0,0)==2 and Arms.next_weapon(2,0,-1)==0,"Saltar escopeta vacía sin perder la desbrozadora")
	var game=Sim.new()
	game.spawn(1)
	var p=game.players[1]
	p.p=Vector3(40,0,66)
	p.ammo=0
	p.tube=0
	game.enemies.clear()
	game.summon(Vector3(40,0,64.45),0)
	game.summon(Vector3(40,0,61.0),0)
	var near=game.enemies[0]
	var far=game.enemies[1]
	near.life=40.
	var far_health=far.life
	Arms.change(p,Arms.BRUSH)
	test(p.gun==Arms.BRUSH and Arms.displayed(p,p.gun)==Arms.SHOTGUN,"Seleccionar desbrozadora sin cartuchos, manteniendo el arma anterior durante la transición")
	for i in 16:Arms.step(p,1./60.,Arms.BRUSH,false,true)
	test(p.stage_r==Arms.IDLE and Arms.frame(p,p.gun)==0,"Desbrozadora limpia en reposo, sin recarga")
	game.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
	test(near.life==20. and near.cut and far.life==far_health and not p.brush_blood and p.brush_left==Arms.BRUSH_LIFE,"Corte de proximidad sin desgaste hasta confirmar la baja")
	test(Arms.frame(p,p.gun)==1 and Arms.cutting(p),"Hilo girando mientras funciona el motor")
	for i in 15:
		if Arms.step(p,1./60.,Arms.BRUSH,true,false):game.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
	test(near.life<=0. and near.death==Arms.CUT_DEATH and p.brush_blood and p.brush_left==9 and p.kills==1 and p.ammo==0 and p.mag==Arms.PISTOL,"Muerte por corte, desgaste y mancha sin consumir cartuchos")
	test(Arms.frame(p,p.gun)==3,"Giro ensangrentado después de la baja")
	# Pose, cutter contact and electric feedback share their compact flag bytes.
	game.summon(Vector3(43,0,61),Clan.POLICE)
	var officer=game.enemies.back()
	officer.charge=.2
	officer.cut=true
	p.shocked=true
	game.tick=42
	var peer=Sim.new()
	test(Packet.apply(peer,Packet.write(game)) and peer.players[1].gun==Arms.BRUSH and peer.players[1].brush_blood==1 and peer.enemies[0].death==Arms.CUT_DEATH and peer.enemies[0].cut,"La red conserva el arma, la sangre y el tipo de muerte")
	test(peer.players[1].swap_from==Arms.SHOTGUN and peer.players[1].shocked and peer.enemies.back().cut and peer.enemies.back().remote_pose==Clan.Pose.AIM,"La sangre de corte, la pose del policía y el aviso eléctrico se replican juntos")
	for i in 20:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	test(Arms.frame(p,p.gun)==2 and not Arms.cutting(p),"Las manchas permanecen con el motor detenido")
	Arms.change(p,Arms.SIDEARM)
	Arms.change(p,Arms.BRUSH)
	test(p.brush_blood==1 and far.life==far_health,"Conservar la sangre al volver a equiparla y respetar el alcance")
	var outside=Arms.trace([[3.,0.,1.,.55,2.,{"id":1}],[1.,1.7,1.,.35,2.,{"id":2}]],p)
	test(outside.is_empty(),"El hilo no alcanza blancos lejanos o fuera del arco")

func check_head_life():
	var game=Sim.new()
	game.spawn(1)
	var p=game.players[1]
	p.p=Vector3(40,0,66)
	game.enemies.clear()
	Arms.change(p,Arms.BRUSH)
	for i in 16:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	game.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
	test(p.brush_left==10 and p.brush_spares==0,"Acelerar al aire no gasta cabezal")
	var wear=true
	for i in Arms.BRUSH_LIFE:
		for j in 11:Arms.step(p,1./60.,Arms.BRUSH,false,false)
		game.enemies.clear()
		game.summon(Vector3(40,0,64.45),0)
		var victim=game.enemies.front()
		victim.life=Arms.BRUSH_DAMAGE
		game.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
		wear=wear and victim.life<=0. and p.brush_left==Arms.BRUSH_LIFE-i-1
		if i<Arms.BRUSH_LIFE-1:wear=wear and Arms.frame(p,Arms.BRUSH)==3
	test(wear and p.kills==10 and Arms.frame(p,Arms.BRUSH)==4 and not Arms.cutting(p),"Rotura visible exactamente en la décima baja")
	game.enemies.clear()
	game.summon(Vector3(40,0,64.45),0)
	var remaining=game.enemies.front()
	var health=remaining.life
	var shots=p.shots
	for i in 30:
		if Arms.step(p,1./60.,Arms.BRUSH,true,false):game.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
	test(remaining.life==health and shots==p.shots and p.stage_r==Arms.IDLE,"El cabezal roto no corta")
	game.enemies.clear()
	var heads=game.items.filter(func(item):return item.kind==Arms.HEAD_PICKUP)
	var shells=game.items.filter(func(item):return item.kind==1)
	test(heads.size()==3 and heads.size()<shells.size(),"Arena con menos recambios que cartuchos")
	var reachable=heads.all(func(item):return not game.level.blocked(item.p,.75) and game.level.nodes.get_point_path(game.level.nodes.get_closest_point(game.level.STARTS[0]),game.level.nodes.get_closest_point(item.p)).size()>0)
	test(reachable,"Los tres recambios son accesibles")
	var input={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"jump":false,"fire":false,"gun":Arms.BRUSH,"fast":false}
	p.p=heads[0].p
	game.step({1:input},1./60.)
	test(p.brush_spares==1 and heads[0].wait>59. and p.msg=="CABEZAL DE REPUESTO +1","Recoger un cabezal con reaparición de un minuto")
	game.step({1:input},1./60.)
	test(p.brush_spares==1,"Un recambio recogido no puede duplicarse")
	game.spawn(2)
	var other=game.players[2]
	other.p=heads[0].p
	game.step({2:input},1./60.)
	test(other.brush_spares==0,"El recambio es compartido y no puede recogerlo otro jugador mientras reaparece")
	p.p=heads[1].p
	game.step({1:input},1./60.)
	p.p=heads[2].p
	game.step({1:input},1./60.)
	test(p.brush_spares==Arms.MAX_HEADS and heads[2].wait==0.,"Conservar en el suelo los recambios que superan la reserva")
	for i in 15:Arms.step(p,1./60.,Arms.BRUSH,true,false)
	test(p.stage_r==Arms.IDLE and p.brush_left==0 and p.brush_spares==2,"El jugador decide cuándo montar un recambio")
	Arms.step(p,1./60.,Arms.BRUSH,false,true)
	for i in 24:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	game.tick+=1
	var replica=Sim.new()
	test(Packet.apply(replica,Packet.write(game)) and replica.players[1].brush_left==0 and replica.players[1].brush_spares==2 and replica.players[1].stage_r==Arms.HEAD_SWAP and replica.items[game.items.find(heads[0])].wait>0,"Red conserva desgaste, reserva, cambio y recogida")
	Arms.change(p,Arms.SIDEARM)
	test(p.brush_left==0 and p.brush_spares==2 and p.stage_r==Arms.IDLE,"Interrumpir el cambio antes de montar conserva el repuesto")
	Arms.change(p,Arms.BRUSH)
	for i in 16:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	Arms.step(p,1./60.,Arms.BRUSH,false,true)
	for i in 50:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	test(p.brush_left==10 and p.brush_spares==1 and p.brush_blood==0 and p.stage_r==Arms.HEAD_SWAP,"El cabezal nuevo queda limpio y consume un único recambio")
	for i in 40:Arms.step(p,1./60.,Arms.BRUSH,false,false)
	test(p.stage_r==Arms.IDLE and Arms.loaded(p)==10 and Arms.frame(p,Arms.BRUSH)==0,"Cambio terminado, diez nuevas bajas disponibles")
	Arms.change(p,Arms.SIDEARM)
	Arms.mark_kill(p)
	test(p.brush_left==10,"Las bajas con armas de fuego no gastan el cabezal")
	game.spawn(1)
	test(game.players[1].brush_left==10 and game.players[1].brush_spares==0,"Reaparición con cabezal nuevo y sin recambios acumulados")

func _initialize():
	check_grip()
	var game=Sim.new()
	game.spawn(1)
	var p=game.players[1]
	p.gun=0
	tick(p,true)
	tick(p,false,true)
	for j in 17:tick(p)
	test(p.mag==14 and p.stage_r==Arms.MAG,"Recarga manual en espera durante el retroceso")
	for j in 60:tick(p)
	test(p.mag==15 and not p.stage_r,"Cargador completo")
	for j in 165:tick(p,true)
	test(p.shots==16 and p.mag==0,"Quince tiros con el gatillo pulsado")
	for j in 82:tick(p)
	test(p.mag==15 and p.dry and not p.stage_r,"Recarga automática de la pistola")
	Arms.change(p,1)
	for j in 16:tick(p)
	tick(p,true)
	for j in 46:tick(p)
	tick(p,true)
	tick(p,false,true)
	for j in 65:tick(p)
	test(p.stage_r==Arms.INSERT and p.tube==6,"Dos disparos y comienzo de la inserción")
	game.tick=21
	var copy=Sim.new()
	test(Packet.apply(copy,Packet.write(game)) and copy.players[1].tube==6 and Arms.frame(copy.players[1],1)==Arms.frame(p,1),"Fotograma de recarga por red")
	tick(p,true)
	for j in 28:tick(p)
	test(p.tube==6 and p.ammo==13 and p.shots==19,"Interrumpir tras introducir un cartucho y disparar")
	for j in 45:tick(p)
	tick(p,false,true)
	for j in 18:tick(p)
	Arms.change(p,0)
	test(p.tube==6 and not p.stage_r and not Arms.consume(p),"Cambio de arma sin cartuchos gratis")
	p.gun=1
	p.ammo=2
	p.tube=0
	for j in 82:tick(p)
	test(p.tube==2 and p.ammo==2 and not p.stage_r,"Auto recarga con reserva inferior a ocho")
	for j in 90:tick(p,true)
	test(p.tube==0 and p.ammo==0 and not p.gun,"Volver a pistola al agotar la escopeta")
	var hits=Arms.trace([[6.,0.,1.,.72,2.,{"id":2}],[3.,0.,1.,.72,2.,{"id":1}]],{"gun":1,"shots":1})
	test(hits.size()==1 and hits[0][0].id==1 and hits[0][3]==14,"Los catorce perdigones los detiene el primer blanco")
	test(used.size()==84 and not used.has(-1),"Fotogramas distintos a 60 Hz · "+str(used.size()))
	check_brush()
	check_head_life()
	quit(int(failures>0))
