extends Node3D
const MESH=[preload("Balas.res"),preload("Cartuchos.res"),preload("Botiquin.res")]
const TITLES=["Balas de pistola","Cartuchos de escopeta","Botiquín"]
const FONT=preload("res://noche/tipos/cormorantgaramond.ttf")
var boxes=[]
var near=-1
var showing=-1
var amount=0
var age=0.
var viewport:SubViewport
var exhibit:MeshInstance3D

func setup(g):
 var police=0
 for vehicle in get_tree().get_nodes_in_group("vehiculo_centro"):
  if not g.is_ancestor_of(vehicle):continue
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
   var spark=Sprite3D.new()
   spark.texture=preload("res://noche/ambiente/dispersion.tres").get_shader_parameter("radial")
   spark.billboard=BaseMaterial3D.BILLBOARD_ENABLED
   spark.position.y=[.066,.14,.19][kind]
   spark.pixel_size=.0022
   spark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   box.add_child(spark)
   break

func update(g,dt):
 near=-1
 if showing>=0:
  age+=dt
  exhibit.rotation.y=.42*sin(age*.95)-.45
  return
 var m=g.sim.rescue
 var best=1.48
 for i in boxes.size():
  var b=boxes[i]
  b.visible=not (m.tomados & (1<<i))
  if not b.visible:continue
  var d=b.position.distance_to(g.pos)
  var spark=b.get_child(0)
  spark.visible=d<15.
  if spark.visible:spark.modulate=Color(1.7,1.52,1.13,.25+.65*pow(.5+.5*sin(i+g.clock*2.7),4))
  if d<best and g.district.visible(g.pos+Vector3.UP,b.position+Vector3.UP*.12):
   near=i
   best=d
 if g.state!="play" or g.map or m.reading or m.prompt(g.sim)!="" or m.entrance>0.:near=-1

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
 exhibit.scale=Vector3.ONE*([1.28,.88,1.22][kind]/rect.size.x)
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
 if near<0 or g.state!="play" or g.map or g.sim.rescue.reading or not (k in [KEY_E,KEY_ENTER] or (tap and g.story_view.menu.action_rect(g.hud.size).has_point(e.position))):return false
 var kind=boxes[near].get_meta("kind")
 var p=g.sim.players[1]
 amount=mini([15,9,35][kind],[90-p.balas,48-p.ammo,100-p.hp][kind])
 if amount<=0:return true
 match kind:
  0:p.balas+=amount
  1:p.ammo+=amount
  2:p.hp+=amount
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
  if near>=0 and not g.map and not g.sim.rescue.reading:
   var k=boxes[near].get_meta("kind")
   var full=[g.weapon.balas>=90,g.shells>=48,g.hp>=100][k]
   var label=TITLES[k]+("   ·   "+("Salud completa" if k==2 else "Sin espacio") if full else "")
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
 g.txt("+%d  %s"%[amount,["balas · 9 mm","cartuchos · calibre 12","de salud"][showing]],mid.x,y+73,17,Color("d4b68a"))
 g.txt("Continuar",mid.x,y+110,14,Color("a7a5a0"))
