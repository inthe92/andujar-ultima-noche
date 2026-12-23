@tool
extends Node3D
## Pivote en el centro del vano. Eje X entre fachadas.
@export_range(3.,30.,.05) var ancho := 10.:
 set(v):
  ancho=v
  rebuild()
@export_range(.05,1.,.01) var flecha := .38:
 set(v):
  flecha=v
  rebuild()
@export var adorno := true:
 set(v):
  adorno=v
  rebuild()
@export_range(0.,1.,.01) var encendido := .76:
 set(v):
  encendido=v
  rebuild()

const CABLE=Color("090d15")
const METAL=Color("63605a")
const BULB=Color("ffce82")
var surface:SurfaceTool
var display:MeshInstance3D
var pending=false
var count=0

func _ready():
 rebuild()

func rebuild():
 if pending or not is_inside_tree():return
 pending=true
 build.call_deferred()

func strip(a:Vector3,b:Vector3,w:Vector3,ink:Color):
 surface.set_color(ink)
 for p in [a-w,b-w,b+w,a-w,b+w,a+w]:surface.add_vertex(p)

func wire(a:Vector3,b:Vector3,width:float,ink:Color):
 strip(a,b,(b-a).cross(Vector3.BACK).normalized()*width,ink)
 strip(a,b,Vector3.BACK*width,ink)

func trace(points:PackedVector2Array,light=true):
 var last=Vector3(points[0].x,points[0].y,0.)
 var spacing=.06
 for i in range(1,points.size()):
  var next=Vector3(points[i].x,points[i].y,0.)
  wire(last,next,.017 if light else .012,METAL)
  var length=last.distance_to(next)
  if light:
   while spacing<length:
    var p=last.move_toward(next,spacing)
    count+=1
    var intensity=minf(1.,encendido*1.1) if count%23<19 else encendido*.14
    var color=METAL.lerp(BULB,intensity)
    for z in [-.023,.023]:
     var c=p+Vector3.BACK*z
     strip(c-Vector3.UP*.036,c+Vector3.UP*.036,Vector3.RIGHT*.033,color)
    spacing+=.143
   spacing-=length
  last=next

func ellipse(x:float,y:float,rx:float,ry:float):
 var points=PackedVector2Array()
 for i in 41:
  var t=TAU*i/40.
  points.append(Vector2(x+cos(t)*rx,y+sin(t)*ry))
 trace(points)

func scroll(side:float):
 var path=Curve2D.new()
 path.bake_interval=.1
 for row in [[.02,.92,0.,0.,.98,-.02],[2.28,.05,-1.,-.66,.85,.58],[2.08,.64,.62,.47,-.25,-.28],[2.38,.55,-.12,-.23,0.,0.]]:
  path.add_point(Vector2(side*row[0],row[1]),Vector2(side*row[2],row[3]),Vector2(side*row[4],row[5]))
 trace(path.get_baked_points())
 var edge=minf(ancho*.48,3.8)
 path.clear_points()
 path.add_point(Vector2(side*.86,.4),Vector2.ZERO,Vector2(side*1.3,-1.62))
 path.add_point(Vector2(side*edge,.26),Vector2(-side*.91,.42))
 trace(path.get_baked_points())
 for i in 18:
  var t=i/17.*TAU*1.21
  var scale=.41*(1.-i/23.)
  var p=Vector2(side*(edge-.27+scale*cos(t-1.1)),.26+scale*sin(t-1.1))
  if i==0:path.clear_points()
  path.add_point(p)
 trace(path.get_baked_points())
 wire(Vector3(side*edge,.26,0),Vector3(side*ancho*.5,1.14,0),.018,CABLE)
 trace([Vector2(side*edge,.26),Vector2(0,1.25)],false)

func build():
 pending=false
 if not is_inside_tree():return
 if not display:
  display=MeshInstance3D.new()
  display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  display.visibility_range_end=60.
  display.material_override=preload("res://noche/ambiente/tendido.tres").duplicate()
  add_child(display)
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 count=0
 for i in 2:
  var previous:Vector3
  for j in 17:
   var t=j/16.
   var sag=4.*t*(1.-t)
   var point=Vector3((t-.5)*ancho,1.14+i*.29-sag*flecha*(1.-i*.5),i*.19)
   if j:wire(previous,point,.026 if i==0 else .015,CABLE)
   previous=point
 if adorno:
  for side in [-1.,1.]:scroll(side)
  ellipse(0.,-.25,1.06,1.06)
  ellipse(0.,-.42,.86,.166)
  ellipse(0.,.12,.47,.105)
  for side in [-1.,1.]:
   trace([Vector2(side*.47,.12),Vector2(side*.5,-.35)])
   trace([Vector2(side*.43,.72),Vector2(side*.43,1.11)],false)
  trace([Vector2(0.,.81),Vector2(0.,1.25)],false)
  wire(Vector3(0,1.25,0),Vector3(0,1.43-flecha*.5,.19),.019,CABLE)
 surface.index()
 display.mesh=surface.commit()
 surface=null
