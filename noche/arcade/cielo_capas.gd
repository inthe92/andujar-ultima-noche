extends Node3D
# Lo que se mueve en el cielo, delante de la bóveda: nubarrones a la deriva, rayos y
# la Sierra ardiendo. Todo cuelga del plano lejano: el mapa siempre lo tapa. El reloj
# es propio, así que se para con la pausa y con el remate.
const CIELO=preload("res://noche/arcade/cielo_infernal.gd")
const ARTE="res://noche/arcade/recursos_propios/cielo/"
# casilla, azimut (0 = norte), elevación, medio tamaño, deriva y giro (grados), bruma
const NUBES=[
 [2,4,50,25,0.,-1.1,.30],[4,46,31,17,.05,0.,.12],
 [1,12,33,23,.30,0.,.42],[1,-100,27,-20,.26,0.,.5],[1,112,31,25,.24,0.,.45],[1,-162,38,-24,.28,0.,.42],
 [0,-47,17,16,.09,0.,.40],[5,66,19,15,.07,0.,.34],[0,171,16,-15,.08,0.,.44],[5,-139,18,-13,.10,0.,.42],
 [3,-14,23,16,.55,0.,.25],[3,88,16,-13,.62,0.,.30],[3,-76,43,20,.50,0.,.22],[3,146,27,-16,.58,0.,.28]]
const SIERRA_BAJA=-8.6 # grados
const SIERRA_ALTA=11.2
# Lo leen el arma y las luces nativas.
static var relampago:=0.
static var rayo_de:=Vector3.UP
var juego:Node
var mapa:=""
var reloj:=0.
var espera:=5.
var edad:=9.
var trueno:=-1.
var azar:=RandomNumberGenerator.new()
var nubes:MultiMeshInstance3D
var rayo:MeshInstance3D
var sierra:MeshInstance3D
func preparar(g)->bool:
 juego=g;name="CapasCieloArcade";top_level=true;relampago=0.;azar.randomize()
 var q=QuadMesh.new();q.size=Vector2(2.,2.)
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=q;mm.instance_count=NUBES.size()
 for i in NUBES.size():
  var f=NUBES[i];mm.set_instance_transform(i,Transform3D.IDENTITY)
  mm.set_instance_custom_data(i,Color(f[0],deg_to_rad(f[1]),deg_to_rad(f[2]),deg_to_rad(f[3])));mm.set_instance_color(i,Color(deg_to_rad(f[4]),deg_to_rad(f[5]),f[6],.96))
 nubes=MultiMeshInstance3D.new();nubes.multimesh=mm;poner(nubes,"Nubarrones",preload("res://noche/arcade/cielo_nubes.gdshader"),"hoja","nubarrones",-122)
 rayo=MeshInstance3D.new();rayo.mesh=q;poner(rayo,"Rayo",preload("res://noche/arcade/cielo_rayo.gdshader"),"hoja","rayos",-121);rayo.hide()
 sierra=MeshInstance3D.new();sierra.mesh=cinta();poner(sierra,"Sierra",preload("res://noche/arcade/cielo_sierra.gdshader"),"lamina","sierra",-120)
 return true
func poner(n:GeometryInstance3D,nombre:String,sh:Shader,clave:String,lamina:String,orden:int):
 var m=ShaderMaterial.new();m.shader=sh;m.set_shader_parameter(clave,load(ARTE+lamina+".webp"));m.render_priority=orden
 n.name=nombre;n.material_override=m;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.custom_aabb=AABB(Vector3.ONE*-8000.,Vector3.ONE*16000.);n.ignore_occlusion_culling=true;add_child(n)
# La vuelta entera, con una falda que baja hasta perderse en la calima.
static func cinta()->ArrayMesh:
 const N=96
 var v=PackedVector3Array();var uv=PackedVector2Array();var ix=PackedInt32Array()
 var a=tan(deg_to_rad(SIERRA_ALTA));var b=tan(deg_to_rad(SIERRA_BAJA));var falda=-.42
 for i in N+1:
  var u=float(i)/N;var d=Vector3(sin(u*TAU),0.,-cos(u*TAU))
  for y in [a,b,falda]:v.append(d+Vector3.UP*y);uv.append(Vector2(u,(a-y)/(a-b)))
  if i>0:
   for k in 2:
    var j=i*3+k;ix.append_array(PackedInt32Array([j-3,j,j-2,j-2,j,j+1]))
 var m=[];m.resize(Mesh.ARRAY_MAX);m[Mesh.ARRAY_VERTEX]=v;m[Mesh.ARRAY_TEX_UV]=uv;m[Mesh.ARRAY_INDEX]=ix
 var malla=ArrayMesh.new();malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,m);return malla
# Dos latidos rojizos, nunca una pantalla en blanco.
static func latido(t:float)->float:
 return clampf(exp(-pow((t-.07)/.05,2.))+.62*exp(-maxf(0.,t-.24)*4.6)*smoothstep(.17,.25,t),0.,1.)
func descargar(az:float,casilla:int):
 edad=0.;rayo_de=Vector3(sin(az),.45,-cos(az)).normalized();trueno=azar.randf_range(1.,2.6)
 rayo.material_override.set_shader_parameter("azimut",az);rayo.material_override.set_shader_parameter("casilla",float(casilla))
func _process(dt):
 if not is_instance_valid(juego):return
 var ambiente=(get_parent() as Camera3D).environment
 # La iglesia/interiores usan otro Environment: no asomar el cielo dentro.
 visible=ambiente!=null and ambiente.sky!=null and ambiente.sky.sky_material is ShaderMaterial and ambiente.sky.sky_material.shader==CIELO.SHADER
 if not visible:relampago=0.;return
 if juego.state!="play":return
 var sim=juego.sim
 if sim and sim.players.has(1) and sim.players[1].get("arcade_remate_fx",0.)>0.:return
 reloj=fposmod(reloj+dt,43200.);espera-=dt;edad+=dt
 if espera<=0.:
  espera=azar.randf_range(7.,16.)
  # Casi siempre donde se mira; si no, se pierden.
  descargar(juego.yaw+azar.randf_range(-.75,.75) if azar.randf()<.7 else azar.randf()*TAU,azar.randi()%4)
 if trueno>0.:
  trueno-=dt
  if trueno<=0.:juego.audio("bomba",-20.,azar.randf_range(.30,.40))
 relampago=latido(edad) if edad<2. else 0.;rayo.visible=relampago>.01
 if rayo.visible:rayo.material_override.set_shader_parameter("fuerza",relampago)
 var m=nubes.material_override as ShaderMaterial;m.set_shader_parameter("reloj",reloj);m.set_shader_parameter("relampago",relampago);m.set_shader_parameter("rayo_de",rayo_de)
 m=sierra.material_override
 if mapa!=juego.mapa:mapa=juego.mapa;m.set_shader_parameter("cabezo",mapa!="santuario")
 m.set_shader_parameter("reloj",fposmod(reloj,1000.));m.set_shader_parameter("relampago",relampago)
func _exit_tree():relampago=0.
