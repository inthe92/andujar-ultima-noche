extends SceneTree
const F=preload("res://noche/arcade/feedback.gd")
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var f=F.new()
 var plano={"hit":0.}
 check(f.observar(plano,0.)==0,"Sin falso acierto al iniciar")
 F.registrar(plano,F.HIT);check(f.observar(plano,1.)==F.HIT and f.intensidad(1.)==1.,"Impacto confirmado")
 check(f.observar(plano,1.04)==0,"Sin repetición en cada frame")
 F.registrar(plano,F.HIT);check(f.observar(plano,1.05)==0,"Ráfagas limitan sonido")
 F.registrar(plano,F.KILL);check(f.observar(plano,1.12)==F.KILL and f.last_kind==F.KILL,"Baja visual distinta")
 check(f.intensidad(1.7)==0.,"Confirmación desaparece")
 f.observar({"hit":0.},2.);check(f.last_kind==0,"Reinicio limpia feedback")
 for tipo in [F.HIT,F.CRITICAL,F.KILL]:
  var wav=F.sonido(tipo);check(wav.get_length()>0. and wav.get_length()<.17 and wav.data.size()>100,"Sonido corto original "+str(tipo))
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 d.pausa=500.;p.safe=999.;sim.enemies.clear()
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<5. and q.distance_to(p.p)>2. and sim.level.visible(p.p+Vector3.UP,q+Vector3.UP))
 check(not vecinos.is_empty(),"Objetivo visible en escena real")
 if vecinos.is_empty():quit(1);return
 var at:Vector3=vecinos[0];sim.add_enemy(at,0);var e=sim.enemies.back()
 e.life=200.;e.arcade=true
 var front=(at-p.p).normalized();front.y=0.;front=front.normalized()
 var right=front.cross(Vector3.UP)
 p.dir=Vector2(atan2(front.x,-front.z),0.)
 sim.shoot(p,front,right)
 check(e.life<200. and p.get("arcade_confirm_seq",0)==1 and e.get("golpes",0)==1,"Impacto real registra contador")
 e.life=1.;p.cool=0.;sim.shoot(p,front,right)
 check(e.life<=0. and p.arcade_confirm_kind==F.KILL,"Baja real registra confirmación")
 g.reflect();g.update_view();check(g.feedback_arcade.last_kind==F.KILL,"Presentación consume el evento")
 check(absf(angle_difference(g.camera.rotation.y,-g.yaw))<.001,"Sin alterar yaw del jugador")
 g.queue_free();await process_frame
 print("ARCADE FEEDBACK · ",errores," fallos");quit(errores)
