extends SceneTree
# Six aligned poses: idle, left sweep, right sweep; then the stained set.
const CELL=Vector2i(320,176)
const SOURCE="res://tools/muestras/vareador/"
const POSES=["01_reposo.png","02_izquierda.png","03_derecha.png","04_reposo_sangre.png","05_izquierda_sangre.png","06_derecha_sangre.png"]

func _initialize():
	var atlas=Image.create(CELL.x*POSES.size(),CELL.y,false,Image.FORMAT_RGBA8)
	for i in POSES.size():
		var pose=Image.new()
		if pose.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE+POSES[i]))!=OK:
			push_error("No se pudo leer "+POSES[i])
			quit(1)
			return
		pose.convert(Image.FORMAT_RGBA8)
		pose.resize(CELL.x,CELL.y,Image.INTERPOLATE_NEAREST)
		atlas.blit_rect(pose,Rect2i(Vector2i.ZERO,CELL),Vector2i(CELL.x*i,0))
	var error=atlas.save_png("res://noche/vareador.png")
	if error==OK:print("Atlas de vareador · ",atlas.get_size())
	quit(int(error!=OK))
