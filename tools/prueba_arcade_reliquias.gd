extends SceneTree
# Mejoras de partida: se cogen pisándolas, sin pausar, y se acumulan de verdad.
const Arms=preload("res://noche/armas.gd")
const Ben=preload("res://noche/arcade/bendiciones.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func blanco(sim,at:Vector3,vida:=400.):
 sim.add_enemy(at,0);var e=sim.enemies.back();e.arcade=true;sim.arcade.demonios.configurar(e,"romero",1);e.life=vida;e.delay=99.;return e
func tick(sim,d,p,n:int):
 for i in n:d.bendiciones.actualizar(sim,d,p,1./60.)
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false
 g.state="title";g.iniciar_arcade(false)
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var b=d.bendiciones
 check(g.state=="play" and b.activa and b.oferta.is_empty() and b.niveles.is_empty(),"Partida nueva sin mejoras")
 for i in 16:b.baja(d,p,{"p":p.p,"k":0})
 check(b.nivel_jugador==2 and b.oferta.is_empty(),"Dieciséis bajas: nivel 2, y en plena oleada no sale nada")
 d.superadas=1;b.superada(d,p)
 check(b.extra==0 and b.empuje==1 and b.oferta.size()==3 and b.oferta.any(func(id):return b.carta(id).get("arma",false)),"Al caer el jefe, tres reliquias con al menos una de arma, en una sola tanda")
 var arma:String=b.oferta.filter(func(id):return b.carta(id).get("arma",false))[0]
 check(b.saltos(arma)==2 and b.nombre(arma).ends_with("×2"),"El nivel subido hace que valga por dos, y se dice")
 tick(sim,d,p,30)
 var r=b.reliquias.puestas
 check(g.state=="play" and r.size()==3,"Salen al suelo sin pausar la partida")
 check(r.all(func(q):return not sim.level.blocked(q.p,.4) and q.p.distance_to(p.p)>1.5),"Se puede llegar a las tres y ninguna sale encima")
 g.reflect();g.update_view();b.reliquias.render(b)
 check(b.reliquias.nodos.filter(func(n):return n.raiz.visible).size()==3,"Se dibujan las tres")
 # Irse lejos las trae; pisar una se lleva sólo esa.
 b.extra=0
 var lejos=d.puntos.filter(func(q):return q.distance_to(p.p)>30.)[0]
 p.p=lejos;tick(sim,d,p,120)
 check(b.reliquias.puestas.size()>0 and b.reliquias.puestas.all(func(q):return q.p.distance_to(p.p)<16.),"Si te alejas, te siguen")
 tick(sim,d,p,40)
 var q=b.reliquias.puestas[1];p.p=q.p;tick(sim,d,p,2)
 check(b.niveles.get(q.id,0)>=1 and b.niveles.values().reduce(func(x,y):return x+y,0)==2 and b.empuje==0 and b.oferta.is_empty() and b.reliquias.puestas.is_empty() and b.cambio,"Pisar una la da y retira las otras")
 # Niveles que no caben: van a otra que ya lleves, y nunca regalan un pacto.
 b.niveles={"explosivas":1};b.empuje=9;b.oferta=["animas","ojo","r_vida"];b.elegir(d,p,0)
 check(b.niveles.animas==3 and b.niveles.explosivas==3 and b.niveles.values().reduce(func(x,y):return x+y,0)==11,"No se pierde ningún nivel")
 check(b.niveles.keys().all(func(id):return not b.carta(id).get("pacto",false) and b.niveles[id]<=b.carta(id).texto.size()),"Sin pactos de regalo ni niveles imposibles")
 # Manos por oleada: una, y dos en los jefes grandes.
 for ola in [1,2,4,5,10]:
  b.oferta=[];b.extra=0;b.empuje=0;b.ganadas=3;d.superadas=ola;b.superada(d,p)
  check(b.extra==int(ola%5==0) and b.empuje==3,"Oleada %d: %d tandas"%[ola,1+b.extra])
 b.oferta=[];b.extra=0;b.empuje=0;b.niveles={}
 # Dos manos seguidas no se pisan.
 b.mano(d,p);b.mano(d,p);check(b.extra==1,"La segunda mano espera")
 b.elegir(d,p,0);check(b.extra==0 and b.oferta.size()==3,"Y sale al coger la primera")
 # --- Balas ---
 b.oferta=[];b.extra=0;b.niveles={};sim.enemies.clear();b.aplicar(d,p)
 for guardado in d.acciones.barriles:guardado.vivo=false
 var base=d.natal;p.p=base;p.hp=100
 var cerca=d.puntos.filter(func(s):return s.distance_to(base)>5. and s.distance_to(base)<9. and sim.level.visible(base+Vector3.UP,s+Vector3.UP))
 var e=blanco(sim,cerca[0])
 b.niveles={"animas":3};b.balas.disparo(b,base+Vector3.UP*1.4,Vector3(-(cerca[0]-base).x,0,-(cerca[0]-base).z).normalized(),Arms.SIDEARM)
 check(b.balas.animas.size()==3,"Tres ánimas por disparo")
 tick(sim,d,p,150)
 check(e.life<400. and b.balas.animas.is_empty(),"Disparando de espaldas, las ánimas dan la vuelta y pegan: %.0f"%e.life)
 var e2=blanco(sim,cerca[0]+Vector3(1.6,0,0));e.life=400.
 b.niveles={"rebote":3};b.balas.impacto(sim,d,p,b,e,50.,Arms.SIDEARM)
 check(e2.life<400. and b.balas.rayos.size()==1,"El rebote salta a otro")
 e2.life=400.;b.niveles={"explosivas":1};b.balas.impacto(sim,d,p,b,e,50.,Arms.SIDEARM);tick(sim,d,p,5)
 check(e2.life<400. or e.life<400.,"El impacto explota")
 e.life=400.;b.niveles={"brasas":1};b.balas.impacto(sim,d,p,b,e,50.,Arms.SIDEARM);tick(sim,d,p,240)
 check(e.life<385. and e.life>350.,"La brasa quema y se apaga: %.0f"%e.life)
 b.niveles={"abanico":3};check(b.abanico(Arms.SIDEARM).size()==6 and b.abanico(Arms.BRUSH).is_empty(),"Abanico de siete balas; la motosierra no se multiplica")
 b.niveles={"gatillo":3};b.aplicar(d,p);p.arcade=true
 check(is_equal_approx(Arms.cadencia(p,Arms.RIFLE)*2.,Arms.ARCADE_CAD[Arms.RIFLE]*(.72 if p.get("arcade_caos",false) else 1.)),"Dedo suelto dobla la cadencia")
 # Evolución: garantizada con las dos mitades, nunca antes.
 b.niveles={"animas":3};check(not b.evolucion_lista("compana") and b.pista("explosivas")=="ENCAJA CON "+Ben.CARTAS.animas.nombre,"La mitad que falta lo dice")
 b.niveles={"animas":3,"explosivas":1};b.ofrecer(d,p);check("compana" in b.oferta,"Santa Compaña sale seguro")
 # Todo a la vez, con la calle llena: topes y final de la cadena.
 for id in Ben.CARTAS:b.niveles[id]=Ben.CARTAS[id].texto.size()
 b.oferta=[];sim.enemies.clear()
 for i in 36:blanco(sim,cerca[i%cerca.size()]+Vector3(.3*(i%5),0,.3*(i%7)),90.)
 b.aplicar(d,p);var t=Time.get_ticks_usec();var pico=0;var pasos=240
 for i in pasos:
  if i%4==0:
   var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var derecha=Vector3(-frente.z,0,frente.x);p.gun=Arms.RIFLE
   for giro in b.abanico(p.gun):sim.descarga(p,frente.rotated(Vector3.UP,giro),derecha.rotated(Vector3.UP,giro),p.p+Vector3.UP*1.48)
   b.balas.disparo(b,p.p+Vector3.UP*1.4,frente,p.gun)
  b.actualizar(sim,d,p,1./60.);b.oferta=[];b.extra=0
  pico=maxi(pico,b.balas.animas.size());p.hp=60
 print("MEDIDA partida rota: %.2f ms por paso, %d ánimas de pico, quedan %d de 36"%[(Time.get_ticks_usec()-t)/1000./pasos,pico,d.vivos(sim)])
 check(pico<=b.balas.MAX_ANIMAS and b.cola.size()<=b.MAX_COLA+48,"Topes respetados")
 check(d.vivos(sim)<18,"Una partida rota vacía la calle")
 for i in 400:b.actualizar(sim,d,p,1./60.);b.oferta=[];b.extra=0;p.hp=60
 check(b.balas.animas.is_empty() and b.cola.is_empty(),"La cadena termina sola")
 # Por el camino real: cae el jefe, salen reliquias y la oleada siguiente entra sin elegir.
 b.niveles={};b.oferta=[];b.extra=0;b.ganadas=0;b.aplicar(d,p);sim.enemies.clear();b.reliquias.limpiar()
 d.ronda=3;d.superadas=2;d.pendientes=0;d.jefe_derrotado=true;d.pausa=0.;p.p=d.natal;p.hp=100;p.armour=100;p.safe=99.
 var siempre=true;var vistas=0
 var cuentas={}
 d.combo=5;d.combo_tiempo=3.
 for i in 700:
  g._physics_process(1./60.);cuentas[d.cuenta_atras(sim)]=true
  if i==500:check(d.combo==5,"La racha espera durante el contador")
  siempre=siempre and g.state=="play";vistas=maxi(vistas,b.reliquias.puestas.size())
 check(d.superadas==3 and vistas>=3 and siempre,"El jefe suelta las reliquias y la partida no se para ni un paso")
 check(range(11).all(func(n):return cuentas.has(n)) and cuentas.size()==11,"El contador baja de 10 a 0")
 check(d.ronda==4 and d.vivos(sim)+d.pendientes>0 and b.reliquias.puestas.size()>=3,"La oleada siguiente empieza con las reliquias aún en el suelo")
 var Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd");var nuevos=[]
 for id in Ben.CARTAS:
  var c=Ben.CARTAS[id]
  if Arte.icono(c.icono)==null or not Rect2(Vector2.ZERO,Arte.icono(c.icono).atlas.get_size()).encloses(Arte.icono(c.icono).region):check(false,"Icono de "+id)
  if c.get("arma",false) or c.get("evolucion",false):nuevos.append(c.icono)
 check(nuevos.size()==12 and nuevos.all(func(n):return nuevos.count(n)==1 and n>=Arte.RELIQUIA),"Doce iconos propios, sin repetir")
 # Guardado con mejoras, y guardado antiguo sin ellas.
 b.niveles={"animas":2,"sangre":1};b.oferta=["rebote","ojo","r_vida"];b.nivel_jugador=7;b.bajas=5;b.extra=2;b.empuje=3;b.angel=true
 var s=b.guardar()
 check(Ben.valido(s),"Estado de mejoras válido")
 var roto=s.duplicate(true);roto.niveles={"animas":9};var raro=s.duplicate(true);raro.oferta=["nada"]
 check(not Ben.valido(roto) and not Ben.valido(raro),"Nivel imposible o reliquia inventada se rechazan")
 var otra=Ben.new();otra.restaurar(d,p,s)
 check(otra.niveles==b.niveles and otra.oferta==b.oferta and otra.nivel_jugador==7 and otra.extra==2 and otra.empuje==3 and otra.angel and not otra.antigua and p.arcade_vida_max==60,"Continuar devuelve mejoras, nivel y manos pendientes")
 var previo=s.duplicate(true);previo.erase("empuje");check(Ben.valido(previo),"Los guardados de antes siguen valiendo")
 otra.restaurar(d,p,{});check(otra.activa and otra.antigua and otra.niveles.is_empty() and p.arcade_vida_max==100,"Un guardado antiguo sigue y no se borra al morir")
 # Ángel: una sola vez.
 b.niveles={};b.angel=true;b.aplicar(d,p);p.hp=1;p.armour=0;p.arcade_invul=0.;p.safe=0.;sim.wound(p,50,Vector3.FORWARD)
 check(p.hp==50 and not b.angel,"El ángel levanta una vez")
 p.hp=1;p.arcade_invul=0.;p.safe=0.;p.hurt=0.;sim.wound(p,50,Vector3.FORWARD);check(p.hp==0,"La segunda ya no")
 print("ARCADE RELIQUIAS · ",errores," fallos")
 g.free();quit(errores)
