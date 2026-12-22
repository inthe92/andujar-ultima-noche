extends SceneTree
# --headless --path . --script res://tools/prueba_puestos_historia.gd -- --centro --solo --historia
const Centro=preload("res://noche/centro.gd")
const Historia=preload("res://noche/historia.gd")
var fallos=0
func comprobar(ok:bool,mensaje:String):
 if not ok:
  fallos+=1
  push_error(mensaje)
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.begin()
 var sim=g.sim
 var m=sim.rescue
 if m==null:
  quit(2)
  return
 var carpeta=g.get_node("Centro/PersonajesHistoria")
 var level=sim.level
 for pair in [[m.VOCES,"Ines"],[m.RELOJ,"Lucia"],[m.TRUCO,"Rafael"],[m.AGENTE,"AgenteRuiz"]]:
  var at=carpeta.get_node(pair[1]).global_position
  comprobar(m.targets[pair[0]].is_equal_approx(at),"Objetivo fijo "+pair[1])
  comprobar(not level.blocked(at,.34),"Puesto libre "+pair[1])
  comprobar(level.reachable.any(func(p):return p.distance_to(at)<2.65 and level.visible(p+Vector3.UP,at+Vector3.UP)),"Interacción accesible "+pair[1])
 var player=sim.players[1]
 var path=level.nodes.get_point_path(level.nodes.get_closest_point(player.p),level.nodes.get_closest_point(m.targets[m.VOCES]))
 comprobar(not path.is_empty(),"Ruta desde inicio hasta Inés")
 comprobar(g.story_view.civilians[m.VOCES].global_position.is_equal_approx(m.targets[m.VOCES]),"Inés coincide con el puesto fijo")
 m.change(m.VOCES)
 player.owned=1
 player.p=m.targets[m.VOCES]+Vector3(0,0,1)
 comprobar(m.prompt(sim)=="Hablar","Se puede hablar con Inés")
 var coche=g.get_node("CocheRojo5")
 var original=coche.position
 # Reproducir el bloqueo anterior solamente en memoria.
 coche.position.z=-59.86074
 var bloqueado=Centro.new(g.get_node("Centro"))
 var nueva=Historia.new()
 nueva.setup(bloqueado)
 comprobar(nueva.targets[m.VOCES].is_equal_approx(m.targets[m.VOCES]),"El coche ya no mueve el NPC")
 # El diseñador puede recolocar explícitamente el marcador.
 var ines=carpeta.get_node("Ines")
 var antes=ines.position
 ines.position+=Vector3(.25,0,0)
 var movida=Historia.new()
 movida.setup(bloqueado)
 comprobar(movida.targets[m.VOCES].is_equal_approx(ines.global_position),"Se respeta la posición editada")
 ines.position=antes
 coche.position=original
 print("PUESTOS HISTORIA · fallos ",fallos," · Inés ",m.targets[m.VOCES]," · ruta ",path.size()," puntos")
 quit(0 if fallos==0 else 1)
