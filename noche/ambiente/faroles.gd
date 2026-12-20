extends MultiMeshInstance3D
## En el editor cada farola conserva sus dos Sprite3D. En partida se dibujan
## juntos, con un único material y una transformación por poste.
var lamps: Array
var last: Array = []
var colors: Array[Color] = []

func setup(items: Array):
 name = "FarolasAgrupadas"
 lamps = items
 var model := SurfaceTool.new()
 model.begin(Mesh.PRIMITIVE_TRIANGLES)
 var sample: Sprite3D = lamps[0]
 model.set_material(sample.material_override)
 add_card(model,sample,Transform3D.IDENTITY)
 add_card(model,sample.get_node("Cruz"),sample.get_node("Cruz").transform)
 multimesh = MultiMesh.new()
 multimesh.transform_format = MultiMesh.TRANSFORM_3D
 multimesh.use_colors = true
 multimesh.mesh = model.commit()
 multimesh.instance_count = lamps.size()
 cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for lamp in lamps:
  lamp.layers = 0
  lamp.get_node("Cruz").layers = 0
  last.append(null)
  colors.append(Color(-1.,0.,0.))
 _process(0.)

func add_card(surface: SurfaceTool, sprite: Sprite3D, local: Transform3D):
 var rect := sprite.region_rect
 var sheet := Vector2(sprite.texture.get_size())
 for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
  var xy: Vector2 = sprite.offset + (corner - Vector2(.5,.5)) * rect.size * Vector2(1,-1)
  surface.set_uv((rect.position + corner * rect.size) / sheet)
  surface.add_vertex(local * (Vector3(xy.x,xy.y,0.) * sprite.pixel_size))

func _process(_delta):
 var cam := get_viewport().get_camera_3d()
 if not cam:return
 var eye := cam.global_position
 var env := get_world_3d().environment
 var range_limit := INF
 if env and env.fog_enabled and env.fog_mode==Environment.FOG_MODE_DEPTH and env.fog_density>=.97:
  range_limit = env.fog_depth_end + 6.
 var n := 0
 for lamp in lamps:
  if not is_instance_valid(lamp) or not lamp.is_visible_in_tree():continue
  var cutoff := minf(range_limit,lamp.visibility_range_end) if lamp.visibility_range_end > 0. else range_limit
  if eye.distance_squared_to(lamp.global_position)>cutoff*cutoff:continue
  var pose: Transform3D = lamp.global_transform
  if last[n] == null or last[n] != pose:
   multimesh.set_instance_transform(n,pose)
   last[n] = pose
  if colors[n] != lamp.modulate:
   multimesh.set_instance_color(n,lamp.modulate)
   colors[n] = lamp.modulate
  n += 1
 multimesh.visible_instance_count = n
