extends SceneTree
# Original animation timing and silhouettes adapted from the supplied v22test6.
# Rebuild with --script res://tools/dibujar_armas.gd -- /path/to/brutal22test6.pk3
const SETS=["PISTABCDE","PISRABCDEFGHIJKLMNOPQRSTUVW","2ISRABCDEFGHIJKLMNOPQRSTUV","SHTAABCDEW","SHTNABCDEFGHIJKLMNOPQRSTUVWXY"+ "Z[]"]
const METAL=["100f1c","171928","202738","2a3749","374d62","547087","7591a1","9bb5bd","d7ddd3","fff0c1"]
const WARM=["25121a","411f21","6f3426","994831","bd6438","df8746","ffc06d","ffde9a","fff2be","fffbed"]
const SHOTS=["7f2516","c3340e","ed5511","ff810c","ffaa15","ffc02c","ffdc6b","fff295","ffface","ffffeb"]
const S=Vector2i(320,176)
# Keep the atlas keys stable. PI3F/G are the right-hand-only poses in the source.
# Each delta is relative to that pose's own grAb anchor. Lift the wrist into view.
const RIGHT={
 "PISTA":["PI3FA",-26,-21], "PISTB":["PI3FB",-28,-21],
 "PISTC":["PI3FC",-24,-21], "PISTD":["PI3FD",-26,-21],
 "PISTE":["PI3GA",-26,-21],
}
# Rotate into the magazine change without flashing a support hand on the grip.
const RAISE={
 "A":["PI3GA",-25,-20], "B":["PI3FC",-23,-15], "C":["PI3FB",-20,-10]
}
const LIFT={"D":0,"E":5,"F":10,"G":12,"H":14,"I":16,"J":16,
 "K":15,"L":14,"M":13,"N":12,"O":10,"P":4,"Q":7,"R":10,"S":12,
 "T":10,"U":11,"V":12,"W":8}
var sheet=Image.create(1920,2464,false,Image.FORMAT_RGBA8)
var names=[]
var zip=ZIPReader.new()
var files={}
var ramp=[]
var ink=Color("120f1d")
func _initialize():
 for list in [METAL,WARM,SHOTS]:
  var line=[]
  for code in list:line.append(Color(code))
  ramp.append(line)
 if zip.open(OS.get_cmdline_user_args()[0])!=OK:quit(1);return
 for path in zip.get_files():
  if path.begins_with("sprites/WEAPONS/") and path.ends_with("0.png"):
   files[path.get_file().left(5).to_upper()]=path
 for s in SETS:
  for key in s.substr(4):
   var id=s.left(4)+key
   var pose=RIGHT.get(id,[id,0,0])
   if id.left(4) in ["PISR","2ISR"]:
    pose=RAISE.get(key,[id,12 if key=="D" else (5 if key=="E" else 0),-LIFT.get(key,0)])
   var data=zip.read_file(files[pose[0]])
   var i=8
   while i+12<data.size() and data.slice(i+4,i+8).get_string_from_ascii()!="grAb":
    i+=12+be32(data,i)
   var origin=Vector2i(-be32(data,i+8),-be32(data,i+12)+8)
   origin+=Vector2i(pose[1],pose[2])
   var source=Image.new()
   source.load_png_from_buffer(data)
   source.convert(Image.FORMAT_RGBA8)
   var frame=redraw(source,origin,id)
   var n=names.size()
   sheet.blit_rect(frame,Rect2i(Vector2i.ZERO,S),Vector2i(n%6,n/6)*S)
   names.append(id)
 sheet.save_png("res://noche/arsenal.png")
 var file=FileAccess.open("res://noche/fotogramas.gd",FileAccess.WRITE)
 file.store_string("extends RefCounted\nconst NAMES="+str(names)+"\n")
 print("Fotogramas ",names.size())
 quit()

func be32(data,i):
 var a=data.slice(i,i+4)
 a.reverse()
 return a.decode_s32(0)

func dash(im,x,y,w,c):
 im.fill_rect(Rect2i(x,y+8,w,1),Color(c))

func redraw(src,origin,id):
 var image=Image.create(S.x,S.y,false,Image.FORMAT_RGBA8)
 var pistol=id.left(4) in ["PIST","PISR","2ISR"]
 var blast=id in ["PISTA","SHTAA","SHTAB"]
 for y in src.get_height():
  for x in src.get_width():
   var p=Vector2i(x,y)+origin
   if p.x<1 or p.x>=319 or p.y<1 or p.y>=176:continue
   var c=src.get_pixel(x,y)
   if c.a<.32:continue
   if id in ["PISRD","2ISRD"] and p.x<160:continue
   var hot=blast and c.r>.57 and c.r>c.b*1.41 and p.y<134
   var lum=(c.r*.27+c.g*.63+c.b*.1)
   var warm=c.r>c.b*1.38 and c.r>c.g*1.10
   var tone=clampi(roundi(sqrt(lum)*10.8-1.),0,9)
   if warm:tone=clampi(roundi(lum*10.),0,9)
   if pistol and warm and not hot:
    tone=clampi(roundi(lum*8.3),0,8)
   var shade=ramp[1 if warm else 0][tone]
   if hot:shade=ramp[2][clampi(roundi(c.g*9.),0,9)]
   elif x>0 and src.get_pixel(x-1,y).a<.32:shade=ramp[1][4 if tone>1 else 2]
   elif x<src.get_width()-1 and src.get_pixel(x+1,y).a<.32:shade=ramp[0][maxi(3,tone)]
   image.set_pixelv(p,shade)
 # Retain the complete fingerless glove, cuff and magazine from each pose.
 if id=="SHTNA":
  dash(image,159,99,2,"ff5626")
  dash(image,159,100,2,"ffce56")
  for i in 4:
   dash(image,147-i*2,123+i*4,25+4*i,"141320")
   dash(image,148-i*2,124+i*4,23+4*i,"6d7f91")
 if id.left(4)=="SHTN":cartridge(image,id[4])
 # Rim pixels follow the moving silhouette, keeping it distinct against flames.
 var edged=image.duplicate()
 for y in range(1,175):
  for x in range(1,319):
   if image.get_pixel(x,y).a==0. and (image.get_pixel(x+1,y).a>0. or image.get_pixel(x-1,y).a>0. or image.get_pixel(x,y+1).a>0.):
    if not blast or y>134:edged.set_pixel(x,y,ink)
 return edged

func cartridge(im,key):
 var i="UVWXY".find(key)
 if i<0:return
 var pos=[Vector2i(150,162),Vector2i(135,148),Vector2i(119,140),Vector2i(110,135),Vector2i(105,132)][i]
 for j in range([26,26,23,15,7][i]):
  var x=pos.x+j
  var y=pos.y+roundi(j*.49)
  var rim=j>=[23,23,20,12,4][i]
  for a in 11:
   if y+a>=168:continue
   var color=["250e1d","801627","e3382b","ff9270","f4472d","dc2721","b21919","911528","671526","48121e","180f20"][a]
   if rim:color=["3f1c15","ee8b29","ffda65","fffab1","ffdc6b","dda032","bc641d","973e10","692619","492012","160b16"][a]
   im.set_pixel(x,y+8+a,Color(color))
