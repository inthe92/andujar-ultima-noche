extends SceneTree
# El catálogo entero, sesenta: ánimas, campanas, acero, sangre, racha y el Espejo.
const Arms=preload("res://noche/armas.gd")
const Ben=preload("res://noche/arcade/bendiciones.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores:=0
var sim;var d;var p;var b;var l;var bal
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func blanco(at:Vector3,vida:=4000.):
 sim.add_enemy(at,0);var e=sim.enemies.back();e.arcade=true;d.demonios.configurar(e,"romero",1);e.life=vida;e.delay=99.;return e
func tick(n:int):
 for i in n:b.actualizar(sim,d,p,1./60.)
func nada(mas:Dictionary):
 sim.enemies.clear();b.oferta=[];b.extra=0;b.cola.clear();bal.limpiar();b.soltar();b.fresca=false;b.niveles=mas;p.hp=100;p.armour=0;p.hurt=0.;p.cool=0.;p.stage_r=Arms.IDLE;d.combo=0;d.caos_tiempo=0.;d.zonas.creditos=0;p.gun=Arms.SIDEARM;p.mag=15;b.aplicar(d,p)
# Un disparo de verdad: gasta la bala y pasa por todo el camino.
func dispara():p.cool=0.;p.stage_r=Arms.IDLE;var f=Vector3(sin(p.dir.x),0,-cos(p.dir.x));sim.shoot(p,f,f.cross(Vector3.UP))
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.state="title";g.iniciar_arcade(false)
 sim=g.sim;d=sim.arcade;p=sim.players[1];b=d.bendiciones;l=sim.level;bal=b.balas
 for x in d.acciones.barriles:x.vivo=false
 p.p=d.natal;p.safe=0.
 var cuantas:Dictionary={}
 for id in Ben.CARTAS:
  var k="evolucion" if Ben.CARTAS[id].has("receta") else ("pacto" if Ben.CARTAS[id].get("pacto",false) else ("arma" if Ben.CARTAS[id].get("arma",false) else "apoyo"));cuantas[k]=int(cuantas.get(k,0))+1
 check(cuantas=={"arma":20,"evolucion":12,"apoyo":20,"pacto":8},"Sesenta mejoras: %s"%str(cuantas))
 check(range(124,148).all(func(n):return Arte.icono(n)!=null and Arte.icono(n).atlas==Arte.textura(Arte.HOJAS[2 if n<136 else 3])),"Las dos láminas nuevas se leen")
 # Recto delante, en línea y a la vista.
 var libre:=0.;var mejor:=0.
 for i in 72:
  var a=TAU*i/72.;var f=Vector3(sin(a),0,-cos(a));var hasta:=0.
  for k in range(3,16):
   if l.blocked(p.p+f*k,.5) or absf(l.surface(p.p.x+f.x*k,p.p.z+f.z*k,p.p.y)-p.p.y)>.1 or not l.visible(p.p+Vector3.UP*1.3,p.p+f*k+Vector3.UP):break
   hasta=k
  if hasta>mejor:mejor=hasta;libre=a
 check(mejor>=10.,"Hay calle recta para probar (%d m)"%int(mejor));p.dir=Vector2(libre,0.)
 var fr=Vector3(sin(libre),0,-cos(libre));var fila=func(vida:=4000.):return [4.,6.,8.,10.].map(func(k):return blanco(p.p+fr*k,vida))
 # Sin nada, la bala da a uno.
 nada({});var es=fila.call();dispara();var base:float=4000.-es[0].life
 check(base>0. and es[1].life==4000.,"Sin mejoras da a uno solo (%d)"%int(base))
 # Taladro.
 nada({"taladro":2});es=fila.call();dispara();check(es[2].life<4000. and es[3].life==4000. and absf((4000.-es[1].life)-base*.8)<1.,"Taladro 2: atraviesa a dos, con algo menos de fuerza")
 nada({"taladro":5});es=fila.call();dispara();check(es.all(func(e):return absf(4000.-e.life-base)<1.),"Taladro 5: toda la fila, sin perder fuerza")
 nada({"taladro":5});var solo_t=blanco(p.p+fr*4.);dispara();check(absf(4000.-solo_t.life-base*1.6)<1.,"Taladro sin nadie detrás: pega un 60 % más")
 # Plomo pesado y Bala única.
 nada({"plomo":1});p.mag=4;es=fila.call();dispara();var una:float=4000.-es[0].life;dispara();check(absf(una-base)<.5 and absf(4000.-es[0].life-una-base*2.5)<1.,"Plomo: las tres últimas del cargador pegan dos veces y media, las demás no")
 nada({"plomo":5,"ojo":1,"unica":1});p.mag=1;es=fila.call();dispara();check(4000.-es[0].life>=base*17.9 and es[3].life<4000.,"Bala única: veinte veces y atraviesa la fila")
 # Cuatro de Acero: el triple es para la primera bala, no para la segunda.
 nada({"abanico":1,"gatillo":1,"cargador":1,"ojo":1});b.fresca=true;es=fila.call();dispara();una=4000.-es[0].life;var dos:float=es[0].life;dispara();dos-=es[0].life;check(una>dos*2.5,"Tras recargar, el triple va en el primer disparo (%d y %d)"%[int(una),int(dos)])
 # Bala de sangre: cuesta, no mata, y La mala hora la vuelve gratis.
 nada({"bala_sangre":1});es=fila.call();p.gun=Arms.SIDEARM
 for i in 12:p.mag=15;dispara()
 check(p.hp<100 and absf((4000.-es[0].life)-base*1.5*12.)<4.,"Bala de sangre: pega un 50 %% más y cuesta vida (%d)"%p.hp)
 p.hp=2
 for i in 40:p.mag=15;dispara()
 check(p.hp==1,"Nunca mata")
 nada({"bala_sangre":5,"agonia":1,"mala_hora":1});p.hp=40;es=fila.call()
 for i in 20:p.mag=15;dispara()
 check(p.hp==40,"La mala hora: con poca vida, gratis");b.baja(d,p,{"p":p.p,"k":0});check(p.hp==42,"Y matar cura")
 # Sangría y Sangre hirviendo.
 nada({"sangria":5});es=fila.call();dispara();var justo:float=es[0].life;tick(240);check(absf((justo-es[0].life)-base*.8)<base*.12,"Sangría: la herida sangra cuatro quintos (%d de %d)"%[int(justo-es[0].life),int(base)])
 nada({"sangria":1});var r=blanco(p.p+fr*3.);r.herida=200.;b.remate(p,r);check(b.cola.size()==1 and b.cola[0].d==440.,"El remate la revienta")
 nada({"sangria":5,"brasas":1,"hirviendo":1});es=fila.call();es[0].herida=90.;es[0].brasa=3.;tick(60);check(es[1].life<4000. and float(es[1].get("brasa",0.))>0.,"Sangre hirviendo: revienta y prende al de al lado")
 # Ánimas.
 nada({"animas":1,"vela":1});es=fila.call();bal.anima(b,p.p+Vector3.UP,fr,10.,Arms.SIDEARM);tick(120);check(b.velas==1 and bal.animas.is_empty(),"El ánima que acierta vuelve")
 b.velas=10;var antes_:float=es[0].life;dispara();check(absf((antes_-es[0].life)-base*1.8)<1. and b.velas==0,"Diez cargan el disparo un 80 %, y se gastan")
 nada({"animas":1,"procesion":3});var flojo=blanco(p.p+fr*5.,1.);bal.anima(b,p.p+Vector3.UP,fr,10.,Arms.SIDEARM);tick(20);var hijas=bal.animas.filter(func(a):return a.partida==1);check(flojo.life<=0. and hijas.size()==2 and hijas.all(func(a):return a.d==7.),"Procesión: el ánima que mata se parte en dos")
 nada({"animas":1,"luto":3})
 for i in 30:bal.anima(b,p.p+Vector3.UP,fr,10.,Arms.SIDEARM)
 b.aplicar(d,p);check(absf(p.arcade_dano-1.6)<.001,"Luto: treinta en el aire cuentan como veinte (+60 %)")
 nada({"animas":1,"silencio":1});es=fila.call();dispara();check(absf((4000.-es[0].life)-base*.5)<1.,"Silencio: la bala, la mitad");tick(1);bal.animas.clear();justo=es[0].life;bal.anima(b,p.p+Vector3.UP,fr,10.,-1);tick(40);check(absf(justo-es[0].life-20.)<.5,"Y el ánima, el doble")
 nada({"animas":1,"procesion":5,"luto":1,"noche":1});for i in 40:bal.anima(b,p.p+Vector3.UP,fr,10.,-1)
 tick(300);check(bal.animas.size()==bal.ESPERAN and bal.animas.all(func(a):return a.p.distance_to(p.p)<7.5),"Noche de ánimas: aguardan contigo, con tope (%d)"%bal.animas.size())
 es=fila.call();tick(60);check(es.any(func(e):return e.life<4000.),"Y salen en cuanto hay presa")
 # Campanas. Cinco en corro para que salten.
 var corro=func():return range(5).map(func(i):return blanco(p.p+fr*7.+Vector3(cos(i*TAU/5.),0,sin(i*TAU/5.))*2.5))
 nada({"rebote":5,"badajo":2});es=corro.call();bal.impacto(sim,d,p,b,es[0],100.,Arms.SIDEARM);var bajas_=es.slice(1).map(func(e):return roundi(4000.-e.life));bajas_.sort()
 var m:float=d.resaca.multiplicador(es[0],Arms.SIDEARM);check(bajas_[0]==roundi(100.*.9*1.25*m) and bajas_[3]==roundi(100.*.9*2.*m),"Badajo: cada salto pega más (%s)"%str(bajas_))
 nada({"rebote":1});var solo=blanco(p.p+fr*7.);bal.impacto(sim,d,p,b,solo,100.,Arms.SIDEARM);check(solo.life<4000.,"Un jefe a solas recibe el rebote")
 nada({"rebote":1});es=corro.call();bal.impacto(sim,d,p,b,es[0],100.,Arms.SIDEARM);var normal:int=es.slice(1).filter(func(e):return e.life<4000.).size()
 nada({"rebote":1,"sordo":1});es=corro.call();bal.impacto(sim,d,p,b,es[0],100.,Arms.SIDEARM);check(normal==1 and es.slice(1).filter(func(e):return e.life<4000.).size()==2 and b.directo()==.5,"Sordo: el doble de saltos y la primera, la mitad")
 nada({"campanero":2});es=corro.call();b.remate(p,es[4]);check(b.campana==3,"Un remate prepara tres disparos");b.tiro(p);bal.impacto(sim,d,p,b,es[0],100.,Arms.SIDEARM);check(es.slice(1).all(func(e):return e.life<4000.) and b.campana==2,"Y saltan a todos aunque no lleves rebote")
 nada({"rebote":5,"badajo":5,"campanero":1,"volteo":1});es=corro.call();bal.impacto(sim,d,p,b,es[0],10.,Arms.SIDEARM);check(es[0].life<4000. and bal.rayos.size()>4 and bal.rayos.size()<=12,"Volteo: da la segunda vuelta y también vuelve al primero (%d saltos)"%bal.rayos.size())
 nada({"rebato":1});es=corro.call()
 for i in 11:bal.impacto(sim,d,p,b,es[0],50.,Arms.SIDEARM)
 check(es[1].life==4000.,"Once impactos: nada");bal.impacto(sim,d,p,b,es[0],50.,Arms.SIDEARM);check(es.all(func(e):return e.life<4000.) and b.toques==0,"El doce se repite en todos")
 # Racha.
 nada({"cuenta":1});d.combo=5
 for i in 40:b.baja(d,p,{"p":p.p,"k":0})
 b.aplicar(d,p);check(b.larga==30 and absf(p.arcade_dano-1.3)<.001,"Cuenta larga: hasta un 30 %");p.hurt=.41;tick(1);check(b.larga==15,"Un golpe la parte por la mitad");tick(5);check(b.larga==15,"Una sola vez por golpe");d.combo=0;tick(1);check(b.larga==0,"Sin racha, a cero")
 nada({"cuenta":3,"locura":1,"fiesta_mayor":1});d.combo=3;d.caos_tiempo=.5;tick(120);check(d.caos_tiempo>=1. and b.tipo("fiesta_mayor")=="apoyo","Fiesta mayor: el Caos sigue mientras haya racha")
 nada({"avaro":1});d.zonas.creditos=400;b.aplicar(d,p);check(absf(p.arcade_dano-1.2)<.001,"Avaro: 400 créditos, un 20 %");d.zonas.creditos=9000;b.aplicar(d,p);b.oferta=["botas","manto","ojo"];check(absf(p.arcade_dano-1.6)<.001 and not b.otras(d,p) and not b.mejora.opciones(d).back().activo,"Hasta un 60 %, y sin cambiar las mejoras")
 # Espejo: repite la de delante, también al máximo, y lo dice.
 nada({"botas":3});check(b.pista("espejo")=="REPITE SIN CHINAS EN EL ZAPATO","La carta dice qué va a repetir");var v3:float=p.arcade_velocidad
 b.niveles={"manto":1,"botas":3,"espejo":3};b.aplicar(d,p);check(b.ef("botas")==6 and p.arcade_velocidad>v3 and b.ef("manto")==1,"Espejo al máximo: la tienes doble")
 b.niveles={"botas":3,"espejo":1};b.aplicar(d,p);check(b.ef("botas")==4,"Al uno, un nivel más")
 for id in Ben.CARTAS:
  if b.tipo(id)!="apoyo" or id=="espejo" or Ben.CARTAS[id].has("receta"):continue
  nada({id:3,"espejo":3});p.arcade_granadas=1;d.combo=2;es=corro.call();es[0].arcade_baja_arma=Arms.BRUSH;es[0].brasa=1.
  b.remate(p,es[0]);b.baja(d,p,es[0]);b.petardo(p.p);b.empieza_ola(p);d.superadas=1;b.superada(d,p);b.oferta=[];b.golpe(1.2);b.factor_barril();b.tiempo_racha();p.gun=Arms.SHOTGUN;b.empujar(sim,es[1],Arms.SHOTGUN,fr);b.en_aire=true;p.p+=fr*2.;tick(5);p.p=d.natal
  if b.ef(id)!=6:check(false,"Espejo con "+id)
 check(true,"El Espejo sirve con cualquiera de apoyo")
 # Todo a la vez, con cuarenta: acaba y no se atasca.
 var todo:Dictionary={}
 for id in Ben.CARTAS:todo[id]=Ben.CARTAS[id].texto.size()
 nada(todo);for i in 40:blanco(p.p+fr*6.+Vector3(cos(i)*(2.+i*.15),0,sin(i)*(2.+i*.15)),600.)
 var lento:=0;var suma:=0
 for i in 600:
  p.hp=100;p.mag=15;var t0=Time.get_ticks_usec()
  if i%6==0:dispara()
  b.actualizar(sim,d,p,1./60.);t0=Time.get_ticks_usec()-t0;lento=maxi(lento,t0);suma+=t0
 check(bal.animas.size()<=bal.MAX_ANIMAS and b.cola.size()<=b.MAX_COLA+24,"Las sesenta juntas no se desbocan (%d ánimas, %d en cola)"%[bal.animas.size(),b.cola.size()])
 print("MEDIDA las sesenta a la vez: paso más lento %.1f ms, de media %.2f"%[lento/1000.,suma/600000.])
 g.queue_free();await process_frame
 print("ARCADE SESENTA · ",errores," fallos");quit(errores)
