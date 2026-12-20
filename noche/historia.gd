extends "res://noche/evacuacion.gd"
# Historia individual. Reutiliza el combate de la azotea, nunca la defensa por oleadas.
enum {FIESTA, VOCES, RELOJ, CUADRO, CORTE, TRUCO, AGENTE, COCHES, SUBIR, SENAL, RESISTIR, SALIR}
const TITLES=["¿Dónde está todo el mundo?", "No estás solo", "Los que quedan",
 "Protocolo de evacuación", "Algo bajo nuestros pies", "La última noche"]
const ACTS=[1,2,3,3,3,3,3,4,5,6,6,6]
const OBJECTIVES=["Vuelve a la celebración en Ollerías","Encuentra a alguien en Ollerías",
 "Busca a alguien junto a Caldereros","Instala el fusible en Constitución",
 "Desbloquea el paso de la calle Truco","Busca a quien llamó desde Truco",
 "Encuentra al policía en San Miguel","Busca dos bengalas en las patrullas",
 "Sube por el andamio hasta la H","Enciende las dos bengalas en la H",
 "Esquiva el veneno hasta la evacuación","Vuelve a la H para embarcar"]
const ACTIONS=["","Hablar","Hablar","Instalar fusible","Abrir cierre","Hablar","Hablar",
 "Recoger bengala","","Encender bengalas","","Embarcar"]
const NOTES=["Ollerías · Fiesta","Ollerías · Voces","Caldereros","Cuadro eléctrico",
 "Cierre de Truco","Truco · Portal","San Miguel","Patrullas","Andamio → H","H · Señal","Esquiva el veneno","H · Embarcar"]
const GATE=Vector3(39,0,91.6)
const NORMAL=Vector3(.947,0,.321)
const EVAC_TIME=75.
var step_id=FIESTA
var act=1
var targets=[]
var cars=[]
var elapsed_act=0.
# Altavoces de la plaza de España. El apagón no se reinicia al alejarse.
const ALTAVOCES=Vector3(-39,4,103)
const CORTE_MUSICA=16.
var corte_fiesta=-1.

func fiesta_activa():
 return act<6 and corte_fiesta<CORTE_MUSICA

var banner=7.
var voice=""
var text=""
var puzzle=false
var circuits=0
var fuse_at=Vector3.ZERO
var ripple=-1.
var barriers=[]
var digits=""
var error=false
var evacuation=EVAC_TIME
var safe_at=Vector3.ZERO
var reading:bool:
 get:return not text.is_empty() or puzzle

func setup(level):
 Roof=level.Roof
 var layout=level.patrol_car.get_parent()
 fuse_at=layout.get_node("Centro/Farolas/Farola_02").global_position
 # Dos parapetos bajos en la cubierta, a los lados de la H.
 for side in [-1,1]:
  var centre=Roof.PAD+Roof.FRAME.basis*Vector3(5.5*side,0,-1.7)
  if Roof.on_deck(centre):barriers.append(centre)
 for point in [Vector3(48,0,-28),level.GOALS[0],Vector3(95,0,6),fuse_at+Vector3(-1,0,-1),
   GATE-NORMAL*1.7,Vector3(54,0,97),Vector3(-14,0,78)]:
  targets.append(nearby(level,point))
 # Los puntos se resuelven desde los coches editados en Godot.
 for vehicle in [level.patrol_car,level.patrol_car.get_parent().get_node("CochePolicia3")]:
  cars.append(nearby(level,vehicle.global_position))
 safe_at=layout.get_node("InicioJuegoPelotas").global_position
 Roof.gate.show()

func destinations(p):
 if step_id==COCHES:
  var left=[]
  for i in cars.size():
   if not (found & (1<<i)):left.append(cars[i])
  return left
 if step_id>=SUBIR and not p.elevated:return [Roof.BASE]
 if step_id>=SUBIR:return [Roof.PAD]
 if step_id==CUADRO:return [targets[CUADRO]]
 return [targets[step_id]]

func nearest(p):
 var pts=destinations(p)
 if pts.size()>1 and p.p.distance_to(pts[1])<p.p.distance_to(pts[0]):return pts[1]
 return pts[0]

func note():
 if step_id==COCHES:return "Llaves · Bengalas %d/2"%count(found)
 if step_id==CUADRO:return "Fusible · 03:17"
 if step_id==CORTE:return "Hora · 03:17"
 if step_id in [SUBIR,SENAL]:return "Dos bengalas"
 return NOTES[step_id]

func prompt(sim):
 if reading or entrance>0. or ACTIONS[step_id]=="":return ""
 var p=sim.players[1]
 var point=nearest(p)
 if step_id>=SENAL:
  if not Roof.on_deck(p.p) or p.p.distance_to(point)>2.8:return ""
 elif step_id==CUADRO:
  if p.p.distance_to(fuse_at)>3.2:return ""
 elif not occupied(sim,point,2.65):return ""
 return ACTIONS[step_id]

func change(to):
 step_id=to
 if ACTS[to]!=act:
  act=ACTS[to]
  elapsed_act=0.
 banner=6.
 Roof.gate.visible=act<5

func talk(who,line):
 voice=who
 text=line

func use(sim):
 if puzzle:return
 if not text.is_empty():
  text=""
  return
 if prompt(sim)=="":return
 var p=sim.players[1]
 safe_at=p.p
 match step_id:
  VOCES:
   talk("INÉS  ·  OLLERÍAS","Estaba bailando con mi hermana. Solté su mano un segundo y ya no había nadie. ¿Tú entiendes algo? Hay una mujer en la esquina de Caldereros. La oí gritar.")
   change(RELOJ)
   sim.add_enemy(nearby(sim.level,Vector3(77,0,-2)),5)
   sim.add_enemy(nearby(sim.level,Vector3(40,0,30)),8)
  RELOJ:
   talk("LUCÍA  ·  CALDEREROS","Yo vi salir a todos hacia Truco. El reloj marcaba las 03:17. Toma este fusible para el cuadro de Constitución. El cierre de Truco usa las tres últimas cifras de la hora.")
   change(CUADRO)
  CUADRO:
   puzzle=true
  CORTE:
   puzzle=true
   digits=""
   error=false
  TRUCO:
   talk("RAFAEL  ·  TRUCO","Por aquí no salió nadie. Vi las sombras subir por las paredes, solas. Después oí a un policía en los jardines de San Miguel. Decía que algo se mueve bajo la plaza.")
   change(AGENTE)
  AGENTE:
   talk("AGENTE RUIZ  ·  SAN MIGUEL","La radio ha vuelto. Para que nos vean desde el aire hacen falta dos bengalas. Toma las llaves de las patrullas de Constitución y Ollerías. Coge una de cada coche y sube a la H del Ayuntamiento.")
   change(COCHES)
  COCHES:
   var index=cars.find(nearest(p))
   found|=1<<index
   banner=4.
   if found==3:
    held=HOLD
    change(SUBIR)
  SENAL:
   launched=3
   peak=boss_health(1)
   boss.life=float(peak)
   entrance=INTRO
   change(RESISTIR)
  SALIR:
   sim.finished=true

func enter_digit(n):
 if not puzzle or n<0 or n>9:return
 error=false
 if step_id==CUADRO:
  # Cada interruptor conmuta también los dos circuitos adyacentes.
  if n in [1,2,3]:
   circuits^=[3,7,6][n-1]
   if circuits==5:
    puzzle=false
    talk("CONSTITUCIÓN  ·  CUADRO ELÉCTRICO","Se encienden los dos pilotos exteriores. El zumbido llega hasta Truco. Ahora puedo abrir el cierre con las tres últimas cifras de la hora que vio Lucía.")
    change(CORTE)
  return
 digits+=str(n)
 if digits.length()<3:return
 if digits=="317":
  puzzle=false
  change(TRUCO)
 else:
  error=true
  digits=""

func closed():
 return step_id>=RELOJ and step_id<=CORTE

func limit_move(previous,next):
 if next.y>Roof.HEIGHT-.2:
  for at in barriers:
   var q=Roof.FRAME.basis.inverse()*(next-at)
   if absf(q.x)<1.54 and absf(q.z)<.55:
    var old=Roof.FRAME.basis.inverse()*(previous-at)
    if absf(old.z)>=.55:q.z=signf(old.z)*.55
    else:q.x=signf(old.x)*1.54
    return at+Roof.FRAME.basis*q
 if not closed():return next
 var delta=next-GATE
 var side=delta.dot(NORMAL)
 if absf(side)<.48 and absf(delta.dot(NORMAL.cross(Vector3.UP)))<6.2:
  var sign_=1. if (previous-GATE).dot(NORMAL)>0 else -1.
  return next+NORMAL*(sign_*.48-side)
 return next

func covered(player):
 # Intercepta la salpicadura solo si se cruza el parapeto entre el impacto y el jugador.
 if step_id!=RESISTIR or not impact:return false
 for at in barriers:
  var a=Roof.FRAME.basis.inverse()*(venom-at)
  var b=Roof.FRAME.basis.inverse()*(player.p-at)
  if a.z*b.z<0. and absf(lerpf(a.x,b.x,-a.z/(b.z-a.z)))<1.2:return true
 return false

func retry(sim):
 retries+=1
 sim.bolts.clear()
 sim.spawn(1)
 var p=sim.players[1]
 if step_id<SUBIR:
  p.p=safe_at
  if step_id==FIESTA:
   var direction=targets[FIESTA]-safe_at
   p.dir.x=atan2(direction.x,-direction.z)
 elif step_id>=SENAL:
  p.p=Roof.PAD
  p.elevated=true
  p.dir=Pose.look_from(self,p.p+Vector3.UP*1.48)
 if step_id==RESISTIR:
  warning=0.
  impact=false
  phase=0.
  flight=0.
  boss.p=PIT
  evacuation=EVAC_TIME
  boss.life=float(peak)
  entrance=INTRO
 banner=4.

func advance(sim,dt):
 if reading or sim.finished:return
 elapsed+=dt
 elapsed_act+=dt
 if corte_fiesta<0. and sim.players[1].p.distance_to(ALTAVOCES)<36.:
  corte_fiesta=0.
 if corte_fiesta>=0.:corte_fiesta=minf(CORTE_MUSICA,corte_fiesta+dt)
 banner=maxf(0.,banner-dt)
 var p=sim.players[1]
 match step_id:
  FIESTA:
   if occupied(sim,targets[FIESTA],2.5):
    safe_at=targets[FIESTA]
    change(VOCES)
    sim.add_enemy(nearby(sim.level,Vector3(10,0,-70)),0)
  SUBIR:
   if ripple<0. and p.p.distance_to(PIT)<32.:ripple=0.
   if ripple>=0.:ripple+=dt
   if Roof.on_deck(p.p) and p.p.distance_to(Roof.PAD)<2.8:
    sim.enemies.clear()
    sim.bolts.clear()
    change(SENAL)
  RESISTIR:
   if boss.life>0.:
    serpent(sim,dt)
   else:
    warning=0.
    impact=false
    evacuation=minf(evacuation,8.)
   if entrance<=0.:
    evacuation=maxf(0.,evacuation-dt)
    if evacuation<=0.:
     warning=0.
     impact=false
     change(SALIR)
