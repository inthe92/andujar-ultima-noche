extends SceneTree
# godot --headless --script res://tools/prueba_marcadores.gd -- --centro --solo --historia
var fallos=0
func comprobar(ok:bool,detalle:String):
 if not ok:
  fallos+=1
  push_error(detalle)
func _initialize():run.call_deferred()
func run():
 var juego=load("res://noche/centro.tscn").instantiate()
 root.add_child(juego)
 juego.set_process(false)
 juego.set_physics_process(false)
 juego.automatic=true
 juego.muted=true
 juego.begin()
 var sim=juego.sim
 var m=sim.rescue
 if m==null:
  push_error("Falta --historia")
  quit(2)
  return
 var uno=m.marcadores(sim,0)
 var resto=m.marcadores(sim,1)
 comprobar(uno.is_empty() and not resto.is_empty(),"Prólogo desactivado; puestos de primer testimonio conservados")
 print("Puestos activos de testimonio: ",resto.size())
 comprobar(sim.enemies.is_empty(),"Las vistas de edición no generan enemigos al iniciar")
 for punto in uno+resto:
  comprobar(punto.get_child_count(true)==0,"Sin malla de previsualización en ejecución: "+str(punto.name))
  var modelo=load(punto.modelo_ruta()) as PackedScene
  comprobar(modelo!=null,"Modelo de previsualización disponible "+str(punto.name))
 var prologo=juego.get_node("Centro/Enemigos/Prologo/PrimerAgenteOllerias")
 comprobar(not prologo.habilitado and not prologo.ver_modelo,"Puesto del prólogo eliminado de la partida y de la vista")
 m.primer_encuentro(sim)
 comprobar(sim.enemies.is_empty(),"El evento no genera infectados")
 prologo.habilitado=true # sólo fixture de editor en la prueba
 var pos_anterior=m.nearby(sim.level,prologo.origen(juego))
 m.primer_encuentro(sim)
 comprobar(sim.enemies.size()==1 and sim.enemies[0].home.is_equal_approx(pos_anterior),"Primer encuentro conserva la posición original")
 prologo.habilitado=false
 comprobar(m.marcadores(sim,0).is_empty(),"Desactivar desde el inspector elimina el puesto")
 prologo.habilitado=true
 # Vínculo a un coche: se puede mover el marcador sin mover el vehículo.
 var asociado=resto[0]
 var origen=asociado.origen(juego)
 asociado.position+=Vector3(2,0,0)
 comprobar(asociado.origen(juego).is_equal_approx(origen+Vector3(2,0,0)),"El desplazamiento del marcador modifica su ancla")
 asociado.position-=Vector3(2,0,0)
 var elegir=sim.level.reachable.filter(func(a):return not sim.level.blocked(a,.76) and a.distance_to(sim.players[1].p)>25. and a.distance_to(pos_anterior)>12.)
 comprobar(not elegir.is_empty(),"Hay un punto transitable alternativo")
 if not elegir.is_empty():
  prologo.global_position=elegir[0]
  prologo.colocacion=1
  prologo.orientar_al_aparecer=true
  prologo.rotation.y=PI/2.
  var antes=sim.enemies.size()
  m.crear_desde_marcador(sim,prologo,[],0.)
  comprobar(sim.enemies.size()==antes+1,"Se genera exactamente un enemigo nuevo")
  comprobar(sim.enemies.back().home.is_equal_approx(elegir[0]),"Se respeta la posición nueva")
  comprobar(sim.enemies.back().mordisco.rumbo.is_equal_approx(Vector3.RIGHT),"Se respeta la orientación inicial")
 print("MARCADORES · fallos ",fallos)
 quit(0 if fallos==0 else 1)
