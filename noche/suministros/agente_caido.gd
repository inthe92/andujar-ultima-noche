@tool
extends Node3D
# El policía de Ollerías utiliza la misma malla y huesos que las patrullas.
# El eje Z del modelo mirando al frente queda hacia arriba al tumbarlo.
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
  preload("res://noche/infectados/agente_3d.gd").iluminar(huesos.get_child(0),null,1.05)

func reposar():
 transform=inicial
 huesos.reset_bone_poses()
 aplicar(huesos,1.)

static func aplicar(esqueleto:Skeleton3D,peso:float):
 for nombre in POSTURA:
  var indice=esqueleto.find_bone(nombre)
  esqueleto.set_bone_pose_rotation(indice,Quaternion.IDENTITY.slerp(Quaternion.from_euler(POSTURA[nombre]*(PI/180.)),peso))
 # Relajar el cuello hacia atrás y apoyar la nuca.
 var cabeza=esqueleto.find_bone("Cabeza")
 esqueleto.set_bone_pose_position(cabeza,esqueleto.get_bone_rest(cabeza).origin-Vector3.BACK*.077*peso)
