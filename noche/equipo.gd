extends MeshInstance3D
const ATLAS=preload("res://noche/equipo.png")
const COLORS=[Color("39f6e5"),Color("ff513a"),Color("ffcb36"),Color("ae86ff")]
var ink=ShaderMaterial.new()

func _init(slot):
 name="Superviviente"
 mesh=QuadMesh.new()
 mesh.size=Vector2(1.97,1.97)
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 ink.shader=preload("res://noche/equipo.gdshader")
 ink.set_shader_parameter("atlas",ATLAS)
 ink.set_shader_parameter("shirt",COLORS[slot%4])
 material_override=ink

func pose(p,eye,yaw,tool):
 rotation.y=p.dir.x-yaw
 var view=Vector3(eye.x-p.p.x,0,eye.z-p.p.z).normalized()
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 var facing=front.dot(view)
 var row=0 if facing>.68 else (2 if facing<-.68 else 1)
 var mirrored=row==1 and front.dot(Vector3(cos(yaw),0,sin(yaw)))<0.
 var frame=0
 if p.v.length_squared()>.15:frame=[0,1,0,2][floori(p.step*2./PI)%4]
 position.y=.98+(.022 if frame else 0.)
 ink.set_shader_parameter("cell",Vector2(frame,row))
 ink.set_shader_parameter("mirrored",mirrored)
 ink.set_shader_parameter("tool",tool)
 ink.set_shader_parameter("firing",not tool and p.shot>.025)
