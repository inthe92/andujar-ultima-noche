@tool
extends RefCounted
# Broad phase in metres. Include every branch near a cell, including the opposite
# end of a hairpin. A capsule covers the entire width of each short road chord.
var cells={}
const CELL=8.0
const REACH=14.0
var sprites=[]
var walls=[]
var skipped=0
var moved=0

func grid(p):
 return Vector2i(floori(p.x/CELL),floori(p.y/CELL))

func build(route):
 var n=ceili(route.path.get_baked_length()/9.0)
 var prev
 var radius
 for j in n+1:
  var s=(route.path.get_baked_length()*j/n-route.start)/route.longitudinal
  var p=route.center(s)/12
  var w=route.limits(s).y*.025
  if j>0:
   var entry=[prev,p,maxf(w,radius)]
   var a=grid(p-Vector2.ONE*REACH)
   var b=grid(p+Vector2.ONE*REACH)
   for x in range(a.x,b.x+1):
    for y in range(a.y,b.y+1):
     var key=Vector2i(x,y)
     if not cells.has(key):cells[key]=[]
     cells[key].append(entry)
  prev=p
  radius=w

func gap(pos):
 var p=Vector2(pos.x,pos.z)
 var best=8.0
 for edge in cells.get(grid(p),[]):
  var d=Geometry2D.get_closest_point_to_segment(p,edge[0],edge[1])
  best=minf(best,p.distance_to(d)-edge[2])
 return best

func fits(a,b,margin=.13):
 # Distance to a set is 1-Lipschitz. Include half a sample in the margin.
 var length=a.distance_to(b)
 var n=maxi(1,ceili(length/.48))
 for j in n+1:
  if gap(a.lerp(b,float(j)/n))<margin+length/(2*n):return false
 return true
