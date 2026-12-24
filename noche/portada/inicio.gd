extends Label
const MAP="res://noche/centro.tscn"
func _ready():
 RenderingServer.set_default_clear_color(Color("080909"))
 if OS.has_feature("arcade_qa") and OS.get_cmdline_user_args().is_empty():
  text="ANDÚJAR ARCADE\n\nCargando mapa y preparando gráficos…\nLa primera carga puede tardar un momento."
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
 ResourceLoader.load_threaded_request(MAP)
 while ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  await get_tree().process_frame
 if ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_LOADED:
  get_tree().change_scene_to_packed.call_deferred(ResourceLoader.load_threaded_get(MAP))
 else:text="No se ha podido cargar Andújar."
