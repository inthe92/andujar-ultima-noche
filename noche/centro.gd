@tool
extends RefCounted

# ETRS89 / UTM 30N. In the editable scene X is east, -Z is north.
const ORIGIN=Vector2(407515,4210552)
const BOUNDS=Rect2(-64,-101,168,225)
const BRIDGE=Rect2()
const UP=Vector3.UP
const RINGS=["Perimetro","Correos","Hoyo_Valenciana_Truco"]
const ROUTES=[
 ["OLLERÍAS",[[503,649],[535,609],[564,581],[609,538]]],
 ["JUEGO PELOTAS",[[565,583],[572,596]]],
 ["CALDEREROS",[[609,539],[616,550]]],
 ["HOYO",[[533,543],[573,505]]],
 ["VALENCIANA",[[565,515],[538,469]]],
 ["TRUCO",[[578,451],[538,469],[508,483]]],
 ["PLAZA DE LA CONSTITUCIÓN",[[562,578],[529,546],[509,525],[493,507]]],
 ["ARCO DE CORREOS",[[490,503],[484,494]]],
 ["PLAZA DE ESPAÑA",[[484,489],[476,437]]],
 ["JARDINES DE SAN MIGUEL",[[499,469],[528,465]]]]
const FIRE=[[505,647,3],[519,628,3],[542,601,3.8],[561,587,4],[579,565,4.4],[599,545,2.7],[608,542,3.7],[553,561,3.5],[538,562,3.2],[524,552,3.5],[497,540,2.9],[482,518,4.2],[529,531,3.7],[520,496,3.1],[542,531,5.2],[561,516,3.8],[553,499,4.1],[540,480,3.2],[562,461,4.3],[519,477,3.2],[473,498,3.2],[505,495,3.4],[466,489,3],[458,458,4.4],[464,439,4.8],[491,435,4.1],[494,464,3.4],[496,481,3.7],[491,534,4.5]]
const SPAWNS=[[512,531],[511,640],[601,546],[478,462],[550,491],[488,514],[565,580],[513,477]]
const CACHE=[[496,533,0],[535,554,1],[556,585,2],[501,644,0],[530,609,1],[598,549,0],[555,522,1],[540,473,2],[507,476,0],[470,489,1],[489,448,2],[498,509,0],
 [539,605,3],[480,462,3]]
const HORDE=[[531,546,0],[526,536,7],[492,516,1],[508,495,4],[540,558,2],[556,575,5],[560,583,11],[542,599,1],[524,622,0],[511,637,10],[506,643,8],[574,573,3],[585,562,4],[597,548,6],[608,540,9],[538,537,0],[551,528,8],[565,516,4],[556,499,5],[546,482,6],[552,462,1],[532,471,3],[516,482,7],[502,485,5],[487,496,2],[475,477,4],[489,467,7],[471,455,9],[476,445,10],[483,443,11],[467,442,1]]
var STARTS=[]
var SUPPLIES=[]
var enemies=[]
var GOALS=[]
var EXIT
var rings=[]
var edges=[]
var trees=[]
var cuts=[]
var cells={}
var nodes=AStar3D.new()
var bot_points=[]
var c
var origin_yaw=-2.56
var road=[]
var lamps=[[505,536],[519,524],[493,515],[485,510],[501,507],[516,542],[534,536],[466,449],[487,446],[470,477],[490,475],[512,473],[555,579],[573,570],[595,548],[523,620],[561,513],[539,476]]
var seats=[[492,520],[501,534],[518,530],[515,518],[510,470],[521,469],[466,458],[471,478],[488,460],[489,480]]

static func pt(e,n):
 return Vector2(e-515.,552.-n)

static func v(p,h=0.):
 return Vector3(p.x,h,p.y)

static func xy(p):
 return Vector2(p.x,p.z)

static func place(row):
 return v(pt(row[0],row[1]))

func _init(layout,playing=true):
 for key in RINGS:
  var ring=PackedVector2Array()
  var points=layout.get_node(key).get_children()
  for i in points.size():
   var marker=points[i]
   var a=xy(marker.position)
   var b=xy(points[(i+1)%points.size()].position)
   var skin=marker.get_meta("tipo")
   ring.append(a)
   edges.append([v(a),v(b),marker.position.y,skin,marker.get_meta("rotulo","")])
   if skin=="corte":cuts.append([a,b])
   index_wall(a,b)
  rings.append(ring)
 for marker in layout.get_node("Arbolado").get_children():
  var p=xy(marker.position)
  trees.append([v(p),marker.position.y,marker.get_meta("tipo")])
  index_wall(p,p,.16,2.7)
 for row in lamps:
  var p=pt(row[0],row[1])
  index_wall(p,p,.14,4.3)
 for marker in layout.get_node("Campanas").get_children():GOALS.append(marker.position)
 EXIT=GOALS.pop_back()
 for row in SPAWNS:STARTS.append(place(row))
 for row in CACHE:SUPPLIES.append([row[0]-515.,552.-row[1],row[2]])
 for row in HORDE:enemies.append([row[0]-515.,552.-row[1],row[2]])
 for route in ROUTES:
  for i in route[1].size()-1:road.append([route[0],xy(place(route[1][i])),xy(place(route[1][i+1]))])
 if playing:make_nav()

# Spatial index for the outlines and trunk cylinders. Geometry and decoration
# use the same markers, but never collide with a sprite's transparent pixels.
func index_wall(a,b,r=0.,h=100.):
 var lo=((a.min(b)-Vector2.ONE*(1.+r))/8.).floor()
 var hi=((a.max(b)+Vector2.ONE*(1.+r))/8.).floor()
 var segment=[a,b,r,h]
 for i in range(lo.x,hi.x+1):
  for j in range(lo.y,hi.y+1):
   var key=Vector2i(i,j)
   if not cells.has(key):cells[key]=[]
   cells[key].append(segment)

func inside(p):
 if not Geometry2D.is_point_in_polygon(p,rings[0]):return false
 for j in range(1,rings.size()):
  if Geometry2D.is_point_in_polygon(p,rings[j]):return false
 return true

func surface(_x,_z,_y):
 return 0.

func blocked(p,r=.34):
 var q=xy(p)
 if not BOUNDS.has_point(q):return true
 for line in cells.get(Vector2i((q/8.).floor()),[]):
  if p.y>line[3]:continue
  var nearest=line[0] if line[2]>0 else Geometry2D.get_closest_point_to_segment(q,line[0],line[1])
  if nearest.distance_squared_to(q)<(r+line[2])**2:return true
 return not inside(q)

func visible(a,b):
 var start=xy(a)
 var end=xy(b)
 if start.is_equal_approx(end):return true
 # Traverse short sections to bound the number of segments tested per ray.
 var steps=maxi(1,ceili(start.distance_to(end)/3.))
 var prev=start
 for i in range(1,steps+1):
  var next=start.lerp(end,float(i)/steps)
  var low=Vector2i((prev.min(next)/8.).floor())
  var high=Vector2i((prev.max(next)/8.).floor())
  for ix in range(low.x,high.x+1):
   for iz in range(low.y,high.y+1):
    for line in cells.get(Vector2i(ix,iz),[]):
     if line[2]>0:
      var near=Geometry2D.get_closest_point_to_segment(line[0],prev,next)
      if near.distance_squared_to(line[0])<line[2]*line[2] and lerpf(a.y,b.y,start.distance_to(near)/start.distance_to(end))<line[3]:return false
     elif Geometry2D.segment_intersects_segment(prev,next,line[0],line[1])!=null:return false
  prev=next
 return true

func slide(p,delta):
 var q=p+delta
 if not blocked(q):return q
 for line in cells.get(Vector2i((xy(q)/8.).floor()),[]):
  var near=line[0] if line[2]>0 else Geometry2D.get_closest_point_to_segment(xy(q),line[0],line[1])
  var normal=near.direction_to(xy(p))
  if xy(q).distance_to(near)>.35+line[2] or normal==Vector2.ZERO:continue
  var along=p+delta.slide(v(normal))
  if not blocked(along):return along
 return p

func make_nav():
 var grid={}
 for z in range(-100,124,2):
  for x in range(-64,105,2):
   var pos=Vector3(x,0,z)
   if blocked(pos,.64):continue
   var id=bot_points.size()
   bot_points.append(pos)
   nodes.add_point(id,pos)
   for off in [Vector2i(-2,0),Vector2i(0,-2),Vector2i(-2,-2),Vector2i(2,-2)]:
    var j=grid.get(Vector2i(x,z)+off,-1)
    if j<0:continue
    var prev=bot_points[j]
    if not blocked(pos.lerp(prev,.5),.69) and visible(pos,prev):nodes.connect_points(j,id)
   grid[Vector2i(x,z)]=id

func waypoint(p,q):
 var path=nodes.get_point_path(nodes.get_closest_point(p),nodes.get_closest_point(q))
 if path.size()<=1:return q
 return path[0] if blocked(p.lerp(path[1],.5)) else path[1]

func district(p):
 var q=xy(p)
 var best=INF
 var name_=""
 for row in road:
  var d=q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,row[1],row[2]))
  if d<best:
   best=d
   name_=row[0]
 if q.y>56 and q.x<-17:return "PLAZA DE ESPAÑA"
 return name_

func render(town):
 c=town
 preload("res://noche/arquitectura.gd").new().build(self,town)
