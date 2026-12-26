extends RefCounted
# Niebla, humo y fuego con volumen (Forward+). La niebla es la del motor: la alumbran los
# mismos focos que alumbran la calle y la cortan las paredes. El fuego se recorre por
# dentro, píxel a píxel. Web, Android y OpenGL no cargan nada de esto.
const Decorado=preload("res://noche/arcade/decorado_infernal.gd")
const Efectos=preload("res://noche/arcade/efectos_graficos.gd")
const Llamas=preload("res://noche/arcade/lanzallamas.gd")
const NIVELES=["NO","SUAVE","DENSA","ULTRA"]
const REJILLA=[[64,64],[64,64],[112,96],[160,128]]
const SOMBRAS=[0,0,3,6] # focos fijos que cortan la niebla con su sombra
const FIJOS=[0,8,12,16]
const SUELTOS=6
const BRILLO=7. # la niebla devuelve poca luz: sin esto sólo oscurece
const HOGUERAS=6
const HUMOS=6
var niebla=0
var fuego=false
var luces
var raiz:Node3D
var ruido:NoiseTexture3D
var fijos:Array=[]
var sueltos:Array=[]
var hogueras:Array=[]
var bolas:Array=[]
var humos:Array=[]
var bruma:FogVolume
var polvora:FogVolume
var chorro:MeshInstance3D
var mat:ShaderMaterial
var piras:Array=[]
var ciudad
var humo_boca:=0.
var suelo_y:=0.
var repaso:=0.
var ambiente:Environment
var original:=false

func montar(g,l):
 luces=l;raiz=Node3D.new();raiz.name="VolumenPC";g.add_child(raiz)
 var r=FastNoiseLite.new();r.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH;r.seed=1808;r.frequency=.055;r.fractal_octaves=3;r.fractal_gain=.52
 ruido=NoiseTexture3D.new();ruido.width=64;ruido.height=64;ruido.depth=64;ruido.seamless=true;ruido.seamless_blend_skirt=.25;ruido.noise=r
 mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/fuego_volumen.gdshader");mat.set_shader_parameter("turbulencia",ruido);mat.render_priority=1
 for i in FIJOS[3]:fijos.append(foco())
 for i in SUELTOS:sueltos.append(foco())
 var caja=BoxMesh.new();caja.size=Vector3.ONE;caja.material=mat
 for i in HOGUERAS:hogueras.append(cuerpo(caja,0.,float(i)*.37))
 for i in 4:bolas.append(cuerpo(caja,1.,float(i)*.61))
 chorro=cuerpo(caja,2.,.2)
 for i in HUMOS:humos.append(nube(0.,Vector3(5.,11.,5.),float(i)*.29))
 bruma=nube(1.,Vector3(96.,5.,96.),0.);polvora=nube(2.,Vector3(1.5,1.2,1.5),.4)

func foco()->OmniLight3D:
 var o=OmniLight3D.new();o.light_cull_mask=0;o.light_specular=0.;o.light_volumetric_fog_energy=BRILLO;o.shadow_enabled=false
 o.omni_shadow_mode=OmniLight3D.SHADOW_DUAL_PARABOLOID;o.shadow_bias=.06;o.visible=false;raiz.add_child(o);return o
func cuerpo(malla:Mesh,clase:float,fase:float)->MeshInstance3D:
 var m=MeshInstance3D.new();m.mesh=malla;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.visible=false;raiz.add_child(m)
 m.set_instance_shader_parameter("clase",clase);m.set_instance_shader_parameter("fase",fase);return m
func nube(clase:float,tam:Vector3,fase:float)->FogVolume:
 var v=FogVolume.new();v.shape=RenderingServer.FOG_VOLUME_SHAPE_BOX;v.size=tam;v.visible=false
 var m=ShaderMaterial.new();m.shader=preload("res://noche/arcade/humo_volumen.gdshader");m.set_shader_parameter("turbulencia",ruido);m.set_shader_parameter("clase",clase);m.set_shader_parameter("fase",fase)
 v.material=m;raiz.add_child(v);return v
static func peso(v:FogVolume,k:float):
 v.visible=k>.002
 if v.visible:v.material.set_shader_parameter("densidad",k)

func poner(n:int,f:bool):
 niebla=clampi(n,0,3);fuego=f
 if raiz==null:return
 if niebla>0:RenderingServer.environment_set_volumetric_fog_volume_size(REJILLA[niebla][0],REJILLA[niebla][1])
 RenderingServer.environment_set_volumetric_fog_filter_active(true)
 for i in fijos.size():fijos[i].shadow_enabled=i<SOMBRAS[niebla]
 mat.set_shader_parameter("pasos",[20,20,28,40][niebla])
 if ambiente:aire(ambiente)

func aire(env:Environment):
 env.volumetric_fog_enabled=niebla>0
 if niebla==0:return
 var dentro:bool=luces.bajo_techo
 env.volumetric_fog_density=.012 if dentro else .016
 env.volumetric_fog_albedo=Color(.62,.54,.50) if dentro else Color(.60,.46,.44)
 env.volumetric_fog_emission=Color(.10,.045,.03) if dentro else Color(.16,.035,.03);env.volumetric_fog_emission_energy=.85
 env.volumetric_fog_anisotropy=.38;env.volumetric_fog_length=52.;env.volumetric_fog_detail_spread=1.7
 env.volumetric_fog_ambient_inject=0.;env.volumetric_fog_sky_affect=.12;env.volumetric_fog_gi_inject=0.
 env.volumetric_fog_temporal_reprojection_enabled=true;env.volumetric_fog_temporal_reprojection_amount=.9

func avanzar(g,dt:float,env:Environment):
 if raiz==null:return
 var va:bool=luces.nivel>=3
 raiz.visible=va and (niebla>0 or fuego)
 if env and (env!=ambiente or env.volumetric_fog_enabled!=(va and niebla>0)):
  ambiente=env;aire(env)
  if not va:env.volumetric_fog_enabled=false
 if not raiz.visible:cubrir(g,[]);return
 var ojo:Vector3=g.camera.global_position
 if g.district!=ciudad:
  ciudad=g.district;piras=[]
  for s in (g.district.get("decorado") if g.district.get("decorado")!=null else []):
   if s.get("tipo",-1)>=0 and s.r>0. and not s.has("frio"):piras.append({"p":s.p,"medio":Decorado.PIEZAS[s.tipo][0]})
 if niebla>0:alumbrar(g,ojo,dt)
 repaso-=dt
 if repaso<=0.:repaso=.25;repartir(g,ojo)
 if fuego:arder(g,ojo)

# Cada foco fijo conserva su lámpara: si no se mueve, su sombra no se vuelve a dibujar.
func alumbrar(g,ojo:Vector3,dt:float):
 var tope:int=FIJOS[niebla]
 for f in luces.vistas:
  if f.get("lampara")!=null:continue
  for o in fijos.slice(0,tope):
   if o.has_meta("de"):continue
   o.set_meta("de",f);f.lampara=o;o.position=f.p;o.light_color=f.c;o.omni_range=f.r*1.15;break
 for o in fijos:
  if not o.has_meta("de"):continue
  var f=o.get_meta("de")
  if not luces.vistas.any(func(x):return is_same(x,f)):f.erase("lampara");o.remove_meta("de");o.visible=false;continue
  o.visible=true;o.light_energy=f.k*f.v*(1.05 if f.tiembla>=1. else .30 if f.tiembla>0. else .60)*(1.-f.tiembla*.14*(1.+sin(luces.reloj*11.3+f.s)))
 # Disparos, explosiones y proyectiles: los más fuertes, sin sombra.
 for i in SUELTOS:
  var o=sueltos[i];o.visible=i<luces.vivas_n
  if not o.visible:continue
  var l:Vector4=luces.luz[i];var t:Vector4=luces.tono[i];var k=maxf(t.x,maxf(t.y,t.z))
  o.position=Vector3(l.x,l.y,l.z);o.omni_range=maxf(.5,l.w*.8);o.light_energy=k*.8;o.light_color=Color(t.x/k,t.y/k,t.z/k)
 suelo_y=lerpf(suelo_y,g.sim.players[g.me].p.y,minf(1.,dt*1.5)) if absf(suelo_y-g.sim.players[g.me].p.y)<12. else g.sim.players[g.me].p.y
 bruma.position=Vector3(ojo.x,suelo_y+2.2,ojo.z);peso(bruma,(.05 if luces.bajo_techo else .13)*(1. if niebla>1 else .6))
 # Pólvora: cada disparo deja algo; se va sola.
 if luces.destello>=1.:humo_boca=minf(1.,humo_boca+.22)
 humo_boca=maxf(0.,humo_boca-dt*.42)
 polvora.position=ojo-g.camera.global_basis.z*1.5+Vector3.UP*(.05+.25*(1.-humo_boca));peso(polvora,humo_boca*humo_boca*.55)

# Las piras más cercanas arden con volumen; las demás conservan sus llamas dibujadas.
func repartir(g,ojo:Vector3):
 var frente:Vector3=-g.camera.global_basis.z
 var l=piras.filter(func(s):return s.p.distance_squared_to(ojo)<1500. and (s.p-ojo).dot(frente)>-5.)
 l.sort_custom(func(a,b):return a.p.distance_squared_to(ojo)<b.p.distance_squared_to(ojo))
 var puestas=[]
 for i in HOGUERAS:
  var m=hogueras[i];m.visible=fuego and i<l.size() and l[i].p.distance_squared_to(ojo)<900.
  if not m.visible:continue
  var ancho:float=l[i].medio*2.6;var alto:float=ancho*2.1
  m.position=l[i].p+Vector3.UP*(alto*.5-.05);m.scale=Vector3(ancho,alto,ancho);m.set_instance_shader_parameter("fase",fmod(l[i].p.x*.137+l[i].p.z*.071,1.));puestas.append(l[i].p)
 cubrir(g,puestas)
 for i in HUMOS:
  if niebla==0 or i>=l.size():humos[i].visible=false;continue
  humos[i].position=l[i].p+Vector3(1.1,6.2,0.);peso(humos[i],.9)
var tapadas=-1
func cubrir(g,l:Array):
 if l.is_empty() and tapadas==0:return
 tapadas=l.size();var v=PackedVector4Array();v.resize(HOGUERAS)
 for i in l.size():v[i]=Vector4(l[i].x,l[i].y,l[i].z,1.)
 for m in g.get_tree().get_nodes_in_group("llamas_dibujadas"):m.set_meta("cubre",v);m.multimesh.mesh.material.set_shader_parameter("con_volumen",v)

func arder(g,ojo:Vector3):
 var n=0
 for f in g.sim.arcade.resaca.graficos.activos:
  if n>=bolas.size():break
  if f.tipo!=Efectos.EXPLOSION or f.p.distance_squared_to(ojo)>1600.:continue
  var m=bolas[n];n+=1;m.visible=true;m.position=f.p+Vector3.UP*.3;m.scale=Vector3.ONE*maxf(2.4,f.tam*1.5)
  m.set_instance_shader_parameter("edad",clampf(f.t/Efectos.DURACIONES[Efectos.EXPLOSION],0.,1.));m.set_instance_shader_parameter("fase",fmod(f.p.x*.31+f.p.z*.17,1.))
 for i in range(n,bolas.size()):bolas[i].visible=false
 var p=g.sim.players[g.me]
 chorro.visible=g.state=="play" and Llamas.activo(p) and float(p.get("arcade_chorro",0.))>0.
 if chorro.visible:
  var b:Basis=g.camera.global_basis;chorro.transform=Transform3D(b.scaled_local(Vector3(3.2,2.6,8.4)),ojo-b.z*4.9-b.y*.42+b.x*.10)
