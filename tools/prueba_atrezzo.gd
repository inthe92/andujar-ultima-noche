extends SceneTree
# Temporary test stage only. No scene is saved.
func _initialize():
 run.call_deferred()

func run():
 var game=preload("res://noche/centro.tscn").instantiate()
 var layout=game.get_node("Centro")
 var stage=Node3D.new()
 layout.add_child(stage)
 var items=[]
 var vehicles=0
 var base="res://noche/atrezzo/"
 var catalog=load(base+"Catalogo.tscn").instantiate()
 for family in DirAccess.get_directories_at(base):
  for filename in DirAccess.get_files_at(base+family):
   if not filename.ends_with(".tscn"):continue
   var prop=load(base+family+"/"+filename).instantiate()
   assert(catalog.has_node(NodePath(prop.name)))
   stage.add_child(prop)
   if prop.is_in_group("vehiculo_centro"):
    assert(prop.find_children("*","MeshInstance3D",true,false).size()==1)
    vehicles+=1
    continue
   var sprite=prop if prop is Sprite3D else prop.get_node("Huella")
   var region=sprite.region_rect
   assert(Rect2(Vector2.ZERO,sprite.texture.get_size()).encloses(region))
   assert(sprite.is_in_group("atrezzo"))
   if family=="Suelo":
    assert(sprite.axis==Vector3.AXIS_Y and sprite.position.y>.04)
   items.append(sprite)
 catalog.free()
 assert(items.size()==35 and vehicles==5)
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 for sprite in items:
  assert(sprite.material_override is ShaderMaterial)
  assert(sprite.material_override.get_shader_parameter("fixed_plane")== (sprite.billboard==0))
 print("40 escenas verificadas en la copia temporal del Centro")
 if DisplayServer.get_name()!="headless":
  # Render individual props on an isolated stage, without HUD or scenery.
  var viewport=SubViewport.new()
  viewport.size=Vector2i(1280,1120)
  viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  viewport.own_world_3d=true
  root.add_child(viewport)
  stage.reparent(viewport,false)
  var cam=Camera3D.new()
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=14.
  cam.position=Vector3(0,0,8)
  viewport.add_child(cam)
  for i in items.size():
   var sprite=items[i]
   var size=sprite.region_rect.size*sprite.pixel_size
   var factor=minf(2.94/size.x,1.52/size.y)
   sprite.scale=Vector3.ONE*factor
   sprite.position=Vector3(i%5*3.2-6.4,6.1-floori(i/5.)*1.75,0)
   if sprite.axis==Vector3.AXIS_Y:sprite.rotation.x=PI*.5
   else:sprite.position-=Vector3(sprite.offset.x,sprite.offset.y,0)*sprite.pixel_size*factor
  await RenderingServer.frame_post_draw
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://revision/atrezzo.png")
 quit()
