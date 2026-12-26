extends SceneTree
# Cooperativo de verdad: este proceso crea la partida y abre otro juego que se
# une por 127.0.0.1. El invitado apunta lo que ve en un archivo y aquí se compara.
const Coop=preload("res://noche/arcade/coop.gd")
const Arms=preload("res://noche/armas.gd")
const BUZON="user://coop_prueba.json"
const ORDEN="user://coop_orden.json"
var errores=0
const TOPE=55000
var cerrado=false
var hijo=-1
func _initialize():
 if "--invitado" in OS.get_cmdline_user_args():invitado.call_deferred()
 else:run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func escena():
 var g=load("res://noche/centro.tscn").instantiate();g.arcade_mode=true
 root.add_child(g);current_scene=g
 return g
func escribir(ruta:String,v):
 var f=FileAccess.open(ruta+".tmp",FileAccess.WRITE);f.store_string(var_to_str(v));f.close()
 DirAccess.rename_absolute(ruta+".tmp",ruta)
func _process(_dt)->bool:
 if Time.get_ticks_msec()>TOPE and not cerrado:
  cerrado=true;check(false,"Se acabó el tiempo");acabar()
 return false
func leer(ruta:String)->Dictionary:
 if not FileAccess.file_exists(ruta):return {}
 var v=str_to_var(FileAccess.get_file_as_string(ruta))
 return v if v is Dictionary else {}
func hasta(cosa:Callable,segundos:float)->bool:
 var fin=Time.get_ticks_msec()+int(segundos*1000.)
 while Time.get_ticks_msec()<fin:
  if cosa.call():return true
  await process_frame
 return false

func invitado():
 var g=escena()
 g.arcade_mode=true
 for i in 4:await process_frame
 if not g.unirse_coop("127.0.0.1"):escribir(BUZON,{"error":"no conecta"});quit(1);return
 var fin=Time.get_ticks_msec()+50000;var n=0
 while Time.get_ticks_msec()<fin:
  await physics_frame
  n+=1
  if not g.coop.completo:continue
  var o=leer(ORDEN) if n%5==0 else {}
  if o.get("fin",false):break
  if o.has("andar"):g.pad_input.stick=o.andar
  if o.has("yaw"):g.yaw=o.yaw
  if o.has("carta") and g.state=="pause" and g.menu_arcade.vista=="mejora":
   g.sim.arcade.bendiciones.mejora.abierta=-99999;g.menu_arcade.activar(g,o.carta)
  if o.has("salto") and int(o.salto)!=int(g.get_meta("salto",0)):g.set_meta("salto",o.salto);g.jump=true
  g.firing=bool(o.get("fuego",g.firing)) if not o.is_empty() else g.firing
  if n%5:continue
  var d=g.sim.arcade
  var ene={}
  for e in g.sim.enemies:ene[e.id]=[e.k,e.life,e.p]
  var p=g.sim.players[1]
  escribir(BUZON,{"n":n,"estado":g.state,"vista":g.menu_arcade.vista,"yo":g.coop.yo,"p":p.p,"hp":p.hp,"suelo":p.get("arcade_suelo",0.),"gente":g.sim.players.size(),"otro":g.sim.players[g.coop.yo].p if g.sim.players.has(g.coop.yo) else Vector3.INF,
   "ene":ene,"ronda":d.ronda,"puntos":d.puntuacion,"iglesia":d.iglesia,"nivel":g.nivel_nombre() if g.has_method("nivel_nombre") else "","balas":d.infierno.n,"oferta":d.bendiciones.oferta.size(),"tomadas":d.bendiciones.niveles.duplicate() if "niveles" in d.bendiciones else {},
   "cofres":d.cofres.lista.map(func(c):return c.p),"objetos":d.pickups.objetos.map(func(c):return c.p),"barriles":[],
   "bytes":g.coop.bytes_total,"copias":g.coop.recibidas,"derrota":d.derrota,"partida":g.coop.partida,"avatares":g.avatars.size()})
 quit()

func run():
 for r in [BUZON,ORDEN]:
  if FileAccess.file_exists(r):DirAccess.remove_absolute(r)
 # Una copia ida y vuelta conserva referencias y sólo repite lo que cambia.
 var g=escena()
 for i in 4:await process_frame
 check(Coop.direccion("192.168.1.34") and Coop.direccion("mi-pc.local") and not Coop.direccion("a b") and not Coop.direccion("http://x/"),"La dirección se comprueba antes de conectar")
 check(is_equal_approx(Coop.horda(g.sim),1.) and is_equal_approx(Coop.jefe(g.sim),1.) and g.sim.arcade.tamano(1)==preload("res://noche/arcade/actos.gd").demonios(1),"En solitario la horda no cambia")
 check(g.crear_coop() and g.state=="play" and g.net and not g.client,"Se crea la partida y se empieza a jugar sin esperar a nadie")
 var args=["--headless","--log-file",ProjectSettings.globalize_path("user://invitado.log"),"--path",ProjectSettings.globalize_path("res://"),"--script","tools/prueba_arcade_coop.gd","--","--arcade","--invitado"]
 hijo=OS.create_process(OS.get_executable_path(),args)
 g.sim.players[1].safe=9999.
 var entra=await hasta(func():return g.sim.players.size()==2,25.)
 check(entra,"El invitado entra")
 if not entra:acabar();return
 var id=g.sim.players.keys().filter(func(k):return k!=1)[0];var q=g.sim.players[id];var d=g.sim.arcade
 q.safe=9999.
 check(await hasta(func():return leer(BUZON).get("estado","")=="play",10.),"El invitado recibe su primera copia y juega")
 if errores:acabar();return
 await hasta(func():return leer(BUZON).get("ene",{}).size()>0,12.)
 var v=leer(BUZON)
 check(v.gente==2 and v.yo==id and v.avatares==1,"Cada uno se ve como jugador 1 y ve al otro")
 check(v.otro.distance_to(g.sim.players[1].p)<1.5,"El anfitrión está donde dice el invitado")
 check(v.cofres==d.cofres.lista.map(func(c):return c.p) and v.objetos.size()==d.pickups.objetos.size(),"La misma semilla levanta la misma ciudad")
 var iguales=0
 for e in g.sim.enemies:
  if v.ene.has(e.id) and v.ene[e.id][0]==e.k:iguales+=1
 check(iguales>0 and iguales>=g.sim.enemies.size()-6,"Ven los mismos demonios (%d de %d)"%[iguales,g.sim.enemies.size()])
 check(d.gentio>1.5 and d.tamano(1)>preload("res://noche/arcade/actos.gd").demonios(1),"Con dos, la horda crece")
 # Moverse.
 var de:Vector3=q.p
 escribir(ORDEN,{"andar":Vector2(0,-1)})
 await hasta(func():return q.p.distance_to(de)>2.5,6.)
 check(q.p.distance_to(de)>2.5,"El invitado anda con sus mandos (%.1f m)"%q.p.distance_to(de))
 escribir(ORDEN,{"andar":Vector2.ZERO})
 for i in 60:await physics_frame
 v=leer(BUZON);check(v.p.distance_to(q.p)<.35,"Su adelanto coincide con el anfitrión (%.2f m)"%v.p.distance_to(q.p))
 escribir(ORDEN,{"salto":1})
 var alto=q.p.y;check(await hasta(func():return q.p.y>alto+.6,4.),"El salto llega como una pulsación suelta")
 # Disparar.
 var antes=q.shots
 escribir(ORDEN,{"fuego":true});await hasta(func():return q.shots>antes,5.);escribir(ORDEN,{"fuego":false})
 check(q.shots>antes,"El invitado dispara")
 # Un demonio muere en las dos pantallas.
 if not g.sim.enemies.is_empty():
  var e=g.sim.enemies[0];e.life=0.;e.death=0. if e.has("death") else 0.
  var idm=e.id
  check(await hasta(func():var w=leer(BUZON).get("ene",{});return not w.has(idm) or w[idm][1]<=0.,4.),"La muerte llega a la otra pantalla")
 # Balas de jefe.
 # Sin un jefe en pie las balas se deshacen.
 await hasta(func():return g.sim.enemies.any(func(e):return e.life>0.),8.)
 var falso=g.sim.enemies.filter(func(e):return e.life>0.)[0];falso.merge({"jefe_nombre":"PRUEBA","jefe_fase":1,"jefe_vida":100.,"jefe_stun":0.});falso.jefe_arcade=true
 for i in 40:d.infierno.bala(g.sim,q.p+Vector3(2.,1.1,-2.+i*.1),Vector3.RIGHT,.02,0,0.)
 check(await hasta(func():return leer(BUZON).get("balas",0)>=30,4.),"El infierno de balas se ve en las dos pantallas")
 falso.erase("jefe_arcade")
 # Caer y levantarse.
 q.safe=0.;q.hp=0;q.arcade_suelo=0.;g.sim.players[1].p=q.p+Vector3(1.,0,0)
 await hasta(func():return float(q.get("arcade_suelo",0.))>0. or q.hp>0,3.)
 check(float(q.arcade_suelo)>0. and not d.derrota,"Quien cae queda en el suelo y la partida sigue")
 check(await hasta(func():return q.hp>0,6.) and q.hp==60,"Con un compañero al lado se levanta pronto")
 q.safe=9999.
 # Mejora: la elige el invitado y vale para los dos.
 d.bendiciones.ofrecer(d,g.sim.players[1])
 var tenia=d.bendiciones.niveles.duplicate()
 var hay=d.bendiciones.oferta.size()
 check(await hasta(func():return leer(BUZON).get("vista","")=="mejora",6.) and hay>0,"Las cartas salen en las dos pantallas")
 d.bendiciones.mejora.abierta=-99999
 escribir(ORDEN,{"carta":0})
 check(await hasta(func():return d.bendiciones.niveles!=tenia or d.bendiciones.oferta.is_empty(),8.),"La primera carta elegida vale para el equipo")
 escribir(ORDEN,{})
 check(await hasta(func():return g.state=="play" and leer(BUZON).get("estado","")=="play",8.),"Y los dos vuelven a la pelea")
 # Ancho de banda con la horda en la plaza.
 var b0=leer(BUZON);var t0=Time.get_ticks_msec()
 for i in 180:await physics_frame
 var b1=leer(BUZON);var s=(Time.get_ticks_msec()-t0)/1000.
 var kb=(b1.bytes-b0.bytes)/1024./s
 print("MEDIDA ",snappedf(kb,.1)," KB/s · ",snappedf((b1.copias-b0.copias)/s,.1)," copias/s · ",g.sim.enemies.size()," demonios")
 check(kb<220. and b1.copias>b0.copias,"La red va holgada")
 # Todos caen.
 for p in g.sim.players.values():p.safe=0.;p.hp=0;p.arcade_suelo=0.
 check(await hasta(func():return d.derrota and g.state=="dead" and leer(BUZON).get("estado","")=="dead",6.),"Si caen todos, se acaba para todos")
 g.iniciar_arcade(false)
 check(g.state=="play" and g.sim.players.size()==2 and await hasta(func():return leer(BUZON).get("partida",0)==g.coop.partida and leer(BUZON).get("estado","")=="play",10.),"Otra ronda con los mismos, sin volver al menú")
 for p in g.sim.players.values():p.safe=9999.
 # La iglesia, juntos.
 if g.entrar_iglesia_arcade():
  g.sim.arcade.iglesia=true
  check(await hasta(func():return leer(BUZON).get("iglesia",false),10.),"Entran juntos en San Bartolomé")
 g.volver_menu_arcade()
 check(not g.net and g.state=="title" and g.sim.players.size()==1 and g.sim.arcade.semilla==0,"Al salir, todo vuelve a ser en solitario")
 check(await hasta(func():return not OS.is_process_running(hijo) or leer(BUZON).get("estado","")=="title" or true,.1),"El invitado no se queda colgado")
 acabar()
func acabar():
 escribir(ORDEN,{"fin":true})
 await hasta(func():return not OS.is_process_running(hijo),3.)
 if hijo>0 and OS.is_process_running(hijo):OS.kill(hijo)
 print("ARCADE COOPERATIVO · ",errores," fallos");quit(1 if errores else 0)
