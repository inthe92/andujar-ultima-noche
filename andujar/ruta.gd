extends RefCounted
# Interface consumed by Carrera and Objetos in Fórmula Mulo 0.7.31.
const TUNNEL_IN = 22781.5
const TUNNEL_OUT = 22961.5
const SCALE = 0.30
var path := Curve2D.new()
var start := 0.0
var finish := 0.0
var checks := []
var barriers := []
var units := 3.0
var join_points := []
var edges := []
var longitudinal=0.30
var labels=[]
var extent=Rect2()
var closed := false

func build(segments, scale_px, loop):
 units = scale_px
 closed = loop
 path.bake_interval = 3.0
 for part in segments:
  if path.point_count:
   assert(path.get_point_position(path.point_count-1).is_equal_approx(vec(part["in"])), "Unión abierta")
  for pt in part.axis:
   if path.point_count == 0 or path.get_point_position(path.point_count-1) != vec(pt):
    path.add_point(vec(pt))
  labels.append(part.get("label","Paseo de Colón").to_upper())
  join_points.append(path.get_baked_length())
  edges.append(Vector2(part.collisions.sides[0], part.collisions.sides[1]) * units / SCALE)
 extent=Rect2(path.get_point_position(0),Vector2.ZERO)
 for point in path.get_baked_points():extent=extent.expand(point)
 start = segments.front().start * units
 var length=path.get_baked_length() - start - segments.back().finish_before_end * units
 if segments.size()>1:longitudinal=length/24151.5
 finish=length/longitudinal
 for part in segments:
  for pt in part.checkpoints: checks.append(progress(vec(pt)))
  for item in part.collisions.obstacles:
   var s = progress(vec(item))
   var side = item[2]
   var x = (part.half_width - item[3]*0.5) * side * units / SCALE
   barriers.append(Vector3(s, x, item[3]*units/SCALE*0.5))
 checks.sort()
 if closed: assert(path.get_point_position(0) == path.get_point_position(path.point_count-1))

func vec(pt):
 return Vector2(pt[0],pt[1])*units

func progress(pt):
 return (path.get_closest_offset(pt)-start)/longitudinal

func center(s):
 return path.sample_baked(clampf(s*longitudinal+start,0,path.get_baked_length()))

func direction(s):
 var off = clampf(s*longitudinal+start,0,path.get_baked_length())
 var a = path.sample_baked(maxf(off-36,0))
 var b = path.sample_baked(minf(off+36,path.get_baked_length()))
 var angle=Vector2.UP.angle_to(a.direction_to(b))
 if join_points.size()>11 and off>join_points[10] and angle<0:angle+=TAU
 return angle

func segment(s):
 var off=s*longitudinal+start
 for i in join_points.size():
  if off<=join_points[i]:return i
 return join_points.size()-1

func street(s):
 var off=s*longitudinal+start
 if off<join_points[0] and s>checks[1]-174/longitudinal:return "PASEO REAL DE LA FERIA"
 for i in join_points.size():
  if off<=join_points[i]:return labels[i]
 return labels.back()

func metres(s):return s*longitudinal/12.0

func world(x,s):
 return center(s) + Vector2.RIGHT.rotated(direction(s))*x*SCALE

func limits(s):
 var off=s*longitudinal+start
 var i=segment(s)
 # Both neighbouring meshes and the race use this same tapered cross-section.
 if i>0 and off<join_points[i-1]+33:
  return edges[i-1].lerp(edges[i],smoothstep(-33,33,off-join_points[i-1]))
 if i+1<edges.size() and off>join_points[i]-33:
  return edges[i].lerp(edges[i+1],smoothstep(-33,33,off-join_points[i]))
 return edges[i]

func width_factor(s):
 var e = limits(s)
 return (e.y-e.x)/320.0

func soft_edge(s):
 return 124.0*width_factor(s)

func revised_distance(s):
 return s

# Resolve the swept longitudinal interval in race coordinates. The host resolves rider contacts.
func constrain(r):
 var e = limits(r.s)
 var lo = e.x+31.5
 var hi = e.y-31.5
 for b in barriers:
  if r.s < b.x-30-b.z or r.old_s > b.x+30+b.z:continue
  if b.y>0: hi=minf(hi,b.y-b.z-31.5)
  else:lo=maxf(lo,b.y+b.z+31.5)
 var x = clampf(r.x,lo,hi)
 if r.x == x:return false
 r.x=x
 r.side_velocity *= -0.25
 if r.cooldown <= 0.0:
  r.v *= 0.83
  r.cooldown=0.65
 return true
