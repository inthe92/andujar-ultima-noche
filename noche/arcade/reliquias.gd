extends RefCounted
# Las mejoras se cogen corriendo, en plena pelea: nada pausa la partida.
# Se pisa una reliquia y las demás desaparecen. Lo que hay en el suelo sale
# siempre de la mano pendiente (bendiciones.oferta), así que un guardado la repone.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const UP=Vector3.UP
const MAX=5
const SEPARACION=1.95
const COGER=.95
const LEJOS=17.
const ARMAR=.45 # margen para no coger una nada más caer
const OTRAS="otras"
const ICONO_OTRAS=13
const COLORES={"arma":Color("#ffb03a"),"evolucion":Color("#8fe3ff"),"pacto":Color("#ff3b2e"),"bendicion":Color("#fff0c8"),"otras":Color("#a99c8c")}
var puestas:Array=[]
var edad:=0.
var reloj:=0.
var lejos:=0.
var mirada:Dictionary={}
var vista:Node3D
var nodos:Array=[]
var vertical:=false # pantalla estrecha: la fila sale más lejos para verse entera
func limpiar():
 puestas.clear();mirada={};edad=0.;lejos=0.
 for n in nodos:
  if is_instance_valid(n.raiz):n.raiz.hide()
static func clase(b,id:String)->String:
 if id==OTRAS:return "otras"
 var c:Dictionary=b.carta(id)
 for k in ["evolucion","pacto","arma"]:
  if c.get(k,false):return k
 return "bendicion"
static func libre(sim,at:Vector3,desde:Vector3)->bool:
 return not sim.level.blocked(at,.45) and absf(at.y-desde.y)<.6 and sim.level.visible(desde+UP*.6,at+UP*.6)
static func suelo(sim,at:Vector3)->Vector3:at.y=sim.level.surface(at.x,at.z,at.y);return at
# En fila delante de ti; si no cabe, se prueba más cerca, más lejos y girando.
func colocar(sim,d,p,n:int)->Array:
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var base=suelo(sim,p.p)
 for giro in [0.,.6,-.6,1.2,-1.2,1.9,-1.9,PI]:
  var f=frente.rotated(UP,giro);var lado=Vector3(-f.z,0,f.x)
  for dist in ([7.6,6.2,4.6] if vertical else [5.2,4.,6.4]):
   var sitios=[]
   for i in n:
    var at=suelo(sim,base+f*dist+lado*(float(i)-float(n-1)*.5)*SEPARACION)
    if not libre(sim,at,base):break
    sitios.append(at)
   if sitios.size()==n:return sitios
 # Calle estrecha: sitios sueltos ya comprobados, separados entre sí.
 var sueltos=[];var cerca=d.puntos.filter(func(q):return q.distance_to(p.p)>1.8 and q.distance_to(p.p)<14.)
 cerca.sort_custom(func(a,b):return a.distance_squared_to(p.p)<b.distance_squared_to(p.p))
 for q in cerca:
  if sueltos.all(func(s):return s.distance_to(q)>=SEPARACION*.9):sueltos.append(q)
  if sueltos.size()==n:break
 return sueltos
func poner(sim,d,p,b):
 var ids:Array=b.oferta.duplicate()
 if d.zonas.creditos>=b.precio_otras():ids.append(OTRAS)
 var sitios=colocar(sim,d,p,ids.size())
 if sitios.size()<ids.size():return # se reintenta al moverse
 puestas=[];edad=0.;lejos=0.
 for i in ids.size():puestas.append({"id":ids[i],"i":i,"p":sitios[i]})
func actualizar(sim,d,p,b,dt:float):
 mirada={};reloj+=dt
 if b.oferta.is_empty():
  if not puestas.is_empty():limpiar()
  return
 if sim.visita_iglesia or p.hp<=0:return
 if puestas.is_empty():
  edad+=dt
  if edad>=.25:poner(sim,d,p,b)
  return
 edad+=dt
 var cerca=INF;var pisada={}
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var mejor=.80
 for r in puestas:
  var v:Vector3=r.p-p.p;var alto=absf(v.y);v.y=0.;var q=v.length()
  cerca=minf(cerca,q)
  if q<COGER and alto<1.3:pisada=r
  var alineada=frente.dot(v/maxf(.01,q))+(.3 if q<2. else 0.)
  if q<13. and alineada>mejor:mejor=alineada;mirada=r
 if not pisada.is_empty() and edad>=ARMAR:
  limpiar()
  if pisada.id==OTRAS:b.otras(d,p)
  else:b.elegir(d,p,pisada.i)
  return
 # Si la pelea te lleva lejos, te siguen: no hay que volver a buscarlas.
 lejos=lejos+dt if cerca>LEJOS else 0.
 if lejos>1.5:poner(sim,d,p,b)
func texto(b)->Array:
 if mirada.is_empty():return []
 if mirada.id==OTRAS:
  var cuesta:int=b.precio_otras()
  return ["CAMBIAR LAS TRES","Gratis" if cuesta==0 else "Cuesta %d CR"%cuesta]
 var filas=[b.carta(mirada.id).nombre,b.texto(mirada.id)]
 var pista:String=b.pista(mirada.id)
 if not pista.is_empty():filas.append(pista)
 return filas
func montar(parent:Node3D):
 if parent.has_node("Reliquias"):parent.get_node("Reliquias").free()
 vista=Node3D.new();vista.name="Reliquias";parent.add_child(vista);nodos=[]
 var aro=CylinderMesh.new();aro.top_radius=.62;aro.bottom_radius=.62;aro.height=.03;aro.radial_segments=16
 var haz=CylinderMesh.new();haz.top_radius=.07;haz.bottom_radius=.16;haz.height=3.4;haz.radial_segments=6;haz.cap_top=false;haz.cap_bottom=false
 var negrita=FontVariation.new();negrita.base_font=preload("res://noche/arcade/hud_metal.gd").TIPOGRAFIA
 negrita.variation_opentype={2003265652:700};negrita.variation_embolden=.6
 for i in MAX:
  var raiz=Node3D.new();vista.add_child(raiz);raiz.hide()
  var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
  for m in [aro,haz]:
   var pieza=MeshInstance3D.new();pieza.mesh=m;pieza.material_override=mat;pieza.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   raiz.add_child(pieza);pieza.position.y=.04 if m==aro else 4.1
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;raiz.add_child(s)
  var l=Label3D.new();l.font=negrita;l.font_size=64;l.pixel_size=.0044;l.outline_size=12;l.outline_modulate=Color("#120b08");l.line_spacing=-14.;l.render_priority=2;l.outline_render_priority=1;l.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM;l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.width=420.;l.autowrap_mode=TextServer.AUTOWRAP_WORD;raiz.add_child(l)
  l.position.y=1.82
  nodos.append({"raiz":raiz,"mat":mat,"icono":s,"nombre":l})
func render(b):
 if not is_instance_valid(vista):return
 var tam=vista.get_viewport().get_visible_rect().size;vertical=tam.y>tam.x
 for i in nodos.size():
  var n=nodos[i]
  if i>=puestas.size():n.raiz.hide();continue
  var r=puestas[i];var col:Color=COLORES[clase(b,r.id)];var elegida:bool=mirada==r
  n.raiz.position=r.p;n.raiz.show()
  n.mat.albedo_color=Color(col,.42 if elegida else .2)
  n.icono.texture=Arte.icono(ICONO_OTRAS if r.id==OTRAS else b.carta(r.id).icono)
  n.icono.pixel_size=(1.5 if elegida else 1.25)/maxf(1.,n.icono.texture.get_height())
  n.icono.position.y=.98+.09*sin(reloj*3.+i)
  n.nombre.text="CAMBIAR" if r.id==OTRAS else b.carta(r.id).nombre;n.nombre.modulate=col
