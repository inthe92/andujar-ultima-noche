extends SceneTree
# La horda y los jefes crecen con la oleada y el mapa, nunca con lo que lleves.
const Arms=preload("res://noche/armas.gd")
const Actos=preload("res://noche/arcade/actos.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var b=d.bendiciones
 var at:Vector3=p.p+Vector3(4,0,0)
 var nace=func():
  d.nacer(sim,p,at,"romero");return sim.enemies.back()
 d.ronda=8;b.activa=true;b.niveles={};var limpio=nace.call()
 b.niveles={"animas":5,"explosivas":5,"gatillo":5};var duro=nace.call()
 check(duro.life==limpio.life and duro.brutal_dmg==limpio.brutal_dmg,"Lo que llevas no endurece la horda: %d de vida"%duro.life)
 check(is_equal_approx(d.dureza(),Actos.vida(8,d.mapa)) and Actos.vida(1,"plaza")==1.,"La dureza sale de la tabla de la noche")
 var sube=true;var jefes=true
 for n in range(2,41):
  sube=sube and Actos.vida(n,"plaza")>=Actos.vida(n-1,"plaza") and Actos.golpe(n,"plaza")>=Actos.golpe(n-1,"plaza")
  # Cada quinto jefe es grande (un 35 % más): por eso el de la 5 parte de menos.
  jefes=jefes and (585+115*n)*Actos.jefe(n,"plaza")*(1.35 if n%5==0 else 1.)>=(470+115*n)*Actos.jefe(n-1,"plaza") and Actos.golpe_jefe(n,"plaza")>=Actos.golpe_jefe(n-1,"plaza")
 check(sube and jefes and Actos.vida(30,"plaza")>Actos.vida(20,"plaza"),"Ninguna oleada es más floja que la anterior, tampoco en el infinito")
 check(Actos.vida(5,"santuario")>Actos.vida(5,"puente") and Actos.vida(5,"puente")>Actos.vida(5,"plaza"),"Cada mapa aguanta más que el anterior")
 d.planificar_grupos(60,Actos.grupo(16));check(d.grupos.max()>6 and d.grupos.max()<=14 and d.grupos.reduce(func(a,q):return a+q,0)==60,"Grupos hasta %d sin cambiar el total"%d.grupos.max())
 # Jefe: el tope no depende de cuánto pegues ni en cuántos golpes.
 var jefe=func(ronda:int,activa:bool):
  sim.enemies.clear();d.ronda=ronda;b.activa=activa;return d.coronar(sim,p,at,"romero")
 var segundos=func(e)->float:
  var t:=0.
  while e.jefe_fase<3 and t<120.:
   e.jefe_stun=0.;d.resaca.reducir_vida(e,99999.);d.resaca.reponer_aguante(sim,1./60.);t+=1./60.
  return t
 var largo:float=segundos.call(jefe.call(8,true))
 check(largo>18. and largo<25.,"Jefe con reliquias: %.1f s de pelea como mínimo"%largo)
 check(segundos.call(jefe.call(2,true))<1. and segundos.call(jefe.call(8,false))<1.,"Sin tope en las dos primeras oleadas ni sin reliquias")
 var e=jefe.call(8,true);e.jefe_fase=3;e.jefe_stun_total=8.;e.jefe_stun=5.;d.resaca.reducir_vida(e,1.,true)
 check(e.life==0.,"El remate final mata igual")
 check(not d.pickups.sellada(Arms.SHOTGUN,0) and d.pickups.sellada(Arms.RIFLE,0),"La escopeta está abierta desde el principio")
 check(b.bajas_nivel(1)==16 and b.bajas_nivel(5)==48,"Subir de nivel cuesta el doble")
 # Botiquín de motosierra con el Pacto de sangre.
 var caen=func(vida:int,tope:int)->int:
  p.hp=vida;p.arcade_vida_max=tope;d.botin.cajas.clear();d.botin.baja(p,{"p":p.p,"arcade_baja_arma":Arms.BRUSH})
  var n:=0
  for c in d.botin.cajas:
   if c.k==d.botin.Arte.BOTIQUIN:n+=c.amount
  return n
 check(caen.call(60,60)==0 and caen.call(30,60)==12 and caen.call(60,100)==12,"Con el pacto y la vida al tope no sale un botiquín inútil")
 g.queue_free();await process_frame
 print("ARCADE HORDA RELIQUIAS · ",errores," fallos");quit(errores)
