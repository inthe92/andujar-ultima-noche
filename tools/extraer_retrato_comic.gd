extends SceneTree
# Recortes de los 12 retratos originales (sin reescalado).
# Máscara sólo del fondo blanco conectado al borde: conserva ojos/dientes.
const SIZE=Vector2i(400,350)
const X=[80,580,1080,1575]
const Y=[20,395,772]
func clear_background(im:Image):
 var queue=PackedInt32Array()
 var seen=PackedByteArray();seen.resize(SIZE.x*SIZE.y)
 for x in SIZE.x:
  queue.append(x);queue.append((SIZE.y-1)*SIZE.x+x)
 for y in SIZE.y:
  queue.append(y*SIZE.x);queue.append(y*SIZE.x+SIZE.x-1)
 var index=0
 while index<queue.size():
  var k=queue[index];index+=1
  if seen[k]:continue
  seen[k]=1
  var x=k%SIZE.x;var y=k/SIZE.x
  var c=im.get_pixel(x,y)
  if minf(c.r,minf(c.g,c.b))<.85 or maxf(c.r,maxf(c.g,c.b))-minf(c.r,minf(c.g,c.b))>.14:continue
  im.set_pixel(x,y,Color(0,0,0,0))
  if x>0:queue.append(k-1)
  if x<SIZE.x-1:queue.append(k+1)
  if y>0:queue.append(k-SIZE.x)
  if y<SIZE.y-1:queue.append(k+SIZE.x)
func _initialize():
 var src=Image.load_from_file("res://noche/arcade/recursos_propios/fuentes/retrato-comic.jpg")
 if src==null or src.get_size()!=Vector2i(2048,1152):quit(1);return
 var out=Image.create_empty(SIZE.x*4,SIZE.y*3,false,Image.FORMAT_RGBA8)
 for row in 3:
  for col in 4:
   var im=src.get_region(Rect2i(Vector2i(X[col],Y[row]),SIZE))
   im.convert(Image.FORMAT_RGBA8);clear_background(im)
   out.blit_rect(im,Rect2i(Vector2i.ZERO,SIZE),Vector2i(col*SIZE.x,row*SIZE.y))
 var err=out.save_png("res://noche/arcade/recursos_propios/retrato_comic.png")
 print("RETRATO COMIC · ",out.get_size()," · ",err)
 quit(err)
