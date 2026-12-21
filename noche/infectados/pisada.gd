extends RefCounted
# El pavimento es unshaded. Una superficie por actor combina las dos botas y la sombra articulada.
static var plano:PlaneMesh
var proxima=0.
var farola
var direccion=Vector3.ZERO
var mundo=Vector3.ZERO
var reloj=-1.
var nodo:MeshInstance3D
var h:Skeleton3D
var indices
var local:Transform3D
var base:Vector3

func _init(actor):
 if not plano:
  plano=PlaneMesh.new()
  plano.size=Vector2(5.2,5.2)
  plano.material=ShaderMaterial.new()
  plano.material.shader=preload("res://noche/infectados/pisada.gdshader")
 h=actor.huesos
 indices=actor.indices
 nodo=actor.sombra
 nodo.mesh=plano
 nodo.scale=Vector3.ONE
 nodo.position.y=.044

func elegir(g):
 farola=null
 var mejor=11.*11.
 for par in g.story_view.lamps:
  var luz=par[0]
  if not luz.is_in_group("farola_ollerias") or not luz.is_visible_in_tree() or luz.energia_hdr<=0.:continue
  var p=luz.luz.global_position
  var d=base.distance_squared_to(p)
  # Acabar fuera del cilindro de colisión del propio poste (radio 14 cm).
  var borde=p+(base-p).slide(Vector3.UP).normalized()*.19
  if d<mejor and g.district.visible(base+Vector3.UP,borde):
   mejor=d
   farola=luz

func proyectar(p):
 return Vector2(p.x+direccion.x*p.y,p.z+direccion.z*p.y)

func hueso(nombre,fin=Vector3.ZERO):
 return local*(h.get_bone_global_pose(indices[nombre])*fin)

func par(clave,a,b):
 var x=proyectar(a)
 var y=proyectar(b)
 nodo.set_instance_shader_parameter(clave,Vector4(x.x,x.y,y.x,y.y))

func actualizar(actor,g):
 if not actor.visible:return
 var t=g.sim.timer
 base=actor.global_position
 var distancia=base.distance_squared_to(g.pos)
 var alcance=12. if g.get_window().positional_shadow_atlas_size<=512 else 20.
 nodo.visible=distancia<alcance*alcance
 if not nodo.visible:return
 var dt=t-reloj
 if t>=proxima or dt<0.:
  elegir(g)
  proxima=t+.22
 var luz=.0
 var eje=Vector3(-.2,0.,.24)
 if farola:
  var foco=farola.luz.global_position
  var delta=base-foco
  luz=farola.intensidad()*(1.-smoothstep(6.,11.,delta.length()))
  eje=eje.lerp((delta*Vector3(1,0,1)/maxf(2.,-delta.y)).limit_length(.96),luz)
 if reloj<0. or dt<0.:mundo=eje
 else:mundo=mundo.lerp(eje,1.-exp(-dt*12.))
 reloj=t
 direccion=actor.basis.inverse()*mundo
 local=actor.global_transform.affine_inverse()*h.global_transform
 var d=hueso("PieD")
 var i=hueso("PieI")
 par("pies",d,i)
 par("rodillas",hueso("PiernaD"),hueso("PiernaI"))
 par("tronco",hueso("Pelvis"),hueso("Cabeza",Vector3.UP*.09))
 par("hombros",hueso("BrazoD"),hueso("BrazoI"))
 par("codos",hueso("AntebrazoD"),hueso("AntebrazoI"))
 par("manos",hueso("AntebrazoD",Vector3(0,-.18,.15)),hueso("AntebrazoI",Vector3(0,-.18,.15)))
 var fade=1.-smoothstep(alcance*.62,alcance,sqrt(distancia))
 nodo.set_instance_shader_parameter("apoyo",Vector4(1.-smoothstep(.15,.37,d.y),1.-smoothstep(.15,.37,i.y),.27+.41*luz,fade))
