extends SceneTree
# Atlas lateral. Ejecutar con Godot --headless --script res://tools/dibujar_equipo.gd
const PAL=["100e15","252434","44495e","747e94","adbacc","f0e2ce","3a1918","713726","a3572b","da8541","ffcc79","74262a","c53729","f3602b","45674d","83af7d"]
var img=Image.create(160,280,false,Image.FORMAT_RGBA8)
var row=0
var ink=[]
func dot(x,y,c):
 img.set_pixel(x,row*56+y,ink[c])
func rect(x,y,w,h,c):
 img.fill_rect(Rect2i(x,row*56+y,w,h),ink[c])
func stroke(x,y,tx,ty,c):
 var n=maxi(1,maxi(abs(tx-x),abs(ty-y)))
 for j in n+1:dot(roundi(lerpf(x,tx,float(j)/n)),roundi(lerpf(y,ty,float(j)/n)),c)
func metal(x,y,w,h):
 rect(x,y,w,h,0)
 rect(x+1,y+1,w-2,h-2,1)
 rect(x+1,y+1,w-2,1,4)
 rect(x+2,y+2,w-4,1,3)
 if h>5:rect(x+1,y+h-2,w-2,1,2)
 for j in range(3,w-3,13):rect(x+j,y+1,2,1,5)
func fastener(x,y):
 rect(x-1,y-1,3,3,0)
 dot(x,y,4)
 dot(x,y-1,5)
func wood(x,y,w,h):
 rect(x,y,w,h,6)
 rect(x+1,y+1,w-2,h-3,8)
 rect(x+1,y+1,w-3,1,9)
 for j in range(1,w-6,5):
  var top=y+2+(j*47)%(h-5)
  stroke(x+j,top,x+j+4,top-1,7)
func pistol():
 for j in 35:
  var left=64-j/4
  rect(left,18+j,18,1,0)
  rect(left+1,18+j,15,1,2)
  rect(left+3,18+j,12,1,6)
  if j%2==0:
   for k in 5:dot(left+4+k*2+(j/2)%2,18+j,8)
  dot(left+2,j+18,9)
  dot(left+15,j+18,3)
 metal(55,50,20,4)
 fastener(68,29)
 fastener(64,46)
 rect(78,22,18,2,1)
 rect(93,20,2,11,2)
 stroke(94,31,90,34,3)
 rect(78,34,13,2,2)
 stroke(85,22,83,29,4)
 stroke(83,29,86,31,2)
 metal(60,14,55,10)
 metal(58,6,61,13)
 rect(61,5,7,3,2)
 rect(111,4,4,3,3)
 rect(112,4,2,1,9)
 rect(77,8,17,5,0)
 rect(78,9,15,2,2)
 for i in 5:stroke(63+i*2,9,61+i*2,15,0)
 for i in 9:
  var x=76+i*4
  stroke(x,15,x+2,13,8)
  stroke(x+2,13,x+4,15,9)
 rect(77,17,38,1,6)
 fastener(70,21)
 rect(57,19,10,2,9)
func long_gun(rifle):
 for j in 46:
  var top=25-j/6
  var h=20-j/4
  rect(4+j,top,1,h,6)
  rect(4+j,top+1,1,h-4,7)
  rect(4+j,top+1,1,3,8)
  dot(4+j,top+1,9)
  dot(4+j,top+4+j%3,8)
  if j<25:dot(4+j,top+10-j/6,8)
 metal(3,24,5,21)
 stroke(10,30,31,25,9)
 stroke(11,39,32,31,6)
 fastener(33,26)
 metal(41,16,115,6)
 rect(148,14,5,3,1)
 dot(149,14,5)
 rect(51,26,2,6,2)
 rect(52,32,14,2,1)
 rect(65,27,2,6,2)
 stroke(58,25,56,30,4)
 if rifle:
  wood(42,20,96,7)
  metal(39,14,32,8)
  metal(70,12,9,6)
  stroke(52,17,48,25,5)
  metal(44,23,7,6)
  for x in [85,121,135]:metal(x,15,5,13)
 else:
  metal(44,15,34,13)
  metal(74,21,61,6)
  wood(82,20,36,10)
  for x in range(85,116,3):rect(x,22,1,7,6)
  for x in range(49,70,5):
   rect(x,16,4,10,11)
   rect(x,16,2,9,12)
   rect(x,23,4,3,9)
   dot(x,24,10)
func tool(rake):
 var c=14 if rake else 12
 metal(20,25,115,6)
 metal(13,20,22,15)
 rect(6,19,20,16,0)
 rect(7,20,17,13,c)
 rect(8,20,15,4,c+1)
 rect(10,20,10,1,10)
 metal(3,24,14,10)
 for i in 4:rect(6+i*2,27,1,5,0)
 metal(7,34,18,5)
 for x in [31,63,117]:metal(x,23,6,10)
 fastener(66,27)
 if rake:
  metal(38,23,16,10)
  metal(130,16,8,23)
  for i in 8:
   var y=10+i*5
   stroke(135,18+i*3,154,y,0)
   stroke(135,17+i*3,154,y-1,3)
   dot(153,y-1,5)
 else:
  for i in 3:
   stroke(65,27+i,48,12+i,3-i)
   stroke(66,27+i,81,12+i,3-i)
  metal(37,10,16,7)
  metal(78,9,17,7)
  rect(82,14,4,3,12)
  metal(130,23,8,16)
  metal(116,37,38,5)
  metal(128,39,12,6)
  for i in 8:
   rect(110+i*2,29-i,4,8,6)
   rect(110+i*2,29-i,4,5,13)
   dot(111+i*2,29-i,10)
func _initialize():
 for c in PAL:ink.append(Color(c))
 pistol()
 row=1
 long_gun(false)
 row=2
 tool(false)
 row=3
 tool(true)
 row=4
 long_gun(true)
 quit(img.save_png("res://noche/equipo_inventario.png"))
