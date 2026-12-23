extends SceneTree
# Doce fotogramas horneados: un muestreo de textura por píxel en la partida.
func _initialize():
 var atlas=Image.create_empty(256,384,false,Image.FORMAT_RGBA8)
 var noise=FastNoiseLite.new();noise.seed=297;noise.frequency=.113;noise.fractal_octaves=2
 var pal=[Color("#b22114"),Color("#e54813"),Color("#ff9124"),Color("#ffd347"),Color("#fff6a1")]
 for f in 12:
  var fase=TAU*float(f)/12.
  for y in 128:
   var h=1.-float(y)/127.
   for x in 64:
    var dx=(float(x)-31.5)/32.-.16*h*sin(fase+h*9.)
    var n=noise.get_noise_3d(float(x)+cos(fase)*5.,float(y)+sin(fase)*5.,cos(fase)*4.)
    var ancho=.78*(1.-h*.93)
    var fuerza=1.-absf(dx)/maxf(.08,ancho)-h*.41+n*.47
    if fuerza<.09:continue
    var nivel=clampi(int(fuerza*4.9),0,4)
    if h>.6:nivel=mini(nivel,2)
    atlas.set_pixel((f%4)*64+x,(f/4)*128+y,pal[nivel])
 atlas.save_png("res://noche/arcade/FuegoPixels.png")
 quit()
