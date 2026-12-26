extends SceneTree
# El Fogonero, jefe del final de La Subida. VERT=1, en vertical.
var g
func _initialize():run.call_deferred()
func foto(n:String,yaw:float,pitch:float):
 RenderingServer.render_loop_enabled=true
 var p=g.sim.players[1];p.dir=Vector2(yaw,pitch);g.pos_previa=p.p;g.pos=p.p;g.yaw=yaw;g.pitch=pitch
 g.alto_previo=g.weapon.get("arcade_eye",1.48)+g.rise
 for i in 8:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/fogonero%s-%s.png"%[OS.get_environment("SUF"),n]);RenderingServer.render_loop_enabled=false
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
 var S:float=l.largo-24.;d.ronda=4;c.lava_s=S-40.;d.pausa=999.;d.infierno.pausa=999.
 var jefe=func(lejos:float,fase:int):
  for o in g.orbs:o.hide()
  sim.enemies.clear();sim.bolts.clear();d.leyendas.limpiar();ponte.call(S,0.);d.sacar_leyenda(sim,p,l.en(l.sitio(S+lejos,0.)),"fogonero");d.aviso=0.
  var e=d.leyendas.jefes[0];e.p=l.en(l.sitio(S+lejos,0.));e.delay=99.;e.jefe_fase=fase;e.ley.fase=fase;e.brutal_rumbo=((p.p-e.p)*Vector3(1,0,1)).normalized();d.pentagramas.limpiar() if d.pentagramas.has_method("limpiar") else null;return e
 var solo:String=OS.get_environment("SOLO")
 for f in [["a",7.5,0,"",0],["b",7.5,2,"",0],["c",11.,0,"gancho",50],["d",11.,0,"gancho",58],["k",11.,0,"gancho",82],["e",7.,0,"horno",45],["f",7.,0,"horno",80],["g",7.,1,"aliento",100],["h",6.,0,"mazazo",66],["i",6.,0,"latigo",56],["j",11.,1,"carrera",48]]:
  if solo!="" and f[0] not in solo:continue
  var e=jefe.call(f[1],f[2])
  if f[3]!="":d.leyendas.iniciar(sim,d,e,p,f[3])
  paso.call(maxi(1,f[4]));await foto(f[0],mira.call(e.p),.10)
 quit()
