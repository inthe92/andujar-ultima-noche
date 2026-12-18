extends SceneTree
# Seven cells for the police weapon, defibrillator, and their attack effects.
var sheet=Image.create(448,64,false,Image.FORMAT_RGBA8)

func _initialize():
	gun(0)
	defib(1,false)
	gun(2)
	burst(2,Vector2i(16,25),Color("ff743b"),Color("ffe7a4"),14)
	burst(3,Vector2i(32,32),Color("e87629"),Color("fff0ba"),12)
	spark(4,false)
	spark(5,true)
	defib(6,true)
	quit(sheet.save_png("res://noche/ataques.png"))

func box(cell:int,x:int,y:int,w:int,h:int,color:String):
	sheet.fill_rect(Rect2i(cell*64+x,y,w,h),Color(color))

func gun(cell:int):
	box(cell,14,24,35,13,"101827")
	box(cell,16,24,32,8,"4b6176")
	box(cell,16,24,30,2,"8a9eae")
	box(cell,13,28,5,7,"202738")
	box(cell,34,32,13,17,"111522")
	box(cell,38,34,7,12,"293044")
	box(cell,26,34,13,8,"161824")
	box(cell,28,36,8,4,"514334")
	for x in [36,39,42,45]:
		box(cell,x,26,1,6,"272f40")

func defib(cell:int,charged:bool):
	box(cell,13,18,38,31,"231824")
	box(cell,15,20,34,26,"d87a29")
	box(cell,17,21,30,4,"ffc86a")
	box(cell,18,25,20,14,"242c39")
	box(cell,20,27,16,10,"304450")
	box(cell,20,34,16,1,"7ac5aa")
	box(cell,40,26,6,9,"883326")
	box(cell,41,27,4,4,"ffcf65")
	box(cell,17,43,29,2,"9c4a26")
	for k in [10,49]:
		box(cell,k,28,7,16,"1c2633")
		box(cell,k+1,30,4,9,"788f98")
		box(cell,k+2,43,2,7,"332939")
		box(cell,k+2,49,9 if k==10 else 4,2,"161424")
		box(cell,k+1,29,5,1,"a6b0a7")
	box(cell,25,29,2,4,"a4f6cb")
	box(cell,27,31,3,2,"a4f6cb")
	box(cell,30,28,2,5,"a4f6cb")
	if charged:
		line(cell,[Vector2i(9,34),Vector2i(4,24),Vector2i(13,28),Vector2i(10,14),Vector2i(20,18)],Color("95ffe9"),2)
		line(cell,[Vector2i(50,35),Vector2i(56,27),Vector2i(51,26),Vector2i(57,17),Vector2i(49,13)],Color("95ffe9"),2)

func spark(cell:int,flipped:bool):
	var points: Array[Vector2i]=[]
	for p in [Vector2i(14,32),Vector2i(20,20),Vector2i(28,33),Vector2i(36,28),Vector2i(35,39),Vector2i(49,27)]:
		points.append(Vector2i(p.x,64-p.y) if flipped else p)
	line(cell,points,Color("214d8f"),6)
	line(cell,points,Color("4abaf1"),4)
	line(cell,points,Color("bbfff8"),2)
	burst(cell,points[2],Color("51bfe9"),Color("d7fff2"),8)

func burst(cell:int,center:Vector2i,outer:Color,inner:Color,radius:int):
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			var p=Vector2(x,y)
			var theta=p.angle()
			var reach=float(radius)*(.49+.51*absf(sin(3.0*theta+.3)))
			if p.length()<=reach:
				sheet.set_pixel(cell*64+center.x+x,center.y+y,inner if p.length()<reach*.50 else outer)

func line(cell:int,points:Array[Vector2i],ink:Color,width:int):
	for i in points.size()-1:
		var a=points[i]
		var b=points[i+1]
		var distance=maxi(1,roundi(a.distance_to(b)))
		for j in distance+1:
			var p=Vector2i(Vector2(a).lerp(Vector2(b),float(j)/distance))
			sheet.fill_rect(Rect2i(cell*64+p.x-width/2,p.y-width/2,width,width),ink)
