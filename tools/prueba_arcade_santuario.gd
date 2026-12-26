extends SceneTree
# Mapa del Santuario: candado, elección en el menú, sitios, cuestas, saltos,
# última misa a cielo abierto, guardado por mapa y vuelta a la ciudad.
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
 # Progreso: sólo se abre con los anteriores que ya se pueden completar y no se pierde.
 var ruta=OS.get_temp_dir().path_join("andoomjar-mapas-%d.json"%Time.get_ticks_usec())
 var m=Mapas.new(ruta)
 check(m.abierto(0) and m.abierto(1) and not m.abierto(2) and not m.abierto(3) and Mapas.ORDEN.size()==4 and Mapas.ORDEN[3].id=="santuario","El Santuario es el cuarto mapa y empieza bloqueado")
 m.completar("plaza");m.completar("no-existe");var otra=Mapas.new(ruta)
 check(otra.hechos.has("plaza") and otra.hechos.size()==1 and otra.llevas(3)==1 and not otra.abierto(3),"Completar la plaza se guarda y no basta para abrirlo")
 otra.completar("puente");check(otra.piden(3)==2 and otra.abierto(3) and Mapas.new(ruta).abierto(3),"Mientras falta el tercer mapa bastan la plaza y el puente")
 var hueco=Mapas.ORDEN[2];Mapas.ORDEN[2]=Mapas.PRUEBA;check(otra.piden(3)==2 and otra.abierto(3),"El tramo de prueba no se exige")
 Mapas.ORDEN[2]={"id":"tercero","nombre":"","lema":""};var pide=otra.piden(3)==3 and not otra.abierto(3);otra.hechos["tercero"]=true;check(pide and otra.abierto(3),"Con el tercero terminado vuelve a pedir los tres");Mapas.ORDEN[2]=hueco
 DirAccess.remove_absolute(ruta)
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 for tam in [Vector2i(1053,486),Vector2i(486,1053),Vector2i(1280,800),Vector2i(360,640)]:
  root.size=tam;await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.stop("title");tap(idx("id","nueva"))
  var bien=g.menu_arcade.vista=="mapas";var r=[]
  for i in g.menu_arcade.opciones(g).size():r.append(g.menu_arcade.rectangulo(g,i))
  for i in r.size():
   bien=bien and Rect2(Vector2.ZERO,g.hud.size).encloses(r[i]) and minf(r[i].size.x,r[i].size.y)>=38.
   for j in i:bien=bien and not r[i].intersects(r[j])
  check(bien,"Carteles de mapa dentro de pantalla y sin solapes "+str(tam))
 tap(idx("mapa","santuario"));check(g.state=="title" and g.menu_arcade.aviso.contains("2 mapas") and g.mapa=="plaza","Tocar el mapa cerrado explica por qué y no arranca")
 g.menu_arcade.seleccionado=0
 for i in 4:g.menu_arcade.horizontal(g,1)
 check(g.menu_arcade.seleccionado==0,"Izquierda y derecha recorren los cuatro mapas")
 var visibles=g.city.get_children().filter(func(n):return n is Node3D and n.visible).size()
 g.mapas.todo_abierto=true;tap(idx("mapa","santuario"))
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level
 check(g.state=="play" and g.mapa=="santuario" and d.al_aire and l==g.santuario and p.p.distance_to(l.arranque)<2.,"Abierto, se elige y se empieza en la plaza de las cofradías")
 check(g.escenario.all(func(f):return not f[0].visible) and g.city.has_node("Santuario") and not g.puerta_arcade.visible,"La ciudad no se dibuja debajo")
 check(d.puntos.size()>1700 and d.puntos.any(func(q):return q.y<.1) and d.puntos.any(func(q):return q.y>9.9),"Un solo cerro transitable, de la plaza a la explanada: %d nodos"%d.puntos.size())
 check(Arms.ARCADE_ACTIVAS.filter(func(a):return a!=Arms.SIDEARM and d.pickups.sellada(a,0)).all(func(a):return d.pickups.objetos.any(func(o):return o.gun==a)) and d.pickups.objetos.filter(func(o):return o.gun>=0).size()==7,"Las siete armas están en el mapa")
 check(d.pickups.objetos.filter(func(o):return o.has("secreto")).size()==5 and d.acciones.barriles.size()==8 and d.cofres.lista.size()>=12 and sim.impulsos.pads.size()==5 and d.tejados.subidas.size()==5,"Cinco secretos, ocho barriles, cofres y diez propulsores")
 check(d.pickups.objetos.all(func(o):return absf(o.p.y-l.cota(o.p.x,o.p.z))<.05 and not l.blocked(o.p,.4)),"Todo apoyado en el suelo y al alcance")
 # Saltos azules: caen donde deben, sin chocar.
 var mal=[];d.pausa=9999.;sim.enemies.clear()
 for s in d.tejados.subidas:
  p.p=s.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false;p.dir=Vector2.ZERO;p.safe=9.
  sim.step({1:mandos()},1./60.);var t=0
  while p.impulso_aire and t<300:sim.step({1:mandos()},1./60.);t+=1;sim.enemies.clear();p.safe=9.
  if p.p.distance_to(s.meta)>1.6:mal.append([s.p,p.p,s.meta])
 check(mal.is_empty(),"Los cinco saltos largos aterrizan en su sitio "+str(mal))
 # A pie: por la calzada, por la carretera y de vuelta, sin dar saltos.
 d.pausa=9999.;sim.enemies.clear();p.p=l.arranque;p.vy=0.;p.v=Vector3.ZERO;p.impulso_aire=false
 var queda=anda(p,l.en(Vector2(20,0)),25.);check(queda<1. and absf(p.p.y-10.)<.05,"Se sube andando de la plaza a la explanada (%.1f)"%queda)
 var aire=0
 for i in 90:
  sim.step({1:mandos(Vector2(0,-1),Vector2(-PI*.5,0.))},1./60.);p.safe=9.
  if p.p.y-l.cota(p.p.x,p.p.z)>.12 and p.p.x<308.:aire+=1
 check(aire<4,"Bajar la cuesta es andar, no caer (%d)"%aire)
 # La horda sube: desde la plaza hasta quien está arriba, y entra en la iglesia.
 for caso in [[Vector2(-38,2),Vector2(20,-2)],[Vector2(20,4),Vector2(45,-1)],[Vector2(24,-34),Vector2(42,-14)]]:
  sim.enemies.clear();p.p=l.en(caso[1]);p.v=Vector3.ZERO;p.vy=0.
  sim.add_enemy(l.en(caso[0]),0);var e=sim.enemies.back();d.demonios.configurar(e,"romero",1);e.life=9999;var cerca=INF;var flota=0.;var para:float=e.get("brutal_hold",3.)+1.6 # hasta donde le gusta disparar
  for i in 60*40:
   p.safe=9.;p.hp=100;p.p=l.en(caso[1]);sim.step({1:mandos()},1./60.);cerca=minf(cerca,e.p.distance_to(p.p));flota=maxf(flota,e.p.y-l.surface(e.p.x,e.p.z,e.p.y))
   if cerca<para:break
  check(cerca<para and flota<.6,"Un romero llega de %s a %s (%.1f m)"%[caso[0],caso[1],cerca])
 # Visión: el cerro tapa; la reja no.
 check(not l.visible(l.en(Vector2(-40,0),1.5),l.en(Vector2(30,0),1.5)) and l.visible(l.en(Vector2(46,1.6),1.3),l.en(Vector2(51.5,2.),1.3)) and l.blocked(l.en(Vector2(49.1,2.)),.34),"El cerro tapa la vista; por la reja se ve y no se pasa")
 # Bomba: se apunta sobre el cerro.
 d.pausa=9999.;sim.enemies.clear();d.ronda=5;d.bomba.limpiar();d.bomba.proxima=0;p.p=l.arranque;d.bomba.empieza_ola(sim,d,p)
 check(not d.bomba.objeto.is_empty() and d.bomba.objeto.p.distance_to(p.p)>22. and d.anuncio.contains("CERRO"),"La bomba sale en el cerro")
 d.bomba.detonar(sim,d,p,Vector2.ZERO);d.bomba.mira=l.en(Vector2(24,2));d.bomba.apuntar(sim,d)
 check(absf(d.bomba.meta.y-10.)<.6,"La bomba apunta a la cota del suelo: "+str(d.bomba.meta));d.bomba.limpiar()
 # Guardado: recuerda el mapa y lo levanta solo.
 var archivo=OS.get_temp_dir().path_join("andoomjar-santuario-%d.dat"%Time.get_ticks_usec())
 g.checkpoint_arcade=Checkpoint.new(archivo);d.ronda=3;d.superadas=3;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();p.hp=71;p.p=l.en(Vector2(20,3))
 check(g.checkpoint_arcade.guardar(sim) and g.checkpoint_arcade.mapa()=="santuario","Se guarda con su mapa")
 g.stop("title");g.cambiar_mapa("plaza");g.prepare()
 check(g.sim.level==g.ciudad and g.city.get_children().filter(func(n):return n is Node3D and n.visible).size()>=visibles-3 and not g.city.get_node("Santuario").visible and not g.checkpoint_arcade.restaurar(g.sim),"La ciudad vuelve entera y no acepta el guardado de otro mapa")
 g.checkpoint_arcade=Checkpoint.new(archivo);g.iniciar_arcade(true);sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(g.mapa=="santuario" and d.superadas==3 and p.hp==71 and p.p.distance_to(l.en(Vector2(20,3)))<4.,"Continuar abre el Santuario en su punto")
 g.checkpoint_arcade.borrar();g.checkpoint_arcade=null
 # Última misa: en la iglesia en ruinas, sin techo y con el cerro abierto.
 d.ronda=19;d.superadas=19;d.pausa=0.;d.jefe_derrotado=true;d.pendientes=0;sim.enemies.clear();p.owned=Arms.ARCADE_MASCARA;g.begin()
 g._physics_process(1./60.)
 check(d.iglesia and d.ronda==20 and not d.bajo_techo() and g.iglesia_arcade==null and sim.level==l and sim.impulsos!=null and p.p.distance_to(l.entrada_final)<2.,"La oleada 20 empieza dentro de la nave, a cielo abierto")
 for i in 480:p.safe=9.;p.hp=100;sim.step({1:mandos()},1./60.)
 check(d.vivos(sim)>0 and sim.enemies.all(func(e):return not l.blocked(e.p,.1) and l.margen(e.p.x-300.,e.p.z)>0.),"La horda entra y nadie sale del cerro")
 d.superadas=20;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();d.victoria=true;sim.finished=true;g.mapas.todo_abierto=false
 g.reflect();check(g.state=="won" and g.mapas.hechos.has("santuario"),"Ganar deja el mapa completado")
 g.stop("title");g.iniciar_arcade(false,"plaza");check(g.mapa=="plaza" and g.sim.level==g.ciudad and g.sim.arcade.naranjos.arboles.size()>30,"De vuelta a la Plaza de España")
 g.queue_free();await process_frame
 print("ARCADE SANTUARIO · ",errores," fallos");quit(errores)
