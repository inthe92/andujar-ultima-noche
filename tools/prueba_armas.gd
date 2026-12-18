extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Sim=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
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
	quit(int(failures>0))
