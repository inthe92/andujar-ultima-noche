extends SceneTree
# Máscaras de las poses originales en celdas de 320 × 176. Horneado sin trabajo por fotograma.
const SKIN=["2e1620","52202a","71302c","90402f","b35736","d47343","ef9556","ffb971","ffde9a"]
var ink=[]
func _initialize():
 # La carpeta de entrada contiene los tres atlas fuente de la revisión df101da.
 var args=OS.get_cmdline_user_args()
 if args.size()!=1:
  print("Indica la carpeta de los atlas originales tras --")
  quit(1)
  return
 for code in SKIN:ink.append(Color(code))
 for name_ in ["arsenal","desbrozadora","vareador"]:
  var im=Image.new()
  if im.load_png_from_buffer(FileAccess.get_file_as_bytes(args[0].path_join(name_+".png")))!=OK:
   quit(1)
   return
  im.convert(Image.FORMAT_RGBA8)
  var cols=im.get_width()/320
  for i in cols*(im.get_height()/176):
   var at=Vector2i(i%cols,i/cols)*Vector2i(320,176)
   for y in range(60,176):
    for x in range(30,320):
     var pos=at+Vector2i(x,y)
     var c=im.get_pixelv(pos)
     if c.a<.3 or c==Color("120f1d"):continue
     if name_=="arsenal":
      if c.r>c.b or not firearm(i,x,y):continue
     elif not garden(name_,x,y) or c.r>c.b*1.65:continue
     var light=c.get_luminance()
     var t=clampi(roundi(sqrt(light)*13.-2.4),0,8)
     if light<.046:t=0
     im.set_pixelv(pos,Color(ink[t],c.a))
   if name_=="desbrozadora":
    wrist(im,at,54,118,-.58,18,18)
    wrist(im,at,269,118,.57,17,18)
   elif name_=="vareador":
    wrist(im,at,200,105,-.5,13,15)
    wrist(im,at,277,148,.84,17,17)
   elif i<50:
    var k=i if i<28 else i-23
    var joint=[Vector2i(229,158),Vector2i(240,166),Vector2i(235,168),Vector2i(230,156),Vector2i(230,156),Vector2i(230,156),Vector2i(236,168),Vector2i(247,173),Vector2i(242,167),Vector2i(243,161),Vector2i(248,156),Vector2i(250,156),Vector2i(250,154),Vector2i(249,154),Vector2i(248,154),Vector2i(248,151),Vector2i(247,150),Vector2i(247,151),Vector2i(248,151),Vector2i(247,151),Vector2i(248,149),Vector2i(249,150),Vector2i(248,150),Vector2i(247,150),Vector2i(245,153),Vector2i(245,153),Vector2i(245,155),Vector2i(242,164)][k]
    wrist(im,at,joint.x,joint.y,.39 if k<8 else .18,31,20)
    if k>=19 and k<=25:wrist(im,at,208,161,-.42,19,15)
  im.save_png("res://noche/"+name_+".png")
 quit()

func firearm(i,x,y):
 if i<50:
  var k=i if i<28 else i-23
  if k<9:
   var p=[Vector2(192,111),Vector2(199,109),Vector2(192,112),Vector2(192,112),Vector2(191,111),Vector2(192,111),Vector2(193,114),Vector2(205,121),Vector2(205,105)][k]
   return y>p.y+clampf((x-p.x)*.82,0.,10. if k in [3,4,5] else 20.)
  if k==9 or k==27:return y>98+clampf((x-217)*1.5,0.,28.)
  if k<19 and x<222 and y>124:return false
  if k==19 and x<222 and y>119:return y>150
  return y>85+clampf((x-224)*1.6,0.,29.)
 if i<58:return false
 if i==58:return x>145 and y>95 and y<141
 if i==59:return x>121 and y>70 and y<131
 if i>=75:
  if x>135 and y>144:return true
  return x>65 and x<131 and y<145 and (y<110 or x>105)
 var j=i-60
 var left=[92,73,65,66,68,70,69,69,68,68,62,60,67,75,72][j]
 var top=[60,60,60,60,88,121,129,130,125,104,89,80,74,60,60][j]
 var bottom=[137,142,146,153,167,176,176,176,176,176,165,152,145,141,127][j]
 return x>left and y>=top and y<bottom and (y<bottom-23 or x>left+12)

func garden(n,x,y):
 if n=="desbrozadora":
  return (x>30 and x<91 and y>86 and y<138 and x<89.-maxf(0.,y-110.)*.88) or (x>=231 and x<294 and y>=85 and y<136 and x>231.+maxf(0.,y-108.)*.84)
 return (x>180 and x<=222 and y>=80 and y<122 and x<206+(y-79)*.55 and x<221.-maxf(0.,y-94.)*.7) or (x>=237 and x<297 and y>=124 and y<168 and x>237.+maxf(0.,y-140.)*1.2 and x<275.+(y-124)*.83)

# Continuidad entre dorso y antebrazo. Sombrear por sección, sin la costura antigua.
func wrist(im,at,cx,cy,slope,radius,span):
 for y in range(cy-span,mini(176,cy+span+1)):
  var mid=roundi(cx+(y-cy)*slope)
  var left=mid
  var right=mid
  if im.get_pixelv(at+Vector2i(mid,y)).a<.45:continue
  while left>0 and left>mid-radius and im.get_pixelv(at+Vector2i(left-1,y)).a>.45:left-=1
  while right<319 and right<mid+radius and im.get_pixelv(at+Vector2i(right+1,y)).a>.45:right+=1
  for x in range(left+1,right):
   var u=float(x-left)/(right-left)
   var z=float(y-cy)/span
   var w=1.-smoothstep(.48,1.,absf(z))
   var v=u if slope<0 else 1.-u
   var highlight=1.-absf(v-.65)*1.58
   var tendon=sin(v*22.+z*1.6)*.42+sin(v*35.-z*2.)*.23
   var grain=sin((x-mid)*21.5+y*3.4)*.26
   var tone=clampi(roundi(2.2+4.1*highlight+tendon+z*.41+grain),1,7)
   var point=at+Vector2i(x,y)
   var c=im.get_pixelv(point)
   im.set_pixelv(point,c.lerp(ink[tone],w))
