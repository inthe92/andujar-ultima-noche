extends SceneTree
# Pack four transparent, original viewmodel drawings, already aligned at 16:9.
# Order: idle, cutting, bloodied idle, bloodied cutting.
const CELL=Vector2i(320,176)
const SOURCE="res://tools/muestras/desbrozadora/"
const POSES=["01_reposo.png","02_giro.png","03_reposo_sangre.png","04_giro_sangre.png"]

func _initialize():
	var paths=OS.get_cmdline_user_args()
	if paths.is_empty():
		paths=PackedStringArray(POSES.map(func(name):return SOURCE+name))
	if paths.size()!=4:
		push_error("Se requieren cuatro PNG: reposo, giro, reposo manchado y giro manchado.")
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
	if error==OK:print("Atlas de desbrozadora · ",atlas.get_size())
	quit(int(error!=OK))
