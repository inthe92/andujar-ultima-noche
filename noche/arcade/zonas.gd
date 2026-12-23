extends RefCounted
# El Arcade es una ciudad abierta. Los créditos se conservan como
# estadística de la partida; no desbloquean rutas ni crean obstáculos.
var zona:=4
var creditos:=0
var nivel

func preparar(l):
 nivel=l
 liberar()

func liberar():
 nivel.arcade_limite_z=INF
 nivel.arcade_limite_perfil.clear()
 for id in nivel.nodes.get_point_ids():nivel.nodes.set_point_disabled(id,false)
 zona=4

func aplicar(d):
 liberar()
 d.refrescar_puntos(nivel)
 print("CIUDAD ABIERTA · ",d.puntos.size()," nodos alcanzables")

func final_abierto()->bool:return true
func requisito()->int:return 0
func precio()->int:return 0
func cerca(_p:Vector3)->bool:return false
func comprar(_d,_p)->bool:return false

func montar(parent:Node3D):
 # No crear portones, ni siquiera nodos invisibles.
 if parent.has_node("AccesosArcade"):parent.get_node("AccesosArcade").free()
