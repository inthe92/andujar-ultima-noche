@tool
extends RefCounted

# ETRS89 / UTM 30N. In the editable scene X is east, -Z is north.
const ORIGIN=Vector2(407515,4210552)
const BOUNDS=Rect2(-64,-101,168,225)
const BRIDGE=Rect2()
const UP=Vector3.UP
var Roof
const RINGS=["Perimetro","Correos","Hoyo_Valenciana_Truco"]
const ROUTES=[
 ["OLLERÍAS",[[503,649],[535,609],[564,581],[609,538]]],
 ["JUEGO PELOTAS",[[565,583],[572,596]]],
 ["CALDEREROS",[[609,539],[616,550]]],
 ["HOYO",[[533,543],[573,505]]],
 ["VALENCIANA",[[565,515],[538,469]]],
 ["TRUCO",[[578,451],[538,469],[508,483]]],
 ["PLAZA DE LA CONSTITUCIÓN",[[562,578],[529,546],[509,525],[493,507]]],
 ["ARCO DE CORREOS",[[490,503],[484,494]]],
 ["PLAZA DE ESPAÑA",[[484,489],[476,437]]],
 ["JARDINES DE SAN MIGUEL",[[499,469],[528,465]]]]
const SPAWNS=[[512,531],[511,640],[601,546],[478,462],[550,491],[488,514],[565,580],[513,477]]
const HORDE=[[531,546,0],[526,536,7],[492,516,1],[508,495,4],[540,558,2],[556,575,5],[560,583,11],[542,599,1],[524,622,0],[511,637,10],[506,643,8],[574,573,3],[585,562,4],[597,548,6],[608,540,9],[538,537,0],[551,528,8],[565,516,4],[556,499,5],[546,482,6],[552,462,1],[532,471,3],[516,482,7],[502,485,5],[487,496,2],[475,477,4],[489,467,7],[471,455,9],[476,445,10],[483,443,11],[467,442,1]]
var STARTS=[]
var patrol_car:Node3D
var SUPPLIES=[]
var enemies=[]
var reachable=[]
var stations={4:[],5:[],9:[]}
var GOALS=[]
var EXIT
var rings=[]
var soportales=[]
var canalones=[]
var relieve_fachadas={}
var servicios_fachada={}
var detalles_pavimento={}
var posiciones_pavimento=[]
var alcorques_urbanos={}
var posiciones_alcorques=[]
var senales_trafico={}
var posiciones_senales=[]
var papeles_viento=0
var posiciones_papeles=[]
var charcos_localizados={}
var posiciones_charcos=[]
var detalles_portales={}
var posiciones_portales=[]
var posiciones_servicios=[]
const SOPORTAL_PROFUNDIDAD=2.2
const SOPORTAL_ALTURA=3.45
const SOPORTAL_PILAR=.62
var edges=[]
var trees=[]
var lamps=[]
var sin_farolas:Image
var fires=[]
var fountains=[]
var bells=[]
var supplies=[]
var pavimentos=[]
var aceras=preload("res://noche/aceras.gd").new()

func cota_objeto(p):
 var y=maxf(-.02,aceras.altura(p))
 for row in pavimentos:
  var offset=p-row[0]
  if absf(offset.dot(row[1]))<=row[2] and absf(offset.dot(row[1].cross(Vector3.UP)))<=row[3]:y=maxf(y,row[4])
 return y+.001

var cuts=[]
var cells={}
var has_props=false
var has_roof=false
# Superficies de vehículos escalonadas solo para el arcade.
var plataformas_vehiculos:Array=[]

# The FPS simulates motion without move_and_slide. Reuse each scene's native
# box in the same spatial index as walls, including rotated parent folders.
class Prop:
 var source
 var to_world:Transform3D
 var to_local:Transform3D
 var box:AABB
 var local_box:AABB
 func _init(shape:CollisionShape3D,parte:AABB=AABB()):
  source=shape
  local_box=parte if parte.has_volume() else AABB(-shape.shape.size*.5,shape.shape.size)
  refrescar()
 func refrescar():
  var t=source.global_transform
  var escala=t.basis.get_scale().abs()
  to_world=t.orthonormalized()
  to_local=to_world.inverse()
  box=AABB(local_box.position*escala,local_box.size*escala)
 func nearest(p:Vector3):
  var local=to_local*p
  var hit=to_world*local.clamp(box.position,box.end)
  return Vector2(hit.x,hit.z)
 func hit(a:Vector3,b:Vector3):
  return box.intersects_segment(to_local*a,to_local*b)!=null

var nodes=AStar3D.new()
# Solo Arcade: límite de acceso de la partida, a cualquier altura.
var arcade_limite_z=INF
var arcade_limite_perfil:=PackedVector2Array()
# Solo Arcade: cubiertas pisables. Nulo en la Historia y en línea.
var tejados=null
var arcade_isla=false
var decorado:Array=[] # piras y ajusticiados del Arcade

func arcade_limite_en(x:float)->float:
 if arcade_limite_perfil.is_empty():return arcade_limite_z
 for i in range(1,arcade_limite_perfil.size()):
  var a=arcade_limite_perfil[i-1];var b=arcade_limite_perfil[i]
  if x<=b.x:return lerpf(a.y,b.y,clampf((x-a.x)/(b.x-a.x),0.,1.))
 return arcade_limite_perfil[-1].y

func arcade_bloqueado(p:Vector3,r:float=0.)->bool:
 if arcade_limite_perfil.is_empty():return p.z+r>arcade_limite_z
 if r<=0.:return p.z>arcade_limite_en(p.x)
 # La distancia perpendicular es exacta para cada tramo recto. Cerca de
 # un vértice, se usa además pendiente del vecino de forma conservadora.
 var margen=r
 for i in range(1,arcade_limite_perfil.size()):
  var a=arcade_limite_perfil[i-1];var b=arcade_limite_perfil[i]
  if p.x+r>=a.x and p.x-r<=b.x:
   margen=maxf(margen,r*a.distance_to(b)/(b.x-a.x))
 return p.z+margen>arcade_limite_en(p.x)

func arcade_camino_abierto(a:Vector3,b:Vector3,r:float=0.)->bool:
 if arcade_limite_perfil.is_empty():return maxf(a.z,b.z)+r<=arcade_limite_z
 if arcade_bloqueado(a,r) or arcade_bloqueado(b,r):return false
 if is_equal_approx(a.x,b.x):return true
 # Dentro de un tramo recto, dos extremos abiertos bastan. Comprobamos
 # también los quiebros del perfil para impedir atravesarlos por diagonal.
 for q in arcade_limite_perfil:
  var t=(q.x-a.x)/(b.x-a.x)
  if t>0. and t<1. and arcade_bloqueado(a.lerp(b,t),r):return false
 return true
var bot_points=[]
var c
var origin_yaw=-2.56
var road=[]

static func pt(e,n):
 return Vector2(e-515.,552.-n)

static func v(p,h=0.):
 return Vector3(p.x,h,p.y)

static func xy(p):
 return Vector2(p.x,p.z)

static func place(row):
 return v(pt(row[0],row[1]))

# Godot adds dropped scenes under the selected folder. Props never become
# fires, pickups or objectives just because they share a parent.
static func fixtures(layout,folder):
 return layout.get_node(folder).get_children().filter(func(node):
  return node is Sprite3D and not node.is_in_group("atrezzo"))

static func farolas_ollerias(layout):
 var postes=layout.get_node("Farolas").get_children()+layout.get_parent().get_children()
 return postes.filter(func(node):return node.is_in_group("farola_ollerias"))

static func local_point(item):
 return item.get_parent().transform*item.position

func _init(layout,playing=true,arcade_vehiculos=false,macabro=true):
 arcade_isla=arcade_vehiculos
 Roof=layout.get_node("Ayuntamiento/Cubierta")
 Roof.refresh()
 has_roof=not playing
 Roof.visible=has_roof
 patrol_car=layout.get_node_or_null("../CochePolicia6")
 for key in RINGS:
  var ring=PackedVector2Array()
  var points=layout.get_node(key).get_children().filter(func(node):return node is Marker3D and node.has_meta("tipo"))
  for i in points.size():
   var marker=points[i]
   var a=xy(marker.position)
   var b=xy(points[(i+1)%points.size()].position)
   var skin=marker.get_meta("tipo")
   ring.append(a)
   edges.append([v(a),v(b),marker.position.y,skin,marker.get_meta("rotulo","")])
   if skin=="corte":cuts.append([a,b])
   if skin=="colegio" and marker.get_meta("rotulo","")=="CAPITÁN CORTÉS":
    preparar_soportal(v(a),v(b),marker)
   else:index_wall(a,b,0.,Roof.RAIL_TOP if skin=="palacio" else 100.)
  rings.append(ring)
 # Read the saved transforms, including edits to the parent folders.
 for tree in fixtures(layout,"Arbolado"):
  var at=local_point(tree)
  var height=tree.pixel_size*tree.region_rect.size.y*tree.scale.y
  trees.append([at,height])
  index_wall(xy(at),xy(at),.16,2.7)
 for lamp in fixtures(layout,"Farolas")+farolas_ollerias(layout):
  var at=lamp.position if lamp.get_parent()==layout.get_parent() else local_point(lamp)
  lamps.append(at)
  index_wall(xy(at),xy(at),.14,4.3)
 for fire in fixtures(layout,"Hogueras"):
  fires.append([local_point(fire),fire.texture.get_height()*fire.pixel_size*fire.scale.y])
 for fountain in fixtures(layout,"Fuentes"):
  fountains.append(local_point(fountain))
 bells=fixtures(layout,"Campanas")
 bells.sort_custom(func(a,b):return a.get_meta("objetivo")<b.get_meta("objetivo"))
 for bell in bells:GOALS.append(local_point(bell))
 EXIT=GOALS.pop_back()
 for row in SPAWNS:STARTS.append(place(row))
 supplies=fixtures(layout,"Suministros")
 for item in supplies:
  var at=local_point(item)
  SUPPLIES.append([at.x,at.z,item.get_meta("clase")])
 for row in HORDE:enemies.append([row[0]-515.,552.-row[1],row[2]])
 for route in ROUTES:
  for i in route[1].size()-1:road.append([route[0],xy(place(route[1][i])),xy(place(route[1][i+1]))])
 # Also accept instances placed directly under the scene root.
 if layout.is_inside_tree():
  for shape in layout.get_tree().get_nodes_in_group("obstaculo_centro"):
   if not layout.get_parent().is_ancestor_of(shape):continue
   if shape.disabled or not shape.is_visible_in_tree() or not shape.shape is BoxShape3D:continue
   var vehiculo=shape.get_parent().get_parent()
   if arcade_vehiculos and vehiculo.is_in_group("vehiculo_centro"):
    registrar_plataforma_vehiculo(shape,vehiculo)
   else:registrar_prop(Prop.new(shape))
 aceras.preparar(self)
 if playing and not Engine.is_editor_hint():elevar_atrezzo(layout)
 if playing:
  if arcade_isla and macabro:decorado=preload("res://noche/arcade/decorado_infernal.gd").sitios(self,layout)
  make_nav()
  if layout.is_inside_tree():preload("res://noche/fauna.gd").populate(self,layout)

# Usa la misma huella que la caja original para la navegación a ras de suelo.
# Los perfiles de capó, lunas y cubierta coinciden con tools/vehiculos.py.
# Son cajas analíticas en el índice espacial, no mallas ni draw calls nuevos.
func registrar_prop(prop:Prop):
 var bounds=prop.to_world*prop.box
 index_wall(xy(bounds.position),xy(bounds.end),0.,bounds.end.y,prop)
 has_props=true

func registrar_plataforma_vehiculo(shape:CollisionShape3D,vehiculo:Node3D):
 var dimensiones:Vector3=shape.shape.size
 var tipo=vehiculo.scene_file_path.get_file().get_basename()
 var ambulancia=tipo.begins_with("Ambulancia")
 var furgon=ambulancia or tipo=="Furgoneta"
 var policia=tipo=="CochePolicia"
 var L=dimensiones.x*.5-.065
 var W=dimensiones.z*.5
 var cinturon=1.09 if furgon else .87
 var cubierta=dimensiones.y-(.16 if policia or ambulancia else 0.)
 var a=-L+(.63 if furgon else 1.03)
 var b=a+(.68 if furgon else .66)
 var d=L-(.92 if policia else .07 if furgon else .68)
 var e=d-(.58 if policia else .16 if furgon else .39)
 var U=W-(.085 if furgon else .135)
 var voltear=-1. if ambulancia else 1.
 var piezas:Array=[]
 # Base a toda la longitud: no se atraviesa el vehículo caminando.
 var tramos=[Vector4(-dimensiones.x*.5,dimensiones.x*.5,cinturon+.054,W),
  Vector4(a,b+.08,lerpf(cinturon+.054,cubierta,.57),U),
  Vector4(b+.08,e,cubierta,U-.04),
  Vector4(e,d,lerpf(cinturon,cubierta,.52),U)]
 for tramo in tramos:
  var x0=minf(tramo.x*voltear,tramo.y*voltear)
  var x1=maxf(tramo.x*voltear,tramo.y*voltear)
  if x1-x0<.04:continue
  var forma=AABB(Vector3(x0,-dimensiones.y*.5,-tramo.w),Vector3(x1-x0,tramo.z,tramo.w*2.))
  var prop=Prop.new(shape,forma)
  registrar_prop(prop)
  piezas.append(prop)
 plataformas_vehiculos.append({"vehiculo":vehiculo,"tipo":tipo,"piezas":piezas,"capo":Vector3((-L+a)*.5*voltear,cinturon+.055,0.),"techo":Vector3((b+.08+e)*.5*voltear,cubierta+.001,0.),"frontal":Vector3(-voltear,0.,0.)})

# La elevación se aplica sólo a instancias de atrezzo al arrancar la partida.
# La escena editable conserva X/Y/Z originales; las referencias de Historia no se mueven.
func elevar_atrezzo(layout):
 var escena=layout.get_parent()
 if not is_instance_valid(escena):return
 var omitidos=["Perimetro","Correos","Hoyo_Valenciana_Truco","PersonajesHistoria","Enemigos","Ayuntamiento","Tendidos","VerjaSanMiguel"]
 for root_node in escena.get_children():
  if root_node==layout:
   for folder in layout.get_children():
    if folder.name in omitidos:continue
    elevar_rama(folder)
  elif root_node is Node3D and root_node.scene_file_path!="":elevar_rama(root_node)
 for row in trees:row[0].y=maxf(row[0].y,aceras.altura(row[0]))
 for i in lamps.size():lamps[i].y=maxf(lamps[i].y,aceras.altura(lamps[i]))
 for row in fires:row[0].y=maxf(row[0].y,aceras.altura(row[0]))
 for i in fountains.size():fountains[i].y=maxf(fountains[i].y,aceras.altura(fountains[i]))
 # El índice usa cajas cacheadas; refrescar la altura después de elevar.
 var vistos={}
 for lista in cells.values():
  for line in lista:
   var prop=line[4]
   if prop==null or vistos.has(prop):continue
   vistos[prop]=true
   prop.refrescar()
   line[3]=(prop.to_world*prop.box).end.y
func elevar_rama(node):
 if not node is Node3D:return
 if node.scene_file_path!="":
  var p:Vector3=node.global_position
  var base=float(node.get_meta("acera_y_original",p.y))
  if absf(base)<=.055:
   var elevacion=aceras.altura(p)
   if elevacion>.004 or node.has_meta("acera_y_original"):
    node.set_meta("acera_y_original",base)
    node.global_position=Vector3(p.x,base+elevacion,p.z)
  return
 for ch in node.get_children():elevar_rama(ch)

# La planta baja del soportal se retranquea sin alterar la posición de los
# marcadores que delimitan el edificio superior. La galería sí es transitable.
func preparar_soportal(a:Vector3,b:Vector3,marker):
 var u=a.direction_to(b)
 var n=u.cross(UP)
 var w=a.distance_to(b)
 var depth=SOPORTAL_PROFUNDIDAD
 var back_a=a-n*depth
 var back_b=b-n*depth
 var cantidad=maxi(1,roundi((w-.72)/4.))
 var pilares:Array[Vector3]=[]
 var lamparas:Array[Vector3]=[]
 for i in range(cantidad+1):
  var p=a+u*(.36+(w-.72)*float(i)/cantidad)-n*.055
  pilares.append(p)
  # Radio conservador que cubre las esquinas de los pilares cuadrados.
  index_wall(xy(p),xy(p),maxf(.77,SOPORTAL_PILAR)*.707,SOPORTAL_ALTURA)
  if i%3==1 and i<cantidad:
   lamparas.append(a+u*2.12-n*depth*.50+UP*SOPORTAL_ALTURA if i==1 else p+u*1.50-n*(depth*.50-.055)+UP*SOPORTAL_ALTURA)
 var pol=PackedVector2Array([xy(a),xy(b),xy(back_b),xy(back_a)])
 soportales.append({"a":a,"b":b,"u":u,"n":n,"w":w,"depth":depth,"pilares":pilares,"lamparas":lamparas,"poligono":pol,"marker":marker})
 # La galería acaba en su techo: encima está la casa, o su tejado en el Arcade.
 index_wall(xy(back_a),xy(back_b),0.,SOPORTAL_ALTURA)
 index_wall(xy(a),xy(back_a),0.,SOPORTAL_ALTURA)
 index_wall(xy(b),xy(back_b),0.,SOPORTAL_ALTURA)
 # Solo a partir del dintel vuelve a haber pared en el frente original.
 index_wall(xy(a),xy(b),0.,100.,null,SOPORTAL_ALTURA)

# Spatial index for the outlines and trunk cylinders. Geometry and decoration
# use the same markers, but never collide with a sprite's transparent pixels.
func index_wall(a,b,r=0.,h=100.,prop=null,base=-INF):
 var lo=((a.min(b)-Vector2.ONE*(1.+r))/8.).floor()
 var hi=((a.max(b)+Vector2.ONE*(1.+r))/8.).floor()
 var segment=[a,b,r,h,prop,base]
 for i in range(lo.x,hi.x+1):
  for j in range(lo.y,hi.y+1):
   var key=Vector2i(i,j)
   if not cells.has(key):cells[key]=[]
   cells[key].append(segment)

func inside(p):
 if not Geometry2D.is_point_in_polygon(p,rings[0]):
  var galeria=false
  for s in soportales:
   if Geometry2D.is_point_in_polygon(p,s.poligono):
    galeria=true
    break
  if not galeria:return false
 for j in range(1,rings.size()):
  if Geometry2D.is_point_in_polygon(p,rings[j]):return false
 return true

func surface(x,z,y):
 if tejados!=null:
  if y>7.:
   var alto:float=tejados.altura(Vector3(x,y,z))
   if alto>-INF:return alto
 elif y>=Roof.HEIGHT and Roof.on_deck(Vector3(x,y,z)):return Roof.HEIGHT
 var height=aceras.altura(Vector3(x,0,z))
 if has_props and y>0.:
  var p=Vector3(x,y,z)
  for line in cells.get(Vector2i((xy(p)/8.).floor()),[]):
   if line[4]!=null and y>=line[3] and line[4].nearest(p).distance_squared_to(xy(p))<.34*.34:
    height=maxf(height,line[3]+.001)
 return height

func closest(p,line):
 if line[4]!=null:return line[4].nearest(p)
 if line[2]>0:return line[0]
 return Geometry2D.get_closest_point_to_segment(xy(p),line[0],line[1])

func blocked(p:Vector3,r:float=.34)->bool:
 # Sin límite de zona basta una comparación: es la consulta más frecuente.
 if arcade_limite_perfil.is_empty():
  if p.z+r>arcade_limite_z:return true
 elif arcade_bloqueado(p,r):return true
 var arriba:bool=tejados!=null and p.y>7.
 if not arriba and p.y>=Roof.HEIGHT and Roof.on_deck(p):return false
 var q=Vector2(p.x,p.z)
 if not arriba and not BOUNDS.has_point(q):return true
 for line:Array in cells.get(Vector2i((q/8.).floor()),[]):
  if p.y>line[3] or p.y<line[5]:continue
  var ancho:float=line[2]
  var nearest:Vector2
  if line[4]!=null:nearest=line[4].nearest(p)
  elif ancho>0.:nearest=line[0]
  else:nearest=Geometry2D.get_closest_point_to_segment(q,line[0],line[1])
  if nearest.distance_squared_to(q)<(r+ancho)**2:return true
 if arriba and tejados.sobre(p):return false
 return not inside(q)

func visible(a:Vector3,b:Vector3,exclude=null)->bool:
 if arcade_limite_perfil.is_empty():
  if not maxf(a.z,b.z)<=arcade_limite_z:return false
 elif not arcade_camino_abierto(a,b):return false
 if tejados!=null and tejados.tapa(a,b):return false
 var start=Vector2(a.x,a.z)
 var end=Vector2(b.x,b.z)
 if start.is_equal_approx(end):return true
 # Traverse short sections to bound the number of segments tested per ray.
 var largo:float=start.distance_to(end)
 var steps:int=maxi(1,ceili(largo/3.))
 var prev:Vector2=start
 var vistas_low=Vector2i.ZERO
 var vistas_high=Vector2i(-1,-1)
 for i in range(1,steps+1):
  var next:Vector2=start.lerp(end,float(i)/steps)
  var low=Vector2i((prev.min(next)/8.).floor())
  var high=Vector2i((prev.max(next)/8.).floor())
  for ix in range(low.x,high.x+1):
   for iz in range(low.y,high.y+1):
    # Las cajas se prueban con el rayo entero: una vez por celda basta.
    var repetida:bool=ix>=vistas_low.x and ix<=vistas_high.x and iz>=vistas_low.y and iz<=vistas_high.y
    for line:Array in cells.get(Vector2i(ix,iz),[]):
     if line[4]!=null:
      if not repetida and line[4].source!=exclude and line[4].hit(a,b):return false
     elif line[2]>0:
      var near:Vector2=Geometry2D.get_closest_point_to_segment(line[0],prev,next)
      if near.distance_squared_to(line[0])>=line[2]*line[2]:continue
      var y=lerpf(a.y,b.y,start.distance_to(near)/largo)
      if y<line[3] and y>=line[5]:return false
     else:
      var crossing=Geometry2D.segment_intersects_segment(prev,next,line[0],line[1])
      if crossing==null:continue
      var height=line[3]
      if has_roof and height==Roof.RAIL_TOP:
       var x=(Roof.FRAME.inverse()*v(crossing)).x
       if x>Roof.LEFT and x<Roof.LADDER:height=Roof.HEIGHT
      var y=lerpf(a.y,b.y,start.distance_to(crossing)/largo)
      if y<height and y>=line[5]:return false
  vistas_low=low;vistas_high=high
  prev=next
 return true

func slide(p,delta):
 # Keep every fast movement step shorter than the player radius, so thin
 # barriers cannot be skipped during a frame stall.
 if has_props and delta.length_squared()>.09:
  var count=ceili(delta.length()/.3)
  for i in count:p=slide_step(p,delta/count)
  return p
 return slide_step(p,delta)

func slide_step(p,delta):
 var q=p+delta
 if not blocked(q):return q
 for line in cells.get(Vector2i((xy(q)/8.).floor()),[]):
  if q.y>line[3] or q.y<line[5]:continue
  var near=closest(q,line)
  var normal=closest(p,line).direction_to(xy(p)) if line[4]!=null else near.direction_to(xy(p))
  if xy(q).distance_to(near)>.35+line[2] or normal==Vector2.ZERO:continue
  var along=p+delta.slide(v(normal))
  if not blocked(along):return along
 return p

func make_nav():
 var grid={}
 for z in range(-100,124,2):
  for x in range(-64,105,2):
   var pos=Vector3(x,0,z)
   if blocked(pos,.64):continue
   var id=bot_points.size()
   bot_points.append(pos)
   nodes.add_point(id,pos)
   for off in [Vector2i(-2,0),Vector2i(0,-2),Vector2i(-2,-2),Vector2i(2,-2)]:
    var j=grid.get(Vector2i(x,z)+off,-1)
    if j<0:continue
    var prev=bot_points[j]
    if not blocked(pos.lerp(prev,.5),.69) and visible(pos,prev):nodes.connect_points(j,id)
   grid[Vector2i(x,z)]=id

 # Añadir una línea de navegación bajo la cubierta; el grid de 2 m del
 # exterior puede saltarse una galería estrecha y oblicua.
 for s in soportales:
  var anterior=-1
  var cantidad=maxi(1,ceili((s.w-2.0)/1.8))
  for i in range(cantidad+1):
   var p:Vector3=s.a+s.u*(1.0+(s.w-2.0)*float(i)/cantidad)-s.n*1.38
   if blocked(p,.64):
    anterior=-1
    continue
   var id=bot_points.size()
   bot_points.append(p)
   nodes.add_point(id,p)
   if anterior>=0 and not blocked(p.lerp(bot_points[anterior],.5),.64) and visible(p,bot_points[anterior]):
    nodes.connect_points(anterior,id)
   anterior=id
   var centro=Vector2i((xy(p)/2.).round())*2
   for x in range(-4,5,2):
    for z in range(-4,5,2):
     var vecino=grid.get(centro+Vector2i(x,z),-1)
     if vecino<0:continue
     var q:Vector3=bot_points[vecino]
     if p.distance_to(q)>3.5:continue
     if not blocked(p.lerp(q,.5),.64) and visible(p,q):
      nodes.connect_points(id,vecino)


func waypoint(p,q):
 var path=nodes.get_point_path(nodes.get_closest_point(p),nodes.get_closest_point(q))
 if path.size()<=1:return q
 return path[0] if blocked(p.lerp(path[1],.5)) else path[1]

func district(p):
 if p.y>=Roof.HEIGHT:return "AZOTEA DEL AYUNTAMIENTO"
 var q=xy(p)
 var best=INF
 var name_=""
 for row in road:
  var d=q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,row[1],row[2]))
  if d<best:
   best=d
   name_=row[0]
 if q.y>56 and q.x<-17:return "PLAZA DE ESPAÑA"
 return name_

func render(town):
 c=town
 preload("res://noche/arquitectura.gd").new().build(self,town)
