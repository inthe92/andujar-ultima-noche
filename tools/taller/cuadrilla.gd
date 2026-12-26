extends SceneTree
# La cuadrilla de La Subida: Tonelero, Carretero, Jabalí y el Trepador en tierra. VERT=1, en vertical.
var g
func _initialize():run.call_deferred()
func foto(n:String,yaw:float,pitch:float):
 RenderingServer.render_loop_enabled=true
 var p=g.sim.players[1];p.dir=Vector2(yaw,pitch);g.pos_previa=p.p;g.pos=p.p;g.yaw=yaw;g.pitch=pitch
 g.alto_previo=g.weapon.get("arcade_eye",1.48)+g.rise
 for i in 8:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/cuadrilla%s-%s.png"%[OS.get_environment("SUF"),n]);RenderingServer.render_loop_enabled=false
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
 var Q=d.cuadrilla;Q.vistos={"tonelero":1,"carretero":1,"jabali":1};d.aviso=0.;d.siguiente=999.;c.lava_s=4.;c.rodantes.reloj=99.
 var trae=func(q:String,s:float,lado:float):
  var e=d.nacer(sim,p,l.en(l.sitio(s,lado)),q);e.awake=true;e.delay=99.;e.municion_arcade=false;e.brutal_rumbo=((p.p-e.p)*Vector3(1,0,1)).normalized();e.salto_t=1e9
  if e.has("gremio"):e.gremio.reloj=99.
  return e
 ponte.call(26.,0.);sim.enemies.clear();d.pausa=999.
 # Los cuatro de frente.
 trae.call("tonelero",32.,-2.6);trae.call("carretero",32.,.0);trae.call("jabali",31.5,2.3);trae.call("trepador",31.,4.2);paso.call(2);await foto("1todos",l.rumbo(c.s),-.04)
 sim.enemies.clear();var t=trae.call("tonelero",32.,0.);t.charge=.5;await foto("2alza",mira.call(t.p),.02)
 t.charge=0.;t.release=.3;Q.tirar(sim,d,t,p);for i in 12:c.rodantes.mover(sim,d,p,c.rodantes.vivos[0],1./60.)
 await foto("3lanza",mira.call(t.p),.05);c.rodantes.vivos.clear();sim.enemies.clear()
 var k=trae.call("carretero",31.,-1.2);k.gremio.tapa=9.;k.pose_ley="CUBRE";var m=trae.call("carretero",31.,1.8);m.pose_ley="";m.charge=.5;await foto("4rueda",l.rumbo(c.s),-.03)
 k.pose_ley="ROMPE";m.charge=0.;m.gremio.rueda=0.;m.release=.25;await foto("5rota",l.rumbo(c.s),-.03);sim.enemies.clear()
 var j=trae.call("jabali",33.,-4.);j.gremio.reloj=0.;paso.call(36);await foto("6escarba",mira.call(j.p),-.10)
 paso.call(24);await foto("7corre",mira.call(j.p),-.10)
 sim.enemies.clear();var v=trae.call("jabali",33.,-3.);v.brutal_rumbo=l.en(l.sitio(33.,3.))-v.p;v.brutal_rumbo=v.brutal_rumbo.normalized();v.stride=.1;v.phase=.5;var w=trae.call("tonelero",32.,2.);Q.crecer(w);await foto("8lado",l.rumbo(c.s),-.06)
 quit()
