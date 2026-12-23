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
 var agente=v.hallazgo.get_node("AgenteCaido")
 var inicial=agente.global_transform
 var arma=v.hallazgo.get_node("Pistola").global_position
 comprobar(v.cuerpos.is_empty() and agente.visible,"El agente sentado mantiene su apoyo")
 p.v=Vector3.RIGHT*2.
 for i in 64:
  p.p=inicial.origin+Vector3(-.9+2.*dt*i,0,.28)
  v.advance(g,dt)
 comprobar(agente.global_transform.is_equal_approx(inicial),"El agente no se desplaza del coche")
 comprobar(arma==v.hallazgo.get_node("Pistola").global_position,"El arma debe seguir en su sitio")
 for k in [0,4,5,9,s.Clan.BIRD]:
  m.infectado(s,Vector3(32,0,-45),k)
 v.advance(g,dt)
 comprobar(v.cuerpos.is_empty(),"Un enemigo vivo pasó a ser cadáver")
 for e in s.enemies:
  e.life=0
  e.dead=0.
 v.advance(g,dt)
 comprobar(v.cuerpos.size()==4,"Deben responder cuatro humanoides")
 for c in v.cuerpos:
  comprobar(c.partes.size()>=8,"Faltan huesos en "+str(c.raiz))
  p.v=Vector3.ZERO
  for i in 90:c.avanzar(p,g.district,dt)
  comprobar(not c.activo,"Rebote sin fin")
  p.v=Vector3.RIGHT
  p.p=c.punto(c.partes[0]).origin; p.p.y=c.raiz.global_position.y
  c.avanzar(p,g.district,dt)
  comprobar(c.activo,"Sin respuesta al contacto")
 v.limpiar_agentes()
 comprobar(v.cuerpos.is_empty() and agente.global_transform.is_equal_approx(inicial),"Reinicio del prólogo")
 print("CUERPOS · fallos ",fallos)
 quit(1 if fallos else 0)
