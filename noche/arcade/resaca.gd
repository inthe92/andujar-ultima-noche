extends RefCounted
# Combate y ondas físicas de Arcade. Sin XP, rangos, cartas ni poderes
# automáticos: los potenciadores son objetos de la partida.
const Arms=preload("res://noche/armas.gd")
const MAX_FX=18
var efectos:Array=[]
var vista:Node3D
var rings:Array[MeshInstance3D]=[]
var graficos=preload("res://noche/arcade/efectos_graficos.gd").new()

func credito()->int:return 100
func poder()->float:return 1.
func chispa(at:Vector3):
 graficos.crear(at,graficos.IMPACTO,.66)
func impacto_arma(sim,d,p,e):
 if p.gun==Arms.BFG:pulso(sim,d,p,e.p,7.,100.,Color("#77ff65"))

func dano(sim,d,p,e,cantidad:float):
 if e.life<=0:return
 e.life-=cantidad
 e.flash=.15
 e.golpes=int(e.get("golpes",0))+1
 e.impacto=e.p+Vector3.UP*e.get("brutal_altura",1.75)*.6
 preload("res://noche/arcade/feedback.gd").registrar(p,3 if e.life<=0 else 1)
 e.awake=true
 if e.life>0:return
 e.dead=1.05 if e.has("brutal") else .66;e.death=0;e.cut=false
 p.kills+=1
 d.baja(p,e)
func visibles(sim,origen:Vector3,radio:float)->Array:
 var candidatos=[]
 for e in sim.enemies:
  if e.life<=0 or e.get("arcade_held",false) or origen.distance_squared_to(e.p)>radio*radio:continue
  if sim.level.visible(origen+Vector3.UP*.65,e.p+Vector3.UP*.9):candidatos.append(e)
 candidatos.sort_custom(func(a,b):return a.p.distance_squared_to(origen)<b.p.distance_squared_to(origen))
 return candidatos
func fx(a:Vector3,b:Vector3,col:Color,radio=0.):
 if efectos.size()>=MAX_FX:efectos.pop_front()
 efectos.append({"a":a,"b":b,"c":col,"r":radio,"t":.28})
func pulso(sim,d,p,at:Vector3,radio:float,impacto:float,col:Color):
 fx(at,at,col,radio)
 graficos.crear(at+Vector3.UP*.65,graficos.EXPLOSION,clampf(radio*.92,1.8,4.2))
 if d.naranjos:d.naranjos.encender_area(at,radio,impacto)
 for e in visibles(sim,at,radio):dano(sim,d,p,e,impacto)

func actualizar(_sim,_d,_p,dt):
 graficos.actualizar(dt)
 for e in efectos:e.t-=dt
 while not efectos.is_empty() and efectos[0].t<=0.:efectos.pop_front()

func montar(parent:Node3D):
 graficos.montar(parent)
 if parent.has_node("PoderesResaca"):parent.get_node("PoderesResaca").free()
 vista=Node3D.new();vista.name="PoderesResaca";parent.add_child(vista)
 rings.clear()
 var torus=TorusMesh.new();torus.inner_radius=.93;torus.outer_radius=1.;torus.rings=24;torus.ring_segments=5
 for i in MAX_FX:
  var n=MeshInstance3D.new();n.mesh=torus
  var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  n.material_override=mat;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  vista.add_child(n);n.hide();rings.append(n)
func render(_p):
 graficos.render(_p)
 if not is_instance_valid(vista):return
 for i in rings.size():
  var ring=rings[i]
  ring.visible=i<efectos.size() and efectos[i].r>0.
  if not ring.visible:continue
  var e=efectos[i]
  var radio=maxf(.01,e.r*(1.-e.t/.28))
  ring.material_override.albedo_color=e.c
  ring.position=e.a+Vector3.UP*.19;ring.scale=Vector3(radio,.6,radio)
