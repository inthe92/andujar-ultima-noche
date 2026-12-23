extends SceneTree
func _initialize():
 var args=OS.get_cmdline_user_args()
 var svg=FileAccess.get_file_as_string(args[0])
 for dim in [16,32,48,180,192,512]:
  var img=Image.new()
  var err=img.load_svg_from_string(svg,float(dim)/512.0)
  if err != OK or img.get_width()!=dim:
   printerr("SVG no válido: ",dim," ",err);quit(2);return
  img.save_png(args[1]+"/icono-"+str(dim)+".png")
 quit()
