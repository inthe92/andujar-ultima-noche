extends RefCounted

const UP=Vector3.UP
const VELOCIDAD=8.5
const VERTICAL=12.8
const GRAVEDAD=21.5
const RADIO=1.02
const TEXTURA="res://noche/arcade/recursos_propios/propulsores.png"
# Cinco tramos distintos del circuito arcade: inicio, zona central, dos
# conexiones y plaza. Los últimos son alternativas si falta un sitio seguro.
const ANCLAS=[Vector3(8,0,-78),Vector3(48,0,-30),Vector3(8,0,10),Vector3(-20,0,34),Vector3(-32,0,78),Vector3(48,0,39),Vector3(10,0,-55),Vector3(-33,0,105)]
var pads:Array=[]
var nivel
var componente:Dictionary={}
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
   # El punto de llegada debe pertenecer también a la parte jugable de la
   # red, no quedarse aislado detrás de la escenografía.
   if not componente.is_empty():
    var id=nivel.nodes.get_closest_point(Vector3(q.x,0.,q.z))
    if not componente.has(id) or nivel.nodes.get_point_position(id).distance_to(Vector3(q.x,0.,q.z))>3.:return false
   return true
 return false
func distancia_recogida(p:Vector3,recogidas:Array)->float:
 var d=INF
 for item in recogidas:d=minf(d,p.distance_to(item.p))
 return d

func abanico(p:Vector3)->Array[Vector3]:
 var salidas:Array[Vector3]=[]
 for i in 12:
  var dir=Vector3.RIGHT.rotated(UP,TAU*float(i)/12.)
  if seguro(p,dir):salidas.append(dir)
 return salidas

func robusto(p:Vector3,dir:Vector3)->bool:
 return seguro(p+dir*.72,dir) and seguro(p-dir*.72,dir) and seguro(p+dir.cross(UP)*.72,dir) and seguro(p-dir.cross(UP)*.72,dir)

func preparar(l,puntos:Array,natal:Vector3,recogidas:Array=[]):
 nivel=l;pads.clear();componente.clear()
 for q:Vector3 in puntos:componente[nivel.nodes.get_closest_point(q)]=true
 # Otros mapas traen sus saltos medidos.
 if "saltos" in l:pads=l.saltos.duplicate(true);return
 for anchor in ANCLAS:
  if pads.size()>=5:break
  # Los puntos ya medidos se revalidan en tiempo de arranque. Buscar de
  # nuevo sólo si cambió el mapa, para no penalizar la carga en móvil.
  var id=nivel.nodes.get_closest_point(anchor)
  if componente.has(id):
   var fijado:Vector3=nivel.nodes.get_point_position(id);fijado.y=piso(fijado)
   if fijado.distance_to(anchor)<.25 and fijado.distance_to(natal)>=5. and not nivel.blocked(fijado,1.12) and distancia_recogida(fijado,recogidas)>=3.3 and not pads.any(func(row):return row.p.distance_to(fijado)<19.):
    var salidas=abanico(fijado)
    if salidas.size()>=4 and salidas.any(func(dir):return robusto(fijado,dir)):
     pads.append({"p":fijado,"salidas":salidas.size()});continue
  var candidatos=[]
  for q:Vector3 in puntos:
   var p=q;p.y=piso(p)
   var dist=p.distance_to(anchor)
   if dist>22. or p.distance_to(natal)<5. or nivel.blocked(p,1.12):continue
   if pads.any(func(row):return row.p.distance_to(p)<19.):continue
   if distancia_recogida(p,recogidas)<3.3:continue
   # Puntuar de forma económica la anchura disponible antes de simular saltos.
   var ancho=0.
   for r in [1.5,2.,2.7,3.4,4.]:
    if nivel.blocked(p,r):break
    ancho=r
   candidatos.append({"p":p,"dist":dist,"base":ancho*3.-dist*.32})
  candidatos.sort_custom(func(a,b):return a.base>b.base)
  var mejor={}
  var puntuacion=-INF
  # Probar primero los espacios abiertos. Las direcciones son evaluaciones
  # de seguridad, jamás una dirección impuesta al jugador.
  for i in mini(20,candidatos.size()):
   var candidato=candidatos[i];var p:Vector3=candidato.p
   var salidas=abanico(p)
   if salidas.size()<3:continue
   var score=salidas.size()*3.-candidato.dist*.22+candidato.base*.25
   if score<=puntuacion:continue
   var seguro_alguno=false
   for dir in salidas:
    if robusto(p,dir):seguro_alguno=true;break
   if not seguro_alguno:continue
   mejor={"p":p,"salidas":salidas.size()};puntuacion=score
   if salidas.size()>=10 and candidato.dist<6.:break
  if not mejor.is_empty():pads.append(mejor)
 print("IMPULSOS ARCADE · ",pads.size()," · salidas ",pads.map(func(p):return p.salidas))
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
  p.impulso_aire=false;p.impulso_fijo=false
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
   # Los de tejado llevan rumbo propio: siempre caen dentro de la cubierta.
   if nivel.tejados!=null:
    for row in nivel.tejados.subidas:
     if Vector2(p.p.x-row.p.x,p.p.z-row.p.z).length()>=RADIO*.95 or absf(p.p.y-row.p.y)>=.22:continue
     p.v=row.v;p.vy=row.vy;p.impulso_aire=true;p.impulso_fijo=true;p.impulso_cool=.8
     p.leaps+=1;p.msg=row.get("msg","¡A LOS TEJADOS!");p.note=1.2
     return true
 return false
func control(p,axes:Vector2,yaw:float,dt:float):
 if p.get("impulso_fijo",false):return
 if axes.length_squared()>.01:
  var deseo=Vector3(axes.x,0,axes.y).rotated(UP,-yaw).limit_length(1.)
  p.v=(p.v+deseo*3.1*dt).limit_length(10.)
func montar(parent:Node3D):
 if parent.has_node("ImpulsosArcade"):parent.get_node("ImpulsosArcade").free()
 var root=Node3D.new();root.name="ImpulsosArcade";parent.add_child(root)
 for row in pads:plataforma(root,row.p,false)
# Naranja, impulso de calle; azul, la que más salta: sube a los tejados.
# Láminas de Seba. El brillo va en el canal alfa.
static func plataforma(root:Node3D,at:Vector3,sube:bool,giro:float=0.):
 var node=Node3D.new();root.add_child(node);node.position=at;node.rotation.y=giro
 var disco=CylinderMesh.new();disco.top_radius=1.09;disco.bottom_radius=1.17;disco.height=.12;disco.radial_segments=16;disco.rings=1;disco.cap_top=false
 var canto=ShaderMaterial.new();canto.shader=preload("res://noche/arcade/impulso.gdshader");canto.set_shader_parameter("canto",true)
 var luz=ShaderMaterial.new();luz.shader=canto.shader
 for m in [canto,luz]:m.set_shader_parameter("hoja",load(TEXTURA));m.set_shader_parameter("sube",sube)
 var base=MeshInstance3D.new();base.mesh=disco;base.material_override=canto;node.add_child(base);base.position.y=.06
 var cuadrado=PlaneMesh.new();cuadrado.size=Vector2(2.18,2.18)
 var aro=MeshInstance3D.new();aro.mesh=cuadrado;aro.material_override=luz;node.add_child(aro);aro.position.y=.125
 if not sube:return
 # Chorro vertical: se reconoce de lejos cuál te sube.
 var haz=CylinderMesh.new();haz.top_radius=.55;haz.bottom_radius=.95;haz.height=6.;haz.radial_segments=14;haz.rings=1;haz.cap_top=false;haz.cap_bottom=false
 var aire=ShaderMaterial.new();aire.shader=preload("res://noche/arcade/chorro_subida.gdshader")
 var columna=MeshInstance3D.new();columna.mesh=haz;columna.material_override=aire;node.add_child(columna);columna.position.y=3.1
 columna.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
