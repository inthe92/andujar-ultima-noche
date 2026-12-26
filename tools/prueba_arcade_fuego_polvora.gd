extends SceneTree
# Tanda de Fuego y Pólvora: charcos, rastro, fuelle, mecha, metralla, sus dos evoluciones y sus dos pactos.
const Arms=preload("res://noche/armas.gd")
const Ben=preload("res://noche/arcade/bendiciones.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores:=0
var sim;var d;var p;var b;var l
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func blanco(at:Vector3,vida:=4000.):
 sim.add_enemy(at,0);var e=sim.enemies.back();e.arcade=true;d.demonios.configurar(e,"romero",1);e.life=vida;e.delay=99.;return e
func tick(n:int):
 for i in n:b.actualizar(sim,d,p,1./60.)
func nada(mas:Dictionary):
 sim.enemies.clear();b.oferta=[];b.extra=0;b.cola.clear();b.balas.limpiar();b.cadena=0;b.cadena_t=0.;b.traca_t=0.;b.niveles=mas;p.hp=100;p.armour=0;p.hurt=0.;p.arcade_fuelle=0;d.superadas=0;b.aplicar(d,p)
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.state="title";g.iniciar_arcade(false)
 sim=g.sim;d=sim.arcade;p=sim.players[1];b=d.bendiciones;l=sim.level
 for x in d.acciones.barriles:x.vivo=false
 p.p=d.natal;p.safe=0.
 var libres=d.puntos.filter(func(s):return s.distance_to(p.p)>7. and s.distance_to(p.p)<16. and absf(s.y-p.p.y)<.3)
 var lejos:Vector3=libres[0]
 # Los dibujos nuevos salen de la segunda lámina.
 var hojas=["aceite","fuelle","mecha","metralla","pies","lumbre","estopin","mar","gran_traca"].map(func(id):return Arte.icono(Ben.CARTAS[id].icono))
 check(hojas.all(func(t):return t!=null and t.atlas==Arte.textura(Arte.RELIQUIAS_2)) and Arte.icono(100).atlas==Arte.textura(Arte.RELIQUIAS),"Nueve iconos de la segunda lámina")
 # Ninguna carta sale si no iba a servir de nada.
 nada({});b.abiertas=Ben.CARTAS.keys().filter(func(id):return not Ben.CARTAS[id].has("receta"))
 var hay=b.disponibles(p);check(["aceite","fuelle","lumbre","mecha","metralla","estopin"].all(func(id):return id not in hay) and "pies" in hay,"Sin fuego ni explosiones no salen las que los necesitan")
 b.niveles={"brasas":1};hay=b.disponibles(p);check("aceite" in hay and "fuelle" in hay and "lumbre" in hay and "mecha" not in hay,"Con brasa entran las de fuego")
 b.niveles={"polvora":1};hay=b.disponibles(p);check("mecha" in hay and "metralla" in hay and "estopin" in hay and "aceite" not in hay,"Con pólvora, las de explosión")
 # Dos de Fuego: quien arde pega menos, y al apagarse vuelve a lo suyo.
 nada({"brasas":1,"cera":1});var f=blanco(lejos);var pega:int=f.brutal_dmg;f.brasa=1.;tick(26);var menos:int=f.brutal_dmg;f.brasa=0.;tick(26)
 check(menos==ceili(pega*.7) and f.brutal_dmg==pega and not f.has("pega"),"Quien arde pega menos: de %d a %d, y luego lo de siempre"%[pega,menos])
 nada({"brasas":1});f=blanco(lejos);f.brasa=3.;tick(26);check(f.brutal_dmg==pega,"Con una sola de Fuego, no")
 # Charco: sólo de quien ya arde, quema a los demás y se apaga.
 nada({"brasas":1,"aceite":1});var a=blanco(lejos);var bal=b.balas
 bal.impacto(sim,d,p,b,a,10.,Arms.SIDEARM);check(bal.charcos.is_empty() and a.brasa>0.,"El primer tiro prende, sin charco")
 bal.impacto(sim,d,p,b,a,10.,Arms.SIDEARM);bal.impacto(sim,d,p,b,a,10.,Arms.SIDEARM);check(bal.charcos.size()==1,"El segundo deja un charco, y el tercero sólo lo aviva")
 a.life=0.;var otro=blanco(lejos+Vector3(.6,0,0));tick(60);check(otro.life<4000. and otro.brasa>0.,"Quien lo pisa se quema y prende (%d)"%int(4000.-otro.life))
 tick(200);check(bal.charcos.is_empty(),"A los tres segundos se apaga")
 nada({"brasas":1});a=blanco(lejos);a.brasa=3.;tick(48);var solo=4000.-a.life
 nada({"brasas":1,"lumbre":1});a=blanco(lejos);a.brasa=3.;tick(48);check(absf((4000.-a.life)-solo*2.)<1.5,"Pacto de la lumbre: quema el doble (%d y %d)"%[int(solo),int(4000.-a.life)])
 for i in 60:bal.charco(b,sim,libres[i%libres.size()]+Vector3(i%7,0,i%5)*.4,bal.CHARCO[4])
 check(bal.charcos.size()<=bal.MAX_CHARCOS,"Con tope de charcos (%d)"%bal.charcos.size())
 # El pacto te quema, pero no te mata, y tu rastro no te quema al nacer.
 nada({"brasas":1,"lumbre":1});bal.charco(b,sim,p.p,bal.CHARCO[3]);tick(30);check(p.hp==100,"El charco recién nacido no te quema")
 p.hurt=0.;tick(60);check(p.hp<100,"Quedarse dentro, sí (%d)"%p.hp)
 p.hp=3
 for i in 8:p.hurt=0.;bal.charco(b,sim,p.p,bal.CHARCO[3]);tick(30)
 check(p.hp>=1,"Y nunca te mata (%d)"%p.hp)
 nada({"brasas":1,"aceite":1});bal.charco(b,sim,p.p,bal.CHARCO[3]);tick(120);check(p.hp==100,"Sin el pacto, tus charcos no te hacen nada")
 # Rastro.
 nada({"pies":1});var paso=p.p;var va=(lejos-paso);va.y=0.;va=va.normalized()
 for i in 40:p.p=l.slide(p.p,va*.12);tick(1)
 check(bal.charcos.size()>=2 and bal.charcos.all(func(c):return c.rastro),"Correr deja rastro (%d llamas)"%bal.charcos.size())
 var n:int=bal.charcos.size();tick(30);check(bal.charcos.size()<=n,"Parado no deja más");p.p=paso
 # Fuelle.
 nada({"brasas":1,"fuelle":5});var quieto:float=p.arcade_cadencia
 for i in 14:blanco(p.p+Vector3(cos(i)*4.,0,sin(i)*4.)).brasa=5.
 tick(30);check(quieto==1. and p.arcade_fuelle==10 and absf(p.arcade_cadencia-1./1.8)<.001,"Fuelle: diez ardiendo cerca, un 80 % más rápido y de ahí no pasa")
 sim.enemies.clear();var jefazo=blanco(p.p+Vector3(5,0,0));jefazo.jefe_arcade=true;jefazo.jefe_vida=4000.;jefazo.brasa=5.;tick(30);check(p.arcade_fuelle==10,"Un jefe ardiendo vale por diez")
 sim.enemies.clear();tick(30);check(p.arcade_cadencia==1.,"Sin nadie ardiendo, lo normal")
 # Mecha: crece seguida y se corta.
 nada({"explosivas":1,"mecha":5});b.explotar(lejos,2.,100.);b.explotar(lejos,2.,100.);b.explotar(lejos,2.,100.)
 check(b.cola[0].d==100. and absf(b.cola[2].d-130.)<.01,"Mecha corta: la tercera pega un 30 %% más (%d)"%int(b.cola[2].d))
 tick(100);b.explotar(lejos,2.,100.);check(b.cola.back().d==100.,"Segundo y medio sin explotar nada: vuelta a empezar")
 for i in 60:b.poner(lejos,.01,2.,100.)
 check(b.cola.back().d<=401.,"Con tope: como mucho 4 veces (%d)"%int(b.cola.back().d))
 # La gran traca: a las diez, y no a cada momento.
 nada({"explosivas":1,"mecha":5,"traca":1,"gran_traca":1})
 for i in 30:b.poner(lejos,.01,2.,10.)
 check(b.cola.filter(func(c):return c.r==11.).size()==1,"A las diez seguidas cae la grande, y no se repite enseguida")
 var masa=range(6).map(func(i):return blanco(lejos+Vector3(cos(i)*3.,0,sin(i)*3.)));tick(60)
 check(masa.filter(func(e):return e.life<3750.).size()>=3,"Y barre a los de alrededor")
 # Metralla: cuenta como bala, enciende, rebota y no vuelve a explotar.
 nada({"explosivas":1,"brasas":1,"metralla":1});a=blanco(lejos);otro=blanco(lejos+Vector3(3.,0,0));b.explotar(lejos+Vector3(0,0,5.),.5,1.);tick(4)
 check(a.life<4000. and otro.life<4000. and a.brasa>0. and otro.brasa>0.,"Dos esquirlas: dan y encienden")
 check(b.cola.is_empty() and bal.rayos.size()==2,"Y no encadenan otra explosión")
 nada({"explosivas":5,"rebote":5,"gatillo":1,"tormenta":1,"metralla":5,"mecha":5,"polvora":3,"cera":3,"brasas":5,"infierno":1,"aceite":5,"pies":3,"mar":1})
 for i in 40:blanco(lejos+Vector3(cos(i)*(2.+i*.15),0,sin(i)*(2.+i*.15)),300.)
 for e in sim.enemies.slice(0,6):bal.impacto(sim,d,p,b,e,30.,Arms.RIFLE)
 var lento:=0;var suma:=0
 for i in 600:
  var t0=Time.get_ticks_usec();b.actualizar(sim,d,p,1./60.);t0=Time.get_ticks_usec()-t0;lento=maxi(lento,t0);suma+=t0
 check(b.cola.size()<=b.MAX_COLA+8 and bal.charcos.size()<=bal.MAX_CHARCOS,"Todo junto con cuarenta demonios termina solo (cola %d)"%b.cola.size())
 print("MEDIDA paso más lento con todo junto %.2f ms, de media %.3f"%[lento/1000.,suma/600000.])
 # Pacto de la mecha: doble de fuerte, y de cerca hiere sin matar.
 nada({"explosivas":1,"estopin":1});b.explotar(p.p+Vector3(1,0,0),4.,50.);check(b.cola[0].d==100.,"Pacto de la mecha: el doble");tick(6);check(p.hp==91,"De cerca hiere (%d)"%p.hp)
 p.hurt=0.;b.explotar(p.p+Vector3(9,0,0),4.,50.);tick(6);check(p.hp==91,"De lejos, no")
 p.hurt=0.;p.hp=4;b.explotar(p.p,4.,50.);tick(6);check(p.hp==1,"Y no te mata")
 p.hurt=0.;p.hp=80;b.niveles={"pisoton":1,"estopin":1};b.en_aire=true;p.impulso_aire=false;tick(6);check(p.hp==80,"El pisotón propio no te hiere")
 # Mar de aceite.
 nada({"aceite":5,"pies":1,"mar":1,"brasas":1});bal.charco(b,sim,lejos,bal.CHARCO[0]);check(bal.charcos[0].r>bal.CHARCO[0][1] and bal.charcos[0].d==bal.CHARCO[0][0]*2.,"Los charcos crecen y queman el doble")
 for i in 5:tick(120);b.baja(d,p,{"p":lejos,"k":0})
 check(bal.charcos.size()==1,"Diez segundos matando y sigue encendido");tick(260);check(bal.charcos.is_empty(),"Si paras, se apaga")
 # Se guarda y vuelve; empezar otra vez lo limpia.
 nada({"aceite":3,"mecha":2,"estopin":1,"brasas":1});b.oferta=["pies","metralla","fuelle"];var s=b.guardar();check(Ben.valido(s),"El guardado admite las nuevas")
 bal.charco(b,sim,lejos,bal.CHARCO[0]);b.cadena=9;b.restaurar(d,p,s);check(b.nivel("aceite")==3 and bal.charcos.is_empty() and b.cadena==0,"Continuar las recupera, sin charcos de antes")
 # El invitado ve los charcos.
 bal.charco(b,sim,lejos,bal.CHARCO[0]);var campos=preload("res://noche/arcade/espejo.gd").campos("bendiciones.balas",bal)
 check("charcos" in campos and "reloj" in campos and "suelos" not in campos,"En cooperativo viajan los charcos")
 bal.montar(g.city);bal.charco(b,sim,lejos,bal.CHARCO[0]);bal.render();check(bal.suelos.multimesh.visible_instance_count==1,"Y se dibujan")
 g.queue_free();await process_frame
 print("ARCADE FUEGO Y PÓLVORA · ",errores," fallos");quit(errores)
