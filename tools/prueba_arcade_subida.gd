extends SceneTree
# Tramo de prueba de «La Subida», a pie: abierto a todos sin contar como completado, barricada que
# corta el paso y revienta, lava que sube, carretas que cargan cuesta abajo, horda en filas y final.
const Arms=preload("res://noche/armas.gd")
const Mapas=preload("res://noche/arcade/mapas.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func mandos(axes:=Vector2.ZERO,dir:=Vector2.ZERO,fuego:=false)->Dictionary:return {"axes":axes,"dir":dir,"fire":fuego,"jump":false,"fast":false,"gun":0,"reload":false}
func pasos(n:int,m:Dictionary):
 for i in n:g.sim.step({1:m},1./60.)
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 var m=Mapas.new()
 m.completar("subida");check(Mapas.ORDEN[2].id=="subida" and "En pruebas" in Mapas.ORDEN[2].lema and m.abierto(2) and g.mapas.abierto(2) and not m.abierto(3) and m.hechos.is_empty() and not "subida" in m.abiertos(),"El tercer mapa lo abre cualquiera, dice En pruebas, no cuenta como completado ni entra en cooperativo")
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.cuesta;var R=c.rivales
 check(g.state=="play" and g.mapa=="subida" and c!=null and g.city.get_node("Subida").visible and g.city.has_node("Cuesta") and p.p.distance_to(l.arranque)<2. and not g.remate_tercera_activo(),"Empieza a pie y en primera persona")
 check(d.puntos.size()>600 and l.largo>170. and l.rasante(l.largo)>l.rasante(0.)+20.,"Carretera de %d m que sube %d m · %d nodos"%[l.largo,l.rasante(l.largo)-l.rasante(0.),d.puntos.size()])
 check(d.pickups.objetos.filter(func(o):return o.gun>=0).size()==7 and d.pickups.objetos.all(func(o):return not l.blocked(o.p,.4)) and d.acciones.barriles.size()==8 and d.cofres.lista.size()==8,"Siete armas, ocho barriles y ocho cofres al alcance")
 # Todo lo que pide una oleada sale antes de su barricada.
 pasos(1,mandos());var a_tiempo=true
 for o in d.pickups.objetos:
  if o.gun>=0:a_tiempo=a_tiempo and l.de(o.p).x<c.parada(int(l.REQUISITO[o.gun])+2)+1.
 check(a_tiempo,"Cada arma está en el tramo que le toca")
 # La barricada corta el paso a cualquiera.
 var calma=func():sim.enemies.clear();d.ronda=1;d.pendientes=9;d.siguiente=99.;R.ola=d.ronda;R.quedan=0;c.rodantes.ola=d.ronda;c.rodantes.reloj=999.;c.rodantes.vivos.clear();c.rodantes.cola.clear()
 var pon=func(s:float,lado:float):p.p=l.en(l.sitio(s,lado));p.v=Vector3.ZERO;p.vy=0.;p.safe=9.
 calma.call();var primera:float=c.barrera;var paso_max=0.
 for lado in [-6.,0.,6.]:
  pon.call(primera-6.,lado)
  for i in 150:
   p.safe=9.;var salto=mandos(Vector2(0,-1),Vector2(l.rumbo(c.s),0.));salto.jump=i%40==0;pasos(1,salto);paso_max=maxf(paso_max,l.de(p.p).x)
 check(paso_max>primera-3. and paso_max<primera-1. and l.blocked(l.en(l.sitio(primera,0.)),.3),"La barricada del metro %d no se pasa ni saltando (%.1f)"%[primera,paso_max])
 # La lava sube en plena oleada y deja siempre sitio.
 var antes:float=l.mar
 for i in 60*20:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 var media:float=l.mar;c.lava_s=primera-c.SITIO-1.
 for i in 60*10:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(media>antes+.2 and is_equal_approx(c.lava_s,primera-c.SITIO) and l.mar>media,"La lava sube peleando y se para a %d m de la barricada"%c.SITIO)
 pon.call(c.lava_s-6.,0.);p.safe=0.;p.hurt=0.;p.hp=100;p.armour=0
 for i in 90:pasos(1,mandos())
 check(p.hp<100,"Y quema a quien se queda abajo");p.hp=100
 check(c.tramo().x>c.lava_s and range(14).all(func(_i):var at=d.punto(sim,p);return at!=Vector3.INF and not l.arde(at) and l.de(at).x<primera),"Nadie aparece en la lava ni al otro lado")
 # Carretas kamikaze: vienen de arriba, avisan, bajan a por ti, marcan un círculo y revientan ahí.
 calma.call();c.lava_s=4.;c.alcance=4.
 var suelta=func(estilo:int,s:float,lado:float)->Dictionary:
  calma.call();pon.call(s,lado);p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;var e=R.sacar(sim,d,p)
  # El estilo sale al azar: aquí se fija cuando arranca.
  while e.carro.modo!=R.AMAGA:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
  e.carro.estilo=estilo;p.safe=0.;p.hurt=0.;return e
 var remate=true;var nota:Array=[];var sube=false;var frenazo=false;var corrio=false;var fijas:Array=[]
 for estilo in [R.RECTA,R.ZIGZAG,R.FRENAZO]:
  var e=suelta.call(estilo,24.,-2.6);var k=e.carro;remate=remate and e.life>150 and d.acciones.objetivo(sim,p,Vector3(sin(p.dir.x),0,-cos(p.dir.x)),99.)==null
  var golpes:int=R.embestidas;var pico:=0.;var fija:=0
  for i in 60*12:
   var s_:float=k.s;d.siguiente=99.;pasos(1,mandos());sube=sube or k.s>s_+.01;pico=maxf(pico,absf(k.vs));fija+=int(k.fija)
   if estilo==R.FRENAZO and corrio and absf(k.vs)<3.:frenazo=true
   corrio=estilo==R.FRENAZO and (corrio or absf(k.vs)>8.)
   if e.life<=0:break
  nota.append(p.hp);fijas.append(fija);remate=remate and R.embestidas==golpes+1 and e.life<=0 and fija>30
 check(remate and not sube and nota.all(func(h):return h>=50 and h<90),"De frente, a zigzag o con frenazo revientan en la cara y no matan: quedan %s de 100 (el círculo avisa %s tics)"%[nota,fijas])
 check(frenazo,"La del frenazo se clava a media carrera y vuelve a arrancar")
 # Quien sale del círculo se libra, venga como venga.
 var libre=true;nota.clear()
 for estilo in [R.RECTA,R.ZIGZAG,R.FRENAZO]:
  var e=suelta.call(estilo,24.,1.);var k=e.carro;var golpes:int=R.embestidas;var antes_:int=R.reventadas;var ve:=0
  for i in 60*12:
   d.siguiente=99.;ve+=int(k.fija);var huye=mandos(Vector2(-1. if ve>12 else 0.,0.),Vector2(l.rumbo(c.s),0.));pasos(1,huye)
   if e.life<=0:break
  nota.append(p.hp);libre=libre and R.embestidas==golpes and R.reventadas==antes_+1
 check(libre,"Con dos décimas para reaccionar, corriendo fuera del círculo no te alcanza ninguna: %s"%[nota])
 # Rota a tiros antes de llegar: a ti nada, y a los suyos sí.
 var rota=suelta.call(R.RECTA,20.,0.);rota.carro.s=36.;R.colocar(rota);var junto=d.nacer(sim,p,l.en(l.sitio(34.,rota.carro.d+2.)),"romero");junto.life=140
 d.resaca.dano(sim,d,p,rota,rota.life+1.,Arms.PISTOL)
 for i in 20:d.siguiente=99.;pasos(1,mandos())
 check(rota.life<=0 and p.hp==100 and junto.life<=0,"Rota a tiros de lejos, la explosión se lleva a los suyos")
 # La que dejas atrás no da la vuelta: se hunde en la lava y vuelve por arriba.
 var e_=suelta.call(R.RECTA,24.,0.);var k_=e_.carro;R.pasar(e_,R.MIDE,9.);k_.s=20.;pon.call(32.,0.);var hundida=false;var vuelve=false
 for i in 60*12:
  p.safe=9.;d.siguiente=99.;pasos(1,mandos());hundida=hundida or k_.modo==R.HUNDE and k_.y<-3.;vuelve=hundida and k_.modo==R.SALTA and k_.s>30.
  if vuelve:break
 check(hundida and vuelve and e_.life>0,"La que dejas atrás se hunde en la lava y vuelve por arriba")
 # Arrimarse a una parada le prende la mecha.
 e_=suelta.call(R.RECTA,24.,0.);k_=e_.carro;R.pasar(e_,R.MIDE,9.);pon.call(k_.s-4.5,k_.d);p.safe=0.;pasos(2,mandos());var prende:bool=k_.modo==R.MECHA and k_.fija;pasos(60,mandos())
 check(prende and e_.life<=0 and p.hp<90,"Parada y contigo encima, prende la mecha y revienta: quedan %d"%p.hp)
 # Contra una peña o un murete revienta; por el borde, al barranco.
 var pena:Array=l.MURETES.filter(func(m):var q=l.de(l.en(m[0]));return q.y<0. and q.x>20. and q.x<50.)[0];var q_:Vector2=l.de(l.en(pena[0]))
 e_=suelta.call(R.RECTA,12.,6.);k_=e_.carro;R.choques=0;k_.s=q_.x+7.;k_.d=q_.y;k_.meta=q_.y;k_.dado=true;k_.vs=-9.;k_.vd=0.;R.pasar(e_,R.CARGA,9.)
 for i in 60:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(R.choques==1 and e_.life<=0,"Contra un murete revienta")
 var filo_:float=l.ancho(14.);e_=suelta.call(R.RECTA,14.,0.);k_=e_.carro;R.tiradas=0;pon.call(14.,filo_-2.);k_.s=26.;k_.d=filo_-2.6;k_.meta=filo_-2.;k_.vs=-10.;k_.vd=0.;k_.fija=true;k_.blanco=Vector2(14.,filo_-2.);R.pasar(e_,R.CARGA,9.)
 for i in 90:
  if k_.s<20.:p.p=l.en(l.sitio(14.,2.))
  p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(e_.life<=0 and k_.get("cae",false) and R.tiradas==1,"Si te busca al borde y te quitas, se va al barranco (%.1f, %.1f)"%[k_.s,k_.d-l.ancho(k_.s)])
 # Barriles rodando: avisan, duelen poco, se saltan y se revientan a tiros.
 var B=c.rodantes;var limpio=func(s:float,lado:float):calma.call();c.lava_s=4.;pon.call(s,lado);p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.vy=0.
 limpio.call(24.,0.);B.golpes=0;pasos(1,mandos());B.echar(d,p,B.BULTO)
 for i in 60*8:
  d.siguiente=99.;pasos(1,mandos())
  if B.golpes>0:break
 check(B.golpes==1 and p.hp>=85 and p.hp<100,"Un barril te lleva por delante y quedan %d de 100"%p.hp)
 limpio.call(24.,0.);B.golpes=0;pasos(1,mandos());B.echar(d,p,B.FILA);pasos(6,mandos());var fila:int=B.vivos.size();var a_mi=false
 for i in 60*8:
  d.siguiente=99.;var salta=mandos();salta.jump=B.vivos.any(func(b):return absf(b.s-c.s)<2.7 and b.s>c.s);pasos(1,salta)
  a_mi=a_mi or B.vivos.any(func(b):return absf(l.de(b.p).y-l.de(p.p).y)<.8)
 check(fila>=6 and a_mi and B.golpes==0 and B.vivos.is_empty(),"La fila de %d se pasa saltando y acaba en la lava"%fila)
 limpio.call(24.,0.);B.golpes=0;pasos(1,mandos());B.echar(d,p,B.MONTE);pasos(8,mandos());var avisa:bool=B.vivos.size()>=1 and B.vivos[0].espera>.5 and B.vivos[0].d<-3.4
 for i in 60*6:
  d.siguiente=99.;pasos(1,mandos())
 check(avisa and B.golpes>=1 and p.hp>55,"Los del monte avisan antes de cruzar (%d golpes, quedan %d)"%[B.golpes,p.hp])
 limpio.call(20.,0.);pasos(1,mandos());B.echar(d,p,B.BULTO);pasos(80,mandos());var va=B.vivos[0];var tira=va.p-(p.p+Vector3.UP*1.48);p.dir=Vector2(atan2(tira.x,-tira.z),atan2(tira.y,Vector2(tira.x,tira.z).length()));B.reventados=0
 check(d.acciones.disparar_barril(sim,d,p,p.p+Vector3.UP*1.48,Vector3(sin(p.dir.x),0,-cos(p.dir.x)),[]) and not va.vivo and B.reventados==1,"Y de un tiro revientan")
 # El Trepador: sube por el murete con sus poses, salta a la carretera y se abalanza avisando.
 limpio.call(26.,0.);pasos(1,mandos());c.saltos(sim,d);var T=d.caldera.trepador;var muros:Array=T.sitios(l,20.,60.);var todos:Array=d.caldera.rio.filter(func(s):return s.has("trepa"))
 check(muros.size()>=8 and todos.size()>=6 and muros.all(func(s):return not l.blocked(s.a,.5)),"%d muretes por los que trepar; %d en este tramo"%[muros.size(),todos.size()])
 T.visto=false;var t=d.nacer(sim,p,muros[1].a,"trepador",muros[1]);var poses:=[];var fuera_:=0.;var dura:=0
 for i in 60*5:
  p.safe=9.;d.siguiente=99.;pasos(1,mandos());dura+=1
  if t.get("trepa_pose",-1)>=0 and not poses.has(t.trepa_pose):poses.append(t.trepa_pose)
  if not t.has("brote"):break
 check(poses==[0,1,2,3,4,5,6,7] and t.p.distance_to(muros[1].a)<.1 and not l.blocked(t.p,.4) and not t.has("colgado") and dura>120 and dura<240 and T.visto,"Trepa en ocho poses y cae en la carretera (%.1f s)"%(dura/60.))
 # Derribado en el muro: muere ahí mismo, se le da en lo que asoma.
 limpio.call(muros[1].a.x*0.+l.de(muros[1].a).x,l.de(muros[1].a).y-2.2);t=d.nacer(sim,p,muros[1].a,"trepador",muros[1]);pasos(75,mandos());var cabeza:Vector3=t.p+Vector3.UP*(float(t.brutal_altura)-.22);var tiro:Vector3=cabeza-(p.p+Vector3.UP*1.48);var vida_:float=t.life
 p.gun=Arms.SIDEARM;p.cool=0.;p.mag=12;p.dir=Vector2(atan2(tiro.x,-tiro.z),atan2(tiro.y,Vector2(tiro.x,tiro.z).length()));for i in 40:p.safe=9.;d.siguiente=99.;pasos(1,mandos(Vector2.ZERO,p.dir,i%8<2))
 check(t.life<vida_,"Asomado al muro, los tiros le dan (%d→%d)"%[vida_,t.life])
 d.resaca.dano(sim,d,p,t,999.,Arms.PISTOL);pasos(3,mandos());check(t.life<=0 and not t.has("brote") and d.demonios.muertes.all(func(m_):return m_==null or m_.e.get("brutal","")!="trepador" or m_.e.has("colgado")),"Derribado, se escurre por el muro")
 # El zarpazo: quieto te da y no mata; andando de lado, no.
 for quieto in [true,false]:
  limpio.call(26.,0.);T.zarpazos=0;t=d.nacer(sim,p,l.en(l.sitio(32.,0.)),"trepador");t.awake=true;t.salto_t=0.;t.trepa_fin=0.;var salto:=0
  for i in 60*4:
   d.siguiente=99.;var lado=0.
   if t.has("brote"):salto+=1;lado=1. if not quieto and salto>12 else 0.
   pasos(1,mandos(Vector2(lado,0.),Vector2(l.rumbo(c.s),0.)))
   if salto>0 and not t.has("brote"):break
  check(salto>45 and T.zarpazos==int(quieto) and p.hp>75,"El Trepador se abalanza (%d pasos de aviso y vuelo): %s, quedan %d"%[salto,"quieto te da" if quieto else "de lado no te toca",p.hp])
 # El mayor: más grande, más vida, un golpe con onda que no mata, y de uno en uno.
 limpio.call(26.,0.);T.zarpazos=0;t=d.nacer(sim,p,l.en(l.sitio(32.,0.)),"trepador_mayor");t.awake=true;t.salto_t=0.
 for i in 60*3:
  d.siguiente=99.;pasos(1,mandos())
  if T.zarpazos>0:break
 check(T.zarpazos==1 and p.hp>=70 and p.hp<90 and t.brutal_altura>2.5,"El Trepador Mayor golpea con onda y quedan %d"%p.hp)
 d.ronda=3;var otro_:=0
 for i in 60:otro_+=int(T.quien(sim,d)==T.MAYOR)
 sim.enemies.clear();var sale:=0
 for i in 200:sale+=int(T.quien(sim,d)==T.MAYOR)
 check(otro_==0 and sale>20 and sale<75,"De uno en uno, y en %d de cada 200 subidas"%sale);d.ronda=1
 # Nunca más de cuatro.
 limpio.call(26.,0.);for i in 5:d.nacer(sim,p,l.en(l.sitio(38.+i*1.8,0.)),"trepador")
 var nunca=true
 for i in 200:nunca=nunca and not d.caldera.elegir(sim,d,p).has("trepa")
 check(nunca,"Con cuatro Trepadores vivos no trepan más");sim.enemies.clear()
 limpio.call(20.,0.)
 # La cuadrilla. Tonelero: lanza y empuja barriles que se esquivan, y se le revientan en las manos.
 var Q=d.cuadrilla;var nace=func(que:String,s:float,lado:float):
  var e=d.nacer(sim,p,l.en(l.sitio(s,lado)),que);e.awake=true;e.delay=0.;e.life=9999 if que=="tonelero" else e.life;return e
 for quieto in [true,false]:
  limpio.call(26.,0.);B.golpes=0;var o=nace.call("tonelero",38.,0.);var tirados:=0;var habia_:=0
  for i in 60*9:
   d.siguiente=99.;B.reloj=99.;var n:int=B.vivos.size();if n>habia_:tirados+=1
   habia_=n;var lado_:float=0. if quieto else (1. if int(i/70)%2==0 else -1.);pasos(1,mandos(Vector2(lado_,0.),Vector2(l.rumbo(c.s),0.)))
   if p.hp<=0:break
  check(tirados>=2 and (B.golpes>=1 if quieto else B.golpes<=1) and p.hp>40,"El Tonelero tira %d barriles; %s te dan %d y quedan %d"%[tirados,"quieto" if quieto else "moviéndote",B.golpes,p.hp])
 limpio.call(26.,0.);var bidon=nace.call("tonelero",38.,0.)
 for i in 200:
  p.safe=9.;d.siguiente=99.;pasos(1,mandos())
  if bidon.charge>0. and bidon.charge<.7:break
 var antes_:int=bidon.life;d.resaca.dano(sim,d,p,bidon,20.,Arms.PISTOL);check(Q.en_las_manos==1 and antes_-bidon.life>100 and bidon.charge==0. and bidon.life>0,"Un tiro cuando lo levanta y le revienta en las manos (−%d)"%(antes_-bidon.life))
 # Carretero: la rueda para los tiros de frente, no por la espalda ni cuando ataca; rota, corre más.
 limpio.call(26.,0.);var K=nace.call("carretero",36.,0.);K.delay=9.;K.gremio.reloj=99.;p.safe=9.;pasos(2,mandos());K.brutal_rumbo=((p.p-K.p)*Vector3(1,0,1)).normalized()
 var pega=func()->int:var v0:int=K.life;d.resaca.dano(sim,d,p,K,20.,Arms.PISTOL);return v0-K.life
 var frente_:int=pega.call();K.brutal_rumbo=-K.brutal_rumbo;var espalda:int=pega.call();K.brutal_rumbo=-K.brutal_rumbo;K.charge=.5;var pecho:int=pega.call();K.charge=0.
 check(frente_<=4 and espalda>=12 and pecho>=12,"La rueda para los tiros: de frente %d, por la espalda %d, atacando %d"%[frente_,espalda,pecho])
 var vel_:float=K.brutal_velocidad;K.life=900;for i in 40:
  if K.gremio.rueda>0.:pega.call()
 var pose_:String=K.pose_ley;for i in 100:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(pose_=="ROMPE" and K.gremio.modo==Q.LIBRE and K.brutal_velocidad>vel_*1.4 and pega.call()>=12,"Rota la rueda, ruge y viene más deprisa")
 limpio.call(26.,0.);Q.golpes=0;K=nace.call("carretero",33.,0.);K.delay=9.;K.gremio.reloj=0.;var embiste:=false
 for i in 60*4:
  d.siguiente=99.;pasos(1,mandos());embiste=embiste or K.pose_ley=="EMBISTE"
  if Q.golpes>0:break
 check(embiste and Q.golpes==1 and p.hp>75 and p.hp<100,"Embiste con la rueda y quedan %d"%p.hp)
 # Jabalí: escarba, cruza; quieto te da, de lado no; y contra un muro se estampa.
 for quieto in [true,false]:
  limpio.call(26.,0.);Q.golpes=0;var j=nace.call("jabali",35.,-3.);j.gremio.reloj=0.;var aviso_:=0
  for i in 60*4:
   d.siguiente=99.;aviso_+=int(j.gremio.modo==Q.AVISA);pasos(1,mandos(Vector2(0. if quieto or j.gremio.modo==Q.LIBRE else 1.,0.),Vector2(l.rumbo(c.s),0.)))
   if j.gremio.modo in [Q.CHOCA] or j.gremio.modo==Q.LIBRE and aviso_>0:break
  check(aviso_>=45 and Q.golpes==int(quieto) and p.hp>70,"El jabalí escarba %d pasos y cruza: %s, quedan %d"%[aviso_,"quieto te da" if quieto else "de lado no",p.hp])
 var mu:Vector2=l.de(muros[1].muro);limpio.call(mu.x,mu.y-2.2);Q.estampados=0;var j_=nace.call("jabali",mu.x,mu.y-10.);j_.gremio.reloj=0.;p.safe=99.
 for i in 60*5:
  d.siguiente=99.;pasos(1,mandos())
  if Q.estampados>0:break
 check(Q.estampados==1 and j_.pose_ley=="DUELE" and absf(l.de(j_.p).y)<l.ancho(l.de(j_.p).x),"Contra el murete se estampa y se queda atontado")
 # Reparto: con cupo, sin pasarse, y el jabalí entre las jaras del monte.
 limpio.call(26.,0.);d.ronda=4;Q.ola=-1;var salen={};var juntos:=0;d.pendientes=60
 for i in 600:
  if i%40==0:sim.enemies.clear()
  var t_=Q.turno(sim,d,p)
  if t_.is_empty():continue
  salen[t_.a]=int(salen.get(t_.a,0))+1;var e=d.nacer(sim,p,t_.p,t_.a);Q.presentar(d,e)
  if t_.a=="jabali" and (l.de(t_.p).y>-3. or l.blocked(t_.p,.7)):salen.mal=1
  juntos=maxi(juntos,Q.vivos(sim))
 check(salen==Q.CUPO[3] and juntos<=Q.TOPE_TODOS,"La cuadrilla sale con cuentagotas: %s, %d juntos como mucho"%[salen,juntos]);d.ronda=1
 limpio.call(20.,0.)
 # Cupo por oleada.
 calma.call();d.ronda=2;R.ola=-1;d.pausa=0.;d.pendientes=20;pon.call(30.,0.);pasos(1,mandos());var cupo:int=R.quedan;var habia:int=d.pendientes
 for i in 60*10:
  p.safe=9.;d.siguiente=99.;pasos(1,mandos())
  if R.quedan<cupo:break
 check(cupo==R.CUPO[1] and R.quedan==cupo-1 and R.vivas(sim).size()<=1 and d.pendientes==habia-1,"Cada oleada trae las suyas y cuentan como enemigos (%d→%d, %d→%d)"%[cupo,R.quedan,habia,d.pendientes])
 R.vivas(sim)[0].carro.modo=R.AMAGA;R.vivas(sim)[0].carro.t=.6;R.vivas(sim)[0].carro.s=44.;R.vivas(sim)[0].carro.fija=true;R.vivas(sim)[0].carro.blanco=Vector2(34.,0.);g.camera.global_position=p.p+Vector3.UP*2.;c.render(g)
 check(R.vistas[0].o.visible and not R.vistas[1].o.visible and R.vistas[0].corcel.visible and R.vistas[0].barriles.visible and R.trazos.get_surface_count()==1 and c.barricada.cajas.multimesh.visible_instance_count>=6 and c.luces.size()>=3,"Se dibujan la carreta con sus barriles, su círculo y la barricada")
 # Filas: cada uno en su calle. Y de un brinco, desde la barricada y el barranco.
 calma.call();d.pendientes=20;c.lava_s=4.;pon.call(18.,0.);pasos(1,mandos());var calles={}
 for i in 6:
  var at=d.punto(sim,p);var e=d.nacer(sim,p,at,"romero");calles[roundi(e.carril)]=l.de(at).x>c.s+10.
 check(calles.size()>=5 and calles.values().all(func(v):return v),"Seis demonios bajan en %d calles, todos por delante"%calles.size())
 c.saltos(sim,d);var rio:Array=d.caldera.rio;var secos=rio.filter(func(s):return s.has("seco"));var brotes=rio.filter(func(s):return s.has("lava"));calma.call()
 for s in [secos[secos.size()/2],brotes[brotes.size()/2]]:d.nacer(sim,p,s.a,"romero",s)
 for i in 200:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(secos.size()>=7 and brotes.size()>=10 and sim.enemies.size()==2 and sim.enemies.all(func(e):return not e.has("brote") and l.de(e.p).x<primera and absf(e.p.y-l.cota(e.p.x,e.p.z))<.1),"Saltan la barricada (%d sitios) y salen del barranco (%d)"%[secos.size(),brotes.size()])
 # Oleada limpia: revienta, sube la lava y manda la siguiente parada.
 calma.call();pon.call(primera-8.,0.);d.pendientes=0;d.superadas=1;d.pausa=9.;d.jefe_derrotado=true;var lava0:float=c.lava_s;pasos(2,mandos())
 check(c.barricada.roto>=0. and c.barrera>primera+30. and d.anuncio.contains("PASO ABIERTO"),"Al limpiar la oleada revienta la barricada")
 for i in 60*5:p.safe=9.;d.pausa=9.;pasos(1,mandos(Vector2(0,-1),Vector2(l.rumbo(c.s),0.)))
 check(l.de(p.p).x>primera+4. and c.lava_s>lava0+4. and c.lava_s<c.s,"Se pasa andando y la lava viene detrás (tú en %d, ella en %d)"%[c.s,c.lava_s])
 check(c.parada(4)>=c.meta()-.1 and range(3).all(func(i):return c.parada(i)+30.<c.parada(i+1)),"Cada oleada tiene su tramo y la cuarta es arriba")
 # Y vuelta a un mapa normal: ni cuesta ni sellos cambiados.
 g.state="dead";g.iniciar_arcade(false,"puente");check(g.sim.arcade.cuesta==null and not g.city.has_node("Cuesta") and g.sim.arcade.pickups.a_mano(Vector3.ZERO) and g.sim.arcade.total_olas()==20 and g.sim.arcade.pickups.REQUISITO[Arms.RIFLE]==2,"El puente no se entera")
 # Final del tramo.
 g.state="dead";g.iniciar_arcade(false,"subida");d=g.sim.arcade;d.ronda=4;d.superadas=4;d.jefe_derrotado=true;d.pausa=2.;g.sim.enemies.clear();pasos(2,mandos());check(d.victoria and g.sim.finished,"Cuatro oleadas y tramo superado")
 print("ARCADE SUBIDA · %d fallos"%errores);quit(1 if errores else 0)
