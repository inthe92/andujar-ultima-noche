extends SceneTree
# Pone una carreta rival en cada postura y saca capturas.
var g
func _initialize():run.call_deferred()
func foto(n:String):
 RenderingServer.render_loop_enabled=true
 g.pos_previa=g.sim.players[1].p;g.pos=g.sim.players[1].p;g.yaw=g.sim.players[1].dir.x;g.pitch=g.sim.players[1].dir.y
 for i in 14:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/rivales%s-%s.png"%[OS.get_environment("SUF"),n]);RenderingServer.render_loop_enabled=false
func run():
 if OS.get_environment("VERT")!="":root.size=Vector2i(720,1280)
 RenderingServer.render_loop_enabled=false
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.carreta;var R=c.rivales
 p.p=c.mando.puesto();p.dir=Vector2(l.rumbo(8.),-.05)
 var paso=func(n:int,ejes:Vector2,fuego:=false):
  for i in n:
   p.safe=9.;c.vida=c.VIDA;p.dir.x=l.rumbo(c.s+3.);sim.step({1:{"axes":ejes,"dir":p.dir,"fire":fuego,"jump":false,"fast":false,"gun":0,"reload":false}},1./60.)
   if d.bendiciones.mejora.lista(d.bendiciones):d.bendiciones.oferta.clear();d.bendiciones.extra=0;d.bendiciones.ganadas=0
 paso.call(200,Vector2(0,-.6));d.ronda=2;R.quedan=0;R.ola=2;paso.call(200,Vector2(0,-1))
 R.turno=0;var e=R.sacar(sim,d,p,false);var visto={};var n=0
 for i in 1500:
  if not e.has("carro") or e.life<=0:break
  paso.call(1,Vector2(0,-.7))
  var k=e.carro
  if not visto.has(k.modo):
   print("t %.1f modo %d rel %.1f d %.1f lado %.1f"%[i/60.,k.modo,k.s-c.s,k.d,c.mando.lado]);visto[k.modo]=i
  if k.modo==R.LLEGA and k.s-c.s>-1. and not visto.has("a"):visto.a=1;await foto("0llega")
  if k.modo==R.AMAGA and k.t<.25 and not visto.has("b"):visto.b=1;await foto("1avisa")
  if R.embestidas>0 and not visto.has("c"):visto.c=1;await foto("2golpe");break
 var otra=R.sacar(sim,d,p,true);otra.carro.s=c.s+11.;otra.carro.d=1.
 paso.call(150,Vector2(0,-.6));await foto("3dispara")
 # Ahora te toca a ti: apartarse y volver con fuerza.
 e.carro.lado=1.;e.carro.d=c.mando.lado+3.4;e.carro.s=c.s+1.;c.mando.vel_lado=3.6;paso.call(4,Vector2(1,-.6));print("tras golpe tuyo: modo ",e.carro.modo," vida ",e.life);await foto("4tuya")
 for i in 60:
  paso.call(1,Vector2(1,-.6))
  if not R.restos.is_empty():break
 paso.call(24,Vector2(0,-.6));print("tiradas ",R.tiradas," restos ",R.restos.size()," vida ",e.life);await foto("5barranco")
 otra.life=1;d.resaca.dano(sim,d,p,otra,50.);paso.call(22,Vector2(0,-.4));await foto("6rota")
 quit()
