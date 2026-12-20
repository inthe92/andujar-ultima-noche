extends RefCounted

static var ART:Texture2D:
 get:
  if ART==null:ART=load("res://noche/huida.png")
  return ART
const BIRD=12
const NESTS=[[-8,31],[10,14],[46,-28],[-32,84],[-39,103]]
const CROWD=[[-9,28],[2,16],[11,8],[-19,38],[39,-19],[65,-12],[9,-70],[31,55],[-33,71],[-42,92],[-35,106],[2,77]]
var people=[]

static func station(k):
 if k==4 or k==5:return k
 return 9 if k in [9,10,11] else -1

# Derive spawn points once from this particular edit of the map.
static func populate(level,layout):
 var start=level.nodes.get_closest_point(level.STARTS[0])
 var queue=[start]
 var seen={}
 seen[start]=true
 var cursor=0
 while cursor<queue.size():
  var id=queue[cursor]
  cursor+=1
  level.reachable.append(level.bot_points[id])
  for neighbor in level.nodes.get_point_connections(id):
   if seen.has(neighbor):continue
   seen[neighbor]=true
   queue.append(neighbor)
 var anchors=level.stations
 for car in layout.get_tree().get_nodes_in_group("vehiculo_centro"):
  if not layout.get_parent().is_ancestor_of(car) or not car.is_visible_in_tree():continue
  var model=car.scene_file_path.get_file()
  if model.begins_with("CochePolicia"):anchors[4].append(car.global_position)
  if model.begins_with("Ambulancia"):anchors[5].append(car.global_position)
 var shrine=layout.get_node_or_null("Ayuntamiento/Ofrenda")
 anchors[9].append(shrine.global_position if shrine else level.EXIT)
 var occupied=level.STARTS+level.GOALS+[level.EXIT]
 for item in level.SUPPLIES:occupied.append(Vector3(item[0],0,item[1]))
 for row in level.enemies:
  if station(row[2])<0:occupied.append(Vector3(row[0],0,row[1]))
 for row in level.enemies:
  var group=station(row[2])
  if group<0:continue
  var point=nearby(level,anchors[group],Vector3(row[0],0,row[1]),occupied)
  row[0]=point.x
  row[1]=point.z
  occupied.append(point)
 for pair in NESTS:
  var origin=Vector3(pair[0],0,pair[1])
  var p=nearby(level,[origin],origin,occupied)
  level.enemies.append([p.x,p.z,BIRD])
  occupied.append(p)

static func nearby(level,anchors,origin,occupied):
 var best=INF
 var choice=origin
 for a in anchors:
  var desired=5.8 if a.z>115. else 3.6
  var bias=origin.distance_to(a)*.026
  for p in level.reachable:
   var d=p.distance_to(a)
   if d>11. or d<2.6:continue
   var score=bias+absf(d-desired)+origin.distance_to(p)*.018
   if score>=best or level.blocked(p,.76):continue
   var free=true
   for other in occupied:
    if p.distance_squared_to(other)<8.5:
     free=false
     break
   if free:
    choice=p
    best=score
 return choice

# Non-combatants are local ambience. They run along walkable graph edges
# and choose a new turn away from nearby threats only at intersections.
func reset(parent,level):
 for actor in people:actor.sp.queue_free()
 people.clear()
 for pair in CROWD:
  var i=people.size()
  var origin=Vector3(pair[0],0,pair[1])
  var nearest=level.reachable[0]
  for point in level.reachable:
   if point.distance_squared_to(origin)<nearest.distance_squared_to(origin):nearest=point
  var node=level.nodes.get_closest_point(nearest)
  var sp=Sprite3D.new()
  sp.texture=ART
  sp.region_enabled=true
  sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
  sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  sp.alpha_scissor_threshold=.52
  sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  sp.visibility_range_end=38
  sp.visible=false
  sp.pixel_size=1.74/310.
  parent.add_child(sp)
  people.append({"sp":sp,"p":level.nodes.get_point_position(node),"next":node,"prev":-1,"phase":float(i),"dir":Vector3.ZERO})

func advance(sim,cam,dt):
 var graph=sim.level.nodes
 for i in people.size():
  var a=people[i]
  var sp=a.sp
  sp.visible=cam.global_position.distance_squared_to(a.p)<38.*38.
  if not sp.visible:continue
  var dest=graph.get_point_position(a.next)
  if a.p.distance_squared_to(dest)<.01:
   var threat=cam.global_position
   var closest=threat.distance_squared_to(a.p)
   for e in sim.enemies:
    if e.life>0 and a.p.distance_squared_to(e.p)<closest:
     threat=e.p
     closest=a.p.distance_squared_to(e.p)
   var best=-INF
   var goal=a.next
   for id in graph.get_point_connections(a.next):
    var candidate=graph.get_point_position(id)
    var direction=dest.direction_to(candidate)
    var score=direction.dot(a.dir)+.52*sin(id*1.74+i+a.phase*.8)
    if closest<196.:score+=direction.dot(threat.direction_to(dest))*2.7
    if id==a.prev:score-=1.4
    if score>best:
     goal=id
     best=score
   a.prev=a.next
   a.next=goal
   dest=graph.get_point_position(goal)
   a.dir=a.p.direction_to(dest)
  a.p=a.p.move_toward(dest,(4.1+.31*(i%4))*dt)
  a.phase+=dt*(9.+i%3)
  sp.position=a.p+Vector3.UP*.91
  sp.flip_h=a.dir.dot(cam.global_basis.x)<0.
  var row=i%3
  sp.region_rect=Rect2(int(a.phase)%4*315,[0,319,637][row],315,[314,316,315][row])
