extends SceneTree
# La composición entregada por el usuario se usa directamente, no se redibuja.
# Sólo se elimina el chroma verde y los valores de muestra.
func pol(im:Image,points:Array,color:Color):
 var pts=PackedVector2Array()
 var low=Vector2(2048,1152);var high=Vector2.ZERO
 for pt in points:
  var p=Vector2(pt[0],pt[1]);pts.append(p);low=low.min(p);high=high.max(p)
 for y in range(int(low.y),mini(im.get_height(),ceili(high.y)+1)):
  for x in range(int(low.x),mini(im.get_width(),ceili(high.x)+1)):
   if Geometry2D.is_point_in_polygon(Vector2(x,y),pts):im.set_pixel(x,y,color)
func _initialize():
 var im=Image.load_from_file("res://noche/arcade/recursos_propios/fuentes/hud-comic-referencia.jpg")
 if im==null or im.get_size()!=Vector2i(2048,1152):quit(1);return
 im.convert(Image.FORMAT_RGBA8)
 for y in im.get_height():
  for x in im.get_width():
   var c=im.get_pixel(x,y)
   if c.g>.25 and c.g>c.r*1.20 and c.g>c.b*1.20:im.set_pixel(x,y,Color(0,0,0,0))
 var ink=Color("#101012");var red=Color("#c61520")
 # Sin tarjetas inexistentes: sólo se conserva la brújula original.
 pol(im,[[337,85],[574,28],[574,210],[366,210],[325,190],[320,140]],Color(0,0,0,0))
 # HP, ARMOR y AMMO: sólo números de muestra y relleno del medidor.
 pol(im,[[81,986],[254,971],[261,1089],[96,1106]],ink)
 pol(im,[[491,982],[626,969],[628,1054],[486,1066]],ink)
 pol(im,[[1646,975],[1797,970],[1803,1063],[1630,1073]],ink)
 pol(im,[[1799,1012],[1924,1009],[1912,1092],[1782,1077]],ink)
 # SCORE/TIME: sustituye sólo las cifras y nombres de ejemplo, conserva viñeta.
 pol(im,[[1664,86],[1999,47],[1988,132],[1765,190],[1745,140],[1673,154]],ink)
 pol(im,[[1840,146],[1980,130],[1973,166],[1810,185]],ink)
 pol(im,[[1730,1063],[1830,1063],[1810,1100],[1720,1090]],ink)
 # Borrar el soldado de ejemplo para que el romero propio ocupe ese hueco.
 pol(im,[[945,827],[1088,827],[1101,863],[1119,911],[1142,941],[1158,1029],[1153,1061],[911,1092],[903,1030],[920,957],[931,917]],ink)
 pol(im,[[945,827],[1088,827],[1101,863],[1113,884],[934,884]],Color(0,0,0,0))
 pol(im,[[1980,192],[2048,191],[2048,220],[1960,220]],Color(0,0,0,0))
 # Plantilla de arma oscura, de la primera placa real.
 pol(im,[[1835,277],[2017,273],[1998,335],[1818,337]],ink)
 # Plantilla de arma activa: limpia el texto/icono ya dibujados; deja la explosión.
 pol(im,[[1733,632],[1975,621],[1973,685],[1737,699]],red)
 # Se usa el marco activo de la muestra; etiquetas estáticas READY/ACTIVE
 # se cubren sólo al dibujar el bloque recortado y no se publican como controles.
 var err=im.save_png("res://noche/arcade/recursos_propios/hud_referencia.png")
 print("HUD REFERENCIA · ",im.get_size()," · ",err)
 quit(err)
