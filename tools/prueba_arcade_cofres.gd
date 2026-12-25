extends SceneTree
# Cofres rompibles: sitio, golpes que los abren, contenido según lo que falte y regreso.
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var k=d.cofres;var l=sim.level;var b=d.botin
 sim.enemies.clear();d.pausa=500.;p.safe=999.
 check(k.lista.size()==k.MAX,"Catorce cofres por la calle y siete en los tejados")
 check(k.lista.all(func(c):return (d.puntos.has(c.p) or d.tejados.arriba.has(c.p)) and l.blocked(c.p,2.1) and not l.blocked(c.p,.6)),"Arrimados a una pared y siempre accesibles")
 check(k.lista.all(func(c):return d.pickups.objetos.all(func(o):return o.p.distance_to(c.p)>=2.5) and d.acciones.barriles.all(func(o):return o.p.distance_to(c.p)>=3.9)),"No pisan armas, objetos ni barriles")
 check(k.lista.filter(func(c):return c.p.distance_to(d.natal)<30.).size()>=4,"Cuatro alrededor de la plaza de salida")
 # Tiro: camino real del disparo.
 var c=k.lista[0];var v=d.puntos.filter(func(q):return q.distance_to(c.p)>3. and q.distance_to(c.p)<7. and l.visible(q+Vector3.UP*1.48,c.p+Vector3.UP*.5))[0]
 var apunta=func(desde:Vector3,cofre):
  p.p=desde;var t:Vector3=cofre.p-desde;p.dir=Vector2(atan2(t.x,-t.z),atan2(.45-1.48,Vector2(t.x,t.z).length()))
  return Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 d.acciones.barriles.clear();var f:Vector3=apunta.call(v,c);p.gun=Arms.SIDEARM;p.hp=30;b.cajas.clear()
 sim.shoot(p,f,Vector3(-f.z,0,f.x))
 check(c.t>0. and k.rotos==1,"Un tiro lo rompe")
 check(b.cajas.size()==1 and b.cajas[0].k==Arte.BOTIQUIN and b.cajas[0].amount==k.VIDA,"Con poca vida suelta vida")
 p.p=c.p;b.actualizar(sim,p,.2);check(p.hp==30+k.VIDA,"Y se recoge: %d"%p.hp)
 sim.shoot(p,f,Vector3(-f.z,0,f.x));check(k.rotos==1,"Roto no da dos veces")
 # Vida y munición a la vez, con una patada.
 d.pickups.ganar_arma(p,Arms.SHOTGUN);p.ammo=0;p.tube=0;p.hp=40;b.cajas.clear()
 var c2=k.lista[1];var cerca=d.puntos.filter(func(q):return q.distance_to(c2.p)>1. and q.distance_to(c2.p)<2.3)[0]
 f=apunta.call(cerca,c2);d.acciones.patada(sim,d,p,f)
 check(c2.t>0. and b.cajas.size()==2 and b.cajas.any(func(q):return q.get("gun",-1)==Arms.SHOTGUN and q.amount==16),"La patada lo abre: vida y cartuchos si faltan los dos")
 p.p=c2.p;b.actualizar(sim,p,.2);b.actualizar(sim,p,.2);check(p.ammo==16 and p.hp==70,"Las dos cosas se recogen")
 # Con todo lleno, siempre queda algo.
 p.hp=100;p.ammo=64;p.arcade_granadas=1;b.cajas.clear();k.romper(d,p,k.lista[2])
 check(b.cajas.is_empty() and p.arcade_granadas==2 and "PETARDO" in d.anuncio,"Si vas sobrado, un petardo")
 # Explosión y enemigo por delante.
 d.acciones.explotar(sim,d,p,k.lista[3].p+Vector3(1.,0,0),4.,1.);check(k.lista[3].t>0.,"Una explosión también")
 var c5=k.lista[4];v=d.puntos.filter(func(q):return q.distance_to(c5.p)>5. and q.distance_to(c5.p)<8. and l.visible(q+Vector3.UP*1.48,c5.p+Vector3.UP*.5))[0]
 f=apunta.call(v,c5);k.disparar(sim,d,p,p.p+Vector3.UP*1.48,f,[[1.,0.,0.,.5,1.8,{}]]);check(c5.t==0.,"Un enemigo delante lo tapa")
 # Vuelve lleno, pero no delante de ti.
 p.p=c2.p+Vector3(0,0,.1)
 for i in 300:k.actualizar(sim,p,.25)
 check(c2.t>0. and c.t==0.,"Se repone al rato, y nunca mientras lo miras")
 p.p=k.lista[13].p
 for i in 3:k.actualizar(sim,p,.25)
 check(c2.t==0.,"Al alejarte vuelve a estar lleno")
 # Guía con la vida en las últimas.
 var cura=k.cura_cerca(d,p);check(not cura.is_empty() and cura.dist<20.,"Sabe dónde queda lo más cercano que cura")
 k.render();check(k.vista.multimesh.visible_instance_count==k.lista.filter(func(q):return q.t<=0.).size(),"Un solo lote dibuja los enteros")
 # San Miguel.
 check(d.abrir_iglesia.is_valid() and d.abrir_iglesia.call(),"Entra en San Miguel")
 check(k.lista.size()==2 and k.lista.all(func(q):return not g.iglesia_arcade.blocked(q.p,.6) and d.pickups.objetos.all(func(o):return o.p.distance_to(q.p)>=2.5)),"Dos cofres dentro de la iglesia")
 print("ARCADE COFRES · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
