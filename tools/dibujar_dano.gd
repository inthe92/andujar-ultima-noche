extends SceneTree
# Original droplets and soft edge, drawn directly on a low-resolution pixel grid.

func _initialize():
	var atlas=Image.create(224,56,false,Image.FORMAT_RGBA8)
	for i in 4:
		atlas.blit_rect(make_splash(i),Rect2i(0,0,56,56),Vector2i(i*56,0))
	var atlas_error=atlas.save_png("res://noche/gotas_pantalla.png")
	var vignette_error=make_vignette().save_png("res://noche/borde_dano.png")
	quit(atlas_error if atlas_error!=OK else vignette_error)

func make_vignette() -> Image:
	var texture=Image.create(112,112,false,Image.FORMAT_RGBA8)
	for y in texture.get_height():
		for x in texture.get_width():
			var p=(Vector2(x,y)+Vector2(.5,.5))/56.-Vector2.ONE
			var edge=maxf(absf(p.x),absf(p.y))
			var corner=minf(absf(p.x),absf(p.y))
			var opacity=smoothstep(.57,.98,edge+corner*.09)
			texture.set_pixel(x,y,Color(1.,1.,1.,opacity*.88))
	return texture

func make_splash(variant: int) -> Image:
	var seed_rng=RandomNumberGenerator.new()
	seed_rng.seed=6612+variant*231
	var shape: Array[Vector4]=[Vector4(-.07,.08,.28,.266)]
	for i in 24:
		var direction=Vector2.RIGHT.rotated(seed_rng.randf_range(-PI,PI))
		var reach=seed_rng.randf_range(.2,.82)
		var point=direction*reach
		var width=seed_rng.randf_range(.024,.132)*(1.27-reach)
		shape.append(Vector4(point.x,point.y,width,width*seed_rng.randf_range(.82,1.5)))
		if i<10:
			var joint=point*.69
			shape.append(Vector4(joint.x,joint.y,width*1.72,width*1.18))
	var frame=Image.create(56,56,false,Image.FORMAT_RGBA8)
	var rim=Color("310d1e")
	var dark=Color("591022")
	var red=Color("9e1d29")
	var wet=Color("db4c40")
	for y in 56:
		for x in 56:
			var p=(Vector2(x,y)+Vector2(.5,.5))/28.-Vector2.ONE
			var mass=0.
			for blob in shape:
				var ellipse=(p-Vector2(blob.x,blob.y))/Vector2(blob.z,blob.w)
				mass+=maxf(0.,1.4-ellipse.length())
			var grain=seed_rng.randf_range(-.14,.14)
			if mass+grain<.22:
				continue
			var color=rim
			if mass>.44:
				color=dark if p.y>-.025 else red
			if mass>.8 and cos(p.x*19.0+p.y*8.0)>.19 and p.y<.24 and grain>.045:
				color=wet
			color.a=.88 if mass>.41 else .63
			frame.set_pixel(x,y,color)
	return frame
