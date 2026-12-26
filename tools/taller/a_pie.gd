extends SceneTree
# Piloto automático de La Subida, a pie. SEG=segundos; FOTOS=1 saca capturas de cada momento.
const Arms=preload("res://noche/armas.gd")
var g
var n:=0
var ultima:=0.
var bajas:=0
func _initialize():run.call_deferred()
func foto(que:String):
 RenderingServer.render_loop_enabled=true
 g.pos_previa=g.sim.players[1].p;g.pos=g.sim.players[1].p;g.yaw=g.sim.players[1].dir.x;g.pitch=g.sim.players[1].dir.y
 g.alto_previo=g.weapon.get("arcade_eye",1.48)+g.rise
 for i in 14:g._process(1./60.);await process_frame
 await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(OS.get_environment("CAPTURAS")+"/apie%s-%s.png"%[OS.get_environment("SUF"),que]);n+=1
 RenderingServer.render_loop_enabled=false
func run():
 var fotos=OS.get_environment("FOTOS")!=""
 if fotos:RenderingServer.render_loop_enabled=false
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.cuesta;var R=c.rivales
 var ult=-99.;var dir=Vector2(l.rumbo(6.),-.05);var maxv=0;var hechas={};var etapa=0;var quemado=0;var modos={}
 for i in 60*int(OS.get_environment("SEG") if OS.has_environment("SEG") else "400"):
  var mejor=30.;var quien=null;var meta=l.rumbo(c.s+2.);var axes=Vector2.ZERO;var fuego=false;var pasa=null
  for e in sim.enemies:
   if e.life<=0:continue
   var r=e.p.distance_to(p.p)
   if r<mejor and l.visible(p.p+Vector3.UP*1.4,e.p+Vector3.UP*.9):mejor=r;quien=e
   if e.has("carro"):
    modos[e.carro.modo]=modos.get(e.carro.modo,0)+1
    if e.carro.modo in [R.AMAGA,R.CARGA,R.MECHA]:pasa=e.carro
  if quien:var v=quien.p-p.p;meta=atan2(v.x,-v.z);dir.y=lerpf(dir.y,atan2(quien.p.y+float(quien.get("brutal_altura",1.8))*(.5 if quien.id%2 else .35)-p.p.y-1.45,Vector2(v.x,v.z).length()),.2);fuego=true
  else:dir.y=lerpf(dir.y,-.02,.1)
  # Torpe a propósito: tiembla y no dispara siempre.
  dir.x=lerp_angle(dir.x,meta+.05*sin(sim.timer*2.3),.09);fuego=fuego and fmod(sim.timer,3.)<2.5 and i%4<2
  var ir=Vector3.ZERO
  if c.barrera<INF or c.etapa==3:
   var objetivo:float=minf(c.techo()-12.,c.lava_s+24. if c.lava_s>0. else 1e9)
   ir=l.en(l.sitio(clampf(objetivo,2.,l.largo-6.),3.*sin(sim.timer*.5)))-p.p
   var arma=d.pickups.proxima(p)
   if not arma.is_empty() and mejor>6.:ir=arma.p-p.p
  if pasa!=null and pasa.fija and l.de(p.p).distance_to(pasa.blanco)<R.RADIO+.6:
   var q=l.de(p.p);var z:float=-1. if q.y>0. else 1.;ir=l.en(l.sitio(q.x,q.y+z*4.))-p.p
  elif mejor<5. and quien!=null and d.pausa<=0.:ir=p.p-quien.p
  if c.lava_s>0. and c.s-c.lava_s<6.:ir=ir.normalized()*.4+(l.en(l.sitio(c.s+3.,0.))-p.p).normalized()
  # A quien esté para rematar, a rematarlo: patada de cerca.
  var patea=false
  for e in sim.enemies:
   if e.get("jefe_arcade",false) and d.acciones.es_rematable(e) and e.p.distance_to(p.p)<14.:
    ir=e.p-p.p;dir.x=atan2(ir.x,-ir.z);fuego=false;patea=ir.length()<2.4 and i%20==0;break
  ir.y=0.
  if ir.length()>1.:ir=ir.normalized();axes=Vector2(ir.dot(Vector3(cos(dir.x),0,sin(dir.x))),-ir.dot(Vector3(sin(dir.x),0,-cos(dir.x))))
  p.dir=dir
  # La mejor que tenga con balas.
  var gun:int=p.gun
  if i%30==0:
   for w in [Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE]:
    if p.owned&(1<<w) and not Arms.seca(p,w):gun=w
  if OS.get_environment("INMORTAL")!="":p.hp=maxi(p.hp,60)
  sim.step({1:{"axes":axes,"dir":dir,"fire":fuego,"jump":false,"fast":false,"gun":gun,"reload":false,"kick":patea}},1./60.)
  if d.bendiciones.mejora.lista(d.bendiciones):d.bendiciones.oferta.clear();d.bendiciones.extra=0;d.bendiciones.ganadas=0
  maxv=maxi(maxv,d.vivos(sim))
  if l.arde(p.p):quemado+=1
  if fotos:
   var que=""
   if i==200:que="0inicio"
   for e in R.vivas(sim):
    if e.carro.modo==R.SALTA and e.carro.t<.5:que="1salta"
    if e.carro.modo==R.AMAGA and e.carro.t<.6:que="2avisa"
    if e.carro.modo==R.CARGA and e.p.distance_to(p.p)<9.:que="3carga"
   if sim.enemies.any(func(e):return e.has("brote") and sim.timer-e.brote.t0>.7) and i>900:que="4brinco"
   if c.barrera<INF and c.barrera-c.s<13. and c.etapa>0:que="6barricada"
   if c.lava_s>0. and c.s-c.lava_s<17. and d.pausa>0.:que="7lava"
   if c.barricada.roto>.25 and c.barricada.roto<.6:que="5abre"
   if que!="" and not hechas.has(que):
    hechas[que]=1
    var antes=dir
    if que in ["1salta","2avisa","3carga"]:
     var v=R.vivas(sim)[0].p-p.p;p.dir=Vector2(atan2(v.x,-v.z),-.06)
    elif que=="7lava":p.dir=Vector2(l.rumbo(c.s-3.)+PI,-.25)
    elif que!="4brinco":p.dir=Vector2(l.rumbo(c.s+3.),.03)
    await foto(que);p.dir=antes
    if hechas.size()>=8:break
  if sim.timer-ult>=12. or etapa!=c.etapa:
   etapa=c.etapa;ult=sim.timer;print("%3d s · ola %d quedan %d vivos %d · s %.1f lava %.1f barricada %.1f · hp %d bajas %d · carretas %d barranco %d choques %d te dan %d · barriles te dan %d, rotos %d · quema %d"%[sim.timer,d.ronda,d.restantes(sim),d.vivos(sim),c.s,c.lava_s,c.barrera,p.hp,p.kills,R.vivas(sim).size(),R.tiradas,R.choques,R.embestidas,c.rodantes.golpes,c.rodantes.reventados,quemado])
  if p.kills>bajas:bajas=p.kills;ultima=sim.timer
  if sim.timer-ultima>40.:
   print("ATASCO arma ",p.gun," cargador ",p.mag," reserva ",p.ammo," mira ",quien.id if quien!=null else -1," dir ",dir," toma ",d.toma())
   for e in sim.enemies:
    if e.life>0:print("  ",e.id," ",e.get("brutal",""),e.has("brote"),e.has("carro")," vida ",e.life," sd ",l.de(e.p)," alto ",e.p.y-l.cota(e.p.x,e.p.z)," a ",e.p.distance_to(p.p)," ve ",l.visible(p.p+Vector3.UP*1.4,e.p+Vector3.UP*.9)," jaque ",e.get("jefe_stun",0.)," quieto ",e.delay)
   break
  if sim.finished or p.hp<=0:break
 print("FIN victoria ",d.victoria," hp ",p.hp," a los ",int(sim.timer)," s · más vivos ",maxv," · modos ",modos," · fallos ",d.fallos_spawn)
 quit()
