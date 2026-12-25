extends SceneTree
# Presentación de los jefes: sale una vez, no hace daño, se salta y devuelve el control.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
var g;var sim;var d;var p
func paso(fuego=false,axes=Vector2.ZERO,vista=true):
 sim.step({1:{"axes":axes,"dir":Vector2(g.yaw,g.pitch),"fire":fuego,"jump":false,"fast":false,"gun":p.gun,"reload":false}},1./60.)
 if vista:g.reflect();g.update_view()
func preparar(ola:int,leyenda:=""):
 sim.enemies.clear();sim.bolts.clear();d.leyendas.limpiar();d.presentacion.limpiar();d.pausa=0.;d.ronda=ola;d.superadas=ola-1;d.jefe_derrotado=false
 d.elite_pendiente=ola%5==0;d.pendientes=1;d.siguiente=0.;p.p=d.natal;p.hp=100;p.v=Vector3.ZERO
 if leyenda!="":d.leyendas.orden=[leyenda,leyenda,leyenda,leyenda]
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 sim=g.sim;d=sim.arcade;p=sim.players[1];var pr=d.presentacion
 for caso in [[4,""],[5,""]]+d.leyendas.JEFES.map(func(a):return [12,a]):
  preparar(caso[0],caso[1]);paso()
  var jefes=pr.jefes.duplicate();var quien="ola %d %s"%[caso[0],caso[1]]
  if not pr.activa() or jefes.is_empty():check(false,"Sale la presentación: "+quien);continue
  var sitios=jefes.map(func(e):return e.p);var tiros=p.shots;var donde=p.p;var cerca=INF;var gestos:={};var tics=0;var movio=false;var fuera=0
  while pr.activa() and tics<400:
   paso(false,Vector2(0,-1));tics+=1
   if pr.fase=="toma":
    cerca=minf(cerca,g.camera.global_position.distance_to(pr.foco));fuera+=int(sim.level.blocked(g.camera.global_position-Vector3.UP*.95,.1))
    for e in jefes:gestos[e.get("pose_ley","") if e.has("ley") else ("C" if e.charge>0. else ("R" if e.release>0. else ""))]=true
   if pr.activa():
    for i in jefes.size():movio=movio or jefes[i].p!=sitios[i]
  var v=pr.foco-p.p;var mira=absf(angle_difference(g.yaw,atan2(v.x,-v.z)))
  check(pr.nombre!="" and pr.lema!="" and pr.hecho and gestos.size()>=2,"%s: %s · %s"%[quien,pr.nombre,pr.lema])
  check(cerca<8.5 and fuera==0 and not movio,"  cámara a %.1f m, sin atravesar nada (%d), y el jefe quieto (%s)"%[cerca,fuera,not movio])
  check(p.p.distance_to(donde)<.05 and p.shots==tiros and p.hp==100,"  el jugador ni se mueve ni recibe")
  check(mira<.03 and jefes.all(func(e):return not e.presenta and e.delay>.4) and tics<230,"  vuelve mirándolo, con respiro (%.1f s)"%(tics/60.))
  if caso[1] in ["atlante","decapitado"]:check(jefes.size()==2 and jefes[0].p.distance_to(jefes[1].p)<4.5,"  la pareja sale junta")
  var de:Vector3=p.p;for i in 20:paso(false,Vector2(0,-1))
  check(p.p.distance_to(de)>.3 and absf(g.camera.global_position.y-p.p.y-p.arcade_eye)<.25,"  y devuelve el control")
 # Con el jefe pegado a un naranjo, la cámara busca un lado sin copas.
 var tapados=0;var vistos=0
 for i in mini(12,sim.level.trees.size()):
  var arbol:Vector3=sim.level.trees[i*int(sim.level.trees.size()/12.)][0];var at=Vector3.INF
  for q in d.puntos:
   if q.distance_to(arbol)>2.2 and q.distance_to(arbol)<4. and not sim.level.blocked(q,1.):at=q;break
  if at==Vector3.INF:continue
  pr.foco=at;pr.alto=3.6
  if pr.encuadrar(sim,p):vistos+=1;tapados+=int(sim.level.trees.any(func(x):return pr.tapa(x[0],pr.sitio,at)))
 check(vistos>=4 and tapados<=vistos/4,"Sin naranjos por medio en %d de %d"%[vistos-tapados,vistos])
 # Se salta disparando, sin gastar bala.
 preparar(12,"bruja");paso();for i in 30:paso()
 var balas=p.shots;paso(true);check(pr.fase=="vuelta","Disparar la salta")
 for i in 40:paso(true)
 check(not pr.activa() and p.shots==balas,"Y ese disparo no gasta munición")
 preparar(12,"serpiente");paso(true);for i in 60:paso(true)
 check(pr.fase=="toma","Llegar disparando no la salta");pr.limpiar();preparar(12,"bruja");paso()
 # No se repite con el mismo jefe.
 for i in 260:paso()
 check(not pr.activa(),"No se repite")
 # Reiniciar a mitad no deja nada colgando.
 preparar(12,"olivo");paso();pr.limpiar();check(not pr.activa() and not d.toma() and sim.enemies.all(func(e):return not e.get("presenta",false)),"Cortarla a mitad suelta al jefe")
 g.free();await process_frame
 print("ARCADE PRESENTACION · %d fallos"%errores);quit(errores)
