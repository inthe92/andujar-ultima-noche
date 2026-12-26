extends SceneTree
# Grietas de lava: avisan, queman a quien las pisa, se saltan y ruedan, no estorban,
# se cierran con la oleada y viajan al invitado. De paso, el himno y los botiquines.
const DT=1./60.
var errores=0
var g;var sim;var d;var p;var r
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func pasa(seg:float,cada:=Callable()):
 var t=0.
 while t<seg:
  p.hurt=0.;p.safe=0.
  if cada.is_valid():cada.call()
  r.actualizar(sim,d,p,DT);t+=DT
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin();sim=g.sim;d=sim.arcade;p=sim.players[1];r=d.grietas
 sim.enemies.clear();d.presentacion.limpiar()
 check(r.lista.is_empty() and r.cuantas(1)==2 and r.cuantas(9)==5 and r.cuantas(90)==r.TOPE,"Dos en la primera oleada y suben hasta %d"%r.TOPE)
 # Se abren solas alrededor de quien pelea, en sitios válidos.
 var sitios=[p.p]
 for i in 5:sitios.append(d.puntos[(i*397+61)%d.puntos.size()])
 var total=0;var llano=true;var libre=true;var encima=false;var tapa="";var corta=false;var us=0
 for i in sitios.size():
  p.p=sitios[i];p.p.y=sim.level.surface(p.p.x,p.p.z,p.p.y);d.ronda=18+i;r.limpiar();r.empieza_ola(d);d.ancla_aparicion=-1
  var vistas_={}
  var t=0.
  while t<9.:
   p.safe=1.
   var antes=r.lista.size();var u=Time.get_ticks_usec();r.actualizar(sim,d,p,DT);us=maxi(us,Time.get_ticks_usec()-u);t+=DT
   if r.lista.size()>antes:
    var c=r.lista.back();vistas_[c.id]=true
    if r.distancia(c,p.p)<2.:encima=true
  total+=r.lista.size()
  for c in r.lista:
   if c.pts.size()<6:corta=true
   for q in c.pts:
    if absf(sim.level.surface(q.x,q.z,q.y+.3)-c.pts[0].y)>.03:llano=false
    if sim.level.blocked(q,.4):libre=false
   for fila in [d.pickups.objetos,d.acciones.barriles,d.cofres.lista,sim.impulsos.pads,d.tejados.subidas]:
    for o in fila:
     # Lo de los tejados no lo tapa una grieta de la calle.
     if absf(o.p.y-c.pts[0].y)<4. and r.distancia(c,o.p)<1.5:tapa=str(o)
 print("MEDIDA %d grietas en %d sitios · paso más lento %.2f ms"%[total,sitios.size(),us/1000.])
 check(total>=sitios.size()*4,"Salen en cualquier barrio (%d en %d sitios)"%[total,sitios.size()])
 check(llano and libre and not corta,"Sobre suelo llano y despejado")
 check(not encima,"Nunca nace bajo los pies")
 check(tapa=="","No tapa armas, cofres, barriles ni subidas "+tapa)
 # Una sola, para medirla.
 var c=r.lista[0];r.lista=[c];r.ronda=0;c.nace=r.reloj;c.muere=r.reloj+30.;c.rota=false;r.quema.clear();r.sonidos.clear()
 var medio:Vector3=c.pts[c.pts.size()/2];p.p=medio;p.vy=0.;p.arcade_roll=0.;p.arcade_invul=0.;p.hp=100;p.armour=0;p.arcade_escudo=-1
 pasa(r.AVISO-.1);check(p.hp==100 and r.boca(c,r.reloj)==0.,"Mientras avisa no quema")
 pasa(.8);check(p.hp<100 and not r.sonidos.is_empty(),"Abierta quema (%d de vida) y suena"%p.hp)
 var hp=p.hp;pasa(2.);check(hp-p.hp>=20 and hp-p.hp<=70,"Quedarse dentro duele por golpes, no de una vez (%d en 2 s)"%(hp-p.hp))
 p.hp=100;pasa(1.,func():p.arcade_roll=.3);check(p.hp==100,"Rodando se cruza");p.arcade_roll=0.
 # Un salto de verdad la cruza por el centro.
 var va:Vector3=(c.pts[c.pts.size()/2+1]-c.pts[c.pts.size()/2-1]).normalized().cross(Vector3.UP)
 r.quema.clear();p.p=medio-va*1.2;p.vy=8.75;var piso:float=medio.y
 pasa(.8,func():
  p.vy-=21.5*DT;p.p.y=maxf(piso,p.p.y+p.vy*DT)
  if p.p.y<=piso:p.vy=0.
  p.p+=va*4.2*DT)
 check(p.hp==100 and r.distancia(c,p.p)>r.MEDIO,"Saltando se cruza")
 p.p=medio+va*.9;pasa(.6);check(p.hp==100,"Al lado no quema")
 # Los demonios salen de ahí.
 sim.add_enemy(medio,0);var e=sim.enemies.back();var vida=e.life;pasa(1.);check(e.life==vida,"A los demonios no les hace nada");sim.enemies.clear()
 # Dibujo
 g.camera.global_position=medio+Vector3(0,2,3);r.render()
 check(r.mallas.size()==1 and r.raiz.get_child_count()==1,"Una malla por grieta")
 # Se cierran al limpiar y no quedan restos.
 d.jefe_derrotado=true;r.ronda=5;d.pendientes=0;p.p=medio;p.hp=100
 r.actualizar(sim,d,p,DT);check(r.ronda==0 and c.muere<=r.reloj,"Al limpiar la oleada empiezan a enfriarse")
 pasa(r.CIERRA+.2);r.render();await process_frame
 check(r.lista.is_empty() and r.mallas.is_empty() and r.raiz.get_child_count()==0,"Y desaparecen")
 # Lejos se cierra sola.
 d.jefe_derrotado=false;c.nace=r.reloj-5.;c.muere=r.reloj+30.;r.lista=[c];p.p=medio+Vector3(60,0,0);pasa(.1);check(c.muere<=r.reloj,"La que dejas atrás se cierra")
 # Cooperativo
 var Espejo=preload("res://noche/arcade/espejo.gd");c.muere=r.reloj+9.
 var m=Espejo.leer(Espejo.new().escribir(sim,1,7,[]))
 check(m.q.has("grietas/lista") and m.q["grietas/lista"].size()==1 and m.q["grietas/lista"][0].pts.size()==c.pts.size() and m.q.has("grietas/reloj") and not m.q.has("grietas/mallas"),"El invitado recibe las mismas grietas")
 r.limpiar();check(r.lista.is_empty(),"Limpiar las borra")
 # Botiquines que no se veían
 sim.drops.clear();sim.enemies.clear();p.p=d.natal;p.hp=60;p.gun=preload("res://noche/armas.gd").SIDEARM
 for i in 60:
  sim.add_enemy(p.p+Vector3(2,0,0),0);var o=sim.enemies.back();o.arcade=true;d.demonios.configurar(o,"romero",3)
  o.life=1.;p.ammo=40;p.tube=8;p.cool=0.;p.dir=Vector2(PI*.5,0.)
  o.jefe_arcade=false;sim.shoot(p,Vector3.RIGHT,Vector3.BACK)
  sim.enemies.clear()
 check(sim.drops.is_empty() and p.kills>=12,"Matar no deja botiquines invisibles (%d bajas)"%p.kills)
 # Himno
 var b=preload("res://noche/arcade/banda_sonora.gd").new();root.add_child(b);b.preparar()
 var h:int=b.indice_por_tema.get(b.HIMNO,-1)
 check(b.canciones.size()==4 and h>=0 and b.canciones[h].get_length()>200. and b.canciones[h].loop,"El himno está y da la vuelta")
 check([5,10,15,20,25].all(func(n):return b.tema_para(n,false)==h) and b.tema_para(12,true)==h,"Suena con los grandes jefes y en la iglesia")
 check([1,4,6,9,11,19,21].all(func(n):return b.tema_para(n,false)!=h) and b.tema_para(2,false)!=b.tema_para(7,false),"Y entre medias, las de siempre")
 print("ARCADE GRIETAS · %d fallos"%errores)
 quit(1 if errores else 0)
