extends SceneTree
# Mapa del Puente Romano: dos pisos, río que quema, saltos, horda por arriba y por
# debajo, última crecida sobre el tablero, guardado por mapa y vuelta a la ciudad.
const Arms=preload("res://noche/armas.gd")
const Mapas=preload("res://noche/arcade/mapas.gd")
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func idx(clave:String,v)->int:return g.menu_arcade.opciones(g).map(func(a):return a.get(clave)).find(v)
func tap(i:int):g.menu_arcade.puntero(g,g.menu_arcade.rectangulo(g,i).get_center())
func mandos(axes:=Vector2.ZERO,dir:=Vector2.ZERO)->Dictionary:return {"axes":axes,"dir":dir,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
func anda(p,meta:Vector3,seg:float)->float:
 var l=g.sim.level
 for i in int(seg*60.):
  p.safe=9.;p.hp=100
  var q:Vector3=l.waypoint(p.p,meta) if not l.recto(p.p,meta) else meta
  var v=q-p.p
  g.sim.step({1:mandos(Vector2(0,-1),Vector2(atan2(v.x,-v.z),0.))},1./60.)
  if Vector2(p.p.x-meta.x,p.p.z-meta.z).length()<1.:break
 return Vector2(p.p.x-meta.x,p.p.z-meta.z).length()
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 var visibles=g.city.get_children().filter(func(n):return n is Node3D and n.visible).size()
 g.stop("title");tap(idx("id","nueva"));tap(idx("mapa","puente"))
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level
 check(g.state=="play" and g.mapa=="puente" and d.al_aire and d.mapa=="puente" and p.p.distance_to(l.arranque)<2. and is_equal_approx(p.p.y,9.),"Se elige y se empieza en el Ejido del Puente")
 check(g.escenario.all(func(f):return not f[0].visible) and g.city.get_node("Puente").visible and not g.puerta_arcade.visible,"La ciudad no se dibuja debajo")
 var arriba=d.puntos.filter(func(q):return absf(q.z)<3.5 and absf(q.x-300.)<40. and q.y>8.5).size();var abajo=d.puntos.filter(func(q):return absf(q.z)<3.5 and absf(q.x-300.)<40. and q.y<4.).size()
 check(d.puntos.size()>1600 and arriba>90 and abajo>35,"Dos pisos en una sola red: %d nodos, %d en el tablero y %d bajo los arcos"%[d.puntos.size(),arriba,abajo])
 check(Arms.ARCADE_ACTIVAS.filter(func(a):return a!=Arms.SIDEARM and d.pickups.sellada(a,0)).all(func(a):return d.pickups.objetos.any(func(o):return o.gun==a)) and d.pickups.objetos.filter(func(o):return o.gun>=0).size()==7,"Las siete armas están en el mapa")
 check(d.pickups.objetos.filter(func(o):return o.has("secreto")).size()==5 and d.acciones.barriles.size()==8 and d.cofres.lista.size()>=12 and sim.impulsos.pads.size()==5 and d.tejados.subidas.size()==10,"Cinco secretos, ocho barriles, cofres y quince propulsores (%d cofres)"%d.cofres.lista.size())
 check(d.pickups.objetos.all(func(o):return absf(o.p.y-l.pisa(o.p.x,o.p.z,o.p.y))<.05 and not l.blocked(o.p,.4) and not l.arde(o.p)),"Todo apoyado, al alcance y fuera de la lava")
 var mal=[];d.pausa=9999.;sim.enemies.clear()
 for s in d.tejados.subidas:
  p.p=s.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false;p.dir=Vector2.ZERO;p.safe=9.
  sim.step({1:mandos()},1./60.);var t=0
  while p.impulso_aire and t<300:sim.step({1:mandos()},1./60.);t+=1;sim.enemies.clear();p.safe=9.
  if p.p.distance_to(s.meta)>1.6:mal.append([s.p,p.p,s.meta])
 check(mal.is_empty(),"Los diez saltos largos aterrizan en su sitio "+str(mal))
 # A pie por los dos pisos, por la rampa del arco hundido, el pontón y el azud.
 p.p=l.arranque;p.vy=0.;p.v=Vector3.ZERO;p.impulso_aire=false
 for tramo in [[Vector2(56,2),30.,8.6,"se cruza por arriba"],[Vector3(34,0,3),20.,3.,"se baja a la Vega y se pasa bajo el arco"],[Vector2(17,-27),16.,2.7,"se cruza el pontón"],[Vector3(-10,-6,2.5),14.,2.4,"se llega al arenal"],[Vector3(-10,6,2.5),6.,2.4,"se pasa bajo un ojo"],[Vector2(.5,-1),16.,9.3,"la rampa del arco hundido sube al tablero"],[Vector2(18,28),20.,1.8,"se cruza el azud"]]:
  var meta=l.en(tramo[0]);var queda=anda(p,meta,tramo[1]);check(queda<1.1 and absf(p.p.y-tramo[2])<.6,"A pie: %s (%.1f m, cota %.1f)"%[tramo[3],queda,p.p.y])
 # La lava del río: quema, no mata de golpe y se sale andando.
 p.p=l.en(Vector2(18,12));p.hp=100;p.armour=0;p.safe=0.;p.v=Vector3.ZERO;p.vy=0.
 for i in 60:sim.step({1:mandos()},1./60.)
 var tras=p.hp;check(l.arde(p.p) and tras<100 and tras>60,"El río quema: de 100 a %d en un segundo"%tras)
 var salio=false
 for i in 240:
  p.safe=9.;sim.step({1:mandos(Vector2(0,-1),Vector2(-PI*.5,0.))},1./60.)
  if not l.arde(p.p):salio=true;break
 check(salio,"De la lava se sale andando")
 # La horda: de una orilla a otra, de abajo arriba y de arriba abajo.
 for caso in [[Vector2(-52,3),Vector2(-14,0)],[Vector2(-5,-24),Vector2(-14,0)],[Vector2(20,0),Vector3(-10,7,2.5)],[Vector2(36,-26),Vector2(3,-28)]]:
  sim.enemies.clear();p.p=l.en(caso[1]);p.v=Vector3.ZERO;p.vy=0.
  sim.add_enemy(l.en(caso[0]),0);var e=sim.enemies.back();d.demonios.configurar(e,"romero",1);e.life=9999;var cerca=INF;var para:float=e.get("brutal_hold",3.)+1.6;var quemado=0
  for i in 60*45:
   p.safe=9.;p.hp=100;p.p=l.en(caso[1]);sim.step({1:mandos()},1./60.);quemado+=int(l.arde(e.p))
   if absf(e.p.y-p.p.y)<2.:cerca=minf(cerca,e.p.distance_to(p.p))
   if cerca<para:break
  check(cerca<para and quemado<20,"Un romero llega de %s a %s (%.1f m, %d en lava)"%[caso[0],caso[1],cerca,quemado])
 # Los demonios salen de la lava: burbuja, salto y a tierra, también al tablero.
 var c=d.caldera;var altos=c.rio.filter(func(s):return s.a.y>8.5 and not s.has("trepa"))
 check(c.rio.size()>120 and altos.size()>8,"Desde el río se llega de un salto a %d sitios, %d de ellos en el puente"%[c.rio.size(),altos.size()])
 for s in [c.rio[0],c.rio[c.rio.size()/2],altos[0],altos.back()]:
  sim.enemies.clear();p.p=l.en(Vector2(-56,-3));p.safe=99.
  var e=d.nacer(sim,p,s.a,"romero",s);var bajo:float=e.p.y;var cima=-INF;var pasos=0
  while e.has("brote") and pasos<400:sim.step({1:mandos()},1./60.);pasos+=1;cima=maxf(cima,e.p.y)
  check(bajo<l.LAVA-1. and e.p.distance_to(s.a)<.1 and cima>s.a.y+.8 and pasos>70 and pasos<200 and not l.blocked(e.p,.3),"Sale de la lava y cae en %s (%d pasos, cima %.1f)"%[s.a-l.ORIGEN,pasos,cima])
 sim.enemies.clear();var caido=d.nacer(sim,p,altos[0].a,"romero",altos[0])
 for i in 95:sim.step({1:mandos()},1./60.)
 var volando:float=caido.p.y;caido.life=0;caido.dead=3.;caido.death=1
 for i in 100:sim.step({1:mandos()},1./60.)
 check(volando>l.LAVA+.5 and not caido.has("brote") and absf(caido.p.y-l.pisa(caido.p.x,caido.p.z,volando))<.1,"Muerto en el aire cae a plomo (de %.1f a %.1f)"%[volando,caido.p.y])
 var de_lava=0;p.p=l.en(Vector3(4,-14,2.5));d.preparar_vecindad(sim,p);sim.enemies.clear()
 for i in 200:de_lava+=int(not c.elegir(sim,d,p).is_empty())
 check(de_lava>60 and de_lava<150,"Junto al río, %d de cada 200 salen de la lava"%de_lava)
 # El Trepador también sube por los pretiles que dan al río.
 var muros:Array=c.rio.filter(func(s):return s.has("trepa"));p.p=l.en(Vector3(-4,-1,2.5));sim.enemies.clear();d.pausa=9999.;var bien:=0;var poses:=[]
 for s in muros:
  sim.enemies.clear();var t=d.nacer(sim,p,s.a,"trepador",s)
  for i in 300:
   p.safe=9.;p.hp=100;sim.step({1:mandos()},1./60.)
   if not poses.has(t.get("trepa_pose",-1)):poses.append(t.get("trepa_pose",-1))
   if not t.has("brote"):break
  bien+=int(t.p.distance_to(s.a)<.15 and not l.blocked(t.p,.3) and not t.has("colgado"))
 check(muros.size()>=6 and bien==muros.size() and poses==[0,1,2,3,4,5,6,7],"Trepan por los %d pretiles sobre la lava y caen en el tablero"%muros.size());sim.enemies.clear()
 # Visión: el tablero tapa de un piso a otro; por los ojos se ve.
 check(not l.visible(l.en(Vector2(-10,0),1.4),l.en(Vector3(-10,1,2.5),1.4)) and l.visible(l.en(Vector3(-10,-9,2.5),1.4),l.en(Vector3(-10,9,2.5),1.4)) and l.visible(l.en(Vector2(-14,0),1.4),l.en(Vector2(-2,-1),1.4)),"El tablero tapa la vista; por debajo de los ojos se ve")
 d.pausa=9999.;sim.enemies.clear();d.ronda=5;d.bomba.limpiar();d.bomba.proxima=0;p.p=l.arranque;d.bomba.empieza_ola(sim,d,p)
 check(not d.bomba.objeto.is_empty() and d.bomba.objeto.p.distance_to(p.p)>22. and d.anuncio.contains("EL RÍO"),"La bomba sale en el río")
 d.bomba.detonar(sim,d,p,Vector2.ZERO);d.bomba.mira=l.en(Vector2(-14,0));d.bomba.apuntar(sim,d)
 check(absf(d.bomba.meta.y-9.2)<.6,"La bomba apunta al tablero: "+str(d.bomba.meta));d.bomba.limpiar()
 # Guardado: recuerda el mapa y lo levanta solo.
 var archivo=OS.get_temp_dir().path_join("andoomjar-puente-%d.dat"%Time.get_ticks_usec())
 g.checkpoint_arcade=Checkpoint.new(archivo);d.ronda=3;d.superadas=3;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();p.hp=71;p.p=l.en(Vector2(-14,1))
 check(g.checkpoint_arcade.guardar(sim) and g.checkpoint_arcade.mapa()=="puente","Se guarda con su mapa")
 g.stop("title");g.cambiar_mapa("plaza");g.prepare()
 check(g.sim.level==g.ciudad and g.city.get_children().filter(func(n):return n is Node3D and n.visible).size()>=visibles-3 and not g.city.get_node("Puente").visible and not g.checkpoint_arcade.restaurar(g.sim),"La ciudad vuelve entera y no acepta el guardado de otro mapa")
 g.checkpoint_arcade=Checkpoint.new(archivo);g.iniciar_arcade(true);sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(g.mapa=="puente" and d.superadas==3 and p.hp==71 and p.p.distance_to(l.en(Vector2(-14,1)))<4.,"Continuar abre el Puente en su punto, en el piso de arriba")
 g.checkpoint_arcade.borrar();g.checkpoint_arcade=null
 # Última crecida: sobre el tablero, con el río abierto.
 d.ronda=19;d.superadas=19;d.pausa=0.;d.jefe_derrotado=true;d.pendientes=0;sim.enemies.clear();p.owned=Arms.ARCADE_MASCARA;g.begin()
 g._physics_process(1./60.)
 check(d.iglesia and d.ronda==20 and not d.bajo_techo() and g.iglesia_arcade==null and sim.level==l and sim.impulsos!=null and p.p.distance_to(l.entrada_final)<2.,"La oleada 20 empieza en mitad del puente")
 for i in 480:p.safe=9.;p.hp=100;sim.step({1:mandos()},1./60.)
 var atascado=func(e):return not ((e.has("brote") or e.vy<-1. or not l.blocked(e.p,.1)) and l.margen(e.p.x-300.,e.p.z)>0.)
 var fuera:Array=sim.enemies.filter(atascado)
 # Al subir por los escombros se roza un instante el canto del tablero: mal es quedarse ahí.
 if not fuera.is_empty():
  var donde={}
  for e in fuera:donde[e.id]=e.p
  for i in 90:p.safe=9.;p.hp=100;sim.step({1:mandos()},1./60.)
  fuera=fuera.filter(func(e):return e.life>0 and atascado.call(e) and e.p.distance_to(donde[e.id])<.6 or l.margen(e.p.x-300.,e.p.z)<=0.)
 check(d.vivos(sim)>0 and fuera.is_empty(),"La horda entra y nadie sale del mapa "+str(fuera.map(func(e):return [e.get("brutal",""),e.p,e.vy,e.life,snappedf(l.margen(e.p.x-300.,e.p.z),.01),l.blocked(e.p,.1)])))
 d.superadas=20;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();d.victoria=true;sim.finished=true;
 g.reflect();check(g.state=="won" and g.mapas.hechos.has("puente"),"Ganar deja el mapa completado")
 g.stop("title");g.iniciar_arcade(false,"plaza");check(g.mapa=="plaza" and g.sim.level==g.ciudad and g.sim.arcade.naranjos.arboles.size()>30,"De vuelta a la Plaza de España")
 g.queue_free();await process_frame
 print("ARCADE PUENTE · ",errores," fallos");quit(errores)
