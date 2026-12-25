extends SceneTree
# La marca dice la verdad sobre el daño, el consejo nombra un arma que sirve y la ronda invita.
const F=preload("res://noche/arcade/feedback.gd")
const Debil=preload("res://noche/arcade/debilidades.gd")
const Arms=preload("res://noche/armas.gd")
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var r=d.resaca;var w=d.debilidades
 d.pausa=500.;p.safe=999.;sim.enemies.clear();Debil.explicados.clear()
 # Marca y daño real van siempre de la mano, con las ocho armas y los dieciséis demonios.
 var mal=0;var buenos=0;var flojos=0
 for alias in d.demonios.ESPECIES:
  for gun in Arms.ARCADE_ACTIVAS:
   for release in [0.,.2]:
    var e={"brutal":alias,"release":release,"life":1000.};var ef=w.medir(r,e,gun)
    r.reducir_vida(e,100.*r.multiplicador(e,gun));var hecho=1000.-e.life
    buenos+=int(ef>0);flojos+=int(ef<0)
    if (ef>0)!=(hecho>=110.) or (ef<0)!=(hecho<=80.):mal+=1
 check(mal==0 and buenos>40 and flojos>10,"La marca coincide con el daño: %d buenos, %d flojos, %d mal"%[buenos,flojos,mal])
 var sin=[]
 for alias in d.demonios.ESPECIES:
  var gun=w.mejor(r,alias)
  if gun<0:sin.append(alias)
  elif w.medir(r,{"brutal":alias},gun)!=1:mal+=1
 check(mal==0 and sin==["borracha_infernal","virgen_noche"],"Todos tienen arma recomendada salvo "+str(sin))
 # Disparo real en la calle.
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<5. and q.distance_to(p.p)>2. and sim.level.visible(p.p+Vector3.UP,q+Vector3.UP))
 var at:Vector3=vecinos[0];var front=at-p.p;front.y=0.;front=front.normalized();var right=front.cross(Vector3.UP)
 p.dir=Vector2(atan2(front.x,-front.z),0.);p.owned=Arms.ARCADE_MASCARA;p.ammo=30;p.tube=8;p.mag=12
 var tira=func(alias,gun,release=0.):
  sim.enemies.clear();sim.add_enemy(at,d.demonios.ESPECIES[alias].k);var e=sim.enemies.back();e.arcade=true;d.demonios.configurar(e,alias,8)
  e.life=5000.;e.release=release;p.gun=gun;p.cool=0.;p.progress=0.;p.stage_r=0;sim.shoot(p,front,right);return e
 w.espera=0.;w.tiempo=0.
 tira.call("herrero_yunque",Arms.SIDEARM)
 check(p.arcade_confirm_efecto==-1 and w.tiempo>0. and "HERRERO" in w.consejo and "MEJOR CON" in w.consejo and "CUANDO ATACA" in w.consejo,"Pistola contra Herrero: gris y «%s»"%w.consejo)
 check(d.demonios.ESPECIES.herrero_yunque.nombre in w.consejo and w.con_carga(p,w.mejor(r,"herrero_yunque",p)),"El consejo nombra un arma que llevas y con munición")
 w.actualizar(20.);tira.call("herrero_yunque",Arms.SIDEARM)
 check(w.tiempo==0.,"No repite el mismo consejo")
 tira.call("herrero_yunque",Arms.SIDEARM,.2)
 check(p.arcade_confirm_efecto==1,"La pistola pasa a dorado si le das mientras ataca")
 tira.call("romero",Arms.SHOTGUN)
 check(p.arcade_confirm_efecto==1 and w.tiempo==0.,"Escopeta contra Romero: dorado y sin consejo")
 p.owned=1<<Arms.SIDEARM;tira.call("romera",Arms.SIDEARM)
 check(w.tiempo==0. and not Debil.explicados.has("romera"),"No manda a buscar un arma sellada")
 w.superadas=2;tira.call("romera",Arms.SIDEARM)
 check(p.arcade_confirm_efecto==0 and "BUSCA FUSIL" in w.consejo,"Sin el arma buena dice cuál buscar: «%s»"%w.consejo)
 w.actualizar(20.);p.arcade_berserk=5.;tira.call("caballo",Arms.SIDEARM);p.arcade_berserk=0.
 check(w.tiempo==0. and not Debil.explicados.has("caballo"),"En Berserk no interrumpe")
 var jefe={"brutal":"romero","jefe_arcade":true,"jefe_fase":3,"jefe_stun":2.}
 check(w.medir(r,jefe,Arms.SHOTGUN)==-1,"Un jefe en la caída final marca que sólo vale el remate")
 # Una explosión que mata a uno y roza a otro cuenta como baja.
 sim.enemies.clear();var seq=0
 for i in 2:
  sim.add_enemy(at,2);d.demonios.configurar(sim.enemies.back(),"cofrade",8);sim.enemies.back().life=[1.,5000.][i]
 seq=p.kills;r.pulso(sim,d,p,at,4.,60.,Color.WHITE,Arms.LANZACOHETES)
 check(p.kills==seq+1 and p.arcade_confirm_kind==F.KILL and p.arcade_confirm_efecto==1 and p.arcade_confirm_count==2,"Explosión: manda la baja y se conserva el efecto")
 # Presentación: cuatro marcas distinguibles también sin color.
 var f=F.new();var largos={};var q={}
 for caso in [[1,0],[1,1],[1,-1],[2,0],[3,0]]:
  F.registrar(q,caso[0],1,caso[1]);f.observar(q,1.+largos.size());largos[[f.largo(),f.color()]]=true
 check(largos.size()==5 and f.tono()==1.,"Cinco marcas distintas")
 F.registrar(q,1);f.observar(q,20.);check(f.last_efecto==0,"Un golpe sin arma vuelve a la marca normal")
 # Ronda invitada.
 var b=d.botin;var sueltos=0;var soltadas=0
 sim.enemies.clear();b.cajas.clear();d.combo=0;p.owned=(1<<Arms.SIDEARM)|(1<<Arms.SHOTGUN);p.ammo=0;p.tube=0;p.hp=100
 for i in 6:d.baja(p,{"k":0,"p":p.p})
 sueltos=b.cajas.size();p.ammo=0;d.aviso=0.;d.baja(p,{"k":0,"p":p.p})
 soltadas=b.cajas.size()-sueltos
 check(soltadas==1 and b.cajas.back().get("invitada",false) and d.anuncio=="¡RONDA INVITADA!  CARTUCHOS","A la séptima seguida cae munición: "+d.anuncio)
 b.para_petardo=0;b.cajas=[b.cajas.back()];b.actualizar(sim,p,.2)
 check(p.ammo>0 and b.para_petardo==0,"Se recoge, y no cuenta además para el petardo")
 var premios=[]
 p.owned=1<<Arms.SIDEARM;p.arcade_granadas=4;p.hp=80
 for i in 3:d.combo=6;d.caos_tiempo=1.;d.baja(p,{"k":0,"p":p.p});premios.append(d.anuncio.get_slice("!  ",1));if i==1:p.hp=100
 check(premios==["PETARDO +1","+10 VIDA","+300 PTS"] and p.arcade_granadas==5,"Sin munición que dar invita a otra cosa: "+str(premios))
 p.arcade_granadas=0;d.combo=55;d.caos_tiempo=0.;d.baja(p,{"k":0,"p":p.p})
 check("CAOS" in d.anuncio and p.arcade_granadas==1,"Si coincide con el Caos, se paga igual")
 d.combo=3;d.anuncio="";p.kills=6;p.kills+=1;d.baja(p,{"k":0,"p":p.p})
 check(not "RONDA" in d.anuncio,"Sin racha no hay cartel")
 g.free();print("ARCADE DEBILIDADES · ",errores," fallos");quit(errores)
