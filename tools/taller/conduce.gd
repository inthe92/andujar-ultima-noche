extends SceneTree
# Piloto automático de La Subida. SEG=segundos, HUMANO=1 conduce torpe, FOTOS=1 saca dos capturas.
var g
var n:=0
func _initialize():run.call_deferred()
func foto():
 RenderingServer.render_loop_enabled=true
 g.pos_previa=g.sim.players[1].p;g.pos=g.sim.players[1].p;g.yaw=g.sim.players[1].dir.x;g.pitch=g.sim.players[1].dir.y
 for i in 14:g._process(1./30.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/conduce%s-%d.png"%[OS.get_environment("SUF"),n]);n+=1
 RenderingServer.render_loop_enabled=false
func run():
 var fotos=OS.get_environment("FOTOS")!=""
 if fotos:RenderingServer.render_loop_enabled=false
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.carreta
 var ult=-1.;var dir=Vector2(l.rumbo(6.),-.05);var maxv=0;var roto=0;var antes=false;var max_b=0
 for i in 60*int(OS.get_environment("SEG") if OS.has_environment("SEG") else "330"):
  var axes=Vector2.ZERO;var fuego=false;var mejor=26.;var quien=null;var meta=l.rumbo(c.s+3.)
  for e in sim.enemies:
   if e.life<=0:continue
   var r=e.p.distance_to(p.p)
   if r<mejor:mejor=r;quien=e
  if quien:var v=quien.p-c.boca(c.dir);meta=atan2(v.x,-v.z);fuego=true
  var torpe:bool=OS.get_environment("HUMANO")!=""
  if torpe:meta+=.13*sin(sim.timer*1.9)+.07*sin(sim.timer*4.7);fuego=fuego and fmod(sim.timer,3.)<1.9
  dir.x=lerp_angle(dir.x,meta,.035 if torpe else .09)
  if not c.mando.activo:
   var h=c.centro-p.p;h.y=0.
   if h.length()>.6:h=h.normalized();var f=Vector3(sin(dir.x),0,-cos(dir.x));var r=Vector3(cos(dir.x),0,sin(dir.x));axes=Vector2(h.dot(r),-h.dot(f))
  else:axes=Vector2(sin(sim.timer*.7),-.6 if mejor>9. else (.6 if mejor<5. else 0.))
  var jefe=d.jefe(sim)
  if jefe!=null and d.acciones.es_rematable(jefe) and c.mando.activo:axes=Vector2(clampf(l.de(jefe.p).y-c.mando.lado,-1.,1.),-1.)
  sim.step({1:{"axes":axes,"dir":dir,"fire":fuego,"jump":false,"fast":false,"gun":0,"reload":p.mag<=0}},1./60.)
  if d.bendiciones.mejora.lista(d.bendiciones):d.bendiciones.oferta.clear();d.bendiciones.extra=0;d.bendiciones.ganadas=0
  maxv=maxi(maxv,d.vivos(sim));max_b=maxi(max_b,c.bolas.size())
  if c.rota and not antes:roto+=1
  antes=c.rota
  if fotos and i in [760,1500]:await foto()
  if fotos and i>1500:break
  if sim.timer-ult>=12.:
   var J=d.jefe(sim)
   if J!=null:print("   jefe ",J.get("brutal",""),"/",J.get("leyenda","")," vida ",J.life," fase ",J.get("jefe_fase",0)," aturdido ",J.get("jefe_stun",0.)," a ",J.p.distance_to(p.p)," sd ",l.de(J.p)," alto ",J.p.y-l.cota(J.p.x,J.p.z)," flota ",J.get("brutal_flota",0.)," carril ",J.has("carril")," rematable ",d.acciones.es_rematable(J)," golpes ",c.golpeadas)
   ult=sim.timer;print("%3d s · ola %d quedan %d vivos %d · s %.1f lava %.1f · carreta %d%s · hp %d bajas %d · bolas %d · conduce %s · rivales %d tiradas %d te dan %d"%[sim.timer,d.ronda,d.restantes(sim),d.vivos(sim),c.s,c.lava_s,c.vida," ROTA" if c.rota else "",p.hp,p.kills,c.bolas.size(),c.mando.activo,c.rivales.vivas(sim).size(),c.rivales.tiradas,c.rivales.embestidas])
  if sim.finished or p.hp<=0:break
 print("FIN victoria ",d.victoria," hp ",p.hp," perdida ",c.perdida," a los ",int(sim.timer)," s · más vivos ",maxv," · más bolas ",max_b," · averías ",roto)
 quit()
