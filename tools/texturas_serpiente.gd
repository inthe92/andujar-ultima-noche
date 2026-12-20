extends SceneTree
# Original photographs, credit and licence in docs/serpiente.md.
# Run with --headless --script res://tools/texturas_serpiente.gd -- escamas.JPG boca.png colmillo.jpg lengua.jpg
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=4:
		quit(1)
		return
	var adder=Image.load_from_file(args[0])
	var cotton=Image.load_from_file(args[1])
	var viper=Image.load_from_file(args[2])
	var tongue=Image.load_from_file(args[3])
	if not adder or not cotton or not viper or not tongue:
		quit(1)
		return
	# Keep the keels following the length of the spine.
	var block=adder.get_region(Rect2i(956,933,2130,1792))
	block.rotate_90(CLOCKWISE)
	block.resize(128,128,Image.INTERPOLATE_LANCZOS)
	var palate=Image.create(96,96,false,Image.FORMAT_RGB8)
	# Straighten the diagonal folds. Never sample the white teeth or background.
	var left=[Vector2(94,71),Vector2(103,117),Vector2(121,179),Vector2(115,236)]
	var right=[Vector2(131,60),Vector2(154,118),Vector2(224,167),Vector2(261,189)]
	for y in 96:
		var v=y/95.*2.999
		var j=int(v)
		var a=left[j].lerp(left[j+1],v-j)
		var b=right[j].lerp(right[j+1],v-j)
		for x in 96:
			var p=a.lerp(b,x/95.)+Vector2(890,550)
			var col=cotton.get_pixelv(Vector2i(p))
			palate.set_pixel(x,y,col)
	var ivory=unwrap(viper,Vector2i(570,160),[Vector3(152,175,136),Vector3(167,180,167),Vector3(177,185,194),Vector3(182,189,213)],16,64)
	var gloss=unwrap(tongue,Vector2i.ZERO,[Vector3(136,155,169),Vector3(110,132,191),Vector3(92,112,227),Vector3(82,105,260),Vector3(78,105,299)],24,96)
	var textures={"vibora":block,"paladar":palate,"marfil":ivory,"lengua":gloss}
	for key in textures:
		if textures[key].save_png("res://noche/"+key+".png")!=OK:
			quit(1)
			return
	quit()

# Each guide stores left x, right x and scanline y in the source crop.
func unwrap(photo,offset,guides,w,h):
	var img=Image.create(w,h,false,Image.FORMAT_RGB8)
	for y in h:
		var t=float(y)/(h-1)*(guides.size()-1)
		var i=mini(int(t),guides.size()-2)
		var g=guides[i].lerp(guides[i+1],t-i)
		for x in w:
			var px=roundi(lerpf(g.x,g.y,float(x)/(w-1)))
			img.set_pixel(x,y,photo.get_pixelv(offset+Vector2i(px,roundi(g.z))))
	return img
