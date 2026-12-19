extends SceneTree
# Original 192px side elevation. Each string paints one horizontal run of pixels.
var img=Image.create(192,28,false,Image.FORMAT_RGBA8)
var palette=["16131b","43222a","75332a","a5512e","cf7339","ffb760","283040","536079","98adc1","eaf6ff"]
func row(x,y,pattern):
	for i in pattern.length():
		if pattern[i]!=" ":img.set_pixel(x+i,y,Color(palette[int(pattern[i])]))
func stripe(x,y,n,c):
	row(x,y,str(c).repeat(n))
func _initialize():
	for x in range(3,68):
		var top=12+clampi((42-x)/7,0,4)
		var bottom=top+5+clampi((38-x)/4,0,6)
		for y in range(top,bottom):
			var depth=y-top
			var grain=(x+depth*7+int(3*sin(x*.21)))%19
			var c=1 if y==bottom-1 else (5 if depth==0 else (4 if depth<=2 else (3 if depth<=6 else 2)))
			if grain<4 and depth>0:c=maxi(1,c-1)
			if x<6:c=[6,8,6][x-3]
			row(x,y,str(c))
	for y in 6:stripe(62,10+y,102,[8,6,5,4,3,1][y])
	for x in [80,102,132,147]:stripe(x,13,9,3)
	for x in [79,83,115,157]:
		for y in 7:row(x,9+y,["7896","6786","6786","6676","6786","6676","6166"][y])
	for y in 3:stripe(164,10+y,24,[8,7,6][y])
	row(180,8,"67")
	row(178,9,"67886")
	row(188,10,"96")
	row(188,11,"76")
	row(188,12,"66")
	stripe(164,15,12,7)
	row(94,8,"677777778")
	row(92,9,"678888888876")
	row(48,9,"66788899999788888767899988776")
	row(46,10,"6876667777777776766788888877666")
	row(48,11,"666666666666666666666666666666")
	row(53,12,"688766777776667776")
	row(55,13,"676")
	row(54,14,"69876")
	row(54,15,"68766")
	row(55,16,"666")
	row(48,17,"76  86   6876666666666666")
	row(48,18,"76   76  66")
	row(49,19,"766   6676")
	row(50,20,"67888876")
	row(16,19,"52")
	row(42,14,"82")
	var source=img.duplicate()
	for y in 28:
		for x in 192:
			if source.get_pixel(x,y).a:continue
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var p=Vector2i(x,y)+d
				if Rect2i(0,0,192,28).has_point(p) and source.get_pixelv(p).a:img.set_pixel(x,y,Color(palette[0]))
	quit(img.save_png("res://noche/mauser_recogida.png"))
