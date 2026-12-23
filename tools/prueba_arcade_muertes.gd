extends SceneTree
# Ejercita el disparo real y el render del juego, incluso durante mejora pausada.
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func indice(dem,id:int)->int:
 for i in dem.muertes.size():
  if dem.muertes[i]!=null and dem.muertes[i].e.id==id:return i
 return -1
func foto(tag:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/arcade-muerte-"+tag+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 p.safe=999.;d.pausa=500.;d.ronda=0
 var candidatos=d.puntos.filter(func(q):return q.distance_to(p.p)<11. and q.distance_to(p.p)>4. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 if candidatos.is_empty():
  check(false,"Posición visible para el ensayo");quit(1);return
 var casos:Array=dem.ESPECIES.keys()+["original"]
 for alias in casos:
  sim.enemies.clear();sim.bolts.clear();d.resaca.ofertas.clear()
  var q:Vector3=candidatos[0]
  var tipo:int=dem.ESPECIES[alias].k if dem.ESPECIES.has(alias) else 0
  sim.add_enemy(q,tipo);var e=sim.enemies.back()
  e.arcade=true
  if dem.ESPECIES.has(alias):dem.configurar(e,alias,8)
  e.p.y+=e.get("brutal_flota",0.)
  e.life=1
  p.gun=Arms.SIDEARM;p.mag=15;p.cool=0.;p.stage_r=0;p.swap_time=0.;p.owned=1023
  var front:Vector3=e.p-p.p;front.y=0.;front=front.normalized()
  var right=Vector3(-front.z,0,front.x)
  var objetivo=e.p+Vector3.UP*float(e.get("brutal_altura",1.94))*.56
  var eye=p.p+Vector3.UP*1.48
  p.dir=Vector2(atan2(front.x,-front.z),atan2(objetivo.y-eye.y,Vector2(e.p.x-p.p.x,e.p.z-p.p.z).length()))
  g.yaw=p.dir.x;g.pitch=p.dir.y;g.reflect();g.update_view()
  sim.shoot(p,front,right)
  p.shot=0.;p.cool=0.;g.reflect()
  g.yaw=p.dir.x+.28;g.pitch=p.dir.y-.12;g.arcade_hud.mostrar_fps=false;g.update_view()
  check(e.life<=0 and e.get("arcade_muerte_registrada",false),"Disparo real registra muerte de "+alias)
  var idx=indice(dem,e.id)
  if idx<0:continue
  # El actor deja de existir incluso si no llegó a dibujarse; la muerte visual sigue.
  sim.enemies.erase(e)
  d.resaca.ofertas.assign([1,2,3])
  var texturas:Dictionary={}
  for n in 37:
   g._process(.05)
   var sp=dem.cadaveres[idx]
   if sp.texture and sp.visible:texturas[sp.texture.resource_path]=true
   if alias=="romero" and n in [2,13,24,36] and DisplayServer.get_name()!="headless":
    d.resaca.ofertas.clear();g.update_view();await foto(str(n))
    d.resaca.ofertas.assign([1,2,3])
  var m=dem.muertes[idx]
  check(m!=null and m.terminada and dem.cadaveres[idx].visible,"Cenizas breves tras retirar actor y pausar por mejora: "+alias)
  if alias!="original":
   var datos:Dictionary=dem.manifest[alias];var esperado:Dictionary={}
   for frame in datos.states.death:
    var opciones:Dictionary=datos.frames[frame]
    var elegido=opciones.values()[0]
    esperado[dem.textura(alias,elegido.name).resource_path]=true
   check(esperado.keys().all(func(k):return texturas.has(k)),"Dibuja todas sus fases originales: "+alias)
  else:check(texturas.size()>=2,"Infectado antiguo cae y cambia a ceniza")
  d.resaca.ofertas.clear()
 # Simultaneidad acotada y descarte de cenizas antiguas.
 for i in 36:
  sim.add_enemy(candidatos[i%candidatos.size()],0);var e=sim.enemies.back();dem.configurar(e,"romero",8);e.life=0
  dem.registrar_muerte(e)
 check(dem.muertes.filter(func(m):return m!=null and not m.terminada).size()==36,"36 muertes simultáneas sin perder cuadros de la oleada")
 for i in 18:dem.avanzar_muertes(.10,p.p,0.,sim.level)
 check(dem.muertes.filter(func(m):return m!=null and m.terminada).size()==dem.MAX_CENIZAS,"Retiene sólo 8 cenizas tras todas las animaciones")
 for i in 25:dem.avanzar_muertes(.10,p.p,0.,sim.level)
 check(dem.muertes.all(func(m):return m==null) and dem.cadaveres.all(func(sp):return not sp.visible),"Las cenizas caducan automáticamente y liberan todos los sprites")
 g.queue_free();await process_frame
 print("ARCADE MUERTES · ",errores," fallos");quit(errores)
