extends Node3D
# Presentación de los infectados 3D de Historia. La simulación decide el contacto y el daño.
const Ataque=preload("res://noche/infectados/mordisco.gd")
const MODELOS=[preload("res://noche/infectados/policia/HombreZombi.glb"),
 preload("res://noche/infectados/policia/MujerZombi.glb")]
const ROMEROS=[preload("res://noche/infectados/romeria/RomeroZombi.glb"),
 preload("res://noche/infectados/romeria/RomeraZombi.glb")]
const VESTUARIO={
 2:preload("res://noche/infectados/romeria/RomeroZombiVerde.png"),
 6:preload("res://noche/infectados/romeria/RomeroZombiBordado.png"),
 7:preload("res://noche/infectados/romeria/RomeraZombiTurquesa.png"),
 8:preload("res://noche/infectados/romeria/RomeraZombiManton.png")}
var modelo
var huesos:Skeleton3D
var player:AnimationPlayer
var indices={}
var estado_previo=-1
var caido=false
var sombra:MeshInstance3D
var vuelco=1.
var contacto_previo=false

# Como los sprites, el tejido conserva un mínimo de luz. Sigue recibiendo
# iluminación de farolas, oclusión de muros y la niebla del escenario.
static func vestir(actor,atlas=null):
 var skin=actor.get_node("Skeleton3D").get_child(0)
 skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=skin.mesh.surface_get_material(0).duplicate()
 if atlas:mat.albedo_texture=atlas
 mat.emission_enabled=true
 mat.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
 mat.emission_texture=mat.albedo_texture
 mat.emission=Color(.98,.94,.9)
 mat.emission_energy_multiplier=1.1
 skin.material_override=mat

func preparar(e,g):
 var modelos=ROMEROS if e.mordisco.romero else MODELOS
 modelo=modelos[int(e.mordisco.mujer)].instantiate()
 add_child(modelo)
 huesos=modelo.get_node("Skeleton3D")
 for i in huesos.get_bone_count():indices[huesos.get_bone_name(i)]=i
 player=modelo.get_node("AnimationPlayer")
 player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 vestir(modelo,VESTUARIO.get(e.k))
 sombra=MeshInstance3D.new()
 sombra.mesh=g.sprites[0][1].mesh
 sombra.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 sombra.position.y=.045
 sombra.scale=Vector3(.76,1.,.51)
 add_child(sombra)

func pose(bone,x,y,z,weight):
 var idx=indices[bone]
 var q=Quaternion.from_euler(Vector3(x,y,z)*(PI/180.))
 huesos.set_bone_pose_rotation(idx,huesos.get_bone_pose_rotation(idx).slerp(q,weight))

func animar_base(clip,segundos):
 if player.current_animation!=clip:player.play(clip)
 player.seek(fposmod(segundos,player.current_animation_length),true)

func caer(e,g,fin=false):
 if caido:return
 visible=true
 var u=1. if fin else clampf(1.-e.dead/.66,0.,1.)
 if estado_previo!=-2:
  estado_previo=-2
  # Si hay una pared justo detrás, cae de frente.
  if g.district.blocked(e.p-e.mordisco.rumbo*.88,.24):vuelco=-1.
 animar_base("Acecho",0.)
 var t=smoothstep(.04,.91,u)
 pose("Columna",0,0,0,t)
 pose("Pecho",0,0,0,t)
 pose("Cabeza",0,18,0,t)
 for sign_ in [1,-1]:
  var side="I" if sign_==1 else "D"
  pose("Brazo"+side,-4,0,23*sign_,t)
  pose("Antebrazo"+side,-13,0,-12*sign_,t)
  pose("Muslo"+side,-6,0,4*sign_,t)
  pose("Pierna"+side,7,0,0,t)
 modelo.rotation.x=-vuelco*t*PI*.5
 modelo.position=Vector3(0,.154*t+.08*sin(PI*t),.78*vuelco*t)
 sombra.scale=Vector3(.85,1.,1.86)
 caido=u>=1.

# Zancada más larga que al caminar. El avance real sincroniza pies y brazos.
func correr(fase):
 var paso=fase*.58
 animar_base("Paso",paso*1.42/TAU)
 pose("Columna",17,0,0,.84)
 pose("Pecho",8,12*sin(paso),2,.9)
 pose("Cabeza",-26,0,-6,.76)
 for s in [1,-1]:
  var side="I" if s==1 else "D"
  var zancada=s*sin(paso)
  pose("Muslo"+side,-11-40*zancada,0,2*s,.92)
  pose("Pierna"+side,12+56*maxf(0.,s*cos(paso)),0,0,.82)
  pose("Brazo"+side,-38+40*zancada,0,-s*15,.9)
  pose("Antebrazo"+side,-47-17*zancada,-s*9,0,.89)

func actualizar(g,e):
 position=e.p
 var a=e.mordisco
 rotation.y=atan2(a.rumbo.x,a.rumbo.z)
 visible=e.life<=0 or position.distance_squared_to(g.pos)<26.*26.
 if not visible:return
 if e.life<=0:
  caer(e,g)
  return
 if estado_previo!=a.estado:
  if a.estado==Ataque.RECUPERAR:contacto_previo=estado_previo==Ataque.MORDISCO
  if a.estado==Ataque.AVISO and not g.muted:g.audio("grito",-14.,.68 if a.mujer else .54)
  if a.estado==Ataque.MORDISCO and not g.muted:g.audio("impacto",-10.,.76)
  estado_previo=a.estado
 if e.stride>.001 and a.estado==Ataque.LIBRE:
  if a.corriendo:correr(e.phase)
  else:animar_base("Paso",e.phase*1.42/TAU)
 else:
  animar_base("Acecho",g.sim.timer+e.id*.41)
 var u=a.fraccion()
 var reach=0.
 var bite=0.
 var pull=0.
 match a.estado:
  Ataque.AVISO:
   reach=smoothstep(0.,1.,u)
   pull=reach
  Ataque.EMBESTIDA:
   reach=1.
   pull=1.-smoothstep(0.,.55,u)
  Ataque.AGARRE:
   reach=1.
   bite=smoothstep(.12,1.,u)
  Ataque.MORDISCO:
   reach=1.
   bite=1.-.25*u
  Ataque.RECUPERAR:
   reach=1.-smoothstep(0.,.64,u)
   bite=.75*(1.-smoothstep(0.,.26,u)) if contacto_previo else 0.
  Ataque.HERIDO:
   var recoil=sin(PI*sqrt(u))
   pose("Pecho",-22,13,5,recoil)
   pose("Cabeza",-26,-15,-4,recoil)
 # Mantén la cabeza fuera del plano de recorte si el jugador avanza.
 modelo.position.z=bite*clampf(g.pos.distance_to(e.p)-.74,-.22,.12)
 if reach<=0.:return
 pose("Columna",16-19*pull+7*bite,0,0,reach)
 pose("Pecho",10-10*pull+6*bite,0,2*bite,reach)
 pose("Cuello",4+13*bite,0,0,reach)
 pose("Cabeza",-24-6*pull,-12*bite,-17*bite,reach)
 for s in [1,-1]:
  var side="I" if s==1 else "D"
  pose("Brazo"+side,-104+14*pull-9*bite+s*5,s*7,-s*(20+8*bite),reach)
  pose("Antebrazo"+side,-14-21*pull,-s*10,-s*22,reach)
  pose("Mano"+side,20,0,-12*s,reach)
