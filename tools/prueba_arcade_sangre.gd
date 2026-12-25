extends SceneTree
# Sangre que mancha fachadas y suelo: dónde cae, cuánto cuesta y que no crece.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);current_scene=g
 g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var s=g.carnage.sangre;var niv=g.sim.level;var p:Dictionary=g.sim.players[1]
 check(s!=null and s.lote!=null and s.aire!=null and s.raiz.get_child_count()==2,"Dos lotes: manchas y gotas")
 # Fachada recta cerca de la salida.
 var ojo=Vector3.INF;var f=Vector3.ZERO;var golpe={}
 for r in 30:
  for a in 24:
   var q=p.p+Vector3(cos(TAU*a/24.),0,sin(TAU*a/24.))*r*1.5
   if ojo.is_finite() or niv.blocked(q,.6):continue
   for b in 16:
    var d=Vector3(sin(TAU*b/16.),0,-cos(TAU*b/16.));var o=Vector3(q.x,niv.surface(q.x,q.z,0.)+1.4,q.z)
    var h=s.pared(niv,o,o+d*4.)
    if h.is_empty() or o.distance_to(h.p)<1.5 or (h.linea[0] as Vector2).distance_to(h.linea[1])<6. or h.linea[5]>0.:continue
    ojo=o;f=d;golpe=h;break
 check(ojo.is_finite(),"Hay fachada cerca de la plaza")
 if not ojo.is_finite():quit(1);return
 check(absf(golpe.n.length()-1.)<.001 and golpe.n.dot(f)<0.,"La mancha mira a la calle")
 s.limpiar();s.rociar(ojo,f,.3,6,Vector2(1.,2.),.5)
 check(s.en_pared==0,"La sangre tarda en llegar")
 for i in 40:s.avanzar(g,1./60.)
 check(s.en_pared>=3 and s.cola.is_empty(),"Seis salpicaduras: %d en la pared"%s.en_pared)
 # Ninguna asoma por una esquina ni por debajo del suelo.
 var bien=true
 for m in s.manchas:
  if m.suelo:continue
  var l:Vector2=golpe.linea[0];var u:Vector2=(golpe.linea[1]-l).normalized();var c=Vector2(m.p.x,m.p.z)-l
  bien=bien and m.p.y>niv.surface(m.p.x+golpe.n.x*.3,m.p.z+golpe.n.z*.3,1.)+.1
  if absf(c.dot(Vector2(-u.y,u.x)))<.1:bien=bien and c.dot(u)>=0. and c.dot(u)<=l.distance_to(golpe.linea[1])
 check(bien,"Las manchas quedan dentro de la fachada y por encima del suelo")
 var viva=s.manchas.filter(func(m):return m.vivo).size()
 for i in 400:s.avanzar(g,1./60.)
 check(viva>0 and not s.manchas.any(func(m):return m.vivo) and s.manchas.size()>=3,"El chorreón baja y se seca; la mancha se queda")
 # Enemigos: herida, repetición, fuego y baja.
 s.limpiar();var e={"id":9001,"llamas":0.};g.clock=50.
 s.herida(g,e,ojo,false);var n:int=s.cola.size();s.herida(g,e,ojo,false)
 check(n==1 and s.cola.size()==1,"El mismo enemigo no salpica dos veces a la vez")
 g.clock+=.2;s.herida(g,e,ojo,true);check(s.cola.size()==3,"Un golpe fuerte salpica más")
 g.clock+=.2;e.llamas=1.;s.herida(g,e,ojo,true);check(s.cola.size()==3,"Quien arde no sangra")
 s.limpiar();s.muerte(g,p.p,2.,true);check(s.manchas.size()==2 and s.manchas[0].celda in s.CHARCO,"Una baja brutal deja charco y rastro")
 # Presupuesto fijo y coste, con doscientas bajas seguidas.
 for movil in [false,true]:
  s.limpiar();s.movil=movil;var peor=0;var total=0
  for i in 200:
   s.muerte(g,p.p+Vector3((i%7)*.4,0,(i%5)*.4),2.,true);var t0=Time.get_ticks_usec();s.avanzar(g,1./60.);var us=Time.get_ticks_usec()-t0;peor=maxi(peor,us);total+=us
  check(s.manchas.size()<=s.tope() and s.gotas.size()<=(s.GOTAS_MOVIL if movil else s.GOTAS) and s.cola.size()<=s.COLA,"Piscinas fijas: %d manchas, %d gotas"%[s.manchas.size(),s.gotas.size()])
  print("COSTE %s · media %d us · peor %d us"%["móvil" if movil else "escritorio",total/200,peor])
 g.carnage.reset();check(s.manchas.is_empty() and s.gotas.is_empty() and s.lote.multimesh.visible_instance_count==0,"Partida nueva, ciudad limpia")
 print("ARCADE SANGRE · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
