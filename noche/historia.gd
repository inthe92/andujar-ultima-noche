extends "res://noche/evacuacion.gd"
# Historia individual. Reutiliza el combate de la azotea, nunca la defensa por oleadas.
enum {FIESTA, VOCES, RELOJ, CUADRO, CORTE, TRUCO, AGENTE, COCHES, SUBIR, SENAL, RESISTIR, SALIR}
const TITLES=["¿Dónde está todo el mundo?", "No estás solo", "Los que quedan",
 "Protocolo de evacuación", "Algo bajo nuestros pies", "La última noche"]
const ACTS=[1,2,3,3,3,3,3,4,5,6,6,6]
const OBJECTIVES=["Vuelve a la celebración en Ollerías","Encuentra a alguien en Ollerías",
 "Busca a alguien junto a Caldereros","Busca la escalera de Telefónica",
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
const CARGA_INICIAL=7
var salida:Transform3D
var aviso=""
var aviso_hasta=0.
# Instante y posición del primer contacto. El reloj de Historia se detiene al pausar.
var fallo_ollerias=-1.
var foco_ollerias=Vector3.ZERO
var ultima_desviacion=-10.
var pistola:Vector3
var cadaver_at:Vector3
var cadaver_rumbo:=Vector3.BACK
const PUESTO_CADAVER=14
const HALLAZGO=preload("res://noche/suministros/Hallazgo.tscn")

func equipo_actual(p):
 p.owned&=3
 if p.gun>1 or p.swap_from>1 or p.stage_r==5:
  p.gun=0
  p.swap_from=0
  p.stage_r=0
  p.progress=0.
  p.swap_time=0.
  p.shot=0.
  p.queued=false
 p.rifle=0
 p.reserve=0
 p.brush_left=0
 p.brush_spares=0
 p.shaker_battery=0.
 p.shaker_recover=0.

func desarmar(p):
 equipo_actual(p)
 p.owned=0
 p.gun=0
 p.mag=0
 p.balas=0
 p.tube=0
 p.ammo=0

func desvio(mensaje):
 if elapsed-ultima_desviacion>1.:
  aviso=mensaje
  aviso_hasta=elapsed+2.6
 ultima_desviacion=elapsed

func salida_alcanzada(at):
 # El marcador mira hacia Ollerías. La sección de paso cubre las dos aceras.
 var q=salida*at
 return -q.z>=8.49 and absf(q.x)<2.6

func guiar(anterior,siguiente,p):
 if step_id!=VOCES:return siguiente
 # Cortes entre fachadas en las bocas de Constitución y Ollerías sur.
 # Mantener libre el regreso a Juego Pelotas y la dirección de Inés.
 # Una partida antigua puede reanudarse fuera del perímetro.
 if anterior.z>-24.5 or (anterior.x>54. and anterior.z>-31.):return siguiente
 if siguiente.z>-24.5 or (siguiente.x>54. and siguiente.z>-31.):
  desvio("Debería investigar la calle Ollerías primero.")
  return anterior
 if p.owned==0 and siguiente.x+siguiente.z< -7.5:
  desvio("Hay algo junto al policía. Debería mirar.")
  return anterior
 return siguiente

const ARCHIVOS=[
 ["TELEFÓNICA  ·  LÍNEA RESTABLECIDA","Ya llega corriente a Truco. Para abrir el cierre necesito las tres últimas cifras de la hora que vio Lucía.",CORTE],
 ["INÉS  ·  OLLERÍAS","Estaba bailando con mi hermana. Solté su mano un segundo y ya no había nadie. ¿Tú entiendes algo? Hay una mujer en la esquina de Caldereros. La oí gritar. Dejaron una escopeta, unas balas y cartuchos junto a mí. Recógelos antes de irte.",RELOJ],
 ["LUCÍA  ·  CALDEREROS","Yo vi salir a todos hacia Truco. El reloj marcaba las 03:17. Toma el fusible. El cuadro está en alto, en Telefónica. Hay una escalera de mano junto a la fachada. El cierre de Truco usa las tres últimas cifras de la hora.",CUADRO],
 ["RAFAEL  ·  TRUCO","Por aquí no salió nadie. Vi las sombras subir por las paredes, solas. Después oí a un policía en los jardines de San Miguel. Decía que algo se mueve bajo la plaza.",AGENTE],
 ["AGENTE RUIZ  ·  SAN MIGUEL","La radio ha vuelto. Para que nos vean desde el aire hacen falta dos bengalas. Toma las llaves de las patrullas de Constitución y Ollerías. Coge una de cada coche y sube a la H del Ayuntamiento.",COCHES],
]
var step_id=FIESTA
var tomados=0
var botiquines=0
var abiertos={}
var rotos={}
var patrullas=[]
func llave():
 return step_id>=COCHES
func identificador(v):
 return str(v.name,"@",v.global_position.snapped(Vector3.ONE*.01))

var act=1
var targets=[]
var cars=[]
var elapsed_act=0.
# Altavoces de la plaza de España. El apagón no se reinicia al alejarse.
const ALTAVOCES=Vector3(-39,4,103)
const FIN_FRASE=2.1
const CORTE_MUSICA=FIN_FRASE+3.

func fiesta_activa():
 return act==1 or (act==2 and elapsed_act<CORTE_MUSICA)

var banner=7.
var voice=""
var text=""
var puzzle=false
enum {BUSCAR, LLEVAR, APOYADA}
var ladder=BUSCAR
var ladder_at=Vector3.ZERO
var normal_caja=Vector3.ZERO
var climb=0.
# Conexiones de cada pieza, en sentido horario desde el norte (1, 2, 4, 8).
var wires=[6,3,6,5,12,9,3,10,9]
var live=0
var powered=false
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
 var panel=layout.get_node("Telefonica/Cuadro")
 fuse_at=panel.global_position
 normal_caja=panel.global_basis.z.normalized()
 ladder_at=layout.get_node("Telefonica/Apoyo").global_position
 # Dos parapetos bajos en la cubierta, a los lados de la H.
 for side in [-1,1]:
  var centre=Roof.PAD+Roof.FRAME.basis*Vector3(5.5*side,0,-1.7)
  if Roof.on_deck(centre):barriers.append(centre)
 # Los cuatro testimonios son puestos narrativos fijos, no puntos de IA.
 # Los demás objetivos siguen usando la búsqueda original de suelo transitable.
 targets.assign([
  nearby(level,Vector3(48,0,-28)),
  puesto_historia(level,layout,"Ines",Vector3(-6,0,-88)),
  puesto_historia(level,layout,"Lucia",Vector3(92,0,8)),
  nearby(level,fuse_at*Vector3(1,0,1)+normal_caja*1.6),
  nearby(level,GATE-NORMAL*1.7),
  puesto_historia(level,layout,"Rafael",Vector3(54,0,96)),
  puesto_historia(level,layout,"AgenteRuiz",Vector3(-14,0,78))
 ])
 # Los puntos se resuelven desde los coches editados en Godot.
 for vehicle in [level.patrol_car,level.patrol_car.get_parent().get_node("CochePolicia3")]:
  patrullas.append(identificador(vehicle))
  cars.append(vehicle.to_global(Vector3(2.85,0,0)))
 var inicio=layout.get_node("InicioJuegoPelotas")
 safe_at=inicio.global_position
 salida=inicio.global_transform.affine_inverse()
 targets[FIESTA]=inicio.to_global(Vector3(0,0,-8.5))
 var escena=HALLAZGO.instantiate()
 pistola=escena.get_node("Pistola").position*Vector3(1,0,1)
 cadaver_at=escena.get_node("AgenteCaido").position*Vector3(1,0,1)
 escena.free()
 situar_hallazgo(level,layout)
 Roof.gate.show()

# El agente se apoya en el flanco del coche que ya existe en Ollerías.
# Si el coche se mueve en Godot, la pistola y el cadáver siguen su carrocería.
func situar_hallazgo(level,layout):
 var coche=layout.get_node_or_null("Centro/Arbolado/CocheRojo2")
 if not coche:return
 var limite=coche.get_node_or_null("Barrera/Limite")
 if not limite or not limite.shape is BoxShape3D:return
 var lado=limite.global_basis.z.normalized()
 lado.y=0.;lado=lado.normalized()
 if (pistola-limite.global_position).dot(lado)<0.:lado=-lado
 var eje=limite.global_basis.x.normalized()
 for margen in [.70,.82,.96]:
  for desplazamiento in [0.,-.45,.45,-.9,.9]:
   var at=limite.global_position+lado*(limite.shape.size.z*.5*limite.global_basis.z.length()+margen)+eje*desplazamiento
   at.y=level.surface(at.x,at.z,0.)
   var arma=at+lado*.96+eje*.30
   arma.y=level.surface(arma.x,arma.z,0.)
   if level.blocked(at,.58) or level.blocked(arma,.24):continue
   if not level.reachable.any(func(p):return p.distance_to(arma)<1.9 and level.visible(p+Vector3.UP,arma+Vector3.UP)):continue
   cadaver_at=at
   cadaver_rumbo=lado
   pistola=arma
   return

func reanimar_cadaver(sim):
 if sim.enemies.any(func(e):return e.get("puesto",-1)==PUESTO_CADAVER):return
 infectado(sim,cadaver_at,PUESTO_CADAVER)
 var e=sim.enemies.back()
 e.mordisco.rumbo=cadaver_rumbo
 e.mordisco.cambiar(Mordisco.LEVANTAR)
 e.awake=true
 e.memory=4.5
 e.last_seen=sim.players[1].p

# El mapa decide la posición y no se teletransporta el NPC aunque cambie la navegación.
func puesto_historia(level,layout,nombre:String,alternativa:Vector3)->Vector3:
 var marcador=layout.get_node_or_null("Centro/PersonajesHistoria/"+nombre) as Marker3D
 var at=marcador.global_position if marcador else alternativa
 if level.blocked(at,.34) or not level.reachable.any(func(p):
  return p.distance_to(at)<2.65 and level.visible(p+Vector3.UP,at+Vector3.UP)):
  push_warning("Historia: puesto de "+nombre+" bloqueado o sin ruta de interacción. Revisa los obstáculos en Centro/PersonajesHistoria.")
 return at

const Mordisco=preload("res://noche/infectados/mordisco.gd")
# Los códigos de puesto siguen siendo los de la primera versión del guardado.
# 0 y 1 son agentes en carrera, 6 y 7 sanitarios, 2 y 8 cofrades.
const CLAN=preload("res://noche/cofradia.gd")
const RELEVO={0:CLAN.POLICE,1:CLAN.POLICE,PUESTO_CADAVER:CLAN.POLICE,6:CLAN.RESCUE,7:CLAN.RESCUE,2:9,8:10}
const PuntoEnemigo=preload("res://noche/punto_enemigo.gd")

func infectado(sim,at,puesto,tambor=false):
 var kind=0 if tambor else RELEVO.get(puesto,puesto)
 sim.add_enemy(at,kind)
 var e=sim.enemies.back()
 e.puesto=puesto
 if tambor:
  e.mordisco=Mordisco.new(false,true)
  e.mordisco.preparar_tambor()
  e.life=Mordisco.VIDA_TAMBOR
  e.delay=.2
  return
 e.reparto=true
 if kind==CLAN.BIRD:return
 var rapido=puesto in [0,1,PUESTO_CADAVER]
 e.mordisco=Mordisco.new(false,rapido)
 if rapido:
  e.life=Mordisco.VIDA
  e.delay=.2
 elif kind==CLAN.RESCUE:e.mordisco.preparar_sanitario()
 elif kind in [9,10,11]:
  e.mordisco.preparar_cofrade()
  e.life=Mordisco.VIDA_COFRADE

# Los marcadores son datos del mapa; los eventos siguen perteneciendo a Historia.
func marcadores(sim,evento):
 var raiz=sim.level.patrol_car.get_parent()
 var carpeta=raiz.get_node_or_null("Centro/Enemigos")
 if not carpeta:return []
 return carpeta.find_children("*","Marker3D",true,false).filter(func(n):
  return n is PuntoEnemigo and n.aparicion==evento and n.habilitado)

func crear_desde_marcador(sim,punto,used,distancia_minima):
 var level=sim.level
 var raiz=level.patrol_car.get_parent()
 var ref=raiz.get_node_or_null(punto.referencia) if not punto.referencia.is_empty() else null
 if punto.condicion==1:
  if ref==null or not level.stations[sim.Clan.POLICE].any(func(a):return a.is_equal_approx(ref.global_position)):return
 elif punto.condicion==2 and (ref==null or not ref.is_visible_in_tree()):return
 var origen=punto.origen(raiz)
 var at=origen
 match punto.colocacion:
  0:
   at=sim.Clan.Fauna.nearby(level,[origen],origen,used)
   if at==origen:return
  1:
   if level.blocked(at,.76) or not level.reachable.any(func(a):return a.distance_to(at)<2.6):
    push_warning("Puesto no transitable: "+str(punto.name))
    return
   if used.any(func(a):return at.distance_squared_to(a)<8.5):return
  2:at=nearby(level,origen)
 if at.distance_to(sim.players[1].p)<distancia_minima:return
 if punto.tipo!=13:used.append(at)
 infectado(sim,at,0 if punto.tipo==13 else punto.tipo,punto.tipo==13)
 if punto.liberar_parasitos and punto.tipo not in [12,13]:sim.enemies.back().parasitos=true
 if punto.orientar_al_aparecer:
  var e=sim.enemies.back()
  if e.has("mordisco"):
   var frente=punto.global_basis.z
   frente.y=0.
   if frente.length_squared()>.001:e.mordisco.rumbo=frente.normalized()

# El primer testimonio activa los puestos una sola vez. Las bajas sobreviven al reintento.
func patrols(sim):
 var used=targets+cars+[ladder_at,Roof.BASE,sim.players[1].p]
 for e in sim.enemies:used.append(e.home)
 for punto in marcadores(sim,1):crear_desde_marcador(sim,punto,used,16.)

func primer_encuentro(sim):
 var used=[]
 for punto in marcadores(sim,0):crear_desde_marcador(sim,punto,used,0.)

# El antiguo puesto queda deshabilitado y sirve únicamente de referencia
# espacial para que el apagón de Ollerías siga ocurriendo sin un infectado.
func ancla_aviso_ollerias(sim)->Vector3:
 var raiz=sim.level.patrol_car.get_parent()
 var punto=raiz.get_node_or_null("Centro/Enemigos/Prologo/PrimerAgenteOllerias")
 if not punto:return Vector3.INF
 return nearby(sim.level,punto.origen(raiz))

func destinations(p):
 if step_id==VOCES and p.owned==0:return [pistola]
 if step_id==COCHES:
  var left=[]
  for i in cars.size():
   if not (found & (1<<i)):left.append(cars[i])
  return left
 if step_id>=SUBIR and not p.elevated:return [Roof.BASE]
 if step_id>=SUBIR:return [Roof.PAD]
 if step_id==CUADRO and ladder==BUSCAR:return [ladder_at+normal_caja*1.4]
 return [targets[step_id]]

func nearest(p):
 var pts=destinations(p)
 if pts.size()>1 and p.p.distance_to(pts[1])<p.p.distance_to(pts[0]):return pts[1]
 return pts[0]

func objetivo(p):
 if step_id==VOCES and not p.owned:return "Sigue el rastro de sangre en Ollerías"
 if step_id==CUADRO and ladder!=BUSCAR:
  return "Apoya la escalera bajo el cuadro" if ladder==LLEVAR else "Sube para conectar la corriente"
 if step_id==COCHES:return OBJECTIVES[step_id]+"  ·  %d/2"%count(found)
 return OBJECTIVES[step_id]

func note():
 if step_id==COCHES:return "Llaves · Bengalas %d/2"%count(found)
 if step_id==CUADRO:return ["Buscar escalera","Llevo escalera","Subir al cuadro"][ladder]+" · 03:17"
 if step_id==CORTE:return "Hora · 03:17"
 if step_id in [SUBIR,SENAL]:return "Dos bengalas"
 return NOTES[step_id]

func prompt(sim):
 if reading or entrance>0. or ACTIONS[step_id]=="":return ""
 var p=sim.players[1]
 var point=nearest(p)
 if step_id==VOCES and p.owned==0:
  return "Recoger pistola" if occupied(sim,pistola,1.85) else ""
 if step_id>=SENAL:
  if not Roof.on_deck(p.p) or p.p.distance_to(point)>2.8:return ""
 elif step_id==CUADRO:
  var at=ladder_at if ladder==BUSCAR else fuse_at*Vector3(1,0,1)
  if p.p.distance_to(at)>2.85 or not sim.level.visible(p.p+Vector3.UP,at+Vector3.UP+normal_caja*.12):return ""
  return ["Coger escalera","Apoyar escalera","Subir e instalar fusible"][ladder]
 elif not occupied(sim,point,2.65):return ""
 if step_id==COCHES and not abiertos.has(patrullas[cars.find(point)]):return "Abrir maletero"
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
   if p.owned==0:
    p.owned=1
    p.mag=CARGA_INICIAL
    p.balas=0
    aviso_hasta=0.
    banner=4.
    reanimar_cadaver(sim)
    return
   # El equipo se recoge físicamente junto a Inés después del testimonio.
   talk(ARCHIVOS[1][0],ARCHIVOS[1][1])
   change(RELOJ)
   patrols(sim)
  RELOJ:
   talk(ARCHIVOS[2][0],ARCHIVOS[2][1])
   change(CUADRO)
  CUADRO:
   if ladder<APOYADA:
    ladder+=1
    banner=5.
   else:
    climb=0.
    puzzle=true
    conduct()
  CORTE:
   puzzle=true
   digits=""
   error=false
  TRUCO:
   talk(ARCHIVOS[3][0],ARCHIVOS[3][1])
   change(AGENTE)
  AGENTE:
   talk(ARCHIVOS[4][0],ARCHIVOS[4][1])
   change(COCHES)
  COCHES:
   var index=cars.find(nearest(p))
   if not abiertos.has(patrullas[index]):
    abiertos[patrullas[index]]=true
    return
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

func conduct():
 # La entrada está en el borde izquierdo de la pieza 4.
 live=0
 if not (wires[3]&8):return
 var pending=[3]
 while not pending.is_empty():
  var i=int(pending.pop_back())
  if live&(1<<i):continue
  live|=1<<i
  for d in 4:
   if not (wires[i]&(1<<d)):continue
   if (d==1 and i%3==2) or (d==3 and i%3==0):continue
   var j=i+[-3,1,3,-1][d]
   if j>=0 and j<9 and (wires[j]&(1<<((d+2)%4))):pending.append(j)

func enter_digit(n):
 if not puzzle or n<0 or n>9:return
 error=false
 if step_id==CUADRO:
  if n==0 or climb<1.:return
  var piece=wires[n-1]
  wires[n-1]=((piece<<1)&15)|(piece>>3)
  conduct()
  if (live&32) and (wires[5]&2):
   puzzle=false
   powered=true
   talk(ARCHIVOS[0][0],ARCHIVOS[0][1])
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

func separados(a,b):
 # El cierre de Truco también interrumpe los agarres entre los dos lados.
 var desde=(a-GATE).dot(NORMAL)
 var hasta=(b-GATE).dot(NORMAL)
 if desde*hasta>=0.:return false
 var cruce=a.lerp(b,desde/(desde-hasta))
 return absf((cruce-GATE).dot(NORMAL.cross(Vector3.UP)))<6.2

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
 sim.parasitos.limpiar()
 retries+=1
 sim.bolts.clear()
 var anterior=sim.players[1]
 sim.spawn(1)
 var p=sim.players[1]
 equipo_actual(p)
 if p.owned==0:desarmar(p)
 else:
  # Conservar las recogidas consumidas del mapa y no reponer 45 balas.
  # Un mínimo de cargador evita un punto de control imposible.
  p.mag=maxi(CARGA_INICIAL,anterior.mag)
  p.balas=anterior.balas
  p.ammo=maxi(4,anterior.ammo) if p.owned&2 else anterior.ammo
  p.tube=mini(sim.Arms.TUBE,p.ammo) if p.owned&2 else 0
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
 banner=maxf(0.,banner-dt)
 var p=sim.players[1]
 match step_id:
  FIESTA:
   if salida_alcanzada(p.p):
    safe_at=targets[FIESTA]
    change(VOCES)
  VOCES:
   if fallo_ollerias<0. and p.owned!=0 and elapsed_act>2.1:
    var foco=Vector3.INF
    var hay_enemigo=not sim.enemies.is_empty()
    if hay_enemigo and sim.enemies[0].get("puesto",-1)!=PUESTO_CADAVER:
     var primero=sim.enemies[0]
     if primero.life>0:foco=primero.p
    elif p.p.distance_to(pistola)>2.0:
     hay_enemigo=false
     foco=ancla_aviso_ollerias(sim)
    if foco.is_finite() and p.p.distance_squared_to(foco)<=400. and (not hay_enemigo or sim.level.visible(p.p+Vector3.UP*1.48,foco+Vector3.UP*1.1)):
     fallo_ollerias=elapsed
     foco_ollerias=foco
  SUBIR:
   if ripple<0. and p.p.distance_to(PIT)<32.:ripple=0.
   if ripple>=0.:ripple+=dt
   if Roof.on_deck(p.p) and p.p.distance_to(Roof.PAD)<2.8:
    sim.enemies.clear()
    sim.parasitos.limpiar()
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
