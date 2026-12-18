extends SceneTree
class ReferenceGame:
 extends Node
 var route
 var level=preload("res://noche/barrio.gd").new()
 func draw_arena(town):
  var saved=level.boxes
  level.boxes=[]
  level.render(town)
  level.boxes=saved
func _initialize():run.call_deferred()
func run():
 var root=Node3D.new()
 root.name="Mapa_Arena"
 var preview=Node3D.new()
 preview.name="Entorno_fijo"
 root.add_child(preview)
 preview.owner=root
 var game=ReferenceGame.new()
 var town=preload("res://andujar/ciudad.gd").new()
 root.add_child(town)
 town.setup(game)
 for node in town.get_children():
  if node is MeshInstance3D:
   var mesh=node.duplicate()
   preview.add_child(mesh)
   mesh.owner=root
 var group=Node3D.new()
 group.name="Edificios_y_obstaculos"
 root.add_child(group)
 group.owner=root
 var level=game.level
 level.c=town
 var index=0
 for box in level.boxes:
  var parent=Node3D.new()
  parent.name="%02d_%s"%[index,box[5]]
  parent.position=Vector3(box[0],0,box[1])
  parent.set_meta("datos",box)
  group.add_child(parent)
  parent.owner=root
  town.batches.clear()
  var w=box[2]
  var d=box[3]
  var h=box[4]
  var kind=box[5]
  var a=Vector3(box[0],0,box[1])
  var pts=[a,a+Vector3.RIGHT*w,a+Vector3(w,0,d),a+Vector3.BACK*d]
  for j in 4:
   if kind=="arco" and j%2==0:continue
   level.front(pts[(j+1)%4],pts[j],h,j,kind)
  level.floor_tile(a.x,a.z,w,d,h,"baldosa","885443")
  for key in town.batches:
   var node=MeshInstance3D.new()
   node.name="Superficie_%s"%str(parent.get_child_count())
   node.mesh=town.batches[key].commit()
   node.position=-parent.position
   parent.add_child(node)
   node.owner=root
  index+=1
 root.remove_child(town)
 town.free()
 game.free()
 var scene=PackedScene.new()
 var error=scene.pack(root)
 if error==OK:error=ResourceSaver.save(scene,"res://noche/mapa_editable.tscn")
 print("MAPA EDITABLE ",error," · edificios ",index)
 root.free()
 quit(error)
