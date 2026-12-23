extends RefCounted
# Nivel de la misa final. Reutiliza las cajas del interior construido, no el
# controlador de visita. Separación espacial: la ciudad queda fuera del frustum.
const ORIGEN=Vector3(500,0,0)
const BOUNDS=Rect2(489.3,-19.05,20.95,38.18)
const BRIDGE=Rect2()
const ENTRADA=ORIGEN+Vector3(0,0,17.4)
var has_roof=false
var nodes=AStar3D.new()
var cajas:Array[AABB]=[]
var celdas={}
var escena:Node3D
var ambiente:Environment
var puntos:Array[Vector3]=[]

func montar(parent):
 escena=load("res://noche/iglesia/SanMiguel.tscn").instantiate()
 escena.name="IglesiaArcade"
 # El modo visita queda intacto para su propia escena.
 escena.set_script(null)
 escena.get_node("Visitante").free()
 var world=escena.get_node("AmbienteInterior")
 ambiente=world.environment.duplicate()
 ambiente.glow_enabled=false
 ambiente.fog_enabled=false
 ambiente.ambient_light_energy=.42
 world.free()
 # Menos luces simultáneas y ninguna sombra dinámica para móvil/web.
 for luz in escena.find_children("*","Light3D",true,false):
  luz.shadow_enabled=false
 var velas=escena.get_node("VelasDelPasillo")
 for i in velas.get_child_count():
  var luz=velas.get_child(i)
  if luz is OmniLight3D and i%2==0:luz.hide()
 escena.position=ORIGEN
 parent.add_child(escena)
 for s in escena.find_children("*","CollisionShape3D",true,false):
  if not s.shape is BoxShape3D or s.disabled:continue
  var box: AABB=s.global_transform*AABB(-s.shape.size*.5,s.shape.size)
  if box.end.y<=.01:continue
  var idx=cajas.size()
  cajas.append(box)
  var low=celda(box.position-Vector3.ONE)
  var high=celda(box.end+Vector3.ONE)
  for ix in range(low.x,high.x+1):
   for iz in range(low.y,high.y+1):
    var k=Vector2i(ix,iz)
    if not celdas.has(k):celdas[k]=[]
    celdas[k].append(idx)
 hacer_nav()

static func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
static func celda(p:Vector3)->Vector2i:return Vector2i((xy(p)/4.).floor())
func district(_p):return "IGLESIA DE SAN MIGUEL"
func dentro(p:Vector3,r:float=0.)->bool:return BOUNDS.grow(-r).has_point(xy(p))
func blocked(p:Vector3,r:float=.34)->bool:
 if not dentro(p,r):return true
 for i in celdas.get(celda(p),[]):
  var b=cajas[i]
  if p.y>=b.end.y-.005 or p.y+1.50<=b.position.y:continue
  var q=xy(p)
  if q.distance_squared_to(q.clamp(xy(b.position),xy(b.end)))<r*r:return true
 return false
func surface(x,z,y)->float:
 var p=Vector3(x,y,z)
 var h=0.
 for i in celdas.get(celda(p),[]):
  var b=cajas[i]
  if b.end.y>y+.02:continue
  var q=xy(p)
  if q.distance_squared_to(q.clamp(xy(b.position),xy(b.end)))<=.30*.30:h=maxf(h,b.end.y)
 return h
func visible(a:Vector3,b:Vector3,_exclude=null)->bool:
 if not dentro(a) or not dentro(b):return false
 var low=celda(a.min(b));var high=celda(a.max(b))
 var seen={}
 for x in range(low.x,high.x+1):
  for z in range(low.y,high.y+1):
   for i in celdas.get(Vector2i(x,z),[]):
    if seen.has(i):continue
    seen[i]=true
    if cajas[i].intersects_segment(a,b)!=null:return false
 return true
func slide(p:Vector3,delta:Vector3)->Vector3:
 var count=maxi(1,ceili(delta.length()/.22))
 var d=delta/count
 for i in count:
  if not blocked(p+d):p+=d;continue
  var x=Vector3(d.x,0,0)
  var z=Vector3(0,0,d.z)
  if not blocked(p+x):p+=x
  if not blocked(p+z):p+=z
 return p
func hacer_nav():
 # Ejes alineados con las naves. Con bancos y pilares siempre queda la
 # nave central y ambas laterales comunicadas por los extremos.
 var grid={}
 for x in range(-10,11):
  for z in range(-18,19):
   var at=ORIGEN+Vector3(x,0,z)
   if blocked(at,.64):continue
   var id=puntos.size()
   puntos.append(at);nodes.add_point(id,at)
   for off in [Vector2i(-1,0),Vector2i(0,-1),Vector2i(-1,-1),Vector2i(-1,1)]:
    var j=grid.get(Vector2i(x,z)+off,-1)
    if j<0:continue
    var prev=puntos[j]
    if not blocked(at.lerp(prev,.25),.64) and not blocked(at.lerp(prev,.5),.64) and not blocked(at.lerp(prev,.75),.64):nodes.connect_points(j,id)
   grid[Vector2i(x,z)]=id
func waypoint(p:Vector3,q:Vector3)->Vector3:
 var camino=nodes.get_point_path(nodes.get_closest_point(p),nodes.get_closest_point(q))
 if camino.size()<=1:return q
 return camino[0] if blocked(p.lerp(camino[1],.5)) else camino[1]
