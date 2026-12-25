extends SceneTree
# Lluvias de balas de los jefes: aviso, colores, hueco real para salvarse, esquive,
# salto, roce y limpieza. Un piloto sencillo juega cada receta en la escena real.
const Arms=preload("res://noche/armas.gd")
const Recetas=preload("res://noche/arcade/recetas_jefes.gd")
const DT=1./60.
var errores=0
var g;var sim;var d;var p;var f;var centro:Vector3
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func sitio()->Vector3:
 for q in d.puntos:
  var bien=true
  for i in 12:
   var v=Vector3(cos(i*TAU/12.),0,sin(i*TAU/12.))*9.
   if sim.level.blocked(q+v,.6) or not sim.level.visible(q+Vector3.UP,q+v+Vector3.UP):bien=false;break
  if bien:return q
 return d.natal
func jefe(alias:String,fase:=0,ola:=12):
 sim.enemies.clear();sim.bolts.clear();f.limpiar();d.leyendas.limpiar();d.presentacion.limpiar();d.ronda=ola;d.superadas=ola-1;d.pendientes=0;d.pausa=0.;d.elite_pendiente=false
 var e=d.coronar(sim,p,centro+Vector3(6.5,0,0),alias)
 if d.leyendas.ATAQUES.has(alias):d.leyendas.preparar(e);e.ley.fase=fase
 e.jefe_fase=fase;e.p=centro+Vector3(6.5,0,0);e.delay=99.
 p.p=centro;p.v=Vector3.ZERO;p.vy=0.;p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_invul=0.;p.arcade_roll=0.;p.arcade_roll_cd=0.;p.arcade_eye=1.48;p.arcade_escudo=-1
 return e
var quita:=0
func paso():
 p.hurt=maxf(0.,p.hurt-DT);p.arcade_roll=maxf(0.,p.arcade_roll-DT);p.arcade_roll_cd=maxf(0.,p.arcade_roll_cd-DT)
 p.vy-=21.5*DT;var y:float=sim.level.surface(p.p.x,p.p.z,p.p.y);p.p.y=maxf(y,p.p.y+p.vy*DT)
 if p.p.y<=y:p.vy=0.
 var antes=p.hp;f.actualizar(sim,d,p,DT);quita+=antes-p.hp;p.hp=100
# Mira medio segundo por delante en ocho direcciones y elige la más limpia.
var rumbo:=Vector3.ZERO
var pensar:=0
func peligro(v:Vector3)->float:
 var malo=0.;var pecho=p.p+Vector3.UP
 for i in f.n:
  if f.pos[i].distance_squared_to(pecho)>36.:continue
  if f.tipo[i]==f.ROJA:continue
  for k in 6:
   var t=.10*(k+1);var a:Vector3=f.pos[i]+f.vel[i]*maxf(0.,t-f.espera[i])-p.p-v*t
   var r=Vector2(a.x,a.z).length()
   if r<.62:malo+=(1.5-t)*4.
   elif r<.95:malo+=.25*(1.-t)
 var fin:Vector3=p.p+v*.5
 if v!=Vector3.ZERO and sim.level.blocked(fin,.4):malo+=50.
 return malo+fin.distance_to(centro)*.03
func pilotar():
 pensar-=1
 if pensar<=0:
  pensar=15;var mejor=INF
  for i in 9:
   var v=Vector3.ZERO if i==8 else Vector3(cos(i*TAU/8.),0,sin(i*TAU/8.))*5.2
   var m=peligro(v)
   if m<mejor-.01:mejor=m;rumbo=v
  if mejor>3. and p.arcade_roll_cd<=0. and rumbo!=Vector3.ZERO:p.arcade_roll=.32;p.arcade_roll_cd=.85
 # Las ondas bajas se saltan.
 for i in f.n:
  if f.tipo[i]!=f.ROJA or p.vy!=0.:continue
  var a=Vector2(p.p.x-f.pos[i].x,p.p.z-f.pos[i].z);var v=Vector2(f.vel[i].x,f.vel[i].z)
  if a.length()<v.length()*.24+.35 and a.dot(v)>0.:p.vy=8.75;break
 p.p=sim.level.slide(p.p,(rumbo.normalized()*8.6 if p.arcade_roll>0. else rumbo)*DT)
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin();sim=g.sim;d=sim.arcade;p=sim.players[1];f=d.infierno;centro=sitio();sim.items.clear()
 # Recetas
 Recetas.escribir();var completas=true;var figuras=0
 for a in d.leyendas.JEFES+["egilona"]+d.demonios.ELITES.values():
  completas=completas and Recetas.libro.has(a) and Recetas.libro[a].size()==3 and Recetas.libro[a].all(func(x):return x.size()>0)
 for a in Recetas.libro:for x in Recetas.libro[a]:figuras+=x.size()
 check(completas,"Cada leyenda y cada gran jefe tiene sus tres fases (%d figuras)"%figuras)
 check(d.demonios.ESPECIES.keys().all(func(a):return Recetas.de(a,0,9).size()>0),"Cualquier ALFA tiene lluvia")
 # Todas las recetas: avisan, se ven venir, el que juega se salva y el quieto no.
 var quieto_total=0;var juega_total=0;var tope=0;var peor=0;var cual="";var temprano=true;var inofensivas:Array=[]
 var partes=OS.get_cmdline_user_args();var mia=-1
 for x in partes:
  if x.begins_with("--parte="):mia=int(x.get_slice("=",1))
 var indice=0
 for a in Recetas.libro:
  if a in ["cofrade","puntero_cruz","borracha_infernal","paloma","cantora_saetas","demonio_alada","anima","tamborilero_animas","herrero_yunque","cofrade_maza"]:continue
  indice+=1
  if mia>=0 and indice%3!=mia:continue
  for fase in 3:
   var lista:Array=Recetas.de(a,fase,12)
   for i in lista.size():
    var danos=[0,0]
    for modo in 2:
     var e=jefe(a,fase);d.rng.seed=77+i;quita=0;rumbo=Vector3.ZERO;pensar=0
     f.empezar(sim,d,e,p,lista[i]);var t=0.;var dur=0.
     for c in lista[i]:dur=maxf(dur,f.AVISO+float(c.get("tras",0.))+c.veces*c.cada)
     while t<dur+2.6:
      if modo==1:pilotar()
      paso();t+=DT;tope=maxi(tope,f.n);f.pausa=9.
      if t<f.AVISO-.05 and f.n>0:temprano=false
     danos[modo]=quita
    quieto_total+=danos[0];juega_total+=danos[1]
    if danos[0]==0:inofensivas.append("%s %d.%d"%[a,fase,i])
    if danos[1]>peor:peor=danos[1];cual="%s %d.%d"%[a,fase,i]
 print("MEDIDA quieto %d · jugando %d · peor %d (%s) · balas a la vez %d · sin daño quieto %s"%[quieto_total,juega_total,peor,cual,tope,inofensivas])
 check(temprano,"Ninguna bala sale antes de acabar el aviso")
 check(juega_total*3<quieto_total,"Moverse salva: %d de daño jugando y %d quieto"%[juega_total,quieto_total])
 check(peor<=33,"Ninguna figura es un muro sin salida (peor %d, %s)"%[peor,cual])
 check(tope<=f.MAX and tope>=40,"Mucha bala, con tope (%d de %d)"%[tope,f.MAX])
 if mia<=0:reglas()
 print("ARCADE INFIERNO · %d fallos"%errores)
 quit(1 if errores else 0)
func reglas():
 # El jefe avisa, se planta y no pisa su propio golpe.
 var e=jefe("nodriza");e.delay=0.;f.pausa=0.
 e.ley.ataque="llaves";f.conducir(sim,d,p,DT);check(f.turno.is_empty(),"No empieza en mitad de otro ataque")
 e.ley.ataque="";f.pausa=0.;f.conducir(sim,d,p,DT);check(f.canta(e) and e.canta and f.n==0,"Empieza cargando, sin balas")
 var donde:Vector3=e.p
 for i in 30:sim.monsters(DT);paso()
 check(Vector2(e.p.x-donde.x,e.p.z-donde.z).length()<.05 and e.ley.ataque=="" and e.pose_ley!="","Se queda plantado y con su dibujo de ataque")
 for i in 40:paso()
 check(f.n>0,"Después del aviso, dispara")
 # Tambalearlo paga.
 var puntos=d.puntuacion;e.jefe_stun=2.;paso()
 check(f.n==0 and f.turno.is_empty() and not e.canta and e.pose_ley=="" and d.puntuacion>puntos,"Tumbarlo borra sus balas y da puntos")
 # Dos jefes, por turnos.
 e=jefe("atlante");var o=d.coronar(sim,p,centro+Vector3(0,0,6.),"atlante");d.leyendas.preparar(o);o.p=centro+Vector3(0,0,6.);var orden=[]
 for i in 60*22:
  p.p=centro;p.hp=100;p.safe=9.;paso()
  if not f.turno.is_empty() and (orden.is_empty() or orden.back()!=f.turno.e.id):orden.append(f.turno.e.id)
 check(orden.size()>=3 and orden[0]!=orden[1] and orden[1]!=orden[2],"En pareja se turnan (%d relevos)"%orden.size())
 # Esquive, salto y paredes, con balas sueltas.
 e=jefe("bruja");f.pausa=99.
 var suelta=func(k:int,lado:=0.):
  f.n=0;f.pausa=99.;p.hp=100;p.hurt=0.;p.safe=0.;p.p=centro;p.vy=0.;quita=0
  f.bala(sim,centro+Vector3(3. if k!=f.MORADA else 6.,f.BAJO if k==f.ROJA else f.ALTO,lado),Vector3.LEFT,6.,k,0.)
 suelta.call(f.NARANJA);for i in 60:paso()
 check(quita>0 and f.n==0,"De frente hiere y desaparece")
 suelta.call(f.NARANJA)
 for i in 60:
  p.arcade_roll=.32;paso()
 check(quita==0,"Rodando se atraviesa")
 suelta.call(f.NARANJA,.75);var antes=f.roces;for i in 60:paso()
 check(quita==0 and f.roces==antes+1,"Pasar cerca cuenta como roce, una sola vez")
 suelta.call(f.ROJA);for i in 60:paso()
 var baja=quita;suelta.call(f.ROJA)
 for i in 60:
  if i==18:p.vy=8.75
  paso()
 check(baja>0 and quita==0,"La onda baja se salta")
 suelta.call(f.MORADA,1.6);for i in 90:paso()
 check(quita>0,"La morada corrige el rumbo")
 suelta.call(f.AZUL);p.gun=Arms.SIDEARM;p.dir=Vector2(PI*.5,0.);var vida=e.life
 f.disparar(sim,d,p,p.p+Vector3.UP*1.48,Vector3.RIGHT,[]);var alta=f.n
 p.dir.y=atan2(f.ALTO-1.48,3.);f.disparar(sim,d,p,p.p+Vector3.UP*1.48,Vector3.RIGHT,[])
 check(f.n==0 and e.life==vida,"La azul se rompe apuntándole (%d antes de apuntar)"%alta)
 suelta.call(f.NARANJA);f.disparar(sim,d,p,p.p+Vector3.UP*1.48,Vector3.RIGHT,[]);check(f.n==1,"La naranja no se rompe")
 # Munición por arriesgar
 d.botin.cajas.clear();p.owned|=1<<Arms.SHOTGUN;p.ammo=0;f.roces=0
 for i in f.ROCES_CAJA:f.roce(d,p,1)
 check(p.ammo>0,"Cada %d roces dan munición (%d cartuchos)"%[f.ROCES_CAJA,p.ammo])
 # Una pared la para.
 var muro=Vector3.INF
 for q in d.puntos:
  for i in 8:
   var v=Vector3(cos(i*TAU/8.),0,sin(i*TAU/8.))
   if sim.level.visible(q+Vector3.UP,q+Vector3.UP+v*2.) and not sim.level.visible(q+Vector3.UP,q+Vector3.UP+v*4.):muro=q;rumbo=v;break
  if muro!=Vector3.INF:break
 p.p=centro;f.n=0;f.bala(sim,muro+Vector3.UP*f.ALTO,rumbo,6.,f.NARANJA,0.);var cruza=false
 for i in 90:
  f.pausa=99.;p.safe=9.;paso()
  if f.n>0 and not sim.level.visible(muro+Vector3.UP,f.pos[0]):cruza=true
 check(f.n==0 and not cruza,"Ninguna atraviesa una pared")
 # Aviso de espalda y ciclo de vida
 p.dir=Vector2(-PI*.5,0.);p.p=centro;f.n=0;f.bala(sim,centro+Vector3(4,f.ALTO,0),Vector3.LEFT,6.,f.NARANJA,0.)
 var fila=f.avisos(p);check(fila.size()==1 and absf(absf(fila[0][1])-PI)<.2,"Lo que llega por la espalda se avisa")
 p.dir=Vector2(PI*.5,0.);check(f.avisos(p).is_empty(),"Lo que tienes delante, no")
 f.render();check(f.lote.multimesh.visible_instance_count==2,"Bala y mancha se dibujan en un lote")
 d.empezar(p);check(f.n==0,"La oleada nueva empieza limpia")
 # El tope se respeta aunque se pida de más.
 for i in f.MAX+50:f.bala(sim,centro+Vector3.UP,Vector3.LEFT.rotated(Vector3.UP,i*.1),4.,f.NARANJA,.5)
 check(f.n<=f.MAX,"Nunca pasa del tope")
 p.safe=9999.;var us=Time.get_ticks_usec();f.pausa=99.
 for i in 60:f.actualizar(sim,d,p,.0001)
 print("MEDIDA %d balas · %.2f ms por paso"%[f.n,(Time.get_ticks_usec()-us)/60000.])
