extends MeshInstance3D
# Dos capas en un solo quad de fondo. La deriva no usa TIME del Sky: no
# fuerza recalcular radiancia, ni sigue avanzando al congelar un remate.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const CIELO=preload("res://noche/arcade/cielo_infernal.gd")
const NUBES="res://noche/arcade/recursos_propios/nubes_parallax.png"
const NUBES_HD="res://noche/arcade/recursos_propios/nubes_parallax_hd.png"
const HUMO="res://noche/arcade/recursos_propios/humo_parallax.png"
var juego:Node
var reloj:=0.
func preparar(g)->bool:
 var n=CIELO.textura_preferida(NUBES,NUBES_HD);var h=Arte.textura(HUMO)
 if n==null or h==null:return false
 juego=g
 var q=QuadMesh.new();q.size=Vector2(2.,2.)
 var material=ShaderMaterial.new();material.shader=preload("res://noche/arcade/cielo_capas.gdshader")
 material.set_shader_parameter("nubes",n);material.set_shader_parameter("humo",h)
 material.render_priority=-120
 mesh=q;material_override=material
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 extra_cull_margin=1000.;ignore_occlusion_culling=true
 position=Vector3(0.,0.,-1.)
 name="CapasCieloArcade"
 return true
func _process(dt):
 if not is_instance_valid(juego):return
 var cam=get_parent() as Camera3D
 var ambiente=cam.environment
 # La iglesia/interiores usan otro Environment: no asomar el cielo dentro.
 visible=ambiente!=null and ambiente.sky!=null and ambiente.sky.sky_material is ShaderMaterial and ambiente.sky.sky_material.shader==CIELO.SHADER
 if not visible or juego.state!="play":return
 var sim=juego.sim
 if sim and sim.players.has(1) and sim.players[1].get("arcade_remate_fx",0.)>0.:return
 reloj=fposmod(reloj+dt,10000.)
 material_override.set_shader_parameter("reloj",reloj)
