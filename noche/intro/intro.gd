extends Control

# Segundos desde el inicio del MP3. La cartela entra al terminar la voz.
const CUTS = [0.0, 2.77, 14.57, 21.64, 29.30, 34.36, 41.43, 45.46,
	51.15, 66.10, 73.75, 77.70, 89.94, 94.08, 100.68]
const TITLE = 15
const HOLD = 4.0
const MUSIC_DB = -26.0
# La advertencia ya está escrita en la carta a pantalla completa.
const CAPTIONS = [
	[0.0, "Hay historias que sobreviven al paso de los siglos."],
	[2.77, "Historias que los padres cuentan a sus hijos,"],
	[6.15, "que los ancianos juran haber escuchado de sus abuelos"],
	[9.26, "y que, con el tiempo, terminamos aceptando\ncomo parte de nuestra identidad."],
	[14.57, "Nunca me han interesado demasiado esas historias."],
	[18.31, "Me interesa lo que esconden."],
	[21.25, ""],
	[21.64, "En agosto de 1227, un pastor aseguró"],
	[25.18, "haber presenciado una aparición\nen la Sierra de Andújar."],
	[28.42, "Afirmó que una presencia divina\nhabía devuelto la movilidad a su brazo."],
	[33.98, ""],
	[34.36, "Ochocientos años después, miles de personas"],
	[37.52, "siguen peregrinando al lugar\ndonde ocurrió aquel supuesto milagro."],
	[41.43, "Supongo que la gente necesita creer en algo."],
	[44.68, ""],
	[45.46, "Soy investigador privado."],
	[47.12, "Normalmente me gano la vida buscando personas\nque no quieren ser encontradas."],
	[51.15, "Hace tres días recibí un encargo anónimo."],
	[54.73, "No había nombre, dirección ni número de teléfono."],
	[58.77, "Solo unos documentos,\nuna cantidad de dinero demasiado generosa"],
	[63.05, "y una petición bastante extraña."],
	[65.94, "Debía acudir a Andújar antes de que terminara la Romería."],
	[69.73, "Alguien quería hablar conmigo\nsobre el pastor de Colomera."],
	[73.46, ""],
	[77.70, "Pensé que se trataba de algún fanático religioso,"],
	[80.65, "un historiador obsesionado"],
	[82.43, "o simplemente alguien con demasiado dinero\ny demasiada imaginación."],
	[86.61, "En cualquier caso, acepté el trabajo."],
	[89.94, "Nunca había estado en Andújar."],
	[92.15, "Llegué un viernes por la tarde."],
	[94.08, "Las calles estaban llenas de gente."],
	[96.46, "Había música, flores y familias enteras celebrando."],
	[100.68, "Recuerdo haber pensado que parecía un buen lugar\npara perderse durante unos días."],
	[105.52, "No sabía cuánto iba a arrepentirme de aquellas palabras."],
	[109.60, ""]
]
const FOCUS = [
	Vector2(.87,.41), Vector2(.76,.42), Vector2(.74,.52), Vector2(.80,.22),
	Vector2(.61,.47), Vector2(.74,.16), Vector2(.40,.64), Vector2(.43,.69),
	Vector2(.46,.71), Vector2(.85,.55), Vector2(.50,.50), Vector2(.84,.53),
	Vector2(.62,.54), Vector2(.74,.34), Vector2(.45,.02), Vector2(.50,.50)
]
var voice = AudioStreamPlayer.new()
var music = AudioStreamPlayer.new()
var caption := 0
var shot := -1
var current: Texture2D
var upcoming: Texture2D
var elapsed := 0.0
var title_time := -1.0
var leaving := false
var hint := 0.0

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	voice.stream = load("res://noche/intro/narracion.mp3")
	add_child(voice)
	music.stream = load("res://noche/intro/andaluz_oscuro.mp3")
	music.volume_db = -80
	add_child(music)
	voice.finished.connect(func(): title_time = 0.0)
	select_shot(0)
	voice.play()
	music.play()

func frame(index: int) -> Texture2D:
	return load("res://noche/intro/%02d.webp" % (index + 1))

func select_shot(index: int):
	current = upcoming if index == shot + 1 and upcoming else frame(index)
	shot = index
	upcoming = frame(index + 1) if index < TITLE else null

func _process(delta):
	hint = maxf(0.0, hint - delta)
	if title_time >= 0.0:
		title_time += delta
		music.volume_linear = db_to_linear(MUSIC_DB) * smoothstep(0, HOLD, HOLD-title_time)
		if shot != TITLE:
			select_shot(TITLE)
		if title_time >= HOLD:
			finish()
			return
	else:
		elapsed = maxf(elapsed, voice.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency())
		var hush := smoothstep(73,73.75,elapsed) * (1.0-smoothstep(77.5,78.5,elapsed))
		music.volume_linear = db_to_linear(MUSIC_DB - 4.0*hush) * smoothstep(0,1.2,elapsed)
		while caption+1 < CAPTIONS.size() and elapsed >= CAPTIONS[caption+1][0]:
			caption += 1
		var index := CUTS.bsearch(elapsed, false) - 1
		if index != shot:
			select_shot(index)
	queue_redraw()

func paint_frame(tex: Texture2D, index: int, progress: float, opacity: float):
	var image_size := tex.get_size()
	var fit := minf(size.x / image_size.x, size.y / image_size.y)
	var zoom := 0.0 if index == TITLE else (0.03 if index == 10 else 0.085)
	var rect := Rect2((size - image_size * fit) * 0.5, image_size * fit)
	var crop := image_size / (1.0 + zoom * smoothstep(0.0, 1.0, progress))
	var source := Rect2((image_size - crop) * FOCUS[index], crop)
	draw_texture_rect_region(tex, rect, source, Color(1,1,1,opacity))

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	if shot == TITLE:
		paint_frame(current, shot, 0, smoothstep(0,.45,title_time) * smoothstep(0,.55,HOLD-title_time))
		return
	var end_time: float = CUTS[shot+1] if shot+1 < TITLE else voice.stream.get_length()
	var progress: float = (elapsed - CUTS[shot]) / (end_time - CUTS[shot])
	var alpha := smoothstep(0,.35,elapsed)
	if shot+1 == TITLE:
		alpha *= smoothstep(0,.65,end_time-elapsed)
	paint_frame(current, shot, progress, alpha)
	if shot+1 < TITLE and end_time-elapsed < .42:
		paint_frame(upcoming, shot+1, 0, smoothstep(0,.42,elapsed-end_time+.42))
	draw_caption(CAPTIONS[caption][1])
	if elapsed < 3.0 or hint > 0:
		if not OS.has_feature("web") and not DisplayServer.is_touchscreen_available():
			draw_rect(Rect2(12,12,190,34),Color(0,0,0,.72))
			draw_string(ThemeDB.fallback_font,Vector2(12,35),"Desarrollador  ·  F8",HORIZONTAL_ALIGNMENT_CENTER,190,16,Color("ffe7bb"))
		var text := "Toca para saltar" if DisplayServer.is_touchscreen_available() else "Saltar  ·  Espacio"
		draw_rect(Rect2(size.x-164,12,152,34), Color(0,0,0,.72))
		draw_string(ThemeDB.fallback_font,Vector2(size.x-164,35),text,HORIZONTAL_ALIGNMENT_CENTER,152,16,Color("ffe7bb"))

func draw_caption(text: String):
	if text.is_empty():
		return
	var font := ThemeDB.fallback_font
	var portrait := size.y > size.x
	var px := 34 if portrait else 24
	var width := minf(size.x * .91, 870)
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	var bounds := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, px, -1, flags)
	var y := size.y - bounds.y - 28
	if portrait:
		y = minf(y, (size.y + size.x*9/16)*.5 + 32)
	draw_rect(Rect2((size.x-bounds.x)*.5-14, y-6, bounds.x+28, bounds.y+12), Color(0,0,0,.79))
	draw_multiline_string(font, Vector2((size.x-width)*.5,y+font.get_ascent(px)), text,
		HORIZONTAL_ALIGNMENT_CENTER, width, px, -1, Color("fff3dc"), flags)

func _input(event):
	if event is InputEventMouseMotion:
		hint = 1.8
		return
	if not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and event.keycode==KEY_F8:
		get_tree().set_meta("developer_menu",true)
		get_viewport().set_input_as_handled()
		finish()
		return
	if (event is InputEventKey and event.keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]) or event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		finish()

func finish():
	if leaving:
		return
	leaving = true
	voice.stop()
	music.stop()
	get_tree().change_scene_to_file.call_deferred("res://noche/centro.tscn")
