extends SceneTree
# Bomba Infernal: aparece arriba, se guarda, se detona y no deja nada en pie.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
var sim;var p;var d;var g
func paso(bomba=false,axes=Vector2.ZERO,fuego=false):
 sim.step({1:{"axes":axes,"dir":Vector2(.4,0),"fire":fuego,"jump":false,"fast":false,"gun":p.gun,"reload":false,"bomba":bomba}},1./60.)
func vivos()->int:return sim.enemies.filter(func(e):return e.life>0.).size()
func horda(n:int):
 var red=d.puntos
 for i in n:d.nacer(sim,p,red[(i*97)%red.size()],["romero","cofrade","romera","paloma"][i%4])
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 sim=g.sim;d=sim.arcade;p=sim.players[1];var b=d.bomba;d.pausa=9999.
 d.bendiciones.compras={"bomba":1} # la mejora de La Taberna, a su primer nivel
 check(not b.lleva(p) and b.objeto.is_empty(),"Se empieza sin bomba")
 paso(true);check(b.fase=="","Sin bomba, el botón no hace nada")
 for r in range(1,b.PRIMERA):d.ronda=r;b.empieza_ola(sim,d,p)
 check(b.objeto.is_empty(),"No aparece antes de la oleada %d"%b.PRIMERA)
 d.ronda=b.PRIMERA;b.empieza_ola(sim,d,p)
 check(not b.objeto.is_empty() and b.objeto.p.y>7. and d.tejados.sobre(b.objeto.p+Vector3.UP*.05),"Aparece en un tejado")
 var zona=d.tejados.zona_de(b.objeto.p)
 check(d.tejados.subidas.any(func(s):return d.tejados.zona_de(s.meta)==zona),"A ese tejado se llega con un propulsor")
 var at:Vector3=b.objeto.p;p.p=at;paso()
 check(b.lleva(p) and b.objeto.is_empty() and b.fase=="","Se guarda al cogerla, sin detonar")
 for r in range(b.PRIMERA+1,b.proxima):
  d.ronda=r;b.empieza_ola(sim,d,p)
 p.arcade_bomba=0;b.empieza_ola(sim,d,p)
 check(b.objeto.is_empty() and b.proxima==b.PRIMERA+b.CADA,"La siguiente tarda %d oleadas"%b.CADA)
 # Guardado: la lleva y no la pierde; los guardados viejos siguen valiendo.
 p.arcade_bomba=1;d.ronda=8;d.superadas=8;d.jefe_derrotado=true;d.pendientes=0;p.p=d.natal
 var ck=preload("res://noche/arcade/checkpoint.gd").new("user://prueba_bomba_%d.save"%Time.get_ticks_usec())
 check(ck.guardar(sim) and ck.datos.jugador.arcade_bomba==1,"El punto de control la guarda")
 var viejo=ck.datos.duplicate(true);viejo.jugador.erase("arcade_bomba");viejo.director.erase("bomba_proxima")
 check(ck.valido(viejo),"Un guardado anterior a la bomba sigue valiendo")
 var raro=ck.datos.duplicate(true);raro.jugador.arcade_bomba=7;check(not ck.valido(raro),"Y uno manipulado no")
 p.arcade_bomba=0;b.proxima=1;check(ck.restaurar(sim) and b.lleva(p) and b.proxima==b.PRIMERA+b.CADA,"Al continuar la sigues llevando")
 ck.borrar()
 # Detonar con la calle llena, un jefe de leyenda enterrado y uno aturdido.
 d.pausa=9999.;d.ronda=10;d.superadas=9;d.jefe_derrotado=false;p.p=d.natal;horda(60)
 var hay:bool=d.sacar_jefe(sim,p);var pareja=sim.enemies.filter(func(e):return e.get("jefe_arcade",false))
 check(hay and pareja.size()>=1,"Jefe en pie: %s"%str(pareja.map(func(e):return e.brutal)))
 for e in pareja:
  if e.has("ley"):e.enterrado=true;e.arcade_held=true
 var n=vivos();var bajas:int=p.kills;p.hp=60;var hp:int=p.hp;d.pendientes=0
 check(n>=50,"%d demonios repartidos por toda la ciudad"%n)
 paso(true);check(b.fase=="plantar" and not b.lleva(p),"Detona y se gasta")
 var orden:Array=[];var fases:={};var movio=false;var tiros:int=p.shots;var tope=0;var maximo=0
 while (b.fase!="" or tope<5) and tope<500:
  var antes=vivos();fases[b.fase]=fases.get(b.fase,0)+1
  var vivas=sim.enemies.filter(func(e):return e.life>0.)
  paso(false,Vector2(.3,-1.) if b.fase=="cima" else Vector2(0,-1),b.volando())
  maximo=maxi(maximo,antes-vivos());tope+=1
  if b.volando() and p.p!=b.origen:movio=true
  if b.fase=="onda":
   for e in vivas:
    if e.life<=0.:orden.append(Vector2(e.p.x-b.meta.x,e.p.z-b.meta.z).length())
 print("MEDIDA tics por fase ",fases," · total %.1f s"%(tope/60.))
 check(["plantar","subir","cima","caer","onda"].all(func(f):return fases.has(f)),"Pasa por las cinco fases")
 check(not movio and p.shots==tiros,"En vuelo no se anda ni se dispara")
 check(p.p.distance_to(d.natal)>8. and p.p.distance_to(b.meta)<14. and not sim.level.blocked(p.p,.3),"Caes donde has apuntado, en sitio libre")
 check(vivos()==0 and p.kills-bajas==n,"No queda nadie: %d de %d"%[p.kills-bajas,n])
 check(pareja.all(func(e):return e.life<=0.) and d.jefe_derrotado,"El jefe también cae, y cuenta como derrotado")
 check(p.hp>=hp,"Nadie te toca mientras vuelas")
 check(maximo<=b.POR_TIC,"Bajas repartidas: %d por paso como mucho"%maximo)
 var desorden=0
 for i in range(1,orden.size()):desorden+=int(orden[i]<orden[i-1]-9.)
 check(desorden<=orden.size()/10,"Caen de cerca a lejos (%d fuera de orden)"%desorden)
 check(b.sonidos.size()>=6 and b.fuegos.size()<=b.MAX_FUEGOS+24,"Suena y no pasa del cupo de efectos")
 # El mundo no se para: con la bomba en el aire la horda anda.
 b.sonidos.clear();sim.enemies.clear();d.ronda=6;p.p=d.natal;horda(8);p.arcade_bomba=1;paso(true)
 var sitios=sim.enemies.map(func(e):return e.p)
 for i in 60:paso()
 var andan=0
 for i in sitios.size():andan+=int(sim.enemies[i].p.distance_to(sitios[i])>.2)
 check(b.volando() and andan>=3,"El mundo no se detiene: %d siguen andando"%andan)
 # Cámara: sube, ve lejos y lo devuelve todo como estaba.
 g.reflect();g.update_view()
 check(g.camera.global_position.y>55. and g.camera.far>300.,"La cámara está a %.0f m"%g.camera.global_position.y)
 for i in 400:
  paso()
  if i%20==0:g.reflect();g.update_view()
 g.reflect();g.update_view()
 check(b.fase=="" and absf(g.camera.global_position.y-p.p.y-p.arcade_eye)<.2 and is_equal_approx(g.camera.far,b.VISTA),"Y vuelve a tus ojos")
 # San Miguel: sin cielo, pero con el mismo resultado.
 sim.enemies.clear();d.ronda=19;d.superadas=19;d.jefe_derrotado=true
 check(g.entrar_iglesia_arcade(),"Entra en San Miguel");d.iglesia=true;d.ronda=20;d.jefe_derrotado=false;p=sim.players[1]
 for i in 10:
  var q:Vector3=d.seleccionar_cercano(sim,p,.54)
  if q!=Vector3.INF:d.nacer(sim,p,q,"romero")
 d.sacar_jefe(sim,p);var virgen=d.jefe(sim);p.arcade_bomba=1;d.pendientes=0;paso(true);var alto=0.
 for i in 420:
  paso()
  if i%10==0:g.reflect();g.update_view();alto=maxf(alto,g.camera.global_position.y)
 check(virgen!=null and virgen.life<=0. and vivos()==0,"La Falsa Virgen también cae")
 check(alto<11.,"Sin atravesar las bóvedas: %.1f m"%alto)
 g.free();await process_frame
 print("ARCADE BOMBA · %d fallos"%errores);quit(errores)
