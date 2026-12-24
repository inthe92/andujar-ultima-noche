extends SceneTree
# Adaptación reversible de la panorámica equirectangular 2:1 aportada.
# Reducción a 2048×1024, sólo suaviza una franja estrecha de la junta 360°
# si los píxeles de los dos bordes no coinciden. No dibuja horizonte ni nubes.
const ROOT="res://noche/arcade/recursos_propios/"
const W=2048
const H=1024
const FRANJA=28
func _initialize():
 var source=Image.load_from_file(ROOT+"fuentes/cielo-infernal-360.jpg")
 if source==null or source.is_empty() or absf(float(source.get_width())/float(source.get_height())-2.)>.025:
  push_error("Se requiere panorámica original 2:1");quit(1);return
 if source.get_width()<W or source.get_height()<H:
  push_error("No ampliar el arte original: mínimo 2048×1024");quit(2);return
 source.convert(Image.FORMAT_RGB8)
 source.resize(W,H,Image.INTERPOLATE_NEAREST)
 var suma=0.
 for y in H:suma+=dist_pixel(source.get_pixel(0,y),source.get_pixel(W-1,y))
 var antes=suma/float(H)
 # En una panorámica imperfectamente cosida, ambos bordes deben terminar
 # en el mismo color. Difuminar sólo la junta, no la imagen completa.
 for y in H:
  for x in FRANJA:
   var izq=source.get_pixel(x,y);var der=source.get_pixel(W-1-x,y)
   var centro=(izq+der)*.5
   var f=1.-smoothstep(0.,float(FRANJA-1),float(x))
   source.set_pixel(x,y,izq.lerp(centro,f));source.set_pixel(W-1-x,y,der.lerp(centro,f))
 var despues=0.
 for y in H:despues+=dist_pixel(source.get_pixel(0,y),source.get_pixel(W-1,y))
 var err=source.save_png(ROOT+"cielo_infernal.png")
 print("CIELO 360 · ",source.get_size()," · ",source.get_data_size()," bytes RGB · junta ",antes," → ",despues/float(H))
 if err==OK:err=preparar_capas()
 quit(err)
func preparar_capas()->Error:
 var nubes=Image.load_from_file(ROOT+"fuentes/nubes-parallax.png")
 var elementos=Image.load_from_file(ROOT+"fuentes/elementos-cielo.png")
 if nubes==null or nubes.get_size()!=Vector2i(2816,1408) or elementos==null or elementos.get_size()!=Vector2i(2688,1512):return ERR_INVALID_DATA
 # La franja tiene nubes en el hemisferio superior y alfa debajo; se
 # elimina esa mitad vacía antes de reducir. No se repinta la lámina.
 var capa=nubes.get_region(Rect2i(0,0,2816,704));capa.convert(Image.FORMAT_RGBA8);capa.resize(1536,384,Image.INTERPOLATE_NEAREST)
 for y in 384:
  for x in 20:
   var a=capa.get_pixel(x,y);var b=capa.get_pixel(1535-x,y);var medio=(a+b)*.5
   var f=1.-smoothstep(0.,19.,float(x))
   capa.set_pixel(x,y,a.lerp(medio,f));capa.set_pixel(1535-x,y,b.lerp(medio,f))
  if y>=378:
   for x in 1536:
    var c=capa.get_pixel(x,y);c.a*=1.-smoothstep(378.,383.,float(y));capa.set_pixel(x,y,c)
 var err=capa.save_png(ROOT+"nubes_parallax.png")
 if err!=OK:return err
 # Última celda de la segunda hoja: humo oscuro limpio, sin relámpagos
 # intensos ni brasas que puedan distraer. Recorte con alfa nativa.
 var humo=elementos.get_region(Rect2i(2016,450,672,650));humo.convert(Image.FORMAT_RGBA8);humo.resize(256,256,Image.INTERPOLATE_NEAREST)
 for y in 256:
  for x in 256:
   var c=humo.get_pixel(x,y)
   var borde=minf(minf(x,255-x),minf(y,255-y))
   c.a*=smoothstep(0.,12.,borde)
   humo.set_pixel(x,y,c)
 print("CAPAS CIELO · ",capa.get_size()," + ",humo.get_size()," · ",capa.get_data_size()+humo.get_data_size()," bytes RGBA")
 return humo.save_png(ROOT+"humo_parallax.png")
func dist_pixel(a:Color,b:Color)->float:return (absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))/3.
