extends SceneTree
const Actos=preload("res://noche/arcade/actos.gd")
# Ejecución: --headless --path . --script res://tools/prueba_arcade_ritmo.gd -- --centro --arcade --solo
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 # Verificación de todos los grupos planificados, sin mover al jugador.
 var grupos_validos=true;var variedad=true;var total=0
 for ronda in range(1,21):
  d.ronda=ronda-1;d.empezar(p)
  var suma=0.;var normales=0
  for n in d.grupos:normales+=n
  for x in d.separaciones:suma+=x
  grupos_validos=grupos_validos and normales==d.pendientes-1 and d.grupos.max()<=Actos.grupo(ronda)+1 and d.separaciones.size()==d.grupos.size()-1 and absf(suma-Actos.ventana(ronda))<.01
  variedad=variedad and d.separaciones.max()-d.separaciones.min()>1.0
  total+=d.pendientes
  print("OLA ",ronda,": ",d.grupos," · pausas ",snappedf(d.separaciones.min(),.01),"–",snappedf(d.separaciones.max(),.01)," s")
 var tabla=0
 for n in range(1,21):tabla+=Actos.demonios(n)
 check(grupos_validos and total==tabla,"20 planes conservan las %d apariciones, la ventana de cada acto y el jefe reservado"%tabla)
 check(variedad,"Intervalos cortos y largos diferenciados en todas las olas")
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 d.rng.seed=20261223;sim.rng.seed=1703;p.safe=99999.
 var jefes={};var normales_vivos=0;var firmas={};var transicion=0;var respira=0;var cap=0
 var fin=0.;var last_wave=0;var comienzo=0.;var duraciones=[]
 # Simulación ideal acelerada: cada grupo cae inmediatamente para medir
 # el reloj mínimo sin inventar una partida humana.
 var companeros=0
 for i in 8400:
  sim.timer+=.25;d.actualizar(sim,.25)
  if d.ronda!=last_wave:
   if last_wave>0:duraciones.append(sim.timer-comienzo)
   last_wave=d.ronda;comienzo=sim.timer
   if d.iglesia:transicion=d.ronda
  cap=maxi(cap,d.vivos(sim))
  if d.anuncio.begins_with("RESPIRA"):respira+=1
  var pareja=0
  for e in sim.enemies:
   if not d.demonios.manifest.has(e.get("brutal","")):errores+=1
   if e.get("jefe_arcade",false):
    # Los de leyenda en pareja salen a la vez: sólo el primero abre la ola.
    pareja+=1
    var dobles:bool=e.has("ley") and d.leyendas.PAREJAS.has(d.leyendas.jefe_de(d.ronda))
    if d.vivos(sim)!=(3-pareja if dobles else 1) or d.pendientes!=0 or (jefes.has(d.ronda) and pareja<2):errores+=1
    jefes[d.ronda]=e.jefe_nombre
    if pareja==2:companeros+=1
   else:normales_vivos+=1
   e.life=0.;p.kills+=1;d.baja(p,e)
  sim.enemies.clear();d.tras_tick(sim)
  if sim.finished:
   fin=sim.timer;duraciones.append(fin-comienzo);break
 print("Duraciones ideales de las olas: ",duraciones," · total ",fin)
 check(fin>=1500. and fin<=1980. and d.victoria and d.superadas==20,"Matando al instante y sin mejoras, entre 25 y 33 minutos: %.0f"%(fin/60.))
 check(jefes.size()==20 and transicion==20 and normales_vivos==total-20 and p.kills==total+companeros,"Un cierre jefe por ola; iglesia en 20; sin perder apariciones")
 check(cap<=d.MAX_VIVOS and respira>0,"Cap intacto y aviso de respiro visible")
 sim.finished=false
 var previa=d.ronda
 for i in 100:
  sim.timer+=.25;d.actualizar(sim,.25)
  if d.ronda>previa:break
 check(d.ronda==21 and d.iglesia and not sim.finished,"Modo infinito continúa con la misma lógica")
 # Prueba de presión: un grupo parcial espera las plazas en lugar de
 # descartarlas o lanzar la pausa larga antes de completarse.
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1];d.ronda=16;d.empezar(p)
 var objetivo=d.grupo_restante
 d.rng.seed=42
 for i in d.MAX_VIVOS-1:
  sim.add_enemy(d.puntos[(i+100)%d.puntos.size()],0)
 d.siguiente=0.;d.actualizar(sim,.01)
 check(d.vivos(sim)==d.MAX_VIVOS and d.grupo_restante==objetivo-1,"Grupo parcial respeta cap y conserva deuda")
 sim.enemies.clear();d.siguiente=0.;d.actualizar(sim,.01)
 check(d.vivos(sim)==objetivo-1 and d.grupo_indice==1 and d.grupo_restante==d.grupos[1],"Completa grupo antes de la siguiente pausa")
 g.queue_free();await process_frame
 print("ARCADE RITMO · ",errores," fallos");quit(errores)
