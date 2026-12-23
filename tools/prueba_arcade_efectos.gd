extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func foto(g,tag):
 if DisplayServer.get_name()=="headless":return
 g.arcade_hud.mostrar_fps=false
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-efectos-"+tag+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var r=d.resaca;var fx=r.graficos
 var tex=load(fx.TEX)
 check(tex is Texture2D and tex.get_size()==Vector2(1568,896),"28 recortes nativos, siete columnas y cuatro filas")
 check(fx.lote!=null and fx.lote.multimesh.instance_count==18 and fx.activos.is_empty(),"Un lote de 18 quads reciclables")
 var posiciones=d.puntos.filter(func(q):return q.distance_to(p.p)<8. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 if posiciones.is_empty():check(false,"Punto real visible");quit(1);return
 var at:Vector3=posiciones[0]
 sim.enemies.clear();sim.add_enemy(at,0)
 var e=sim.enemies.back();e.life=100.
 var delta:Vector3=e.p-p.p
 p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
 g.yaw=p.dir.x;g.pitch=p.dir.y
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
 sim.shoot(p,front,right)
 check(e.life<100. and fx.activos.size()==1 and fx.activos[0].tipo==fx.IMPACTO,"Impacto real de pistola reproduce destello y chispas")
 fx.actualizar(.11);fx.render(p)
 check(fx.cuadro(fx.IMPACTO,.02)==0 and fx.cuadro(fx.IMPACTO,.11)>=21,"Destello y chispas proceden de las filas correctas")
 await foto(g,"impacto")
 fx.limpiar()
 r.pulso(sim,d,p,at,4.,115.,Color.ORANGE)
 check(e.life<=0. and fx.activos.size()==1 and fx.activos[0].tipo==fx.EXPLOSION,"Pulso real conserva daño y añade explosión visual")
 fx.actualizar(.3);fx.render(p)
 check(fx.cuadro(fx.EXPLOSION,.3) in range(14,21),"Secuencia de explosión original")
 await foto(g,"explosion")
 fx.actualizar(.46);fx.render(p)
 check(fx.cuadro(fx.EXPLOSION,.76) in range(11,14),"Cola de humo original")
 await foto(g,"humo")
 fx.actualizar(.5);fx.render(p)
 check(fx.activos.is_empty() and fx.lote.multimesh.visible_instance_count==0,"Los efectos caducan sin dejar restos")
 for i in 100:r.chispa(p.p+Vector3.UP)
 fx.render(p)
 check(fx.activos.size()==18 and fx.lote.multimesh.visible_instance_count==18,"Presupuesto estricto ante una ráfaga")
 r.pulso(sim,d,p,at,4.,115.,Color.ORANGE)
 check(fx.activos.size()==18 and fx.activos.any(func(f):return f.tipo==fx.EXPLOSION),"Recicla chispas para mantener visible la explosión")
 check(g.entrar_iglesia_arcade() and fx.activos.is_empty(),"Transición a San Miguel limpia los gráficos anteriores")
 g.prepare()
 check(g.sim.arcade.resaca.graficos.activos.is_empty(),"Reinicio sin efectos acumulados")
 print("ARCADE EFECTOS · ",errores," fallos");quit(errores)
