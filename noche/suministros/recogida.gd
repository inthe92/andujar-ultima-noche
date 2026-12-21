extends Node3D
const MESH=[preload("Balas.res"),preload("Cartuchos.res"),preload("Botiquin.res"),preload("Bengala.res"),preload("Pistola.res")]
const TITLES=["Balas de pistola","Cartuchos de escopeta","Botiquín","Bengala de emergencia","Pistola de servicio"]
const FONT=preload("res://noche/tipos/cormorantgaramond.ttf")
var boxes=[]
var autos=[]
var maletero=null
var audio=AudioStreamPlayer3D.new()
var near=-1
var showing=-1
var amount=0
var age=0.
var viewport:SubViewport
var exhibit:MeshInstance3D

func setup(g):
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
  exhibit.rotation.y=.42*sin(age*.95)-.45
  return
 var m=g.sim.rescue
 actualizar_coches(g,m,dt)
 var best=1.48
 for i in boxes.size():
  var b=boxes[i]
  b.visible=not (m.tomados & (1<<i))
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
 if not viewport:
  viewport=SubViewport.new()
  viewport.size=Vector2i(512,320)
  viewport.own_world_3d=true
  viewport.transparent_bg=true
  add_child(viewport)
  var cam=Camera3D.new()
  viewport.add_child(cam)
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=1.24
  cam.position=Vector3(0,1.3,2.)
  cam.look_at(Vector3.ZERO)
  exhibit=MeshInstance3D.new()
  viewport.add_child(exhibit)
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 exhibit.mesh=MESH[kind]
 var rect=exhibit.mesh.get_aabb()
 exhibit.scale=Vector3.ONE*([1.28,.88,1.22,1.48,1.25][kind]/rect.size.x)
 exhibit.position=-rect.get_center()*exhibit.scale
 exhibit.rotation.y=-.45
 showing=kind
 age=0.

func handle(g,e):
 var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else KEY_NONE
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 var tap=e is InputEventScreenTouch and e.pressed
 if showing>=0:
  if age>.24 and (click or tap or k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_ESCAPE]):
   showing=-1
   viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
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
 amount=mini([15,9,1][kind],[90-p.balas,48-p.ammo,3-m.botiquines][kind])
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
   var label="Necesitas la llave del policía"
   if m.llave():label=("A" if Input.get_connected_joypads().size() else "E")+("   Cerrar maletero" if m.abiertos.has(maletero.id) else "   Abrir maletero")
   g.txt(label,mid.x,h.size.y*.68,16,Color("eddfbc"))
  if near>=0 and not g.map and not g.sim.rescue.reading:
   var k=boxes[near].get_meta("kind")
   var full=[g.weapon.balas>=90,g.shells>=48,g.sim.rescue.botiquines>=3][k]
   var label=TITLES[k]+("   ·   "+"Sin espacio" if full else "")
   var prefix="" if g.touch or full else ("A   " if Input.get_connected_joypads().size() else "E   ")
   g.txt(prefix+label,mid.x,h.size.y*.68,16,Color("eddfbc"))
  return
 h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("060708eb"))
 var scale_=minf(h.size.x/640.,h.size.y/550.)
 var area=Vector2(512,320)*scale_
 h.draw_texture_rect(viewport.get_texture(),Rect2(mid-area*.5-Vector2(0,42)*scale_,area),false)
 var y=mid.y+136*scale_
 h.draw_line(Vector2(mid.x-96,y),Vector2(mid.x+96,y),Color("8d5041"))
 h.draw_string(FONT,Vector2(0,y+43),TITLES[showing],HORIZONTAL_ALIGNMENT_CENTER,h.size.x,35,Color("e4ddcb"))
 g.txt("+%d  %s"%[amount,["balas · 9 mm","cartuchos · calibre 12","botiquín · Consumibles","bengala · Objetos clave","balas en el cargador · 9 mm"][showing]],mid.x,y+73,17,Color("d4b68a"))
 g.txt("Continuar",mid.x,y+110,14,Color("a7a5a0"))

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
