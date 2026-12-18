extends SceneTree
# 64px cells. Police, four moving bolts, then 128px pairs for both paddles.
var sheet=Image.create(1536,64,false,Image.FORMAT_RGBA8)
var rng=RandomNumberGenerator.new()

func _initialize():
	rng.seed=4517
	gun(0)
	gun(1)
	burst(1,Vector2i(16,25),Color("ff743b"),Color("ffe7a4"),14)
	burst(2,Vector2i(32,32),Color("e87629"),Color("fff0ba"),12)
	for i in 4:
		spark(4+i)
		paddles(8+i*2,false)
		paddles(16+i*2,true)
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

func arc(cell:int,a:Vector2i,b:Vector2i,strong:bool):
	var points: Array[Vector2i]=[a]
	var steps=maxi(2,roundi(a.distance_to(b)/4.))
	var side=Vector2(b-a).normalized().orthogonal()
	for i in range(1,steps):
		var offset=side*rng.randf_range(-4.5,4.5)
		points.append(Vector2i(Vector2(a).lerp(Vector2(b),float(i)/steps)+offset))
	points.append(b)
	line(cell,points,Color("2846c1"),5 if strong else 3)
	line(cell,points,Color("34bdff"),3 if strong else 2)
	line(cell,points,Color("e4ffff"),2 if strong else 1)

func paddles(cell:int,firing:bool):
	var core=Vector2i(64,32+rng.randi_range(-4,4))
	for sign_ in [-1,1]:
		var pad=Vector2i(64+sign_*32,32)
		var joint=pad+Vector2i(-sign_*15,rng.randi_range(-6,6))
		arc(cell,pad,joint,firing)
		arc(cell,joint,core,firing)
		arc(cell,joint,joint+Vector2i(-sign_*8,rng.randi_range(10,19)),false)
		for y in [-1,1]:
			arc(cell,pad,pad+Vector2i(rng.randi_range(-6,6),y*rng.randi_range(8,13)),false)
		burst(cell,pad,Color("50dfff"),Color("ffffff"),10 if firing else 5)
	if firing:
		for side in [-1,1]:
			arc(cell,core,core+Vector2i(rng.randi_range(-11,11),22*side),true)
		burst(cell,core,Color("72edff"),Color("ffffff"),15)

func spark(cell:int):
	var core=Vector2i(32,32)
	for i in 6:
		var direction=Vector2.from_angle(i*TAU/6.+rng.randf_range(-.29,.29))
		var joint=core+Vector2i(direction*14.)
		arc(cell,joint,core+Vector2i(direction*rng.randf_range(21.,28.)),false)
		arc(cell,core,joint,true)
		arc(cell,joint,joint+Vector2i(direction.rotated(.88)*10.),false)
	burst(cell,core,Color("4cbafa"),Color("caffff"),13)
	burst(cell,core,Color("e7ffff"),Color("ffffff"),8)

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
