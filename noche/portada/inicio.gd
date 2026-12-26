extends Label
const Idioma=preload("res://noche/idioma/idioma.gd")
const MAP="res://noche/centro.tscn"
const PORTADA=preload("res://noche/arcade/recursos_propios/carga/inicio.webp")
const LOGO=preload("res://noche/arcade/marca/logo.png")
func lamina(tex:Texture2D,modo:int,arriba:float,abajo:float):
 var arte=TextureRect.new()
 arte.texture=tex
 arte.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 arte.stretch_mode=modo
 arte.mouse_filter=Control.MOUSE_FILTER_IGNORE
 arte.show_behind_parent=true
 add_child(arte)
 arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 arte.anchor_top=arriba;arte.anchor_bottom=abajo
 if abajo==1.:arte.offset_bottom=2. # sin rendija por el redondeo
func mostrar_portada():
 Idioma.empezar() # desde aquí siempre se va a Arcade; Historia sigue en español
 # La lámina llena la pantalla, se apaga por abajo y el logotipo va sobre lo oscuro.
 lamina(PORTADA,TextureRect.STRETCH_KEEP_ASPECT_COVERED,0.,1.)
 var g=Gradient.new();g.offsets=PackedFloat32Array([0.,.42,1.]);g.colors=PackedColorArray([Color("08060600"),Color("080606c8"),Color("080606f2")])
 var sombra=GradientTexture2D.new();sombra.gradient=g;sombra.fill_from=Vector2.ZERO;sombra.fill_to=Vector2(0,1);sombra.width=4;sombra.height=128
 lamina(sombra,TextureRect.STRETCH_SCALE,.46,1.)
 lamina(LOGO,TextureRect.STRETCH_KEEP_ASPECT_CENTERED,.49,.785)
 vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
 text=Idioma.t("Cargando mapa y preparando gráficos…")+"\n"+Idioma.t("La primera carga puede tardar un momento.")+"\n"
# La misma barra que la pantalla de carga de la partida; sólo avanza.
var avance:=0.
func barra(k:float):
 avance=maxf(avance,k);queue_redraw()
func _draw():
 if text.is_empty():return
 var w=minf(size.x*.78,minf(size.x,size.y)*1.15);var r=Rect2((size.x-w)*.5,size.y*.80,w,maxf(8.,minf(size.x,size.y)*.02))
 draw_rect(r.grow(3.),Color("#5b4630"));draw_rect(r.grow(1.5),Color("#080606"))
 draw_rect(Rect2(r.position,Vector2(w*avance,r.size.y)),Color("#a3240f"));draw_rect(Rect2(r.position,Vector2(w*avance,r.size.y*.45)),Color("#f0702a"))
func _ready():
 RenderingServer.set_default_clear_color(Color("080909"))
 if OS.has_feature("arcade_qa") and Array(OS.get_cmdline_user_args()).filter(func(a):return not a.begins_with("--idioma=")).is_empty():
  mostrar_portada()
  print("ARCADE MAC · preparando inicio")
  if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
  else:await get_tree().process_frame
  # Una escena exportada contiene scripts que necesitan precargar varios
  # recursos. Evitar la ruta de carga en hilo y conservar el aviso visible.
  var mapa=load(MAP) as PackedScene
  if mapa==null:
   text=Idioma.t("No se pudo cargar Andújar. Reinicia la aplicación.")
   push_error("No se pudo cargar el mapa Arcade")
   return
  var error=get_tree().change_scene_to_packed(mapa)
  if error!=OK:text=Idioma.t("No se pudo abrir Andújar. Reinicia la aplicación.")
  return
 # --tactil sólo selecciona controles; no cambia el mapa ni el aviso inicial.
 var ruta=Array(OS.get_cmdline_user_args()).filter(func(arg):return arg!="--tactil" and not arg.begins_with("--idioma="))
 if not ruta.is_empty():
  get_tree().change_scene_to_file.call_deferred("res://noche/arena.tscn")
  return
 mostrar_portada()
 ResourceLoader.load_threaded_request(MAP)
 var leido:Array=[]
 while ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  await get_tree().process_frame
  ResourceLoader.load_threaded_get_status(MAP,leido);barra(leido[0] if not leido.is_empty() else 0.)
 if ResourceLoader.load_threaded_get_status(MAP)==ResourceLoader.THREAD_LOAD_LOADED:
  barra(1.);await get_tree().process_frame
  get_tree().change_scene_to_packed.call_deferred(ResourceLoader.load_threaded_get(MAP))
 else:text="No se ha podido cargar Andújar."
