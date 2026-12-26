extends SceneTree
# La Subida, a pie: aviso de la carreta, barricada, paso abierto, lava detrás y brinco. VERT=1, en vertical.
var g
func _initialize():run.call_deferred()
func foto(n:String,yaw:float,pitch:float):
 RenderingServer.render_loop_enabled=true
 var p=g.sim.players[1];p.dir=Vector2(yaw,pitch);g.pos_previa=p.p;g.pos=p.p;g.yaw=yaw;g.pitch=pitch
 g.alto_previo=g.weapon.get("arcade_eye",1.48)+g.rise
 for i in 8:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/cuesta%s-%s.png"%[OS.get_environment("SUF"),n]);RenderingServer.render_loop_enabled=false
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
 ponte.call(20.,0.);d.ronda=1;d.pendientes=30;d.siguiente=999.;R.ola=1;R.quedan=0;paso.call(4)
 var e=R.sacar(sim,d,p);paso.call(34);await foto("1salta",mira.call(e.p),.05)
 while e.carro.modo!=R.AMAGA:paso.call(1)
 e.carro.estilo=R.RECTA
 while not e.carro.fija:paso.call(1)
 paso.call(8);await foto("2avisa",mira.call(e.p),-.08)
 while e.carro.s-c.s>8.5:paso.call(1)
 ponte.call(c.s,-3.6);await foto("3carga",mira.call(e.p),-.04)
 # Barriles: la fila con su hueco y los del monte.
 sim.enemies.clear();d.aviso=0.;ponte.call(20.,0.);c.rodantes.visto=true;c.rodantes.echar(d,p,c.rodantes.FILA);paso.call(150);await foto("9fila",l.rumbo(c.s),-.06)
 c.rodantes.vivos.clear();c.rodantes.echar(d,p,c.rodantes.MONTE);paso.call(82);await foto("10monte",l.rumbo(c.s)-.75,-.12);c.rodantes.vivos.clear();c.rodantes.cola.clear()
 sim.enemies.clear();c.lava_s=22.;ponte.call(c.barrera-9.,0.);paso.call(2);await foto("4barricada",l.rumbo(c.s),.0)
 # Oleada limpia: revienta.
 d.superadas=1;d.pausa=9.;d.pendientes=0;paso.call(26);await foto("5abre",l.rumbo(c.s),.06)
 c.espera=0.;d.aviso=0.;c.lava_s=c.s-9.;paso.call(30);await foto("6lava",l.rumbo(c.s)+PI,-.12)
 ponte.call(c.s+9.,0.);await foto("7lava",l.rumbo(c.s)+PI+.5,-.10)
 # Demonios por encima de la barricada y desde el barranco.
 d.ronda=2;d.pausa=0.;d.pendientes=20;d.siguiente=99.;ponte.call(c.barrera-13.,1.);paso.call(80)
 for s in d.caldera.rio:
  if (s.has("seco") and s.mas>0. and absf(l.de(s.a).y)<3.) or l.de(s.a).x>c.barrera-9. and s.has("lava"):d.nacer(sim,p,s.a,"romero",s)
 for q in sim.enemies:
  if q.has("brote") and q.brote.has("seco"):q.brote.t0+=.62
 paso.call(72);await foto("8brinco",l.rumbo(c.s)+.25,.04)
 quit()
