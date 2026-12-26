extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func foto(g,tag):
 if DisplayServer.get_name()=="headless":return
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-paleta-"+tag+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;await process_frame;g.begin()
 var pal=g.paleta_arcade
 check(pal.materiales.size()>10 and pal.activo,"Paleta aplicada una vez a los materiales de calles y edificios: "+str(pal.materiales.size()))
 check(pal.materiales.all(func(m):return is_equal_approx(m.get_shader_parameter("paleta_arcade"),1.)),"Uniforme activo sólo en los materiales de la partida Arcade")
 check(g.city.cam.environment==pal.ambiente and pal.ambiente.ambient_light_color.b>pal.ambiente.ambient_light_color.r and not pal.ambiente.fog_enabled and not pal.ambiente.glow_enabled,"Ambiente frío con las mismas opciones ligeras")
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<14. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP,q+Vector3.UP))
 var anchor=Vector3(-32,0,72)
 p.p=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(anchor)<a.distance_squared_to(anchor) else a,d.natal)
 var usados=[];var i=0
 for alias in dem.ESPECIES:
  if alias=="cofrade_maza" or dem.ESPECIES[alias].ola>=99 or dem.ESPECIES[alias].get("especial",false):continue
  var ancho:float=[-5.,-2.2,2.2,5.,0.][i]
  var ref=p.p+Vector3(ancho,0,8.+floori(float(i)/4.)*4.)
  var pts=d.puntos.filter(func(q):return q.distance_to(ref)<7. and q.distance_to(p.p)>5. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP) and not usados.any(func(ocupado):return ocupado.distance_squared_to(q)<4.))
  if pts.is_empty():i+=1;continue
  pts.sort_custom(func(a,v):return a.distance_squared_to(ref)<v.distance_squared_to(ref))
  var at:Vector3=pts[0];usados.append(at)
  sim.add_enemy(at,dem.ESPECIES[alias].k);var e=sim.enemies.back()
  dem.configurar(e,alias,15);e.arcade=true;e.brutal_rumbo=(p.p-e.p).normalized();e.p.y+=e.brutal_flota
  i+=1
 d.ronda=15;d.pendientes=30;d.zonas.creditos=12300
 g.arcade_hud.mostrar_fps=false;g.yaw=PI;g.pitch=0.
 var poses=sim.enemies.map(func(e):return e.p)
 var materiales=pal.materiales.size()
 pal.aplicar(false);await foto(g,"antes")
 check(pal.materiales.all(func(m):return is_equal_approx(m.get_shader_parameter("paleta_arcade"),0.)),"La comparación desactiva los uniformes sin alterar la geometría")
 pal.aplicar(true);await foto(g,"despues")
 check(sim.enemies.size()==5 and sim.enemies.map(func(e):return e.p)==poses and pal.materiales.size()==materiales,"Mismas posiciones y cantidad de enemigos/materiales, sin nodos nuevos")
 check(pal.NORMAL.r>1. and pal.NORMAL.g>1. and pal.NORMAL.b>=1.,"Tinte de enemigo propio más legible sin perder color")
 print("ARCADE PALETA · ",errores," fallos")
 quit(errores)
