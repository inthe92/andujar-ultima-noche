extends SceneTree
# Tramo de prueba de «La Subida»: escondido salvo que se pida, carreta que avanza y te
# lleva, horda en filas, bolas que rebotan, lava que persigue y final del tramo.
const Arms=preload("res://noche/armas.gd")
const Mapas=preload("res://noche/arcade/mapas.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func mandos(axes:=Vector2.ZERO,dir:=Vector2.ZERO,fuego:=false)->Dictionary:return {"axes":axes,"dir":dir,"fire":fuego,"jump":false,"fast":false,"gun":0,"reload":false}
func pasos(n:int,m:Dictionary):
 for i in n:g.sim.step({1:m},1./60.)
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 check(not Mapas.existe("subida") and Mapas.ORDEN[2].id.is_empty() and not g.mapas.abierto(2),"Sin pedirlo, el tercer cartel sigue en Próximamente")
 Mapas.abrir_pruebas();var m=Mapas.new()
 m.completar("subida");check(m.abierto(2) and m.hechos.is_empty() and not "subida" in m.abiertos(),"En pruebas se abre, no cuenta como completado ni entra en cooperativo")
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.carreta
 check(g.state=="play" and g.mapa=="subida" and c!=null and g.city.get_node("Subida").visible and g.city.has_node("Carreta") and p.p.distance_to(l.arranque)<2.,"Empieza junto a la carreta")
 check(d.puntos.size()>600 and l.largo>170. and l.rasante(l.largo)>l.rasante(0.)+20.,"Carretera de %d m que sube %d m · %d nodos"%[l.largo,l.rasante(l.largo)-l.rasante(0.),d.puntos.size()])
 check(d.pickups.objetos.filter(func(o):return o.gun>=0).size()==7 and d.pickups.objetos.all(func(o):return not l.blocked(o.p,.4)) and d.acciones.barriles.size()==8 and d.cofres.lista.size()==8,"Siete armas, ocho barriles y ocho cofres al alcance")
 # Se sube andando y te lleva.
 var u:Vector3=c.dir;var lado=Vector3(-u.z,0,u.x);p.p=c.centro-lado*2.6;p.p.y=l.surface(p.p.x,p.p.z,p.p.y+1.);p.v=Vector3.ZERO
 for i in 90:
  p.safe=9.;var v=c.centro-p.p;pasos(1,mandos(Vector2(0,-1),Vector2(atan2(v.x,-v.z),0.)))
  if c.mando.activo:break
 check(c.montado(p.p),"A la carreta se sube andando")
 pasos(4,mandos());check(c.mando.activo and p.p.distance_to(c.mando.puesto())<.05,"Al subir se conduce, de pie en su sitio")
 p.v=Vector3.ZERO;sim.enemies.clear();d.pendientes=5;d.siguiente=99.;d.ronda=maxi(1,d.ronda);var s0:float=c.s;var q0=c.local(p.p.x,p.p.z)
 for i in 60:p.safe=9.;sim.enemies.clear();pasos(1,mandos())
 check(absf(c.s-s0)<.01,"Sin tocar nada, espera")
 for i in 180:p.safe=9.;sim.enemies.clear();pasos(1,mandos(Vector2(0,-1)))
 check(c.s-s0>4. and c.montado(p.p) and c.local(p.p.x,p.p.z).distance_to(q0)<.3 and l.de(p.p).x>s0+3.,"Avanza %.1f m en tres segundos contigo encima (deriva %.2f)"%[c.s-s0,c.local(p.p.x,p.p.z).distance_to(q0)])
 # Volante, cañón, golpes y bajada.
 for i in 90:p.safe=9.;sim.enemies.clear();pasos(1,mandos(Vector2(1,0)))
 var der:float=c.mando.lado;for i in 180:p.safe=9.;sim.enemies.clear();pasos(1,mandos(Vector2(-1,0)))
 check(is_equal_approx(der,c.mando.LADO_MAX) and is_equal_approx(c.mando.lado,-c.mando.LADO_MAX) and c.montado(p.p),"Va de lado a lado de la carretera sin salirse")
 for i in 60:p.safe=9.;sim.enemies.clear();pasos(1,mandos(Vector2(1,0)))
 c.bolas.clear();c.tregua=0.;var tiros:int=p.shots;var bala:int=p.mag;pasos(1,mandos(Vector2.ZERO,Vector2(c.l.rumbo(c.s),0.),true));check(c.bolas.size()==1 and p.shots==tiros and p.mag==bala,"Conduciendo dispara el cañón y no gasta balas")
 p.safe=0.;p.hurt=0.;c.vida=c.VIDA;var salud:int=p.hp;sim.wound(p,20,Vector3.UP);check(p.hp==salud and c.vida<c.VIDA,"Los golpes se los lleva la carreta")
 sim.add_enemy(l.en(l.sitio(c.s+4.6,c.mando.lado)),0);var victima=sim.enemies.back();victima.life=40;victima.delay=9.
 d.ronda=2
 for i in 90:p.safe=9.;pasos(1,mandos(Vector2(0,-1)))
 check(victima.life<=0,"Embestir atropella")
 sim.enemies.clear();sim.add_enemy(l.en(l.sitio(c.s+3.,c.mando.lado+4.)),0);var gordo=sim.enemies.back();gordo.jefe_arcade=true;gordo.jefe_vida=500.;gordo.life=50.;gordo.jefe_fase=3;gordo.jefe_stun_total=8.;gordo.jefe_stun=6.;p.safe=9.
 pasos(2,mandos());var sigue:bool=gordo.life>0 and c.mando.remate;pasos(2,mandos(Vector2(0,-1)));check(sigue and gordo.life<=0,"Un jefe aturdido se remata embistiendo")
 # Los linces: dos, por delante y a los lados; de frente no hay dibujo y se deshacen.
 g.camera.global_position=c.centro-c.dir*8.+Vector3.UP*4.;c.render(g);var queda=func():return c.linces.map(func(m):return float(m.material_override.get_shader_parameter("queda")))
 var detras:Array=queda.call();g.camera.global_position=c.centro+c.dir*16.+Vector3.UP*2.;c.render(g);var delante:Array=queda.call()
 check(c.linces.size()==2 and detras.min()>.95 and delante.max()<.05 and c.linces.all(func(m):return c.local(m.global_position.x,m.global_position.z).x>c.LARGO+2.),"Dos linces tiran por delante y se deshacen vistos de frente")
 var salto=mandos(Vector2(1,0));salto.jump=true;sim.enemies.clear();p.safe=9.;pasos(1,salto)
 for i in 70:p.safe=9.;sim.enemies.clear();pasos(1,mandos())
 check(not c.mando.activo and not c.montado(p.p) and absf(p.p.y-l.surface(p.p.x,p.p.z,p.p.y))<.05,"Saltando se baja al suelo")
 s0=c.s;p.p=c.mando.puesto();p.vy=0.;pasos(3,mandos());d.ronda=1
 # Atasco y avería, sin nadie a las riendas.
 p.p=c.centro+u*0.-Vector3(-c.dir.z,0,c.dir.x)*3.2;p.p.y=l.surface(p.p.x,p.p.z,p.p.y);d.ronda=3;pasos(1,mandos())
 sim.enemies.clear();s0=c.s
 for k in 3:sim.add_enemy(l.en(l.sitio(c.s+3.4,c.mando.lado+(k-1)*.7)),0);sim.enemies.back().arcade_held=true;sim.enemies.back().life=9999
 for i in 60:p.safe=9.;pasos(1,mandos())
 check(c.atasco>=2 and c.s-s0<.1,"Tres demonios delante la paran")
 sim.enemies.clear();c.vida=0.;c.rota=true;c.arreglo=0.;s0=c.s
 for i in 60:p.safe=9.;sim.enemies.clear();pasos(1,mandos())
 var quieta:bool=c.rota and is_equal_approx(c.s,s0)
 for i in 150:p.safe=9.;sim.enemies.clear();pasos(1,mandos())
 check(quieta and not c.rota and c.vida>100.,"Rota no anda; contigo al lado se arregla en tres segundos")
 # Bolas: rebotan y hieren.
 c.bolas.clear();c.lanzar(c.centro+Vector3.UP,lado,0);var b=c.bolas[0];var fuera=false;var tope=0
 for i in 180:
  p.safe=9.;sim.enemies.clear();p.p=l.en(l.sitio(c.s+60.,0.));pasos(1,mandos());tope=maxi(tope,b.n)
  fuera=fuera or not l.dentro(b.p.x,b.p.z,.05) or not b.p.is_finite()
 check(tope>=2 and not fuera,"Una bola suelta rebota %d veces en tres segundos sin salirse (%s)"%[tope,"fuera" if fuera else "dentro"])
 var bien=true
 for clase in 4:
  c.bolas.clear();sim.enemies.clear();sim.add_enemy(l.en(l.sitio(c.s+9.,0.)),0);var e=sim.enemies[0];e.life=400;e.arcade_held=false;e.delay=9.;e.arcade=true
  c.lanzar(e.p-u*3.+Vector3.UP*.9,u,clase)
  for i in 20:p.safe=9.;pasos(1,mandos())
  bien=bien and e.life<400 and (c.bolas.size()>=3)==(clase in [1,3])
 check(bien,"Los cuatro tipos hieren; dos de ellos se parten")
 # Filas: salen por delante, cada uno en su calle.
 sim.enemies.clear();d.pendientes=20;p.p=l.en(l.sitio(c.s,0.));var por_delante=true;var calles={}
 for i in 6:
  var at=d.punto(sim,p);por_delante=por_delante and at!=Vector3.INF and l.de(at).x>c.s+10.;var e=d.nacer(sim,p,at,"romero");calles[roundi(e.carril)]=true
 check(por_delante and calles.size()>=5,"Seis demonios bajan en %d calles, todos por delante"%calles.size())
 # Tres oleadas arrasadas: suelo que alcanza la carreta y bola nueva.
 sim.enemies.clear();d.ronda=2;d.superadas=1;d.pendientes=9;d.siguiente=99.;c.bolas.clear();p.safe=9.;pasos(1,mandos());check(c.tipo==1 and d.anuncio.contains("SE PARTE"),"Cada oleada limpia da una bola nueva")
 check(c.tope(4)>=c.meta()-.1 and c.tope(1)<c.tope(2),"Cada oleada tiene su parada y la cuarta es arriba")
 # La lava alcanza la carreta: se acabó.
 c.rota=true;c.arreglo=-99.;c.lava_s=c.s-6.;var nivel:float=l.mar
 for i in 60*12:
  p.safe=9.;sim.enemies.clear();d.pausa=0.;pasos(1,mandos())
  if p.hp<=0:break
 check(c.perdida and p.hp<=0 and l.mar>nivel,"Si la lava llega a la carreta, se pierde")
 # Y vuelta a un mapa normal: ni carreta ni sellos cambiados.
 g.state="dead";g.iniciar_arcade(false,"puente");check(g.sim.arcade.carreta==null and not g.city.has_node("Carreta") and g.sim.arcade.total_olas()==20 and g.sim.arcade.pickups.REQUISITO[Arms.RIFLE]==2,"El puente no se entera")
 # Final del tramo.
 g.state="dead";g.iniciar_arcade(false,"subida");d=g.sim.arcade;d.ronda=4;d.superadas=4;d.jefe_derrotado=true;d.pausa=2.;g.sim.enemies.clear();d.carreta.premio_visto=4;pasos(2,mandos());check(d.victoria and g.sim.finished,"Cuatro oleadas y tramo superado")
 print("ARCADE SUBIDA · %d fallos"%errores);quit(1 if errores else 0)
