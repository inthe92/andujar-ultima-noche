extends SceneTree
# Recorte técnico del primer dibujo de la hoja de Sebastián, sólo disco,
# protector y asta. Sin manos ni fondo. Celda libre 2 del atlas 3×3.
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.is_empty():push_error("Indica hoja original JPG");quit(2);return
 var fuente=Image.load_from_file(args[0])
 var atlas=Image.load_from_file(ProjectSettings.globalize_path("res://noche/arcade/recursos_propios/pickups_armas.png"))
 if not fuente or fuente.get_width()<2000 or not atlas:quit(2);return
 var recorte=fuente.get_region(Rect2i(52,340,152,232))
 recorte.convert(Image.FORMAT_RGBA8)
 for y in recorte.get_height():
  for x in recorte.get_width():
   var c=recorte.get_pixel(x,y)
   if minf(c.r,minf(c.g,c.b))>.89:c=Color.TRANSPARENT
   recorte.set_pixel(x,y,c)
 recorte.resize(55,84,Image.INTERPOLATE_LANCZOS)
 var cell=Image.create(96,96,false,Image.FORMAT_RGBA8);cell.fill(Color.TRANSPARENT)
 cell.blit_rect(recorte,Rect2i(Vector2i.ZERO,recorte.get_size()),Vector2i(20,6))
 atlas.convert(Image.FORMAT_RGBA8)
 atlas.blit_rect(cell,Rect2i(0,0,96,96),Vector2i(192,0))
 quit(0 if atlas.save_png(ProjectSettings.globalize_path("res://noche/arcade/recursos_propios/pickups_armas.png"))==OK else 2)
