extends SceneTree
# Un solo atlas de datos. R = nubes periódicas, G = relieve lunar, B = estrellas.
const N = 512
func _initialize():
 var rng := RandomNumberGenerator.new()
 rng.seed = 420155
 var noise := FastNoiseLite.new()
 noise.seed = 9117
 noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
 noise.frequency = .012
 noise.fractal_octaves = 6
 noise.fractal_gain = .59
 var cloud := noise.get_seamless_image(N,N,false,false,.35)
 var art := Image.create(N,N,false,Image.FORMAT_RGB8)
 for y in N:
  for x in N:
   var relief := noise.get_noise_2d(x*1.6,y*1.6)
   var basalt := smoothstep(-.08,.12,noise.get_noise_2d(x*.77,y*.77)+.31*relief)
   var star := rng.randf_range(.27,1.) if rng.randf()<.003 else 0.
   art.set_pixel(x,y,Color(cloud.get_pixel(x,y).r,.32+.33*basalt+.36*relief+rng.randf_range(-.08,.08),star))
 for i in 185:
  var r := int(3.+30.*pow(rng.randf(),4.))
  var origin := Vector2i(rng.randi_range(r,N-r-1),rng.randi_range(r,N-r-1))
  for j in range(-r,r+1):
   for k in range(-r,r+1):
    var d := Vector2(k,j).length()/r
    if d>1.:continue
    var p := origin+Vector2i(k,j)
    var rgba := art.get_pixelv(p)
    var light := (.63*k-.77*j)/r
    rgba.g += -.16*(1.-smoothstep(.48,.83,d))+(.085+.31*light)*(1.-smoothstep(.0,.18,absf(d-.79)))
    art.set_pixelv(p,rgba)
 quit(art.save_png("res://noche/ambiente/firmamento.png"))
