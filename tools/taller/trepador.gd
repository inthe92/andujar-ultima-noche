extends SceneTree
# El Trepador, en el muro de La Subida y en el pretil del Puente. VERT=1, en vertical.
var g
func _initialize():run.call_deferred()
func foto(n:String,yaw:float,pitch:float):
 RenderingServer.render_loop_enabled=true
 var p=g.sim.players[1];p.dir=Vector2(yaw,pitch);g.pos_previa=p.p;g.pos=p.p;g.yaw=yaw;g.pitch=pitch
 g.alto_previo=g.weapon.get("arcade_eye",1.48)+g.rise
 for i in 8:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/trepa%s-%s.png"%[OS.get_environment("SUF"),n]);RenderingServer.render_loop_enabled=false
func run():
 if OS.get_environment("VERT")!="":root.size=Vector2i(720,1280)
 RenderingServer.render_loop_enabled=false
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.cuesta;var R=c.rivales
 var ponte=func(s:float,lado:float):p.p=l.en(l.sitio(s,lado));p.v=Vector3.ZERO
 var paso=func(n:int):
  for i in n:
   p.safe=9.;p.hp=100;sim.step({1:{"axes":Vector2.ZERO,"dir":p.dir,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}},1./60.)
 var mira=func(at:Vector3)->float:return atan2(at.x-p.p.x,-(at.z-p.p.z))
 d.ronda=1;d.pendientes=30;R.ola=1;R.quedan=0;paso.call(4)
 # El Trepador: las cinco poses del muro a la vez, el salto y el zarpazo.
 var T=d.caldera.trepador;T.visto=true;sim.enemies.clear();d.aviso=0.;d.siguiente=999.;ponte.call(24.,2.);c.lava_s=4.
 var muros:Array=T.sitios(l,25.,52.);var k:=0
 for m in muros:
  if k>4:break
  var t=d.nacer(sim,p,m.a,"trepador",m);var u:=0.
  for i in k:u+=T.TIEMPOS[i]
  t.brote.t0-=u+.12;k+=1
 paso.call(1);await foto("11trepa",mira.call(sim.enemies[2].p),-.03)
 var cerca=sim.enemies[1];ponte.call(l.de(cerca.p).x-1.5,l.ancho(30.)-4.6);paso.call(1);await foto("12cerca",mira.call(cerca.p),-.10)
 cerca.brote.t0-=9.;for i in 3:paso.call(16);if i>0:await foto("13salta%d"%i,mira.call(cerca.p),.02)
 for t in sim.enemies.duplicate():
  if t!=cerca:sim.enemies.erase(t)
 while cerca.has("brote"):paso.call(1)
 await foto("14cae",mira.call(cerca.p),-.10)
 cerca.p=p.p+(cerca.p-p.p).normalized()*6.;cerca.salto_t=0.;cerca.trepa_fin=0.
 while not cerca.has("brote"):paso.call(1)
 paso.call(46);await foto("15zarpa",mira.call(cerca.p),.05)
 # Y derribado en el muro.
 sim.enemies.clear();ponte.call(l.de(muros[1].muro).x-1.5,l.ancho(30.)-4.6);var ult=d.nacer(sim,p,muros[1].a,"trepador",muros[1]);ult.brote.t0-=1.5;paso.call(1);d.resaca.dano(sim,d,p,ult,999.,4)
 paso.call(4);d.demonios.avanzar_muertes(.1,g.cam.global_position if "cam" in g else p.p,g.clock,l);await foto("16hunde",mira.call(ult.p),-.08)
 # El mayor, junto a uno corriente.
 sim.enemies.clear();ponte.call(26.,0.);T.visto_mayor=true;var uno=d.nacer(sim,p,l.en(l.sitio(32.,-1.6)),"trepador");var gran=d.nacer(sim,p,l.en(l.sitio(32.,1.4)),"trepador_mayor")
 for x in [uno,gran]:x.salto_t=1e9;x.brutal_rumbo=(p.p-x.p).normalized()
 sim.timer+=0.;await foto("18mayor",mira.call((uno.p+gran.p)*.5),-.04)
 sim.enemies.clear();var sube=d.nacer(sim,p,muros[1].a,"trepador_mayor",muros[1]);sube.brote.t0-=1.5;ponte.call(l.de(muros[1].a).x-2.,l.ancho(30.)-5.);paso.call(1);await foto("19mayor",mira.call(sube.p),.0)
 # El Puente.
 g.stop("title");g.mapas.todo_abierto=true;g.iniciar_arcade(false,"puente");sim=g.sim;d=sim.arcade;p=sim.players[1];l=sim.level;d.pausa=999.;T=d.caldera.trepador;T.visto=true
 var pre:Array=d.caldera.rio.filter(func(s):return s.has("trepa") and s.muro.z<0.);p.p=pre[pre.size()/2].a+Vector3(-3.4,0,1.8);k=0
 for m in pre:
  if m.a.distance_to(p.p)>14.:continue
  var t=d.nacer(sim,p,m.a,"trepador",m);t.brote.t0-=[1.4,.7,1.9,1.1][k%4];k+=1
 paso.call(1);await foto("17puente",mira.call(pre[pre.size()/2].muro),-.02)
 quit()
