extends SceneTree
# --script tools/prueba_cuerpos.gd -- --centro --solo --historia
var fallos=0

func comprobar(ok,texto):
 if not ok:
  fallos+=1
  push_error(texto)

func _initialize():run.call_deferred()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.begin()
 var s=g.sim
 var p=s.players[1]
 var m=s.rescue
 var v=g.story_view
 var dt=1./60.
 p.p=m.targets[0]
 m.advance(s,.1)
 v.advance(g,dt)
 if v.cuerpos.size()!=1:
  push_error("No aparece el agente de Ollerías")
  quit(1)
  return
 var cuerpo=v.cuerpos[0]
 var inicial=cuerpo.raiz.global_transform
 var arma=v.hallazgo.get_node("Pistola").global_position
 p.v=Vector3.RIGHT*2.
 p.p=inicial.origin
 g.map=true
 v.advance(g,.08)
 g.map=false
 comprobar(not cuerpo.activo,"El mapa debe pausar la reacción")
 for i in 64:
  p.p=inicial.origin+Vector3(-.9+2.*dt*i,0,.28)
  v.advance(g,dt)
 var distancia=cuerpo.raiz.global_position.distance_to(inicial.origin)
 comprobar(distancia>.05 and distancia<.8,"Desplazamiento del cuerpo")
 comprobar(cuerpo.partes.any(func(a):return absf(a.angulo)>.01),"Faltan giros de extremidades")
 comprobar(arma==v.hallazgo.get_node("Pistola").global_position,"El arma debe seguir en su sitio")
 p.v=Vector3.ZERO
 for i in 150:v.advance(g,dt)
 comprobar(not cuerpo.activo,"Reposo al terminar")
 var final=cuerpo.raiz.global_transform
 p.p+=Vector3.RIGHT*6.
 p.v=Vector3.RIGHT
 v.advance(g,dt)
 comprobar(final==cuerpo.raiz.global_transform,"Movimiento a distancia")
 print("Agente desplazado ",distancia," m. Articulaciones ",cuerpo.partes.size())
 for k in [0,4,5,9,s.Clan.BIRD]:
  m.infectado(s,Vector3(32,0,-45),k)
 v.advance(g,dt)
 comprobar(v.cuerpos.size()==1,"Un enemigo vivo pasó a ser cadáver")
 for e in s.enemies:
  e.life=0
  e.dead=0.
 v.advance(g,dt)
 comprobar(v.cuerpos.size()==5,"Deben responder cuatro humanoides y el agente")
 for c in v.cuerpos.slice(1):
  comprobar(c.partes.size()>=8,"Faltan huesos en "+str(c.raiz))
  p.v=Vector3.ZERO
  for i in 90:c.avanzar(p,g.district,dt)
  comprobar(not c.activo,"Rebote sin fin")
  p.v=Vector3.RIGHT
  p.p=c.raiz.global_position+Vector3(.1,0,0)
  c.avanzar(p,g.district,dt)
  comprobar(c.activo,"Sin respuesta al contacto")
 v.limpiar_agentes()
 comprobar(v.cuerpos.is_empty() and cuerpo.raiz.global_transform.is_equal_approx(inicial),"Reinicio del prólogo")
 print("CUERPOS · fallos ",fallos)
 quit(1 if fallos else 0)
