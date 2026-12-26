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
 var calma=func():sim.enemies.clear();d.ronda=1;d.pendientes=9;d.siguiente=99.;R.ola=d.ronda;R.quedan=0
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
 # Carretas: vienen de arriba, avisan, cargan cuesta abajo y no dan la vuelta.
 calma.call();c.lava_s=4.;c.alcance=4.;pon.call(26.,-2.6);R.turno=0
 var e_=R.sacar(sim,d,p);var k_=e_.carro;var avisa=0;var sube=false;var alto_=0.
 check(k_.s>primera and e_.life>200 and d.acciones.objetivo(sim,p,Vector3(sin(p.dir.x),0,-cos(p.dir.x)),99.)==null,"La carreta sale de detrás de la barricada y no se remata a mano")
 p.safe=0.;p.hurt=0.;p.armour=0;p.hp=100
 for i in 60*12:
  var s_:float=k_.s;d.siguiente=99.;pasos(1,mandos());avisa+=int(k_.modo==R.AMAGA);alto_=maxf(alto_,k_.y);sube=sube or k_.modo in [R.CARGA,R.MIDE] and k_.s>s_+.01
  if R.embestidas>0:break
 check(R.embestidas==1 and avisa>=60 and p.hp<100 and p.hp>50 and alto_>2.,"Salta, avisa %.1f s y arrolla a quien no se aparta: quedan %d"%[avisa/60.,p.hp])
 var hundida=false;var vuelve=false
 for i in 60*12:
  p.safe=9.;var s_:float=k_.s;d.siguiente=99.;var m_:int=k_.modo;pasos(1,mandos());sube=sube or k_.modo==m_ and k_.modo!=R.SALTA and k_.s>s_+.01
  hundida=hundida or k_.modo==R.HUNDE and k_.y<-3.;vuelve=vuelve or hundida and k_.modo==R.SALTA and k_.s>30.
  if vuelve:break
 check(hundida and vuelve and not sube and e_.life>0,"Pasa de largo, se hunde en la lava y vuelve por arriba; nunca carga cuesta arriba")
 # Quien se aparta de la franja se libra.
 pon.call(26.,2.4);var golpes:int=R.embestidas;p.hp=100
 for i in 60*14:
  p.safe=0.;d.siguiente=99.;var fija:bool=k_.modo==R.AMAGA and k_.t<R.FIJA or k_.modo==R.CARGA
  pasos(1,mandos(Vector2(-1. if fija and l.de(p.p).y>-2.6 else 0.,0.),Vector2(l.rumbo(c.s),0.)))
  if k_.modo==R.HUNDE:break
 check(R.embestidas==golpes and k_.modo==R.HUNDE,"Apartándose cuando la franja parpadea, no te toca")
 # Contra una peña o un murete se estrella; por el borde, al barranco.
 var pena:Array=l.MURETES.filter(func(m):var q=l.de(l.en(m[0]));return q.y<0. and q.x>20. and q.x<50.)[0];var q_:Vector2=l.de(l.en(pena[0]))
 pon.call(12.,6.);k_.s=q_.x+7.;k_.d=q_.y;k_.meta=q_.y;k_.y=0.;k_.vs=-9.;k_.vd=0.;k_.dado=false;R.pasar(e_,R.CARGA,9.);var v0:float=e_.life
 for i in 60:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(R.choques==1 and e_.life<v0,"Contra un murete se estrella y pierde %d de vida"%(v0-e_.life))
 e_.life=300;var filo_:float=l.ancho(14.);pon.call(14.,filo_-2.);k_.s=26.;k_.d=filo_-2.6;k_.meta=filo_-2.;k_.vs=-10.;k_.vd=0.;k_.y=0.;k_.dado=false;R.pasar(e_,R.CARGA,9.)
 for i in 90:
  if k_.s<20.:p.p=l.en(l.sitio(14.,2.))
  p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(e_.life<=0 and k_.get("cae",false) and R.tiradas==1,"Si te busca al borde y te quitas, se va al barranco (%.1f, %.1f)"%[k_.s,k_.d-l.ancho(k_.s)])
 # Cupo por oleada.
 calma.call();d.ronda=2;R.ola=-1;d.pausa=0.;d.pendientes=20;pon.call(30.,0.);pasos(1,mandos());var cupo:int=R.quedan;var habia:int=d.pendientes
 for i in 60*10:p.safe=9.;d.siguiente=99.;pasos(1,mandos())
 check(cupo==R.CUPO[1] and R.quedan==cupo-1 and R.vivas(sim).size()==1 and d.pendientes==habia-1,"Cada oleada trae las suyas y cuentan como enemigos (%d→%d, %d→%d)"%[cupo,R.quedan,habia,d.pendientes])
 R.vivas(sim)[0].carro.modo=R.AMAGA;R.vivas(sim)[0].carro.t=.6;R.vivas(sim)[0].carro.s=44.;g.camera.global_position=p.p+Vector3.UP*2.;c.render(g)
 check(R.vistas[0].o.visible and not R.vistas[1].o.visible and R.vistas[0].corcel.visible and R.trazos.get_surface_count()==1 and c.barricada.cajas.multimesh.visible_instance_count>=6 and c.luces.size()>=3,"Se dibujan la carreta, su franja y la barricada")
 # Filas: cada uno en su calle. Y de un brinco, desde la barricada y el barranco.
 calma.call();d.pendientes=20;c.lava_s=4.;pon.call(18.,0.);pasos(1,mandos());var calles={}
 for i in 6:
  var at=d.punto(sim,p);var e=d.nacer(sim,p,at,"romero");calles[roundi(e.carril)]=l.de(at).x>c.s+10.
 check(calles.size()>=5 and calles.values().all(func(v):return v),"Seis demonios bajan en %d calles, todos por delante"%calles.size())
 var rio:Array=d.caldera.rio;var secos=rio.filter(func(s):return s.has("seco"));var brotes=rio.filter(func(s):return s.has("lava"));calma.call()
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
