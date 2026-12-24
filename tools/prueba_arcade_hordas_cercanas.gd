extends SceneTree
# Comprueba el director real en toda la componente de navegación y el
# traslado de una horda cuando el jugador cambia radicalmente de barrio.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func plana(a:Vector3,b:Vector3)->float:return Vector2(a.x-b.x,a.z-b.z).length()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 p.safe=999.;d.rng.seed=20261224
 var sitios:Array[Vector3]=[]
 var barrios={}
 for q in d.puntos:
  var barrio=sim.level.district(q)
  if not barrios.has(barrio):barrios[barrio]=[]
  barrios[barrio].append(q)
 for barrio in barrios:
  var qs:Array=barrios[barrio]
  for frac in [0.,.25,.5,.75,1.]:sitios.append(qs[roundi(float(qs.size()-1)*frac)])
 for i in range(0,d.puntos.size(),29):sitios.append(d.puntos[i])
 var validos=0;var jefes=0;var maximo=0.;var media=0.;var fuera:Array=[]
 for n in sitios.size():
  p.p=sitios[n];p.dir=Vector2(float(n%8)*TAU/8.,0.)
  var a=d.punto(sim,p);var j=d.punto_jefe(sim,p)
  if a.is_finite() and plana(a,p.p)>=4.5 and plana(a,p.p)<=d.DIST_FLEX and not sim.level.blocked(a,.54):
   validos+=1;maximo=maxf(maximo,plana(a,p.p));media+=plana(a,p.p)
  else:fuera.append([sim.level.district(p.p),p.p,a])
  if j.is_finite() and plana(j,p.p)>=4.5 and plana(j,p.p)<=d.DIST_FLEX and not sim.level.blocked(j,.74):jefes+=1
 print("APARICIONES MUESTRA ",sitios.size()," horda ",validos," jefes ",jefes," MEDIA ",media/maxi(1,validos)," MÁXIMO ",maximo)
 if not fuera.is_empty():print("POSICIONES SIN CANDIDATO ",fuera)
 check(validos==sitios.size() and jefes==sitios.size(),"Hordas y jefes cercanos en todas las ubicaciones muestreadas")
 check(media/maxi(1,validos)<15.,"Distancia media inferior a 15m")
 # El jugador puede estar encima de un coche o altillo: el origen se
 # aproxima a la calle, no a otra parte del mapa por su altura.
 p.p=sitios[sitios.size()/2]+Vector3.UP*3.2
 var alto=d.punto(sim,p)
 check(alto.is_finite() and plana(alto,p.p)<=d.DIST_FLEX,"Aparición cercana también desde altura")
 # Tras cruzar de un extremo a otro, la presión regresa rápidamente.
 sim.enemies.clear()
 var remoto=d.natal
 var lejos=d.puntos.reduce(func(a,b):return b if plana(b,remoto)>plana(a,remoto) else a,d.natal)
 p.p=lejos
 var direccion=(p.p-remoto).slide(Vector3.UP).normalized()
 p.dir=Vector2(atan2(direccion.x,-direccion.z),0.)
 for i in 6:
  sim.add_enemy(remoto,0);sim.enemies.back().arcade=true
 var identidades=sim.enemies.map(func(e):return e.id)
 var vidas=sim.enemies.map(func(e):return e.life)
 var score=d.puntuacion
 var bajas=p.kills
 var anterior=d.recuperados
 for i in 12:d.vigilar_rezagados(sim,p,.65)
 var cercanos=sim.enemies.filter(func(e):return plana(e.p,p.p)<=d.DIST_FLEX).size()
 check(cercanos==6 and d.recuperados-anterior==6,"La horda rezagada vuelve a distancia jugable en menos de ocho segundos")
 check(sim.enemies.map(func(e):return e.id)==identidades and sim.enemies.map(func(e):return e.life)==vidas and d.puntuacion==score and p.kills==bajas,"No elimina, duplica, cura ni regala bajas")
 check(sim.enemies.all(func(e):return plana(e.p,p.p)>=4.5 and (not sim.level.visible(p.p+Vector3.UP*1.35,e.p+Vector3.UP*.9) or direccion.dot((e.p-p.p).slide(Vector3.UP).normalized())<-.25)),"Reubicación fuera de vista o detrás, nunca encima")
 # La última ola mantiene la misma selección en la iglesia.
 sim.enemies.clear();d.ronda=19;d.superadas=19;d.pendientes=0;d.pausa=0.;d.jefe_derrotado=true
 check(g.entrar_iglesia_arcade(),"San Miguel accesible")
 for q in [d.natal,d.puntos[d.puntos.size()/2],d.puntos.back()]:
  p.p=q;var dest=d.punto(sim,p)
  check(dest.is_finite() and plana(dest,p.p)>=3.8 and plana(dest,p.p)<=17.,"Cerca dentro de San Miguel")
 g.queue_free();await process_frame
 print("ARCADE HORDAS CERCANAS · ",errores," fallos");quit(errores)
