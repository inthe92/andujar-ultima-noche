@tool
extends Node3D
# El policía de Ollerías utiliza la misma malla y huesos que las patrullas.
# Misma malla y huesos durante la espera sentada y el levantamiento.
const POSTURA={
 "Pecho":Vector3(-26,0,0), "Cabeza":Vector3(-12,49,-7),
 "BrazoD":Vector3(-15,30,-10), "AntebrazoD":Vector3(57,-4,0),
 "BrazoI":Vector3(27,12,8), "AntebrazoI":Vector3(61,17,8),
 "MusloD":Vector3(25,0,-7), "PiernaD":Vector3(-19,0,0), "PieD":Vector3(13,-18,0),
 "MusloI":Vector3(-9,0,7), "PiernaI":Vector3(-19,0,0), "PieI":Vector3(8,13,0)}
@onready var huesos:Skeleton3D=$Modelo/Skeleton3D
var inicial:Transform3D

func _ready():
 inicial=transform
 reposar()
 if not Engine.is_editor_hint():
  preload("res://noche/infectados/agente_3d.gd").iluminar(huesos.get_child(0),null,1.3)

func reposar():
 transform=inicial
 huesos.reset_bone_poses()
 pose_levantarse(huesos,0.)
 show()

static func aplicar(esqueleto:Skeleton3D,peso:float):
 for nombre in POSTURA:
  var indice=esqueleto.find_bone(nombre)
  esqueleto.set_bone_pose_rotation(indice,Quaternion.IDENTITY.slerp(Quaternion.from_euler(POSTURA[nombre]*(PI/180.)),peso))
 # Relajar el cuello hacia atrás y apoyar la nuca.
 var cabeza=esqueleto.find_bone("Cabeza")
 esqueleto.set_bone_pose_position(cabeza,esqueleto.get_bone_rest(cabeza).origin-Vector3.BACK*.077*peso)


# La pelvis sigue tres fases: sentada contra el coche, apoyo sobre los
# pies y extensión de rodillas. IK de piernas mantiene botas en el suelo.
static func pose_levantarse(sk:Skeleton3D,u:float):
 u=clampf(u,0.,1.)
 var cabeza=smoothstep(.02,.23,u)
 var preparar=smoothstep(.14,.46,u)
 var subir=smoothstep(.43,.91,u)
 var final=smoothstep(.88,1.,u)
 var indices={}
 for i in sk.get_bone_count():indices[sk.get_bone_name(i)]=i
 sk.reset_bone_poses()
 var centro=sk.get_bone_rest(indices.Pelvis).origin
 var pelvis=centro+Vector3(0.,lerpf(-.84,-.056,subir),lerpf(-.54,-.10,preparar)+.10*subir)
 var giro=Quaternion.from_euler(Vector3(0.,0.,.04*(1.-subir)))
 sk.set_bone_pose_position(indices.Pelvis,pelvis)
 sk.set_bone_pose_rotation(indices.Pelvis,giro)
 # Resolver las dos piernas; la rodilla busca arriba cuando está sentado
 # y delante al erguirse, para no atravesar el suelo durante la transición.
 for i in 2:
  var lado="D" if i==0 else "I"
  var signo=-1. if i==0 else 1.
  var muslo=indices["Muslo"+lado]
  var rodilla=indices["Pierna"+lado]
  var pie=indices["Pie"+lado]
  var cadera=sk.get_bone_rest(muslo).origin
  var femur=sk.get_bone_rest(rodilla).origin
  var tibia=sk.get_bone_rest(pie).origin
  var tobillo=Vector3(centro.x+.139*signo,.143 if i==0 else .113,centro.z+lerpf(.18+.16*i,-.08*signo,preparar))
  var hacia=tobillo-pelvis-giro*cadera
  var d=clampf(hacia.length(),.27,femur.length()+tibia.length()-.001)
  var eje=hacia.normalized()
  var delante=Vector3.UP.lerp(Vector3.BACK,subir).slide(eje).normalized()
  if delante.length_squared()<.001:delante=Vector3.BACK.slide(eje).normalized()
  var a=(femur.length_squared()-tibia.length_squared()+d*d)/(2.*d)
  var medio=eje*a+delante*sqrt(maxf(0.,femur.length_squared()-a*a))
  var q1=Quaternion(femur.normalized(),medio.normalized())
  var q2=Quaternion(tibia.normalized(),(eje*d-medio).normalized())
  sk.set_bone_pose_rotation(muslo,giro.inverse()*q1)
  sk.set_bone_pose_rotation(rodilla,q1.inverse()*q2)
  sk.set_bone_pose_rotation(pie,q2.inverse()*Quaternion(Vector3.RIGHT,-.31 if i==1 else 0.))
 var inclinacion=lerpf(-24.,35.,preparar)*(1.-subir)
 sk.set_bone_pose_rotation(indices.Pecho,Quaternion.from_euler(Vector3(deg_to_rad(inclinacion),0.,deg_to_rad(-4.*(1.-subir)))))
 sk.set_bone_pose_rotation(indices.Cabeza,Quaternion.from_euler(Vector3(deg_to_rad(48.*(1.-cabeza)-18.*preparar*(1.-subir)),deg_to_rad(14.*(1.-cabeza)),deg_to_rad(-12.*(1.-cabeza)+7.*final))))
 for i in 2:
  var lado="D" if i==0 else "I"
  var signo=-1. if i==0 else 1.
  var apoyo=sin(PI*preparar)*(1.-subir)
  var brazo=Vector3(-10.*(1.-subir)+17.*apoyo,-signo*9.*apoyo,-signo*(32. if i==0 else 20.))
  var codo=Vector3(-21.*(1.-subir)-30.*apoyo,0.,signo*8.)
  sk.set_bone_pose_rotation(indices["Brazo"+lado],Quaternion.from_euler(brazo*PI/180.))
  sk.set_bone_pose_rotation(indices["Antebrazo"+lado],Quaternion.from_euler(codo*PI/180.))
