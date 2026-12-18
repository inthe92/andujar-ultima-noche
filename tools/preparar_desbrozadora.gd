extends SceneTree
# Pack the aligned first-person poses and the independent spare pickup.
const CELL=Vector2i(320,176)
const SOURCE="res://tools/muestras/desbrozadora/"
const POSES=["01_reposo.png","02_giro.png","03_reposo_sangre.png","04_giro_sangre.png","05_cabezal_roto.png"]

func _initialize():
	var paths=OS.get_cmdline_user_args()
	if paths.is_empty():
		paths=PackedStringArray(POSES.map(func(name):return SOURCE+name))
	elif paths.size()==4:
		paths.append(SOURCE+POSES[4])
	if paths.size()!=POSES.size():
		push_error("Se requieren cinco PNG: reposo, giro, reposo manchado, giro manchado y cabezal roto.")
		quit(1)
		return
	var atlas=Image.create(CELL.x*paths.size(),CELL.y,false,Image.FORMAT_RGBA8)
	for i in paths.size():
		var pose=Image.new()
		if pose.load_png_from_buffer(FileAccess.get_file_as_bytes(paths[i]))!=OK:
			push_error("No se pudo leer "+paths[i])
			quit(1)
			return
		pose.convert(Image.FORMAT_RGBA8)
		pose.resize(CELL.x,CELL.y,Image.INTERPOLATE_NEAREST)
		atlas.blit_rect(pose,Rect2i(Vector2i.ZERO,CELL),Vector2i(CELL.x*i,0))
	var error=atlas.save_png("res://noche/desbrozadora.png")
	if error!=OK:
		quit(1)
		return
	print("Atlas de desbrozadora · ",atlas.get_size())
	var spare=Image.new()
	if spare.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE+"06_cabezal_repuesto.png"))!=OK:
		push_error("No se pudo leer el cabezal de repuesto.")
		quit(1)
		return
	spare.convert(Image.FORMAT_RGBA8)
	spare.resize(96,96,Image.INTERPOLATE_NEAREST)
	error=spare.save_png("res://noche/cabezal_repuesto.png")
	if error==OK:print("Cabezal de repuesto · ",spare.get_size())
	quit(int(error!=OK))
