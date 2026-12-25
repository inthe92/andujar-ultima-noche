extends SceneTree
# Cada arma se abre al superar su oleada: ni antes, ni con un atajo, ni se pierde lo ya ganado.
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var k=d.pickups
 var armas=k.objetos.filter(func(q):return q.gun>=0)
 check(armas.size()==7 and armas.all(func(q):return k.REQUISITO.has(q.gun)) and not k.sellada(Arms.SIDEARM,0),"Las siete armas de la calle tienen oleada; la pistola no")
 var olas=k.REQUISITO.values();olas.sort()
 check(olas.size()==7 and range(1,7).all(func(i):return olas[i]>olas[i-1]) and olas[-1]<d.FINAL_OLA-1,"Una sola arma por oleada: "+str(olas))
 # Por cada oleada se pisa cada arma y sólo entra la que toca.
 var orden=[];var bien=true;var tarde=true
 for ola in range(0,10):
  d.superadas=ola
  for q in armas:
   var tenia=p.owned;p.p=q.p;k.actualizar(sim,p,d.botin,.2);k.render()
   if p.owned!=tenia:orden.append(Arms.ARCADE_NAMES[q.gun]);bien=bien and k.REQUISITO[q.gun]==ola
   elif q.t==0.:tarde=tarde and ("SUPERA LA OLEADA %d"%k.REQUISITO[q.gun]) in k.cartel and not p.owned&(1<<q.gun)
 check(bien and tarde and p.owned==Arms.ARCADE_MASCARA,"Orden: "+" → ".join(orden))
 p.p=d.natal;k.actualizar(sim,p,d.botin,.2);check(k.cartel.is_empty(),"El cartel se va al alejarse")
 # Aviso al terminar la oleada, con la calle, y señal encendida sólo en lo abierto.
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1];k=d.pickups
 d.ronda=2;d.superadas=1;d.pendientes=0;d.pausa=0.;d.jefe_derrotado=true;sim.enemies.clear();d.tras_tick(sim)
 var fusil=k.objetos.filter(func(q):return q.gun==Arms.RIFLE)[0]
 check(d.anuncio.begins_with("¡SELLO ROTO!  FUSIL EN ") and str(sim.level.district(fusil.p)).to_upper() in d.anuncio,d.anuncio)
 k.actualizar(sim,p,d.botin,.2);k.render()
 check(k.encendidas==2 and k.senales.multimesh.visible_instance_count==7 and k.armas.multimesh.visible_instance_count==6,"Dos señales encendidas y las selladas a la vista, apagadas")
 var guia=k.proxima(p);check(not guia.is_empty() and not k.sellada(guia.gun,k.superadas),"La guía lleva a un arma que ya se puede coger")
 d.ronda=4;d.superadas=3;d.pausa=0.;d.tras_tick(sim)
 check("OLEADA LIMPIA" in d.anuncio,"Sin arma nueva, el aviso de siempre: "+d.anuncio)
 # Un guardado anterior con un arma que hoy estaría sellada la conserva.
 var ruta="user://prueba-sellos.dat";var c=preload("res://noche/arcade/checkpoint.gd").new(ruta)
 d.ronda=1;d.superadas=1;d.pendientes=0;d.jefe_derrotado=true;p.hp=80;k.ganar_arma(p,Arms.LANZACOHETES)
 check(c.guardar(sim),"Guarda tras la oleada 1");g.prepare()
 check(c.restaurar(g.sim) and bool(g.sim.players[1].owned&(1<<Arms.LANZACOHETES)),"Un guardado con lanzacohetes en la oleada 1 lo conserva")
 c.borrar()
 g.sim.arcade.pickups.actualizar(g.sim,g.sim.players[1],g.sim.arcade.botin,.2)
 check(not k.sellada(Arms.SHOTGUN,g.sim.arcade.pickups.superadas) and k.sellada(Arms.RIFLE,g.sim.arcade.pickups.superadas),"Al continuar, los sellos siguen a la oleada guardada")
 g.queue_free();await process_frame
 print("ARCADE SELLOS · ",errores," fallos");quit(errores)
