extends SceneTree
# La propia escena, todos los sprites de la ampliación, y dos perfiles de ataque.
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 p.safe=999.
 var nuevos=dem.ESPECIES.keys().filter(func(a):return dem.ESPECIES[a].get("especial",false))
 var tipos=0
 var memoria=0
 for alias in nuevos:
  check(dem.manifest.has(alias),"Hoja completa: "+alias)
  if not dem.manifest.has(alias):continue
  var man=dem.manifest[alias]
  check(dem.hoja_direccional(man) and man.states.attack.size()>=2 and man.states.death.size()>=(4 if alias in ["egilona","anima"] else 5),"Ángulos y animaciones reales: "+alias)
  if dem.ESPECIES[alias].ola<99:
   for item in man.files.values():memoria+=int(item.w)*int(item.h)*4
  sim.enemies.clear();sim.add_enemy(d.natal,dem.ESPECIES[alias].k)
  var e=sim.enemies.back();dem.configurar(e,alias,20);e.arcade=true
  e.brutal_rumbo=Vector3.BACK
  var direcciones={}
  for i in 8:
   var cam=e.p+Vector3.BACK.rotated(Vector3.UP,float(i)*TAU/8.)*8.
   var f=dem.info_frame(e,cam,0.)
   if not f.is_empty():direcciones[f.angulo]=true
  check(direcciones.size()==8,"Ocho direcciones en escena: "+alias)
  if e.brutal_maza:
   p.p=e.p+Vector3(0,0,1.9);e.delay=0.;e.flash=0.
   check(dem.preparar_maza(e,p,.01)==1,"Ataque de área avisa: "+alias)
   var released=false
   for i in 30:
    if dem.preparar_maza(e,p,.05)==2:released=true;break
   check(released,"Ataque de área libera: "+alias)
   sim.bolts.clear();dem.golpe_maza(sim,d,e,p)
   check(sim.bolts.is_empty(),"Sin proyectil en ataque de área: "+alias)
   tipos+=1
  else:
   sim.bolts.clear();p.p=e.p+Vector3(0,0,9.);e.aim=p.p+Vector3.UP*1.1
   sim.enemy_attack(e,p,9.)
   # El que embiste con el cuerpo no tira nada.
   if dem.ESPECIES[alias].bolt<0:check(sim.bolts.is_empty(),"Sin proyectil a distancia: "+alias)
   else:check(sim.bolts.size()==e.brutal_rafaga and sim.bolts.size()<=Clan.BOLT_CAP and sim.bolts.all(func(b):return b.kind>=4 and b.has("arte_proyectil")),"Abanico de proyectiles acotado: "+alias)
   tipos+=1
  e.life=0.;e.dead=.1
  check(not dem.info_frame(e,p.p,0.).is_empty(),"Pose de cenizas renderizable: "+alias)
 # Todas las variantes a distancia del elenco, incluso las originales,
 # usan la nueva familia y jamás medallas o ramos en Arcade.
 var artes={}
 for alias in dem.ESPECIES:
  sim.enemies.clear();sim.add_enemy(d.natal,dem.ESPECIES[alias].k)
  var e=sim.enemies.back();dem.configurar(e,alias,20);e.arcade=true
  if e.brutal_bolt<0:continue
  p.p=e.p+Vector3.BACK*6.;e.aim=p.p+Vector3.UP
  for alt in [false,true]:
   sim.bolts.clear();e.especial_alt=alt;sim.enemy_attack(e,p,6.)
   for b in sim.bolts:
    check(b.kind>=4 and b.has("arte_proyectil"),"Sin ofrendas antiguas: "+alias)
    if b.has("arte_proyectil"):artes[b.arte_proyectil]=true
 check(artes.size()>=12,"Al menos doce familias visuales nuevas utilizadas")
 # Impacto real: contacto de proyectil con el jugador dispara la animación,
 # sin modificar reglas de daño ni dejarlo vivo en el pool de simulación.
 sim.enemies.clear();sim.bolts.clear();p.p=d.natal;p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_invul=0.
 var disponibles=d.puntos.filter(func(q):return q.distance_to(p.p)>1.2 and q.distance_to(p.p)<4. and sim.level.visible(q+Vector3.UP,p.p+Vector3.UP))
 check(not disponibles.is_empty(),"Hay punto visible para comprobar impacto")
 if not disponibles.is_empty():
  var at:Vector3=disponibles[0]+Vector3.UP*1.08
  var pecho:Vector3=p.p+Vector3.UP*1.08
  sim.bolts.append({"kind":4,"p":at,"v":(pecho-at).normalized()*12.,"g":0.,"life":1.,"dmg":15,"owner":9999,"familia":"test","arte_proyectil":4})
  sim.step_bolts(.40)
  check(p.hp==85 and sim.bolts.is_empty() and d.resaca.proyectiles.impactos.size()==1 and d.resaca.proyectiles.impactos[0].arte==4,"Impacto real daña y reproduce el estallido de cruz")
  d.resaca.proyectiles.actualizar(.6)
  check(d.resaca.proyectiles.impactos.is_empty(),"Impacto caduca y no acumula efectos")

 check(tipos==nuevos.size() and memoria<38*1048576,"Coste de texturas de la ampliación acotado: %.2f MiB"% (memoria/1048576.))
 d.rng.seed=121
 var vistos={}
 var jefes={}
 for ronda in range(1,21):
  for i in 70:
   var alias=dem.elegir(ronda,70-i,d.rng,false)
   if not alias.is_empty():vistos[alias]=true
  if ronda%5==0:jefes[ronda]=dem.elegir(ronda,1,d.rng,true)
 check(jefes==dem.ELITES,"Cuatro grandes jefes distintos")
 check(vistos.has("demonio_alada"),"Incensaria alada aparece a partir de la oleada nueve")
 var alada=dem.manifest.get("demonio_alada",{})
 if not alada.is_empty():
  var base=alada.frames[alada.states.idle[0]]
  check(base.size()==8 and base.values().map(func(v):return v.name).size()==8 and base.values().all(func(v):return not v.flip),"Ocho vistas originales sin espejos en la Incensaria")
  var unicos={}
  for v in base.values():unicos[v.name]=true
  check(unicos.size()==8,"Las ocho poses de reposo no son fotogramas duplicados")
  sim.enemies.clear();sim.add_enemy(d.natal,dem.ESPECIES.demonio_alada.k)
  var e=sim.enemies.back();dem.configurar(e,"demonio_alada",9);e.arcade=true
  check(e.brutal_flota>1. and e.brutal_rafaga==2 and e.brutal_proyectil==0,"Incensaria tiene el perfil aéreo propio")
  p.p=e.p+Vector3.BACK*6.;e.aim=p.p+Vector3.UP
  e.especial_alt=true;sim.bolts.clear();sim.enemy_attack(e,p,6.)
  check(sim.bolts.size()==1 and sim.bolts[0].arte_proyectil==9,"Ataque alternativo de incensario con una sola descarga")
  e.release=.2
  check(d.resaca.multiplicador(e,Arms.BALLESTA)>d.resaca.multiplicador(e,Arms.SIDEARM) and d.resaca.multiplicador(e,Arms.RIFLE)>1.,"Armas especializadas contra la criatura aérea")
 check(vistos.has("borracha_infernal"),"Borracha infernal aparece en las hordas desde oleada cinco")
 var borracha=dem.manifest.get("borracha_infernal",{})
 if not borracha.is_empty():
  var vista_b=borracha.frames[borracha.states.idle[0]]
  var distintas={}
  for v in vista_b.values():distintas[v.name]=true
  check(distintas.size()==8 and vista_b.values().all(func(v):return not v.flip),"Borracha: ocho vistas originales sin espejos")
  sim.enemies.clear();sim.add_enemy(d.natal,dem.ESPECIES.borracha_infernal.k)
  var e=sim.enemies.back();dem.configurar(e,"borracha_infernal",9);e.arcade=true
  p.p=d.natal+Vector3.BACK*6.;e.aim=p.p+Vector3.UP
  e.especial_alt=false;sim.bolts.clear();sim.enemy_attack(e,p,6.)
  check(sim.bolts.size()==1,"A distancia lanza un proyectil")
  e.especial_alt=true;sim.bolts.clear();p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_invul=0.
  var cerca=d.puntos.filter(func(q):return q.distance_to(e.p)>.5 and q.distance_to(e.p)<2.2 and sim.level.visible(q+Vector3.UP*.75,e.p+Vector3.UP*.75))
  if not cerca.is_empty():
   p.p=cerca[0];sim.enemy_attack(e,p,p.p.distance_to(e.p))
   check(sim.bolts.is_empty() and p.hp<100,"La estocada sólo daña de cerca")
  else:check(false,"Punto de prueba de contacto accesible")
  p.p=e.p+Vector3.BACK*6.;p.hp=100;p.safe=0.;p.hurt=0.
  sim.enemy_attack(e,p,6.)
  check(p.hp==100 and sim.bolts.is_empty(),"La estocada no alcanza desde lejos")
 check(not vistos.has("virgen_noche") and not vistos.has("portador_trono"),"Jefes exclusivos nunca aparecen como horda")
 check(vistos.has("nazareno_fuego") and vistos.has("tamborilero_animas") and vistos.has("cantora_saetas"),"Variantes especiales aparecen entre la horda")
 g.queue_free();await process_frame
 print("ARCADE ELENCO RITUAL · ",errores," fallos");quit(errores)
