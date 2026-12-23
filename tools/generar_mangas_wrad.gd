extends SceneTree
func _initialize():
 var img:=Image.load_from_file('res://noche/viewmodel/externos/wrad/arm_albedo_pale.png')
 var p1:=PackedVector2Array([Vector2(0,75),Vector2(181,54),Vector2(181,260),Vector2(160,333),Vector2(124,402),Vector2(25,478),Vector2(0,478)])
 var p2:=PackedVector2Array([Vector2(190,0),Vector2(355,0),Vector2(351,142),Vector2(337,235),Vector2(343,301),Vector2(350,414),Vector2(277,447),Vector2(219,314),Vector2(182,238)])
 for y in range(img.get_height()):
  for x in range(img.get_width()):
   var p:=Vector2(x,y)
   if not Geometry2D.is_point_in_polygon(p,p1) and not Geometry2D.is_point_in_polygon(p,p2):continue
   var c:=img.get_pixel(x,y)
   var lum:=c.get_luminance()
   var tejido:=.018*sin(float(x)*1.57)+.014*cos(float(y)*1.57)+.01*sin(float(x+y)*.19)
   var val:=clampf(.20+lum*.19+tejido,0.,1.)
   img.set_pixel(x,y,Color(val*.76,val*.85,val*.83,c.a))
 print(img.save_png('res://noche/viewmodel/externos/wrad/brazos_manga.png'))
 quit()
