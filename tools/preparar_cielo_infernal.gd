extends SceneTree
# Dos resoluciones sin inventar detalle. Escritorio/Deck conserva el original
# equirectangular nativo 2816×1408; móvil/Web usa copia 2048×1024 antialias.
# Sólo se cose la franja estrecha de la junta 360°, no se redibuja el cielo.
const ROOT="res://noche/arcade/recursos_propios/"
const W=2048
const H=1024
func coser(im:Image,franja:int):
 var ancho=im.get_width()
 for y in im.get_height():
  for x in franja:
   var izq=im.get_pixel(x,y);var der=im.get_pixel(ancho-1-x,y)
   var medio=(izq+der)*.5
   var f=1.-smoothstep(0.,float(franja-1),float(x))
   im.set_pixel(x,y,izq.lerp(medio,f));im.set_pixel(ancho-1-x,y,der.lerp(medio,f))
func junta(im:Image)->float:
 var suma=0.
 for y in im.get_height():suma+=dist_pixel(im.get_pixel(0,y),im.get_pixel(im.get_width()-1,y))
 return suma/float(im.get_height())
func _initialize():
 var source=Image.load_from_file(ROOT+"fuentes/cielo-infernal-360.jpg")
 if source==null or source.is_empty() or absf(float(source.get_width())/float(source.get_height())-2.)>.025:
  push_error("Se requiere panorámica original 2:1");quit(1);return
 if source.get_width()<W or source.get_height()<H:
  push_error("No ampliar el arte original: mínimo 2048×1024");quit(2);return
 source.convert(Image.FORMAT_RGB8)
 var antes=junta(source)
 coser(source,roundi(28.*float(source.get_width())/W))
 var err=source.save_png(ROOT+"cielo_infernal_hd.png")
 print("CIELO 360 HD nativo · ",source.get_size()," · ",source.get_data_size()," bytes RGB · junta ",antes," → ",junta(source))
 if err==OK:
  var movil:Image=source.duplicate();movil.resize(W,H,Image.INTERPOLATE_LANCZOS);coser(movil,28)
  err=movil.save_png(ROOT+"cielo_infernal.png")
  print("CIELO 360 móvil · ",movil.get_size()," · ",movil.get_data_size()," bytes RGB")
 if err==OK:err=preparar_capas()
 quit(err)
func franja_inferior(capa:Image,filas:int):
 var alto=capa.get_height();var ancho=capa.get_width()
 for y in range(alto-filas,alto):
  for x in ancho:
   var c=capa.get_pixel(x,y);c.a*=1.-smoothstep(float(alto-filas),float(alto-1),float(y));capa.set_pixel(x,y,c)
func preparar_capas()->Error:
 var nubes=Image.load_from_file(ROOT+"fuentes/nubes-parallax.png")
 var elementos=Image.load_from_file(ROOT+"fuentes/elementos-cielo.png")
 if nubes==null or nubes.get_size()!=Vector2i(2816,1408) or elementos==null or elementos.get_size()!=Vector2i(2688,1512):return ERR_INVALID_DATA
 # Hemisferio superior original con alfa, sin ampliar ni modificar dibujo.
 var capa=nubes.get_region(Rect2i(0,0,2816,704));capa.convert(Image.FORMAT_RGBA8)
 coser(capa,36);franja_inferior(capa,11)
 var err=capa.save_png(ROOT+"nubes_parallax_hd.png")
 if err!=OK:return err
 var pequena:Image=capa.duplicate();pequena.resize(1536,384,Image.INTERPOLATE_LANCZOS);coser(pequena,20);franja_inferior(pequena,6)
 err=pequena.save_png(ROOT+"nubes_parallax.png")
 if err!=OK:return err
 # Última celda: humo oscuro limpio con alfa nativa. Su pequeño tamaño
 # basta para el velo de baja opacidad en ambas resoluciones.
 var humo=elementos.get_region(Rect2i(2016,450,672,650));humo.convert(Image.FORMAT_RGBA8);humo.resize(256,256,Image.INTERPOLATE_LANCZOS)
 for y in 256:
  for x in 256:
   var c=humo.get_pixel(x,y);var borde=minf(minf(x,255-x),minf(y,255-y))
   c.a*=smoothstep(0.,12.,borde);humo.set_pixel(x,y,c)
 print("CAPAS HD · ",capa.get_size()," + ",humo.get_size()," · ",capa.get_data_size()+humo.get_data_size()," bytes RGBA")
 print("CAPAS móvil · ",pequena.get_size()," + ",humo.get_size()," · ",pequena.get_data_size()+humo.get_data_size()," bytes RGBA")
 return humo.save_png(ROOT+"humo_parallax.png")
func dist_pixel(a:Color,b:Color)->float:return (absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))/3.
