extends SceneTree
# Construye muestras de luz y oclusión a partir de mapas CC0. No se cargan en el juego.
# godot --headless --script tools/tejidos.gd -- /carpeta/con/mapas
func _initialize():
 var src=OS.get_cmdline_user_args()[0]
 var file=FileAccess.open("res://tools/tejidos.bin",FileAccess.WRITE)
 for material in ["denim_fabric","cotton_jersey","brown_leather"]:
  var scans=[]
  for channel in ["Diffuse","nor_gl","AO"]:
   var path=src.path_join(material+"_"+channel+".jpg")
   var scan=Image.load_from_file(path)
   if not scan or scan.get_width()!=1024:
    push_error(path)
    quit(1)
    return
   # Muestreo amplio de las arrugas y de cerca para la trama y el cuero.
   if material!="denim_fabric":scan=scan.get_region(Rect2i(128,128,256,256))
   scan.resize(128,128,Image.INTERPOLATE_LANCZOS)
   scans.append(scan)
  var values=PackedFloat32Array()
  var mean=0.
  var power=0.
  for y in 128:
   for x in 128:
    var n=scans[1].get_pixel(x,y)
    var luminance=scans[0].get_pixel(x,y).get_luminance()
    var occlusion=scans[2].get_pixel(x,y).r
    var value=luminance*.6+occlusion*.7+(n.g-.5)*2.1-(n.r-.5)*.8
    values.append(value)
    mean+=value
    power+=value*value
  mean/=values.size()
  var deviation=sqrt(maxf(.000001,power/values.size()-mean*mean))
  for value in values:file.store_8(clampi(roundi(128+39*(value-mean)/deviation),0,255))
 file.close()
 quit()
