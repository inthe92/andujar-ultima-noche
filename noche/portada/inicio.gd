extends Label
const MAP="res://noche/centro.tscn"
const PORTADA=preload("res://noche/arcade/marca/portada.jpeg")
func mostrar_portada():
 var arte=TextureRect.new()
 arte.texture=PORTADA
 arte.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 arte.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 arte.mouse_filter=Control.MOUSE_FILTER_IGNORE
 arte.show_behind_parent=true
 add_child(arte)
 arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 arte.anchor_bottom=.81
 vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
 text="Cargando mapa y preparando gráficos…\nLa primera carga puede tardar un momento.\n"
func _ready():
 RenderingServer.set_default_clear_color(Color("080909"))
 if OS.has_feature("arcade_qa") and OS.get_cmdline_user_args().is_empty():
  mostrar_portada()
  print("ARCADE MAC · preparando inicio")
  if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
  else:await get_tree().process_frame
  # Una escena exportada contiene scripts que necesitan precargar varios
  # recursos. Evitar la ruta de carga en hilo y conservar el aviso visible.
  var mapa=load(MAP) as PackedScene
  if mapa==null:
   text="No se pudo cargar Andújar. Reinicia la aplicación."
   push_error("No se pudo cargar el mapa Arcade")
   return
  var error=get_tree().change_scene_to_packed(mapa)
  if error!=OK:text="No se pudo abrir Andújar. Reinicia la aplicación."
  return
 # --tactil sólo selecciona controles; no cambia el mapa ni el aviso inicial.
 var ruta=Array(OS.get_cmdline_user_args()).filter(func(arg):return arg!="--tactil")
 if not ruta.is_empty():
  get_tree().change_scene_to_file.call_deferred("res://noche/arena.tscn")
  return
 mostrar_portada()
 ResourceLoader.load_threaded_request(MAP)
 while ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  await get_tree().process_frame
 if ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_LOADED:
  get_tree().change_scene_to_packed.call_deferred(ResourceLoader.load_threaded_get(MAP))
 else:text="No se ha podido cargar Andújar."
