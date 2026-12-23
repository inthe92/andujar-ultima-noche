extends Node3D
const UI=preload("res://noche/interfaz.gd")
const MESH=[preload("Balas.res"),preload("Cartuchos.res"),preload("Botiquin.res"),preload("Bengala.res"),preload("Pistola.res")]
const TITLES=["Balas de pistola","Cartuchos de escopeta","Botiquín","Bengala de emergencia","Pistola de servicio","Escopeta"]
const FONT=preload("res://noche/tipos/cormorantgaramond.ttf")
var boxes=[]
var autos=[]
var maletero=null
var audio=AudioStreamPlayer3D.new()
var near=-1
var showing=-1
var amount=0
var age=0.
var desenfoque=ColorRect.new()

func setup(g):
 desenfoque.mouse_filter=Control.MOUSE_FILTER_IGNORE
 desenfoque.show_behind_parent=true
 desenfoque.material=ShaderMaterial.new()
 desenfoque.material.shader=preload("res://noche/medalla/desenfoque.gdshader")
 desenfoque.hide()
 g.hud.add_child(desenfoque)
 desenfoque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 audio.stream=preload("cristal.wav")
 add_child(audio)
 var police=0
 for vehicle in get_tree().get_nodes_in_group("vehiculo_centro"):
  if not g.is_ancestor_of(vehicle):continue
  var auto=null
  if vehicle.has_node("Modelo/Tapa"):
   auto=registrar(g,vehicle)
  var medic=vehicle.name.begins_with("Ambulancia")
  if not medic and not vehicle.name.begins_with("CochePolicia"):continue
  var dims=vehicle.get_node("Barrera/Limite").shape.size
  var kind=2 if medic else police%2
  if not medic:police+=1
  for offset in [Vector3(dims.x*.5+.65,0,0),Vector3(.34,0,dims.z*.5+.64),Vector3(.34,0,-dims.z*.5-.64),Vector3(-dims.x*.5-.64,0,0)]:
   var p=vehicle.to_global(offset)
   p.y=0.
   if g.district.blocked(p,.40) or boxes.any(func(b):return b.position.distance_to(p)<1.6):continue
   var box=MeshInstance3D.new()
   box.mesh=MESH[kind]
   box.set_meta("kind",kind)
   box.position=p+Vector3.UP*g.district.cota_objeto(p)
   box.rotation.y=vehicle.global_rotation.y+.25
   box.visibility_range_end=26.
   box.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   add_child(box)
   boxes.append(box)
   if auto and police%3!=0:
    box.set_meta("auto",auto.id)
    box.set_meta("indice",autos.size()-1)
    box.position=vehicle.to_global(Vector3(.29,.895,.34))
    box.rotation.y=vehicle.global_rotation.y+.4
   brillo(box,[.066,.14,.19][kind])
   break

 preparar_entrega_ines(g)

# Al final de boxes para no cambiar índices de suministros anteriores en
# partidas guardadas. Se resuelve a partir del puesto editable de Inés.
func preparar_entrega_ines(g):
 var m=g.sim.rescue
 var origen=m.targets[m.VOCES]
 var hacia=origen.direction_to(m.targets[m.RELOJ])
 var lado=hacia.cross(Vector3.UP)
 var usados:Array[Vector3]=[]
 for fila in [[5,4,origen+hacia*1.6+lado*.5],[0,15,origen+hacia*2.7+lado*.7],[1,6,origen+hacia*3.8+lado*.9]]:
  var preferido:Vector3=fila[2]
  var at=Vector3.INF
  var best=INF
  for p in g.district.reachable:
   var distancia=p.distance_to(origen)
   if distancia<1.6 or distancia>5.5 or g.district.blocked(p,.32):continue
   if usados.any(func(otro):return p.distance_to(otro)<1.15):continue
   if boxes.any(func(b):return p.distance_to(b.position)<1.1):continue
   if not g.district.visible(origen+Vector3.UP,p+Vector3.UP*.1):continue
   var score=p.distance_squared_to(preferido)
   if score<best:
    at=p;best=score
  if not at.is_finite():continue
  usados.append(at)
  var box=MeshInstance3D.new()
  box.name=["BalasInes","CartuchosInes","Botiquin","Bengala","Pistola","EscopetaInes"][fila[0]]
  box.mesh=MESH[1 if fila[0]==5 else fila[0]]
  box.set_meta("kind",fila[0])
  box.set_meta("cantidad",fila[1])
  box.set_meta("entrega_ines",true)
  box.position=Vector3(at.x,g.district.cota_objeto(at),at.z)
  box.rotation.y=atan2(hacia.x,hacia.z)+.31
  box.visibility_range_end=26.
  box.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(box)
  boxes.append(box)
  brillo(box,.18 if fila[0]==5 else .10)
  if fila[0]==5:
   # Reutilizar el nuevo modelo puramente visual de escopeta, sin manos
   # ni colisiones, sobre los cartuchos. Capa de mundo (no viewmodel).
   var arma=preload("res://noche/viewmodel/modelos.gd").arma(1)
   arma.name="EscopetaVisible"
   arma.position=Vector3(0,.14,.12)
   arma.rotation=Vector3(0.,.70,PI*.5)
   for pieza in arma.find_children("*","MeshInstance3D",true,false):
    pieza.layers=1
    pieza.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
   box.add_child(arma)


func brillo(box,height):
 var spark=Sprite3D.new()
 spark.texture=preload("brillo.tres")
 spark.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 spark.position.y=height
 spark.pixel_size=.0022
 spark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 box.add_child(spark)

func update(g,dt):
 near=-1
 maletero=null
 if showing>=0:
  age+=dt
  return
 var m=g.sim.rescue
 actualizar_coches(g,m,dt)
 var best=1.48
 for i in boxes.size():
  var b=boxes[i]
  b.visible=not (m.tomados & (1<<i))
  if b.get_meta("entrega_ines",false):
   b.visible=b.visible and m.step_id>=m.RELOJ
   if b.get_meta("kind")==5 and g.sim.players[1].owned&2:b.visible=false
  if not b.visible:continue
  var d=b.position.distance_to(g.pos)
  var interior=b.has_meta("auto")
  if interior:
   if d>3.:
    b.get_child(0).hide()
    continue
   var id=b.get_meta("auto")
   var car=autos[b.get_meta("indice")]
   var local=car.node.to_local(g.pos)
   var mask=m.rotos.get(id,0)
   var side=2 if local.z>0 else 0
   if not (mask & (3<<side)) or absf(local.x)>.99 or absf(local.z)>1.95 or not g.district.visible(g.pos+Vector3.UP,b.position,car.shape):
    b.get_child(0).hide()
    continue
   d=absf(local.z)-.8
  var spark=b.get_child(0)
  spark.visible=d<15.
  if spark.visible:spark.modulate=Color(1.7,1.52,1.13,.25+.65*pow(.5+.5*sin(i+g.clock*2.7),4))
  if d<best and (interior or g.district.visible(g.pos+Vector3.UP,b.position+Vector3.UP*.12)):
   near=i
   best=d
 if g.state!="play" or g.map or m.reading or m.prompt(g.sim)!="" or m.entrance>0.:
  near=-1
  maletero=null

func show_item(kind):
 desenfoque.show()
 showing=kind
 age=0.

func handle(g,e):
 var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 var tap=e is InputEventScreenTouch and e.pressed
 if showing>=0:
  if age>.24 and (click or tap or k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_ESCAPE]):
   desenfoque.hide()
   showing=-1
   near=-1
  return true
 if (near<0 and not maletero) or g.state!="play" or g.map or g.sim.rescue.reading or not (k in [KEY_E,KEY_ENTER] or (tap and g.story_view.menu.action_rect(g.hud.size).has_point(e.position))):return false
 var m=g.sim.rescue
 if m.prompt(g.sim)!="":return false
 if near<0:
  if m.llave():
   if not m.abiertos.erase(maletero.id):m.abiertos[maletero.id]=true
   g.audio("recoge",-17.,.55)
  return true
 var kind=boxes[near].get_meta("kind")
 var p=g.sim.players[1]
 if kind==5:
  if p.owned&2:return true
  amount=int(boxes[near].get_meta("cantidad",4))
  p.owned|=2
  p.ammo=mini(48,p.ammo+amount)
  p.tube=mini(8,p.ammo)
 else:
  amount=mini(int(boxes[near].get_meta("cantidad",[15,9,1][kind])),[90-p.balas,48-p.ammo,3-m.botiquines][kind])
  if amount<=0:return true
  match kind:
   0:p.balas+=amount
   1:p.ammo+=amount
   2:m.botiquines+=amount
 g.sim.rescue.tomados|=1<<near
 boxes[near].hide()
 g.clear_input()
 g.audio("recoge",-12.,.82)
 g.reflect()
 if g.portada and not g.previewing():g.portada.archivo.registrar(g.sim)
 show_item(kind)
 return true

func paint(g):
 var h=g.hud
 var mid=h.size*.5
 if showing<0:
  if maletero and near<0:
   var m=g.sim.rescue
   if m.llave():UI.tecla(g)
   else:g.txt("Necesitas la llave del policía",mid.x,h.size.y*.68,16,UI.BRASS)
  if near>=0 and not g.map and not g.sim.rescue.reading:
   var k=boxes[near].get_meta("kind")
   var full=bool(g.weapon.owned&2) if k==5 else [g.weapon.balas>=90,g.shells>=48,g.sim.rescue.botiquines>=3][k]
   if full:g.txt("Sin espacio",mid.x,h.size.y*.68,16,UI.ASH)
   else:UI.tecla(g)
  return
 var scale_=minf(h.size.x/640.,h.size.y/550.)
 h.draw_set_transform(mid,0,Vector2.ONE*scale_)
 var dims=Vector2(459,276)*lerpf(.88,1.,smoothstep(0.,.36,age))
 UI.pieza(h,[11,12,0,5,9,10][showing],Rect2(Vector2(0,-42)-dims*.5,dims))
 UI.texto(h,"O B J E T O   A D Q U I R I D O",Vector2(0,-212),14,UI.BRASS)
 UI.regla(h,Vector2(0,123),161)
 UI.texto(h,TITLES[showing],Vector2(0,169),39,UI.PAPER,FONT)
 UI.texto(h,"+%d  %s"%[amount,["balas · 9 mm","cartuchos · calibre 12","botiquín · Consumibles","bengala · Objetos clave","balas en el cargador · 9 mm","cartuchos · calibre 12"][showing]],Vector2(0,198),16,UI.BRASS)
 UI.texto(h,("A" if UI.mando else "INTRO")+"   Continuar",Vector2(0,244),14,UI.ASH)
 h.draw_set_transform(Vector2.ZERO)

func registrar(g,v):
 var m=g.sim.rescue
 var id=m.identificador(v)
 var index=m.patrullas.find(id)
 var car={"id":id,"node":v,"shape":v.get_node("Barrera/Limite"),"variants":[],"index":index,"flare":null}
 for model in v.get_children():
  if not model.has_node("Tapa"):continue
  var lid=model.get_node("Tapa")
  var pivot=Vector3(lid.mesh.get_aabb().position.x,.88,0)
  var windows=[]
  for i in 6:
   var pane=model.get_node("Luna"+str(i))
   windows.append([pane,pane.mesh.get_faces()])
  car.variants.append({"model":model,"lid":lid,"pivot":pivot,"windows":windows,"bits":-1})
 if index>=0:
  var flare=MeshInstance3D.new()
  flare.mesh=MESH[3]
  v.get_node("Modelo").add_child(flare)
  flare.position=Vector3(1.69,.794,.07)
  flare.rotation.y=1.29
  brillo(flare,.045)
  car.flare=flare
 autos.append(car)
 return car

func actualizar_coches(g,m,dt):
 for car in autos:
  var open=m.abiertos.has(car.id)
  var bits=m.rotos.get(car.id,0)
  for variant in car.variants:
   if variant.bits!=bits:
    variant.bits=bits
    for i in 6:variant.windows[i][0].visible=not (bits & (1<<i))
   var lid=variant.lid
   var target=1.4 if open else 0.
   if not is_equal_approx(lid.rotation.z,target):
    lid.rotation.z=move_toward(lid.rotation.z,target,dt*3.)
    lid.position=variant.pivot-lid.basis*variant.pivot
  if car.flare:
   car.flare.visible=open and not (m.found&(1<<car.index))
   if car.flare.visible:car.flare.get_child(0).modulate=Color(1.7,1.52,1.13,.3+.35*pow(.5+.5*sin(g.clock*2.7),4))
  if g.pos.distance_squared_to(car.node.global_position)>20.:continue
  var rear=car.node.to_global(Vector3(car.shape.shape.size.x*.5+.24,0,0))
  if rear.distance_to(g.pos)<1.55 and g.district.visible(g.pos+Vector3.UP,rear+Vector3.UP,car.shape):
   maletero=car

func disparo(eye,dir,limit,g):
 var hit=null
 var point=Vector3.ZERO
 for car in autos:
  if eye.distance_to(car.node.global_position)>limit*dir.length()+3.:continue
  for variant in car.variants:
   if not variant.model.is_visible_in_tree():continue
   var inv=variant.model.global_transform.affine_inverse()
   var origin=inv*eye
   var ray=inv.basis*dir
   for i in 6:
    var pane=variant.windows[i]
    var f=pane[1]
    for j in range(0,f.size(),3):
     var pos=Geometry3D.ray_intersects_triangle(origin,ray,f[j],f[j+1],f[j+2])
     if pos==null:continue
     var world=variant.model.to_global(pos)
     var t=(world-eye).dot(dir)/dir.length_squared()
     if t>=limit or not g.district.visible(eye,world,car.shape):continue
     limit=t
     point=world
     hit=[car.id,i,pane[0]]
 if not hit or not hit[2].visible:return false
 var m=g.sim.rescue
 m.rotos[hit[0]]=m.rotos.get(hit[0],0)|(1<<hit[1])
 hit[2].hide()
 audio.global_position=point
 audio.play()
 return true
