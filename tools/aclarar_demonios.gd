extends SceneTree
# Ajuste artístico de las copias finales, no de las hojas privadas.
# En WebGL, Sprite3D.modulate satura por encima de 1.0; esta curva de
# medios tonos es idéntica en Compatibility y Forward+. No cambia alpha,
# resolución, pivotes, dimensiones, animación ni número de texturas.
const GAMMA=.80
func _initialize():
 var root="res://noche/arcade/recursos_propios/"
 var count=0
 for alias in ["romero","romera","cofrade","caballo","paloma","cofrade_maza"]:
  var dir=DirAccess.open(root+alias)
  for file in dir.get_files():
   if not file.ends_with(".png"):continue
   var path=root+alias+"/"+file
   var im=Image.load_from_file(path)
   if im==null:quit(1);return
   im.convert(Image.FORMAT_RGBA8)
   for y in im.get_height():
    for x in im.get_width():
     var c=im.get_pixel(x,y)
     if c.a==0.:continue
     im.set_pixel(x,y,Color(pow(c.r,GAMMA),pow(c.g,GAMMA),pow(c.b,GAMMA),c.a))
   if im.save_png(path)!=OK:quit(1);return
   count+=1
 print("DEMONIOS ACLARADOS · ",count)
 quit(0 if count==279 else 1)
