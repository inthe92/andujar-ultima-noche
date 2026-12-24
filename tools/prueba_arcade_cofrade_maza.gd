extends SceneTree
# Ejecución en Arcade real. El comportamiento no depende de la disponibilidad
# temporal de sprites (se integra una hoja propia por separado).
const Clan=preload("res://noche/cofradia.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 var alias="cofrade_maza"
 check(dem.ESPECIES.has("cofrade") and dem.ESPECIES.has(alias),"Conserva cofrade original y pesado")
 var row=dem.ESPECIES[alias]
 check(row.hp>dem.ESPECIES.cofrade.hp and row.vel<dem.ESPECIES.cofrade.vel and not row.lanz and row.ola==7,"Pesado resistente lento de contacto desde ola 7")
 var arte=dem.manifest.has(alias)
 if not arte:dem.manifest[alias]={}
 # Sorteos deterministas con la nueva especie habilitada.
 var tempranos=0;var maximo=0;var total=0;var cap=true
 for ola in range(1,21):
  var cantidad=0
  for i in 90:
   var a=dem.elegir(ola,90-i,d.rng,false)
   if a==alias:
    cantidad+=1
    if ola<7:tempranos+=1
   cap=cap and dem.elegir(ola,90-i,d.rng,false,2)!="cofrade_maza"
  maximo=maxi(maximo,cantidad);total+=cantidad
 check(cap and tempranos==0 and total>0 and maximo<=2,"Aparición desde 7, escasa, máximo dos por oleada")
 check(dem.elegir(15,1,d.rng,true)=="mayordomo_caos" and dem.elegir(20,1,d.rng,true)=="virgen_noche","Jefes finales propios diferenciados")
 # Aparece realmente mediante director en oleada 7 y nunca rompe MAX_VIVOS.
 dem.vistos.erase(alias);dem.maza_ola=-1
 d.ronda=7;d.pendientes=20;d.siguiente=0.;d.lote=3;d.pausa=500.;p.safe=999.
 d.actualizar(sim,.25)
 var pesados=sim.enemies.filter(func(e):return e.get("brutal","")==alias)
 check(pesados.size()==1 and d.vivos(sim)<=d.MAX_VIVOS,"Director crea un pesado real sin ampliar cap")
 if pesados.is_empty():quit(1);return
 var e=pesados[0]
 check(e.life>dem.ESPECIES.cofrade.hp and e.brutal_velocidad==row.vel and not e.get("jefe_arcade",false),"No es jefe, estadísticas propias")
 sim.enemies.clear();sim.enemies.append(e)
 p.safe=0.;p.hp=100;p.armour=0;p.hurt=0.;p.p=d.natal
 var cercanos=d.puntos.filter(func(q):return q.distance_to(p.p)>1.4 and q.distance_to(p.p)<=2.35 and sim.level.visible(q+Vector3.UP*.8,p.p+Vector3.UP*.7))
 check(not cercanos.is_empty(),"Zona próxima navegable y visible")
 e.p=cercanos[0];e.home=e.p;e.delay=0.;e.charge=0.;e.release=0.
 var original=e.p
 sim.monsters(.05)
 check(e.charge>0. and p.hp==100 and e.maza_tipo==0,"Primer golpe telegrafiado, sin daño de inicio")
 check(d.resaca.area.indice(e.id)>=0 and not d.resaca.area.efectos[d.resaca.area.indice(e.id)].impacto,"Círculo de aviso visible antes del impacto")
 for i in 12:sim.monsters(.05)
 check(p.hp==100 and e.p.distance_to(original)<.03,"Permanece quieto durante aviso")
 for i in 7:sim.monsters(.05)
 check(p.hp==100-e.brutal_dmg and e.release>0. and sim.bolts.is_empty() and not d.resaca.efectos.is_empty(),"Golpe al suelo consume fase real y causa daño cercano sin proyectiles")
 check(d.resaca.area.indice(e.id)>=0 and d.resaca.area.efectos[d.resaca.area.indice(e.id)].impacto,"El gráfico pasa a impacto justo al causar daño")
 p.hp=100;p.hurt=0.;e.delay=0.;e.release=0.;e.charge=0.
 # Siguiente ataque alterna a barrido; objetivo se aleja detrás de la maza.
 var a=dem.preparar_maza(e,p,.01)
 check(a==1 and e.maza_tipo==1,"Segunda fase es barrido")
 var rumbo=e.maza_rumbo
 p.p=e.p-rumbo*1.5
 for i in 25:
  var accion=dem.preparar_maza(e,p,.04)
  if accion==2:dem.golpe_maza(sim,d,e,p)
 check(p.hp==100 and e.maza_rumbo==rumbo,"Salir detrás del arco evita barrido; rumbo no sigue al jugador")
 p.p=e.p+rumbo*1.5;p.hurt=0.;e.maza_tipo=1
 if not sim.level.visible(e.p+Vector3.UP*.8,p.p+Vector3.UP*.7):p.p=cercanos[0]
 dem.golpe_maza(sim,d,e,p)
 check(p.hp==100-maxi(1,e.brutal_dmg-4),"Barrido frontal cercano causa daño diferenciado")
 p.hp=100;p.hurt=0.;p.p=e.p+Vector3.UP*2.0;dem.golpe_maza(sim,d,e,p)
 check(p.hp==100,"Altura de plataforma evita contacto")
 check(d.resaca.efectos.size()<=d.resaca.MAX_FX and dem.DURACION_CENIZA==2.2 and dem.MAX_CADAVERES==36,"Efectos y cenizas conservan límites")
 if arte:
  # Contrato visual propio, incluyendo fase golpe y barrido.
  var data=dem.manifest[alias]
  check(data.states.walk.size()==1 and data.frames[data.states.walk[0]].size()==8,"Seis vistas reales, ocho ángulos vía espejos sin inventar marcha")
  e.p=original;e.life=row.hp;e.release=0.;e.charge=.65;e.flash=0.;e.maza_tipo=0
  var inicio=dem.info_frame(e,p.p,0.)
  e.charge=0.;e.release=dem.MAZA_RELEASE;var impacto=dem.info_frame(e,p.p,0.)
  e.maza_tipo=1;var barrido=dem.info_frame(e,p.p,0.)
  check(not inicio.is_empty() and not impacto.is_empty() and inicio.frame!=impacto.frame,"Golpe muestra fase de aviso y contacto")
  check(data.states.has("attack_sweep") and not barrido.is_empty() and barrido.frame!=impacto.frame,"Barrido usa secuencia de arte propia")
  e.life=0.;e.dead=0.;d.baja(p,e)
  check(e.get("arcade_muerte_registrada",false) and dem.muertes.any(func(m):return m!=null and m.e.get("brutal","")==alias),"Muerte propia entra en pool de cenizas")
 else:
  dem.manifest.erase(alias)
  print("ARTE PENDIENTE: mecánica verificada; assets en integración separada")
 g.queue_free();await process_frame
 print("ARCADE COFRADE MAZA · ",errores," fallos");quit(errores)
