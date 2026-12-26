extends SceneTree
# Piedras que levitan sobre el Puente: se suben a saltos de verdad, los azules caen en
# su sitio, la horda sube y baja detrás y nada del mapa queda encima sin querer.
var errores:=0
var g
var l
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func mandos(axes:=Vector2.ZERO,dir:=Vector2.ZERO,salta:=false)->Dictionary:return {"axes":axes,"dir":dir,"fire":false,"jump":salta,"fast":false,"gun":0,"reload":false}
func piedra(i:int)->Vector3:var r=l.PIEDRAS[i];return Vector3(r[0]+l.ORIGEN.x,r[3],r[1])
# Corre desde "de" hacia "a", salta al llegar al filo y dice si acaba arriba.
func salta(p,de:Vector3,a:Vector3,filo:float)->bool:
 p.p=de;p.v=Vector3.ZERO;p.vy=0.;p.impulso_aire=false;p.impulso_fijo=false;p.safe=9.;var salto=false;var v=a-de;var yaw=atan2(v.x,-v.z)
 for i in 150:
  p.safe=9.;p.hp=100
  var ya=Vector2(p.p.x-de.x,p.p.z-de.z).length()>=filo;var cerca=Vector2(p.p.x-a.x,p.p.z-a.z).length()<.7
  g.sim.step({1:mandos(Vector2.ZERO if cerca else Vector2(0,-1),Vector2(yaw,0.),ya and not salto)},1./60.);salto=salto or ya
  if salto and i>20 and p.vy==0. and absf(p.p.y-l.surface(p.p.x,p.p.z,p.p.y))<.03 and Vector2(p.p.x-a.x,p.p.z-a.z).length()<2.4:return absf(p.p.y-a.y)<.2
 return false
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"puente")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];l=sim.level;var N:int=l.PIEDRAS.size()
 d.pausa=9999.;sim.enemies.clear()
 # Sitio: ni se pisan entre ellas ni al puente, y dejan pasar por debajo o hacen de escalón.
 var mal=[]
 for i in N:
  var r=l.PIEDRAS[i]
  for j in i:
   var q=l.PIEDRAS[j]
   if Vector2(r[0]-q[0],r[1]-q[1]).length()<r[2]+q[2]+.6:mal.append([i,j])
  if absf(r[1])-r[2]<l.MEDIO+.4 and absf(r[0])<l.LARGO+r[2]:mal.append([i,"tablero"])
  if l.PONTON.grow(r[2]).has_point(Vector2(r[0],r[1])):mal.append([i,"pontón"])
  for t in l.ARBOLES:
   if Vector2(r[0]-t[0],r[1]-t[1]).length()<r[2]+1.1 and l.cota(t[0]+300.,t[1])+t[3]>r[3]-1.:mal.append([i,"árbol",t])
 check(mal.is_empty(),"%d piedras, cada una en su sitio %s"%[N,mal])
 check(d.pickups.objetos.all(func(o):return absf(o.p.y-l.pisa(o.p.x,o.p.z,o.p.y))<.05 and not l.blocked(o.p,.4)) and d.cofres.lista.filter(func(c):return l.isla(c.p)>=0).size()==3,"Tres cofres en lo alto y lo demás, donde estaba")
 # A saltos, con el mando de verdad: las cuatro escaleras enteras.
 var fallos=[]
 for tramo in [[0,8],[9,17],[18,23],[24,29]]:
  for i in range(tramo[0],tramo[1]):
   if not salta(p,piedra(i),piedra(i+1),l.PIEDRAS[i][2]-.35):fallos.append("%d-%d"%[i,i+1])
 check(fallos.is_empty(),"Las cuatro escaleras se suben saltando "+str(fallos))
 fallos=[]
 for c in [[Vector2(19.,-26.4),0,.7],[Vector2(15.4,27.),9,1.3],[Vector2(-10.4,-15.4),18,1.2],[Vector2(-19.4,16.),24,1.]]:
  if not salta(p,l.en(c[0]),piedra(c[1]),c[2]):fallos.append(c)
 check(fallos.is_empty(),"Se empieza a subir desde el pontón, el azud y los vados "+str(fallos))
 fallos=[]
 for c in [[4,Vector2(20.,0.)],[13,Vector2(16.2,0.)],[22,Vector2(-36.4,0.)],[28,Vector2(-32.6,0.)]]:
  if not salta(p,piedra(c[0]),l.en(c[1])*Vector3(1,1,0)+Vector3(0,0,1.8*signf(l.PIEDRAS[c[0]][1])),l.PIEDRAS[c[0]][2]-.35):fallos.append(c)
 check(fallos.is_empty(),"Y de las piedras se salta al puente por encima del pretil "+str(fallos))
 # Saltos azules de piedra en piedra.
 mal=[]
 for s in d.tejados.subidas.slice(6):
  p.p=s.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false;p.dir=Vector2.ZERO
  sim.step({1:mandos()},1./60.);var t=0
  while p.impulso_aire and t<300:sim.step({1:mandos()},1./60.);t+=1;p.safe=9.
  if p.p.distance_to(s.meta)>1.6:mal.append([s.p,p.p,s.meta])
 check(d.tejados.subidas.size()==10 and mal.is_empty(),"Cuatro saltos azules nuevos aterrizan en su piedra "+str(mal))
 # La red: cada piedra tiene por dónde subir, y todas están en la misma componente.
 var solas=range(N).filter(func(i):return not d.nodos_aparicion.has(l.nodos_piedra[i][0]))
 check(solas.is_empty(),"La horda tiene camino a todas (%d tramos de salto) %s"%[l.brincos.size()/2,solas])
 # Un romero persigue: del suelo a la piedra, a la corona, y de vuelta abajo.
 for caso in [[Vector2(2,-30),2],[Vector2(26,-1.4),12],[Vector2(-7,-20),30],[Vector3(19.,-21.4,4.1),7],[Vector3(-3.,-12.6,17.),-1],[Vector2(-52,3),21]]:
  var meta:Vector3=piedra(caso[1]) if caso[1]>=0 else l.en(Vector2(-14,0))
  sim.enemies.clear();p.p=meta;p.v=Vector3.ZERO;p.vy=0.
  sim.add_enemy(l.en(caso[0]),0);var e=sim.enemies.back();d.demonios.configurar(e,"romero",1);e.life=9999;var cerca=INF;var para:float=e.get("brutal_hold",3.)+1.6;var t=0;var brincos=0;var antes=false
  while t<60*40:
   p.safe=9.;p.hp=100;p.p=meta;p.vy=0.;sim.step({1:mandos()},1./60.);t+=1
   if e.has("brote") and not antes:brincos+=1
   antes=e.has("brote")
   if absf(e.p.y-p.p.y)<3.2:cerca=minf(cerca,e.p.distance_to(p.p))
   if cerca<para and not antes:break
  check(cerca<para,"Un romero va de %s a %s: %d brincos, %.1f s, a %.1f m"%[caso[0],"la piedra %d"%caso[1] if caso[1]>=0 else "el tablero",brincos,t/60.,cerca])
 # Nadie se queda a salvo arriba: la horda sigue naciendo cerca.
 var secos=[]
 for i in N:
  sim.enemies.clear();p.p=piedra(i);p.vy=0.
  if d.seleccionar_cercano(sim,p,.55)==Vector3.INF:secos.append(i)
 check(secos.is_empty(),"Con el jugador en cualquier piedra hay de dónde salir "+str(secos))
 # Tapan disparos y se oculta lo que hay detrás, como el tablero.
 var c=piedra(12);check(not l.visible(c+Vector3.UP*1.4,c-Vector3.UP*2.5) and l.visible(c+Vector3.UP*1.4,piedra(13)+Vector3.UP*1.4) and l.isla(c)==12 and l.isla(c-Vector3.UP*4.)==-1 and l.district(piedra(30))=="LA CORONA","Son sólidas y tienen nombre")
 g.queue_free();await process_frame
 print("ARCADE PIEDRAS · ",errores," fallos");quit(errores)
