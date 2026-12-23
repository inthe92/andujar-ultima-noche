extends RefCounted

const UP=Vector3.UP
const VELOCIDAD=8.5
const VERTICAL=12.8
const GRAVEDAD=21.5
const RADIO=1.02
const ANCLAS=[Vector3(0,0,-78),Vector3(-32,0,78),Vector3(-33,0,105),Vector3(0,0,48),Vector3(25,0,12),Vector3(48,0,39),Vector3(10,0,-55),Vector3(65,0,-14)]
var pads:Array=[]
var nivel
func piso(p:Vector3)->float:return nivel.surface(p.x,p.z,0.)
func seguro(p:Vector3,d:Vector3)->bool:
 var q=p
 var vy=VERTICAL
 var dt=1./60.
 for i in 100:
  q+=d*VELOCIDAD*dt
  vy-=GRAVEDAD*dt
  q.y+=vy*dt
  var floor_y=piso(q)
  if nivel.blocked(q,.48) or nivel.blocked(q+UP*1.35,.48):return false
  if q.y<=floor_y and vy<0.:
   q.y=floor_y
   if nivel.blocked(q,.70) or nivel.blocked(q+UP*1.4,.70):return false
   for side in [-1.,1.]:
    if nivel.blocked(q+d.cross(UP)*side*.64,.42):return false
   return true
 return false
func preparar(l,puntos:Array,natal:Vector3):
 nivel=l;pads.clear()
 for anchor in ANCLAS:
  if pads.size()>=5:break
  var candidatos=puntos.duplicate()
  candidatos.sort_custom(func(a,b):return a.distance_squared_to(anchor)<b.distance_squared_to(anchor))
  var puesto=false
  for i in mini(55,candidatos.size()):
   var p:Vector3=candidatos[i];p.y=piso(p)
   if p.distance_to(anchor)>22. or p.distance_to(natal)<4. or nivel.blocked(p,1.12):continue
   if pads.any(func(row):return row.p.distance_to(p)<13.):continue
   for a in range(0,12):
    var angle=TAU*float(a)/12.
    var dir=Vector3(cos(angle),0,sin(angle))
    if seguro(p,dir) and seguro(p+dir*.72,dir) and seguro(p-dir*.72,dir) and seguro(p+dir.cross(UP)*.72,dir) and seguro(p-dir.cross(UP)*.72,dir):
     pads.append({"p":p});puesto=true;break
   if puesto:break
 print("IMPULSOS ARCADE · ",pads.size())
# Usa la intención actual del jugador (mando, teclado o joystick táctil).
# Sin input, conserva la inercia; en reposo el salto es vertical.
func direccion(p,axes:Vector2,yaw:float)->Vector3:
 if axes.length_squared()>.01:
  return Vector3(axes.x,0,axes.y).rotated(UP,-yaw).normalized()
 var movimiento=Vector3(p.v.x,0,p.v.z)
 return movimiento.normalized() if movimiento.length_squared()>.04 else Vector3.ZERO

func activar(p,landed:bool,dt:float,axes:Vector2,yaw:float)->bool:
 p.impulso_cool=maxf(0.,p.get("impulso_cool",0.)-dt)
 if landed:
  p.impulso_aire=false
  if p.impulso_cool<=0.:
   for row in pads:
    var dist=Vector2(p.p.x-row.p.x,p.p.z-row.p.z).length()
    if dist<RADIO and absf(p.p.y-row.p.y)<.22:
     p.v=direccion(p,axes,yaw)*VELOCIDAD
     p.vy=VERTICAL
     p.impulso_aire=true
     p.impulso_cool=2.2
     p.leaps+=1
     p.msg="¡IMPULSO!"
     p.note=1.
     return true
 return false
func control(p,axes:Vector2,yaw:float,dt:float):
 if axes.length_squared()>.01:
  var deseo=Vector3(axes.x,0,axes.y).rotated(UP,-yaw).limit_length(1.)
  p.v=(p.v+deseo*3.1*dt).limit_length(10.)
func montar(parent:Node3D):
 if parent.has_node("ImpulsosArcade"):parent.get_node("ImpulsosArcade").free()
 var root=Node3D.new();root.name="ImpulsosArcade";parent.add_child(root)
 var metal=StandardMaterial3D.new();metal.albedo_color=Color("22252d");metal.metallic=.7;metal.roughness=.68
 var luz=ShaderMaterial.new();luz.shader=preload("res://noche/arcade/impulso.gdshader")
 for row in pads:
  var node=Node3D.new();root.add_child(node);node.position=row.p
  var disco=CylinderMesh.new();disco.top_radius=1.09;disco.bottom_radius=1.17;disco.height=.09;disco.radial_segments=12
  var base=MeshInstance3D.new();base.mesh=disco;base.material_override=metal;node.add_child(base);base.position.y=.045
  var cuadrado=PlaneMesh.new();cuadrado.size=Vector2(2.12,2.12)
  var aro=MeshInstance3D.new();aro.mesh=cuadrado;aro.material_override=luz;node.add_child(aro);aro.position.y=.096
