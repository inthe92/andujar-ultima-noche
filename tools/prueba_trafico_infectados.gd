extends SceneTree
const Ataque=preload("res://noche/infectados/mordisco.gd")
const DT=1./60.
var g
var s
var m
var p
var at:Vector3
var fallos:=0
func _initialize():run.call_deferred()
func check(ok:bool,label_:String):
 print("OK " if ok else "FALLO ",label_)
 if not ok:fallos+=1
func crear(q:Vector3):
 m.infectado(s,q,0)
 var e=s.enemies.back()
 e.mordisco.rumbo=Vector3.BACK
 e.delay=0.
 e.awake=true
 return e
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.begin();g.muted=true;g.automatic=true
 s=g.sim;m=s.rescue;p=s.players[1]
 m.change(m.VOCES)
 s.enemies.clear()
 at=g.district.place([512,531])
 var hallado=false
 for q in g.district.reachable:
  if q.distance_to(at)>18.:continue
  var libre=true
  for x in [-2.,-1.,0.,1.,2.]:
   for z in [-2.,-1.,0.,1.,2.,3.,4.,5.]:
    if g.district.blocked(q+Vector3(x,0.,z),.47):libre=false;break
   if not libre:break
  if libre:at=q;hallado=true;break
 check(hallado,"Plaza real con espacio suficiente")
 p.p=at+Vector3.BACK*4.4;p.safe=30.
 var primero=crear(at+Vector3.BACK*3.1)
 var segundo=crear(at+Vector3.BACK*1.6)
 var tercero=crear(at)
 var cuarto=crear(at+Vector3(.1,0.,-1.2))
 var min_gap=INF
 var lateral=0.
 var d0=tercero.p.distance_to(p.p)
 g.pos=p.p
 # El jugador no se mueve y el infectado delantero permanece en distancia
 # de aviso; los de detrás deben alcanzar los laterales.
 for i in 240:
  s.timer+=DT;s.monsters(DT)
  if i%5==0:g.story_view.patrullas(g)
  for a in s.enemies:
   for b in s.enemies:
    if a.id>=b.id:continue
    min_gap=minf(min_gap,((s.trafico_infectados.centro(a)-s.trafico_infectados.centro(b))*Vector3(1.,0.,1.)).length()-s.trafico_infectados.radio(a)-s.trafico_infectados.radio(b))
  lateral=maxf(lateral,absf(tercero.p.x-at.x))
 print("Holgura mínima ",min_gap," desvío lateral ",lateral," rodeos ",s.trafico_infectados.rodeos," contactos ",s.trafico_infectados.contactos," distancia inicial ",d0," final ",tercero.p.distance_to(p.p))
 for e in s.enemies:print("Agente ",e.id," posición ",e.p-at," jugador ",e.p.distance_to(p.p))
 check(min_gap>=-.008,"Ninguna cápsula de infectado atraviesa a otra")
 check(s.trafico_infectados.rodeos>0 and lateral>.45,"Rodea al infectado delantero")
 check(tercero.p.distance_to(p.p)<2.2 and segundo.p.distance_to(p.p)<2.2,"Llega hasta el jugador por otra ruta")
 check(s.enemies.all(func(e):return not g.district.blocked(e.p,.30)),"Respeta obstáculos reales")
 # Comprobar barrido directo de embestida: no puede pasar por el cuerpo.
 s.enemies.clear()
 primero=crear(at+Vector3.BACK*1.1);segundo=crear(at)
 var antes=segundo.p
 var q=s.desplazar_infectado(segundo,Vector3.BACK*2.)
 var limite=s.trafico_infectados.radio(primero)+s.trafico_infectados.radio(segundo)
 check(q.distance_to(primero.p)>=limite-.008 and q.distance_to(antes)<.35,"Embiste/retrocede hasta contacto, no atraviesa")
 check(not s.despejado_infectado(segundo,at+Vector3.BACK*3.),"Otro infectado bloquea el contacto de ataque")
 # Un corredor a solas mantiene su velocidad y búsqueda normal.
 s.enemies.erase(primero)
 check(s.desplazar_infectado(segundo,Vector3.BACK*.20).distance_to(antes)>.19,"Sin bloqueo recupera el avance directo")
 print("TRÁFICO INFECTADOS · ",fallos," fallos")
 g.queue_free();await process_frame;quit(fallos)
