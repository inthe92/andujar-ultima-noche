extends SceneTree
# Recorte técnico del arte aportado por Sebastián; sólo silueta visual
# del objeto ficticio (sin manos ni fondo). Celda libre 4 del atlas.
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.is_empty():push_error("Indica hoja original JPG");quit(2);return
 var fuente=Image.load_from_file(args[0])
 var ruta=ProjectSettings.globalize_path("res://noche/arcade/recursos_propios/pickups_armas.png")
 var atlas=Image.load_from_file(ruta)
 if not fuente or fuente.get_width()<2000 or not atlas:quit(2);return
 var recorte=fuente.get_region(Rect2i(49,498,145,192))
 recorte.convert(Image.FORMAT_RGBA8)
 for y in recorte.get_height():
  for x in recorte.get_width():
   var c=recorte.get_pixel(x,y)
   # Separar el cuerpo dibujado de los guantes contiguos.
   if minf(c.r,minf(c.g,c.b))>.89 or (y>121 and x<36) or (y>176 and (x<52 or x>109)):c=Color.TRANSPARENT
   recorte.set_pixel(x,y,c)
 recorte.resize(61,81,Image.INTERPOLATE_LANCZOS)
 var cell=Image.create(96,96,false,Image.FORMAT_RGBA8);cell.fill(Color.TRANSPARENT)
 cell.blit_rect(recorte,Rect2i(Vector2i.ZERO,recorte.get_size()),Vector2i(17,7))
 atlas.convert(Image.FORMAT_RGBA8)
 atlas.blit_rect(cell,Rect2i(0,0,96,96),Vector2i(96,96))
 quit(0 if atlas.save_png(ruta)==OK else 2)
