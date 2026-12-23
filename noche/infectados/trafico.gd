extends RefCounted
# Cápsulas horizontales para los infectados vivos de Historia. Esto no sustituye
# la navegación estática: añade obstáculos dinámicos, anticipación y barrido.
const Plano=Vector3(1.,0.,1.)
const RADIO:=.42
const MARGEN:=.012
var activo:=true
var rodeos:=0
var contactos:=0

func valido(e)->bool:
 return activo and e.life>0 and e.has("mordisco") and e.has("p")

func radio(e)->float:
 var a=e.mordisco
 var r=.61 if a.cofrade else (.46 if a.tamborilero else RADIO)
 if a.estado==a.DERRIBADO:r=lerpf(r,.87 if a.cofrade else .58,a.caida_viva())
 return r

func centro(e)->Vector3:
 return e.p+e.mordisco.desplazamiento_caido() if e.mordisco.estado==e.mordisco.DERRIBADO else e.p

func vecinos(sim,e,distancia:float)->Array:
 var lista=[]
 var at=centro(e)
 var limite=distancia*distancia
 for otro in sim.enemies:
  if otro.id==e.id or not valido(otro):continue
  var c=centro(otro)
  if absf(c.y-at.y)>.68 or ((c-at)*Plano).length_squared()>limite:continue
  lista.append([c,radio(otro),otro.id])
 return lista

# Fracción del segmento antes de tocar otro círculo. Aun si dos enemigos
# estaban solapados por datos antiguos, se les permite salir del solapamiento.
func barrido(at:Vector3,delta:Vector3,r:float,lista:Array)->float:
 var v=delta*Plano
 var a=v.length_squared()
 if a<.00000001:return 1.
 var t:=1.
 for vecino in lista:
  var rel=(at-vecino[0])*Plano
  var suma=r+float(vecino[1])+MARGEN
  var c=rel.length_squared()-suma*suma
  var b=rel.dot(v)
  if c<0.:
   if b<-.00001:t=0.
   continue
  if b>=0.:continue
  var disc=b*b-a*c
  if disc<0.:continue
  var entra=(-b-sqrt(disc))/a
  if entra>=0. and entra<t:t=maxf(0.,entra-.002/maxf(.001,sqrt(a)))
 return t

func libre_hacia(sim,e,d:Vector3,alcance:float,lista:Array)->bool:
 var at=centro(e)
 var paso=d*alcance
 var r=radio(e)
 if barrido(at,paso,r,lista)<.999:return false
 var q=e.p+paso
 if sim.level.blocked(q,r) or sim.level.blocked(e.p+paso*.5,r):return false
 return sim.level.visible(e.p+Vector3.UP*.42,q+Vector3.UP*.42)

func direccion(sim,e,d:Vector3,dt:float)->Vector3:
 if not valido(e) or d.length_squared()<.001:return d
 var frente=(d*Plano).normalized()
 var lista=vecinos(sim,e,2.7)
 if lista.is_empty():
  e.evitar_lado=0.;e.evitar_tiempo=0.
  return d
 var at=centro(e)
 var r=radio(e)
 var alcance=.94 if e.mordisco.corredor else .72
 # Si el rumbo libre no se cruza con nadie, conservar la ruta de navegación.
 var libre=barrido(at,frente*alcance,r,lista)>=.999
 var espera=maxf(0.,float(e.get("evitar_tiempo",0.))-dt)
 e.evitar_tiempo=espera
 if libre and espera<=0.:
  e.evitar_lado=0.
  return d
 var preferido=float(e.get("evitar_lado",0.))
 if preferido==0.:preferido=1. if e.id%2==0 else -1.
 var elegir=Vector3.ZERO
 var nota=-INF
 # Buscar la salida por el mismo lado durante unas décimas evita el baile
 # izquierda/derecha cuando dos infectados avanzan simultáneamente.
 for grados in [0.,30.,-30.,57.,-57.,88.,-88.,120.,-120.]:
  var ang=deg_to_rad(grados)
  var candidato=frente.rotated(Vector3.UP,ang)
  if not libre_hacia(sim,e,candidato,alcance,lista):continue
  var valor=candidato.dot(frente)
  if absf(grados)>1. and signf(grados)==preferido:valor+=.24 if espera>0. else .065
  if libre and grados==0.:valor+=.12
  if valor>nota:
   nota=valor;elegir=candidato
 if elegir.length_squared()>.001:
  var lado=signf(frente.signed_angle_to(elegir,Vector3.UP))
  if lado!=0.:
   e.evitar_lado=lado;e.evitar_tiempo=.42
   rodeos+=1
  else:e.evitar_tiempo=0.
  return elegir*d.length()
 # Pasillo cerrado: esperar y reintentar en lugar de empujar atravesando.
 # Si ya estaban solapados, favorecer una salida real.
 var separar=Vector3.ZERO
 for vecino in lista:
  var rel=(at-vecino[0])*Plano
  var suma=r+float(vecino[1])
  if rel.length()<suma:
   if rel.length_squared()<.000001:rel=Vector3.RIGHT*(1. if e.id>int(vecino[2]) else -1.)
   separar+=rel.normalized()
 if separar.length_squared()>.01:
  var n=separar.normalized()
  if not sim.level.blocked(e.p+n*.45,r):return n*d.length()
 # Acercarse hasta la distancia mínima si el obstáculo todavía está lejos.
 if barrido(at,frente*.22,r,lista)>.99:return d
 return Vector3.ZERO

func mover(sim,e,delta:Vector3)->Vector3:
 var at:Vector3=e.p
 var q:Vector3=sim.level.slide(at,delta)
 if not valido(e):return q
 # El peregrino de tres metros tiene mayor volumen; no cruza los muros como uno normal.
 if e.mordisco.cofrade and sim.level.blocked(q,.61) and not sim.level.blocked(at,.61):
  var alternativas=[Vector3(q.x,at.y,at.z),Vector3(at.x,at.y,q.z)]
  q=at
  for candidato in alternativas:
   if not sim.level.blocked(candidato,.61) and candidato.distance_squared_to(at)>q.distance_squared_to(at):q=candidato
 var lista=vecinos(sim,e,3.0)
 if lista.is_empty():return q
 var d=q-at
 var t=barrido(centro(e),d,radio(e),lista)
 if t>=.999:return q
 contactos+=1
 # El desplazamiento permitido se limita antes del contacto. Nunca se
 # teletransporta ni se empuja a otro NPC para atravesarlo.
 return sim.level.slide(at,d*t)

func linea(sim,e,objetivo:Vector3)->bool:
 var at=centro(e)
 var delta=(objetivo-at)*Plano
 if delta.length_squared()<.002:return true
 # Línea del torso al jugador, sin atravesar a otro infectado.
 return barrido(at,delta,.09,vecinos(sim,e,delta.length()+1.))>=.999
