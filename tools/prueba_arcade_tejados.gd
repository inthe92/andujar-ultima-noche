extends SceneTree
# Segundo piso del Arcade: se sube, se cruza, se baja y la horda acompaña.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
const DT=1./60.
var sim;var p;var t
func orden(axes=Vector2.ZERO,yaw=0.,salto=false)->Dictionary:
 return {1:{"axes":axes,"dir":Vector2(yaw,0),"fire":false,"jump":salto,"fast":false,"gun":p.gun,"reload":false}}
func colocar(at:Vector3):
 p.p=at;p.v=Vector3.ZERO;p.vy=0.;p.hp=100;p.impulso_cool=0.;p.impulso_aire=false;p.impulso_fijo=false
func hacia(a:Vector3,b:Vector3)->float:return atan2(b.x-a.x,-(b.z-a.z))
# Anda por una serie de puntos como lo haría una persona: apuntando y adelante.
func andar(puntos:Array)->bool:
 for q in puntos:
  var tope=0
  while Vector2(p.p.x-q.x,p.p.z-q.z).length()>.45:
   sim.step(orden(Vector2(0,-1),hacia(p.p,q)),DT);p.safe=9.;tope+=1
   if tope>420 or p.p.y<7.:return false
 return true
func libre(i:int,ini:Vector2,fin:Vector2,medio:Vector2)->bool:
 return t.en(ini)==i and t.en(fin)==i and not t.cerca_de_tabla(medio,6.5) and not t.chimeneas.any(func(c):return c.q.distance_to(Geometry2D.get_closest_point_to_segment(c.q,ini,fin))<1.)
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 sim=g.sim;p=sim.players[1];t=sim.arcade.tejados;var d=sim.arcade;d.pausa=9999.;var l=sim.level
 var t0=Time.get_ticks_usec();var copia=preload("res://noche/arcade/tejados.gd").new()
 var nuevo=load("res://noche/centro.gd").new(g.get_node("Centro"),true,true);var t1=Time.get_ticks_usec()
 copia.preparar(nuevo);var t2=Time.get_ticks_usec();copia.colocar_subidas(d.natal,d.puntos,[]);var t3=Time.get_ticks_usec()
 print("MEDIDA mapa %d ms · tejados %d ms · subidas %d ms"%[(t1-t0)/1000,(t2-t1)/1000,(t3-t2)/1000])
 check(l.tejados==t and t.lista.size()>=40,"Cada edificio tiene cubierta: %d"%t.lista.size())
 check(t.lista.all(func(q):return Geometry2D.intersect_polygons(q.pol,l.rings[0]).all(func(r):return absf(area(r))<.5 or t.lista.find(q)<3)),"Ningún tejado invade la calle")
 # Cada edificio con su forma: aguas y cumbrera, y azotea sólo donde la hay.
 var aguas=t.lista.filter(func(q):return q.tipo==t.TEJA);var altas=aguas.filter(func(q):return q.cima>q.h+1.2 and q.ejes.size()>=2)
 check(aguas.size()>=45 and altas.size()>=aguas.size()*.8,"%d cubiertas de teja, %d con cumbrera"%[aguas.size(),altas.size()])
 check(t.lista.filter(func(q):return q.tipo==t.PALACIO).size()==1 and t.lista.all(func(q):return q.tipo==t.TEJA or q.cima==q.h),"Azotea llana en los bloques modernos y en el Ayuntamiento")
 var M=preload("res://noche/monumentos.gd");var arco=M.correos(l);var bajo:Vector3=(arco.a+arco.b+arco.ra+arco.rb)*.25
 check(not l.blocked(bajo,.5) and not l.blocked((arco.a+arco.b)*.5,.5) and t.altura(bajo+Vector3.UP*30.)>arco.cuerpo+1.,"Por el Arco de Correos se pasa por debajo y por encima")
 for fachada in l.edges:
  if fachada[3] in ["san_miguel","capilla","palacio"]:
   var pie:Vector3=fachada[0].lerp(fachada[1],.7)-M.fuera(fachada[0],fachada[1])*.05;var sube:float=t.altura(pie+Vector3.UP*40.)-M.cota(l,fachada)
   check(absf(sube)<.05 or fachada[3]=="palacio" and absf(sube-t.BALAUSTRE)<.05 or absf(sube-t.BORDILLO)<.05,"%s: la cubierta arranca en su cornisa"%fachada[3])
 # De un alero al otro pasando por la cumbrera, andando.
 var cruces=0;var probadas=0
 for i in t.lista.size():
  var q=t.lista[i]
  if q.tipo!=t.TEJA or q.frente.is_empty() or q.cima<q.h+2.:continue
  var n:Vector2=(q.frente[1]-q.frente[0]).normalized();n=Vector2(n.y,-n.x)
  # Por el centro o por un lado: donde no haya chimenea ni tabla.
  var m=Vector2.INF
  for f in [.5,.3,.7,.2,.8]:
   var c:Vector2=q.frente[0].lerp(q.frente[1],f)
   if libre(i,c+n*1.2,c+n*11.6,c+n*6.):m=c;break
  if m==Vector2.INF:continue
  var ini=m+n*1.2;var fin=m+n*11.6
  probadas+=1;colocar(t.v(ini,t.suelo(i,ini)))
  var tope=0;var alto=0.;var cresta=range(40).map(func(j):return t.suelo(i,ini.lerp(fin,j/39.))).max()
  while Vector2(p.p.x,p.p.z).distance_to(fin)>.5 and tope<300:sim.step(orden(Vector2(0,-1),hacia(p.p,t.v(fin,0.))),DT);p.safe=9.;tope+=1;alto=maxf(alto,p.p.y)
  cruces+=int(tope<300 and alto>cresta-.1 and absf(p.p.y-t.suelo(i,Vector2(p.p.x,p.p.z)))<.1)
 check(probadas>=8 and cruces==probadas,"Se sube a la cumbrera y se baja por el otro lado: %d de %d"%[cruces,probadas])
 check(t.subidas.size()>=6 and t.tablas.filter(func(q):return q.p.size()>3).size()>=6,"%d propulsores y %d tablas"%[t.subidas.size(),t.tablas.size()])
 check(t.subidas[0].p.distance_to(d.natal)<30.,"El primer propulsor queda a la vista del inicio")
 check(t.subidas.all(func(q):return sim.impulsos.pads.all(func(o):return o.p.distance_to(q.p)>2.5) and d.acciones.barriles.all(func(o):return o.p.distance_to(q.p)>2.5) and d.pickups.objetos.all(func(o):return o.p.distance_to(q.p)>2.5)),"No pisan armas, barriles ni otros propulsores")
 for fila in t.subidas:
  colocar(fila.p);sim.step(orden(Vector2(1,0),2.),DT);var volando:bool=p.vy>10.;var n=0
  while n<240 and (p.vy!=0. or n<5):sim.step(orden(Vector2(.7,-.7),1.),DT);p.safe=9.;n+=1
  check(volando and t.sobre(p.p) and p.p.y>7. and Vector2(p.p.x-fila.meta.x,p.p.z-fila.meta.z).length()<1.2 and not l.blocked(p.p,.3),"Sube a %.1f m en %d tics, aunque se empuje el mando"%[p.p.y,n])
 for q in t.tablas:
  var ida:Array=q.p;var vuelta:Array=ida.duplicate();vuelta.reverse();var calle:bool=ida.size()>3
  colocar(ida[0]);var a=andar(ida);colocar(vuelta[0]);var b=andar(vuelta)
  check(a and b,"%s de %.1f a %.1f m, ida y vuelta"%["Tabla" if calle else "Rampa",ida[0].y,ida[-1].y])
 # El pretil frena andando y se salta para bajar.
 var fila=t.subidas[0];var fuera:Vector3=((fila.p-fila.meta)*Vector3(1,0,1)).normalized()
 colocar(fila.meta)
 for i in 90:sim.step(orden(Vector2(0,-1),hacia(Vector3.ZERO,fuera)),DT);p.safe=9.
 check(p.p.y>7.,"Andando no te caes por el pretil")
 for i in 260:
  sim.step(orden(Vector2(0,-1),hacia(Vector3.ZERO,fuera),i==1 or i==60),DT);p.safe=9.
  if p.p.y<.3 and i>20:break
 check(p.p.y<2. and l.inside(Vector2(p.p.x,p.p.z)),"Saltando el pretil se baja a la calle")
 for i in 30:sim.step(orden(),DT)
 check(not l.blocked(p.p,.3) and p.hp==100,"Se cae de pie, sin daño y sin quedar atascado")
 # Vista: el forjado tapa y desde el borde se ve la calle.
 var m:Vector3=fila.meta
 check(not l.visible(m+Vector3.UP*1.5,fila.p+Vector3.UP*.9) and l.visible(m+Vector3.UP*4.,fila.p+fuera*12.+Vector3.UP*1.),"El pretil cubre; por encima se ve la calle")
 check(not l.visible(m+Vector3.UP,Vector3(m.x+.4,1.,m.z)),"No se dispara a través del tejado")
 # La horda sube contigo y baja contigo.
 colocar(m);d.ronda=6
 for i in 5:
  var at:Vector3=d.seleccionar_cercano(sim,p,.54)
  check(at!=Vector3.INF and at.y>7. and t.sobre(at+Vector3.UP*.05),"Aparición %d en los tejados"%i)
  if at!=Vector3.INF:d.nacer(sim,p,at,"romero")
 # De contacto, como los que fija el director para la primera línea.
 for e in sim.enemies:e.life=99999.;e.brutal_bolt=-1;e.brutal_hold=1.35;e.brutal_alcance=2.1
 var abajo=d.nacer(sim,p,l.nodes.get_point_position(l.nodes.get_closest_point(Vector3(m.x,0,m.z)+fuera*14.)*1),"romero");abajo.life=99999.
 for i in 60*11:sim.step(orden(),DT);p.safe=9.;p.hp=100;p.p.x=m.x;p.p.z=m.z
 check(sim.enemies.all(func(e):return e.p.y>7. or e.life<=0),"El que estaba en la calle ha subido: "+str(sim.enemies.map(func(e):return snappedf(e.p.y,.1))))
 var cerca=sim.enemies.filter(func(e):return e.p.distance_to(p.p)<3.).size()
 check(cerca>=2,"Y llegan hasta ti andando por arriba: %d"%cerca)
 colocar(fila.p+fuera*5.)
 for i in 60*12:sim.step(orden(),DT);p.safe=9.;p.hp=100
 check(sim.enemies.filter(func(e):return e.p.y<7.).size()>=5,"Al bajar tú, bajan ellos: "+str(sim.enemies.map(func(e):return snappedf(e.p.y,.1))))
 check(d.cofres.lista.filter(func(c):return c.p.y>7.).size()==d.cofres.MAX_TEJADO,"Cofres que sólo se alcanzan subiendo")
 # La Historia y el modo en línea no llevan nada de esto.
 var historia=load("res://noche/centro.gd").new(g.get_node("Centro"),true)
 check(historia.tejados==null and not historia.arcade_isla and historia.blocked(Vector3(m.x,m.y,m.z)),"La Historia conserva sus muros")
 g.free();await process_frame
 print("ARCADE TEJADOS · %d fallos"%errores);quit(errores)
func area(r)->float:
 var s=0.
 for i in r.size():s+=r[i].cross(r[(i+1)%r.size()])*.5
 return s
