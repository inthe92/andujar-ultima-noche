extends RefCounted
# Compact adaptation. Coordinates are play-space metres, X east and Z south.
const GOALS=[Vector3(8,0,40),Vector3(40,3.8,40),Vector3(72,0,40)]
const EXIT=Vector3(40,0,5)
const STARTS=[Vector3(40,0,67),Vector3(6,0,9),Vector3(74,0,65),Vector3(74,0,8),Vector3(6,0,67),Vector3(28,0,12),Vector3(52,0,61),Vector3(29,0,54)]
const BOUNDS=Rect2(0,0,80,76)
const BRIDGE=Rect2(19,38,42,5)
const RAMPS=[Rect2(19,26,6,12),Rect2(55,43,6,12)]
const BOXES=[
 [20,18,16.75,7,10,"arco"],[43.25,18,16.75,7,10,"arco"],
 [14,29,4,22,9,"mercado"],[62,29,4,22,12,"memphis"],
 [26,30,6,6,7,"capilla"],[48,45,6,7,8,"meson"],
 [26,45,6,7,7,"casas"],[48,28,6,8,7,"inss"],
 [12,57,14,9,10,"casas"],[54,57,14,9,10,"tienda"],
 [9,7,9,5,3,"tapia"],[62,7,9,5,3,"tapia"],
 [35,10,3,3,1.3,"piedra"],[44,10,3,3,1.3,"piedra"],
 [7,21,5,2,1.2,"piedra"],[67,21,5,2,1.2,"piedra"],
 [3,31,6,3,1.5,"tapia"],[9,46,4,3,1.15,"tapia"],
 [67,31,6,3,1.2,"piedra"],[72,46,5,3,1.45,"tapia"],
 [31,38,2,5,3.8,"piedra"],[47,38,2,5,3.8,"piedra"],
 [36,51,2,2,1.1,"piedra"],[43,51,2,2,1.1,"piedra"],
 [30,60,5,3,1.3,"tapia"],[45,60,5,3,1.3,"tapia"],
 [37,71,6,2,2.1,"tapia"],[5,54,3,3,1.2,"piedra"]]
const BLAZE=[[33.3,61.4,4.7,1.3],[46,60,3.8,1.3],[28,52.4,5.6],[52,52.4,4.1],[55,42,3.6],[14,45,5],[65,29,4],[33,24.8,4,5],[1,4,5],[16,13,4],[33,17,3],[53,25.4,4],[52,25.5,4,5],[70,12.6,4],[76,29,5],[78,48,3],[54,57,4],[63,66,5],[62,66.4,4,5],[36,73,4],[13,66,5],[16,66,4,4],[1.5,49,6],[1.5,22,3],[14,50,5],[32,30,3],[61.5,33,4],[50,1,4],[78,59,5],[21,17,5],[28,59,3],[53,47,3]]
const SUPPLIES=[[16,4,0],[64,14,1],[9,27,1],[75,57,2],[4,64,0],[37,32,1],[42,48,0],[22,40,2],[58,40,1],[69,18,0],[33,69,1],[49,68,2],
 [22,54,3],[56,36,3],[40,11,3]]
var boxes=[]
var solids=[]
var ledges=[]
var nodes=AStar3D.new()
var bot_points=[]
var c
func _init():
 var packed=load("res://noche/mapa_editable.tscn") if ResourceLoader.exists("res://noche/mapa_editable.tscn") else null
 if packed:
  var map=packed.instantiate()
  var group=map.get_node("Edificios_y_obstaculos")
  for node in group.get_children():
   var original=node.get_meta("datos")
   var pos=node.position
   var scale_=node.scale
   boxes.append([pos.x,pos.z,original[2]*scale_.x,original[3]*scale_.z,original[4]*scale_.y,original[5]])
  map.free()
 else:boxes=BOXES.duplicate(true)
 for b in boxes:solids.append(AABB(Vector3(b[0],-.15,b[1]),Vector3(b[2],b[4]+.15,b[3])))
 for box in solids:
  if box.end.y<=1.55:ledges.append(box)
 solids.append(AABB(Vector3(19,3.38,38),Vector3(42,.42,5)))
 solids.append(AABB(Vector3(36.75,5.3,18),Vector3(6.5,5.,7)))
 for r in RAMPS:
  for i in 12:
   var y=(i+.5)*3.8/12 if r.position.x<40 else (11.5-i)*3.8/12
   solids.append(AABB(Vector3(r.position.x,0,r.position.y+i),Vector3(6,y,1)))
 make_nav()

func surface(x,z,y):
 var pt=Vector2(x,z)
 if BRIDGE.has_point(pt) and y>2.65:return 3.8
 if RAMPS[0].has_point(pt):return (z-26.)*3.8/12.
 if RAMPS[1].has_point(pt):return (55.-z)*3.8/12.
 if y>.55:
  for b in ledges:
   if y+.43>=b.end.y and x>b.position.x-.34 and x<b.end.x+.34 and z>b.position.z-.34 and z<b.end.z+.34:return b.end.y
 return 0.

func blocked(p,r=.34):
 if p.x<r or p.z<r or p.x>80.-r or p.z>76.-r:return true
 for b in solids:
  if p.y+.43>=b.end.y or p.y+1.77<=b.position.y:continue
  if p.x>b.position.x-r and p.x<b.end.x+r and p.z>b.position.z-r and p.z<b.end.z+r:return true
 return false

func visible(a,b):
 for box in solids:
  if box.intersects_segment(a,b)!=null:return false
 return true

func slide(p,v):
 for axis in [0,2]:
  var q=p
  q[axis]+=v[axis]
  var ground=surface(q.x,q.z,p.y)
  if ground>p.y+.45:continue
  q.y=maxf(q.y,ground)
  if not blocked(q):p=q
 return p

func make_nav():
 # Two layers share an XZ coordinate below the catwalk. Edges connect only
 # where the change of height is walkable and the entire segment is clear.
 var index={}
 for z in range(1,76,2):
  for x in range(1,80,2):
   for deck in 2:
    var h=surface(x,z,deck*3.8)
    if deck and h!=3.8:continue
    var p=Vector3(x,h,z)
    if blocked(p,.54):continue
    var id=nodes.get_available_point_id()
    nodes.add_point(id,p)
    bot_points.append(p)
    for off in [Vector2i(-2,0),Vector2i(0,-2)]:
     for k in 2:
      var other=index.get(Vector3i(x+off.x,k,z+off.y),-1)
      if other<0:continue
      var q=nodes.get_point_position(other)
      if absf(h-q.y)<.8 and not blocked((q+p)*.5):nodes.connect_points(id,other)
    index[Vector3i(x,deck,z)]=id

func waypoint(p,q):
 var a=nodes.get_closest_point(p)
 var b=nodes.get_closest_point(q)
 if a==b:return q
 var path=nodes.get_point_path(a,b)
 if path.size()<2:return q
 if blocked(p.lerp(path[1],.5)) or absf(path[1].y-p.y)>1.:return path[0]
 return path[1]

func district(p):
 if p.z<18:return "PLAZA DE ESPAÑA"
 if p.x<14:return "LAS VISTILLAS"
 if p.x>66:return "DOCTOR FLEMING"
 if p.z<26:return "ARCO DE CORREOS"
 if p.z>55:return "EL MERCAO"
 if p.y>2.7:return "GALERÍA ALTA"
 return "PLAZA DE LA JAMUGA"

func render(city):
 c=city
 var im=Image.create(768,768,false,Image.FORMAT_RG8)
 for f in BLAZE:
  var h=f[3] if f.size()>3 else 0
  c.fires.append([Vector3(f[0],h,f[1]),f[2]])
  for x in range(-13,14):
   for z in range(-13,14):
    var pixel=Vector2i(f[0]+x+60,f[1]+z+256)
    var heat=exp(-(x*x+z*z)/(2.55*f[2]*f[2]))
    if heat>im.get_pixelv(pixel).r:im.set_pixelv(pixel,Color(heat,.3,0))
 c.heat=ImageTexture.create_from_image(im)
 floor_tile(0,0,80,76,.0,"adoquin")
 floor_tile(0,0,80,18,.014,"marmol")
 floor_tile(0,18,14,40,.017,"baldosa","698568")
 floor_tile(66,12,14,52,.021,"asfalto")
 floor_tile(32,25,16,50,.026,"marmol","d49677")
 for i in range(13):
  floor_tile(66+i,52,.57,3,.04,"marmol")
 # Perimeter landmarks and rotated street facades.
 c.wall("palacio",Vector3(40,0,0),Vector3.RIGHT,40,17.8,Rect2(0,0,1,1))
 c.ofrenda(Vector3(40,0,.18),Vector3.RIGHT)
 c.wall("san_miguel",Vector3(80,0,12),Vector3.BACK,24,29,Rect2(0,0,1,1))
 for row in [[0,0,20,0],[60,0,80,0],[0,76,0,0],[80,24,80,76],[80,76,0,76]]:
  front(Vector3(row[0],0,row[1]),Vector3(row[2],0,row[3]),15,0,"borde")
 for b in boxes:
  var a=Vector3(b[0],0,b[1])
  var w=b[2]
  var d=b[3]
  var h=b[4]
  var kind=b[5]
  var pts=[a,a+Vector3.RIGHT*w,a+Vector3(w,0,d),a+Vector3.BACK*d]
  for j in 4:
   if kind=="arco" and j%2==0:continue
   front(pts[(j+1)%4],pts[j],h,j,kind)
  floor_tile(a.x,a.z,w,d,h,"baldosa","885443")
 for z in [18,25]:
  c.wall("correos",Vector3(40,0,z),Vector3.RIGHT,40,13.75,Rect2(0,0,1,1))
 for j in 18:
  var u=Vector3(3.28*cos(j*PI/18),2.77+3.28*sin(j*PI/18),0)
  var v=Vector3(3.28*cos((j+1)*PI/18),2.77+3.28*sin((j+1)*PI/18),0)
  var a=Vector3(40,0,18)
  var b=Vector3(40,0,25)
  c.quad("sillar",a+u,a+v,b+v,b+u,Rect2(0,0,1,1),Color("9e806e"))
 for ramp in RAMPS:
  var west=ramp.position.x<40
  var x=ramp.position.x
  var start=ramp.position.y if west else ramp.end.y
  var dir=1 if west else -1
  for i in 12:
   var a=Vector3(x,i*3.8/12,start+dir*i)
   var b=a+Vector3(0,3.8/12,dir)
   var r=Vector3.RIGHT*6
   c.quad("baldosa",a,a+r,b+r,b,Rect2(0,i*.26,1.5,.26),Color("c39776"))
   for offset in [Vector3.ZERO,r]:
    c.quad("ladrillo",a+offset,b+offset,Vector3(b.x,0,b.z)+offset,Vector3(a.x,0,a.z)+offset,Rect2(0,0,.4,b.y*.32),Color("a4543a"))
   c.wall("",a+r*.5,Vector3.RIGHT,6,.035,Rect2(),Color("ffb748"))
 floor_tile(19,38,42,5,3.8,"baldosa","c89262")
 floor_tile(19,38,42,5,3.38,"adoquin","754331")
 for z in [38,43]:
  c.wall("sillar",Vector3(40,3.38,z),Vector3.RIGHT,42,.42,Rect2(0,0,12,.16),Color("c18664"))
  for x in [28,35,45,52]:
   for i in range(-4,5):c.wall("",Vector3(x+i*.53,3.8,z),Vector3.RIGHT,.063,.87,Rect2(),Color("61403c"))
   c.wall("",Vector3(x,4.65,z),Vector3.RIGHT,4.42,.09,Rect2(),Color("c79055"))
 # Pennants and charred posts mark the ends of the bridge.
 for x in [31.9,48.1]:
  for z in [37.94,43.06]:
   c.wall("",Vector3(x,3.8,z),Vector3.RIGHT,.095,2.5,Rect2(),Color("d4a970"))
   var cloth=Vector3(x,6.17,z)
   var dx=Vector3.RIGHT*(-1 if x<40 else 1)
   for i in 6:
    var start=cloth+dx*.29*i+Vector3.BACK*(.12*sin(i*1.7))
    var stop=cloth+dx*.29*(i+1)+Vector3.BACK*(.12*sin((i+1)*1.7))
    c.quad("",start,stop,stop-Vector3.UP*(.79+.1*sin(i+1)),start-Vector3.UP*(.79+.1*sin(i)),Rect2(),Color("f1c164") if i==2 or i==3 else Color("af1626"))
 for x in [23.9,56.1]:
  for i in range(-2,3):
   var base=Vector3(x+i*.65,0,66.1)
   var out=Vector3.BACK*1.5
   var high=base+Vector3.UP*3.75
   var edge=high+out-Vector3.UP*.54
   var tone=Color("f8eabf") if i%2 else Color("b6372b")
   c.quad("",high-Vector3.RIGHT*.325,high+Vector3.RIGHT*.325,edge+Vector3.RIGHT*.325,edge-Vector3.RIGHT*.325,Rect2(),tone)
   c.wall("",edge-Vector3.UP*.25,Vector3.RIGHT,.65,.25,Rect2(),tone)
 # Sculptures sit on cover, so both feet and collision footprints agree.
 for item in [["jamuga",48.6,1.3,61.45,3.6],["hortelano",10.55,1.15,47.5,3.83]]:
  var p=Vector3(item[1],item[2],item[3])
  c.stone_ring(p,.86,.27,Color("d9b173"),Color("aa6947"))
  c.billboard(item[0],p+Vector3.UP*.27,item[4],Rect2(0,0,1,1),Color.WHITE)
 for i in range(11):
  var loc=Vector3(.32,0,8+i*5.7)
  c.billboard("parque",loc,6.7+i%4,c.region(i%2),Color.WHITE)
 for xz in [[12,8],[67,10],[10,22],[69,22],[38,72],[6,33],[64,49],[15,60],[21,22],[56,22],[17,48]]:
  c.billboard("parque",Vector3(xz[0],0,xz[1]),6.7,c.region(xz[0]%2),Color.WHITE)

func floor_tile(x,z,w,d,y,texture,tint="ffffff"):
 c.horizontal(texture,Vector3(x+w*.5,y,z+d*.5),w,d,0,Rect2(0,0,w/4.,d/4.),Color(tint))

func front(a,b,h,j,kind):
 var u=a.direction_to(b)
 var length=a.distance_to(b)
 var mid=(a+b)*.5
 if kind in ["tapia","piedra","arco"]:
  c.wall("sillar" if kind=="piedra" else "ladrillo",mid,u,length,h,Rect2(0,0,1,1),Color("c89c83") if kind!="piedra" else Color("b0a7a0"))
  c.wall("caliza",mid+Vector3.UP*(h-.17)+u.cross(Vector3.UP)*.018,u,length,.15,Rect2(0,0,1,1),Color("e0c3a4"))
  return
 if kind=="capilla" and j==1:
  c.wall("capilla",mid,u,length,11,Rect2(0,0,1,1))
  return
 var n=maxi(1,roundi(length/11.))
 for k in n:
  var p=a+u*(k+.5)*length/n
  var shop=(k+int(a.x)+j)%6
  var floor_id={"inss":11,"memphis":10,"tienda":9,"meson":13,"mercado":8}.get(kind,14)
  if kind=="borde" and a.x==80 and b.x==80:floor_id=[8,9,10,12,11][k%5]
  var levels=maxi(2,roundi(h/3.36))
  var storey_height=float(h)/levels
  for level in levels:
   var id=floor_id if level==0 else (shop+level*2)%6
   c.wall("fleming",p+Vector3.UP*level*storey_height,u,length/n,storey_height,c.cell(id))
  c.wall("caliza",p+Vector3.UP*h,u,length/n,.23,Rect2(0,0,1,1),Color("deb281"))
