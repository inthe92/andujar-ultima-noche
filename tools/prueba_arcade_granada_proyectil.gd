extends SceneTree
# Comprueba la granada propia a través de la entrada G, la simulación original
# y el lote que dibuja el mapa. No altera física, temporizador ni daño.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func celda(mm:MultiMesh,i:int,esperada:int)->bool:
 return DisplayServer.get_name()=="headless" or roundi(mm.get_instance_custom_data(i).r*255.)==esperada
func foto(g,archivo:String):
 if DisplayServer.get_name()=="headless":return
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 10:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/"+archivo+"-"+RenderingServer.get_current_rendering_method()+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var sim=g.sim;var d=sim.arcade;var a=d.acciones;var p=sim.players[1]
 var mm=a.lanzadas.multimesh
 check(mm.use_custom_data and mm.mesh is QuadMesh and mm.instance_count==a.MAX_GRANADAS and mm.visible_instance_count==0,"Pool original de cuatro granadas, quads con atlas")
 var m=mm.mesh.material as ShaderMaterial
 var atlas=m.get_shader_parameter("atlas") as Texture2D
 check(atlas.get_size()==Vector2(768,384) and m.get_shader_parameter("cuadricula")==Vector2(4,2),"Ocho celdas HD originales transparentes, cuadrícula 4×2")
 check(atlas.get_image().detect_alpha()!=Image.ALPHA_NONE and a.lanzadas.cast_shadow==0,"Recorte alfa y sin nuevas sombras")
 var fases=[]
 for i in 8:fases.append(a.fase_granada(1.1-(float(i)+.25)/16.))
 check(fases==[0,1,2,3,4,5,6,7],"Las ocho rotaciones auténticas recorren su secuencia")
 check(a.fase_granada(1.1-.52)==0 and a.fase_granada(.02)==1,"Secuencia cíclica por edad simulada, no TIME de shader")
 sim.enemies.clear()
 g.yaw=2.46;g.pitch=0.;p.dir=Vector2(g.yaw,g.pitch);g.arcade_hud.mostrar_fps=false
 var frente=Vector3(sin(g.yaw),0.,-cos(g.yaw));var derecha=Vector3(-frente.z,0.,frente.x)
 var cantidad=p.arcade_granadas
 var i=InputEventKey.new();i.keycode=KEY_G;i.pressed=true;g._input(i)
 check(g.acciones_pulsadas.get("grenade",false),"G solicita petardo desde entrada real")
 a.entrada(sim,d,p,g.acciones_pulsadas,.01,true,frente,derecha);g.acciones_pulsadas.clear()
 check(a.granadas.size()==1 and p.arcade_granadas==cantidad-1,"Consumo original de una unidad")
 var b=a.granadas[0]
 check(absf(float(b.t)-1.1)<.01 and b.v.is_equal_approx(frente*8.+Vector3.UP*4.),"Física y fusible originales")
 a.render(p)
 check(mm.visible_instance_count==1 and celda(mm,0,0),"Primera pose de granada desde el lanzamiento")
 if DisplayServer.get_name()!="headless":
  check(mm.get_instance_transform(0).origin.is_equal_approx(b.p),"Centro visual coincide con posición simulada b.p")
 # Avance real. Se congela exclusivamente el reloj simulado, sin shader TIME.
 a.entrada(sim,d,p,{},.18,true,frente,derecha)
 a.actualizar(sim,d,p,.18);a.render(p)
 var pose=a.fase_granada(float(b.t));var pos:Vector3=b.p;var t:float=b.t
 check(pose==2 and celda(mm,0,pose),"La granada gira a medida que avanza su tiempo de vuelo")
 await foto(g,"arcade-granada-proyectil-volando")
 for n in 12:a.render(p)
 check(b.p==pos and b.t==t and celda(mm,0,pose),"Redibujar sin avanzar simulación congela la posición y rotación")
 a.entrada(sim,d,p,{},.13,true,frente,derecha)
 a.actualizar(sim,d,p,.13);a.render(p)
 check(a.fase_granada(float(b.t))!=pose and celda(mm,0,a.fase_granada(float(b.t))),"Al reanudar, vuelve a girar")
 await foto(g,"arcade-granada-proyectil-rotacion")
 # Después de acabar la vista FPP, el proyectil real sigue en el mundo.
 a.entrada(sim,d,p,{},.20,true,frente,derecha)
 a.actualizar(sim,d,p,.20);a.render(p)
 check(p.arcade_grenade_fx<=0. and mm.visible_instance_count==1,"La granada real continúa en vuelo al regresar el arma FPP")
 await foto(g,"arcade-granada-proyectil-solo")
 # Dibujo durante la vida y desaparición con la detonación original.
 b.t=.01
 a.actualizar(sim,d,p,.02);a.render(p)
 check(a.granadas.is_empty() and mm.visible_instance_count==0,"Al detonar, desaparece la instancia; no añade escombros persistentes")
 check(mm.instance_count==4,"No crea nodos al lanzar o detonar")
 g.queue_free();await process_frame
 print("ARCADE GRANADA PROYECTIL · ",errores," fallos");quit(errores)
