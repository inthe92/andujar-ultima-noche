extends SceneTree
# Lanzallamas: premio temporal que sustituye el disparo, quema en abanico y contagia.
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var ll=d.lanzallamas;var a=d.acciones
 sim.enemies.clear();d.pausa=500.;p.safe=999.;p.p=d.natal
 var paso=func(fuego:bool,n:int,gun=0):
  for i in n:sim.step({1:{"axes":Vector2.ZERO,"dir":p.dir,"fire":fuego,"jump":false,"fast":false,"gun":gun,"reload":false,"tick":sim.tick}},1./60.)
 # Cuándo cae y cómo se coge.
 check(ll.toca(45) and ll.toca(195) and not ll.toca(46) and not ll.toca(36),"Cae a las 45 bajas y luego cada 150")
 a.bajas=44;a.premios.clear();a.baja(d,p,{"p":p.p+Vector3(30,0,0)})
 check(a.premios.size()==1 and a.premios[0].k==ll.PREMIO and "LANZALLAMAS" in d.anuncio,"La antorcha aparece en el suelo y se anuncia")
 a.render(p);a.premios[0].p=p.p;a.actualizar(sim,d,p,.02)
 check(p.arcade_llamas==ll.DURACION and a.premios.is_empty(),"Al pisarla, catorce segundos")
 # Dirección sin obstáculos.
 var f=Vector3.FORWARD
 for i in 16:
  var v=Vector3.FORWARD.rotated(Vector3.UP,i*TAU/16.)
  if range(1,12).all(func(k):return not sim.level.blocked(p.p+v*k,.9)):f=v;break
 p.dir=Vector2(atan2(f.x,-f.z),0.)
 var cerca=d.acciones.barriles;d.acciones.barriles=[];d.cofres.lista=[]
 for x in [4.,7.,10.,16.]:sim.add_enemy(p.p+f*x,0)
 sim.add_enemy(p.p-f*5.,0)
 for e in sim.enemies:e.life=4000.;e.delay=99.
 var mag:int=p.mag;var tiros:int=p.shots;paso.call(true,1)
 check(ll.chorro and p.mag==mag and p.shots==tiros,"El chorro sale en vez de la bala y no gasta munición")
 var vidas=sim.enemies.map(func(e):return e.life)
 check(vidas[0]<4000. and vidas[1]<4000. and vidas[2]<4000.,"Quema a la vez a todos los de delante")
 check(vidas[3]==4000. and vidas[4]==4000.,"Ni al que está lejos ni al de la espalda")
 var antes:float=sim.enemies[0].life;paso.call(true,60)
 var segundo:float=antes-sim.enemies[0].life
 check(segundo>=200.,"Más de 200 de daño por segundo a cada uno: %d"%segundo)
 # Suelta el gatillo: siguen ardiendo.
 antes=sim.enemies[0].life;paso.call(false,30)
 check(not ll.chorro and sim.enemies[0].life<antes and sim.enemies[0].llamas>0.,"Al soltar, siguen ardiendo")
 # Contagio.
 sim.enemies.clear();sim.add_enemy(p.p+f*5.,0);sim.add_enemy(p.p+f*5.+f.rotated(Vector3.UP,PI*.5)*2.,0)
 var uno=sim.enemies[0];var otro=sim.enemies[1];uno.life=1.;otro.life=500.;uno.llamas=1.;uno.delay=99.;otro.delay=99.
 var k:int=p.kills;paso.call(false,30)
 check(uno.life<=0. and p.kills==k+1 and float(otro.get("llamas",0.))>0. and otro.life<500.,"Quien cae ardiendo prende al de al lado")
 # Barriles, cofres, lote de dibujo.
 sim.enemies.clear();d.acciones.barriles=[{"p":p.p+f*6.,"vivo":true},{"p":p.p-f*6.,"vivo":true}];d.cofres.lista=[{"p":p.p+f*3.,"t":0.}]
 paso.call(true,20)
 check(not d.acciones.barriles[0].vivo and d.acciones.barriles[1].vivo and d.cofres.lista[0].t>0.,"Revienta barriles y abre cofres que tenga delante")
 sim.add_enemy(p.p+f*4.,0);sim.enemies[0].life=900.;sim.enemies[0].delay=99.;paso.call(true,30)
 ll.render();check(ll.nubes.multimesh.visible_instance_count>5 and ll.bolas.size()<=ll.MAX_BOLAS and ll.ardiendo.multimesh.visible_instance_count==1,"Chorro y enemigos ardiendo en dos lotes acotados")
 # Jefe: duele, pero no salta sus fases.
 sim.enemies.clear();sim.add_enemy(p.p+f*5.,0);var j=sim.enemies[0];j.jefe_arcade=true;j.jefe_vida=2000.;j.life=2000.;j.delay=99.;j.jefe_fase=0
 for i in 30:ll.disparar(sim,d,p,.1,true)
 check(j.life>=2000.*.70 and j.life<2000. and j.jefe_fase<=1,"Un jefe no se salta fases: queda en %d"%j.life)
 # Lámina propia: sacarlo, reposo, chorro y apagado.
 var vb=g.vista_brutal;var pose=func():return vb.fotograma(p,Arms.displayed(p,p.gun),0.)
 p.arcade_llamas=ll.DURACION;p.arcade_chorro=0.;p.arcade_apaga=0.
 check(vb.disponible(Arms.LANZACOHETES) and vb.alias_para(p,Arms.LANZACOHETES)=="lanzallamas" and pose.call()=="saca1","Se saca con su propio dibujo")
 p.arcade_llamas=10.;check(pose.call()=="reposo1","En reposo, llama piloto")
 var vistas={}
 for i in 20:ll.disparar(sim,d,p,.03,true);vistas[pose.call()]=true
 check(vistas.keys().size()==3 and vistas.has("enciende") and vistas.has("fuego1") and vistas.has("fuego2"),"Enciende y alterna las dos llamaradas")
 ll.disparar(sim,d,p,.03,false);check(pose.call()=="apaga","Al soltar, la última bocanada")
 for i in 10:ll.disparar(sim,d,p,.03,false)
 check(pose.call().begins_with("reposo"),"Y vuelve al reposo")
 var todas=vb.manifest.sets.lanzallamas.frames.keys()
 check(todas.size()==8 and todas.all(func(n):return vb._textura("lanzallamas",n)!=null and vb._textura("lanzallamas",n).get_size()==Vector2(300,338)),"Ocho poses del mismo tamaño")
 # El soplido suena de verdad: sin silenciar, un fotograma con chorro lo dispara.
 sim.enemies.clear();g.reflect();g.muted=false;g.automatic=false;ll.chorro=true;g.soplido_llamas=0.;var canal:int=g.channel;g._process(.016)
 check(g.voices.get("siseo")!=null and range(g.fx.size()).any(func(i):return g.fx[i].stream==g.voices.siseo) and g.channel!=canal,"El chorro suena");g.muted=true
 # Fin: arma anterior intacta.
 sim.enemies.clear();p.arcade_llamas=.05;paso.call(true,8)
 check(p.arcade_llamas==0. and not ll.chorro and p.gun==Arms.SIDEARM,"Al acabarse sigues con tu arma")
 paso.call(false,20);tiros=p.shots;paso.call(true,2);check(p.shots==tiros+1,"Y vuelve a disparar normal")
 # Con Berserk, manda el chorro y se conserva el arma previa.
 a.otorgar(d,p,0);paso.call(false,20);a.otorgar(d,p,ll.PREMIO);paso.call(false,20)
 check(p.arcade_berserk==0. and p.gun==Arms.SIDEARM and p.arcade_llamas>0.,"Con Berserk activo, guarda los puños")
 g.prepare();check(g.sim.players[1].arcade_llamas==0.,"No pasa a otra partida")
 print("ARCADE LANZALLAMAS · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
