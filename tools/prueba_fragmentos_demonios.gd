extends SceneTree
const Impactos=preload("res://noche/impactos.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var car=g.carnage
 check(car.arcade_ligero and car.fragmentos!=null and car.fragmentos.get_size()==Vector2(768,576),"Un atlas propio con presupuesto de 1.69MiB RGBA")
 var atlas=car.fragmentos.get_image()
 if atlas:
  check(atlas.get_region(Rect2i(0,0,192,192)).get_used_rect().size==Vector2i.ZERO and atlas.get_region(Rect2i(0,384,192,192)).get_used_rect().size==Vector2i.ZERO,"Celdas de cabeza separada y salpicadura omitidas")
 var p:Vector3=g.pos+Vector3(1.,0.,1.)
 var e={"id":70001,"k":0,"p":p,"brutal":"cofrade_maza","brutal_altura":2.84,"life":100.,"flash":.12,"death":0,"golpes":1}
 car.impact(g,e,p)
 check(car.pieces.size()==1 and car.pieces[0].celda==car.CHISPA and car.pieces[0].node.texture==car.fragmentos,"Golpe reproduce chispa original, no spray de sangre")
 car.impact(g,e,p)
 check(car.pieces.size()==1,"Mismo impacto no duplica el efecto")
 e.life=0.;e.death=2;e.arcade_muerte_registrada=true
 car.impact(g,e,p)
 var n=car.pieces.size()
 check(n>1 and car.remains.is_empty() and car.pieces.all(func(b):return b.fx_arcade and b.celda not in [0,8]),"Derrota añade fragmentos/brasas fugaces, sin mancha ni duplicar cadáver")
 car.impact(g,e,p)
 check(car.pieces.size()==n,"Misma derrota sólo una vez")
 for i in 200:
  var x={"id":71000+i,"k":0,"life":0.,"death":2,"flash":.1,"brutal":"cofrade_maza"}
  car.impact(g,x,p)
 check(car.pieces.size()==48 and car.remains.is_empty(),"200 bajas: respeta 48 partículas en escritorio")
 car.movil_ligero=true
 for i in 200:
  var x={"id":72000+i,"k":0,"life":0.,"death":2,"flash":.1,"brutal":"nazareno_fuego"}
  car.impact(g,x,p)
 check(car.pieces.size()==24 and car.remains.is_empty(),"200 bajas: recorta pool a 24 en móvil")
 for i in 20:car.advance(.1,g)
 check(car.pieces.all(func(b):return not b.node.visible and b.life<=0.),"Todos los nuevos fragmentos desaparecen antes de 2 s; ceniza ajena intacta")
 car.reset()
 check(car.seen.is_empty() and car.pieces.size()==24,"Reinicio reutiliza pool sin rastros anteriores")
 # El componente de Historia conserva su textura procedural y no carga atlas.
 var historia=Impactos.new();root.add_child(historia)
 check(historia.fragmentos==null and historia.drops.size()==4 and historia.pool!=null,"Historia conserva el efecto anterior y no carga el atlas Arcade")
 historia.queue_free();g.queue_free();await process_frame
 print("ARCADE FRAGMENTOS · ",errores," fallos");quit(errores)
