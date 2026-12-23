extends Label
const MAP="res://noche/centro.tscn"
func _ready():
 RenderingServer.set_default_clear_color(Color("080909"))
 # --tactil sólo selecciona controles; no cambia el mapa ni el aviso inicial.
 var ruta=Array(OS.get_cmdline_user_args()).filter(func(arg):return arg!="--tactil")
 if not ruta.is_empty():
  get_tree().change_scene_to_file.call_deferred("res://noche/arena.tscn")
  return
 ResourceLoader.load_threaded_request(MAP)
 while ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  await get_tree().process_frame
 if ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_LOADED:
  get_tree().change_scene_to_packed.call_deferred(ResourceLoader.load_threaded_get(MAP))
 else:text="No se ha podido cargar Andújar."
