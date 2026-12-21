extends RefCounted
# Estado de los infectados 3D de Historia. Los tiempos se
# consumen en la simulación, nunca en el render ni en el reloj de animación.
enum { LIBRE, AVISO, EMBESTIDA, AGARRE, MORDISCO, RECUPERAR, HERIDO, REDOBLE, GOLPE, DESCARGA, ESTOCADA }
const DURACION=[0.,.42,.34,.40,.22,1.05,.43]
const RAPIDO=[0.,.24,.32,.28,.18,.72,.26]
const TAMBOR=[0.,.48,.33,0.,0.,.95,.28,.66,.29]
const PALAS=[0.,.66,.47,0.,0.,1.34,.46,0.,0.,.32]
const BASTON=[0.,.71,0.,0.,0.,1.16,.45,0.,0.,0.,.47]
const PUNTA=1.84
const ALTURA_COFRADE=2.
const VIDA_TAMBOR=240.
const TRAJES=[0,1,2,6,7,8]
const VIDA=200.
const MAX_IMPACTO=46.25
const CARRERA=5.2
const ALCANCE=1.84
const CONTACTO=.89
var estado=LIBRE
var tiempo=0.
var rumbo=Vector3.BACK
var mujer=false

var corredor=false
var sanitario=false
var cofrade=false
var tamborilero=false
var espera_redoble=0.
var acierto=false
var corriendo=false
var duraciones=DURACION

func _init(female,rapido=false):
 corredor=rapido
 if corredor:duraciones=RAPIDO
 mujer=female

func preparar_cofrade():
 cofrade=true
 duraciones=BASTON

func preparar_sanitario():
 sanitario=true
 duraciones=PALAS

func preparar_tambor():
 tamborilero=true
 duraciones=TAMBOR

func cambiar(fase):
 estado=fase
 tiempo=0.

func sujeta():
 return estado in [AGARRE,MORDISCO]

func fraccion():
 return clampf(tiempo/duraciones[estado],0.,1.) if estado!=LIBRE else 0.

func altura():
 if cofrade:return ALTURA_COFRADE
 if tamborilero:return 1.84
 return (1.72 if mujer else 1.85)-(.22 if sujeta() else .05)

func contacto(p,e):
 if not p or p.safe>0. or absf(e.p.y-p.p.y)>.48:return false
 var delta=p.p-e.p
 return delta.length()<=CONTACTO and delta.normalized().dot(rumbo)>.52

func girar(dir,dt):
 if dir.length_squared()<.001:return
 var a=atan2(rumbo.x,rumbo.z)
 var b=rotate_toward(a,atan2(dir.x,dir.z),dt*4.6)
 rumbo=Vector3(sin(b),0,cos(b))

func mover(sim,e,p,d,dt):
 corriendo=false
 tiempo+=dt
 if tamborilero:espera_redoble=maxf(0.,espera_redoble-dt)
 if e.flash>0. and estado!=HERIDO:cambiar(HERIDO)
 if p:
  e.last_seen=p.p
  e.memory=4.5 if corredor else 3.
  e.awake=true
 var walk=Vector3.ZERO
 var previo=e.p
 match estado:
  LIBRE:
   if p:
    var dir=(p.p-e.p)*Vector3(1,0,1)
    girar(dir,dt)
    if tamborilero and espera_redoble<=0. and d>ALCANCE:
     espera_redoble=14.
     cambiar(REDOBLE)
    elif d<=(2.65 if sanitario else ALCANCE) and absf(e.p.y-p.p.y)<.48 and rumbo.dot(dir.normalized())>.93:
     if p.safe<=0. and e.delay<=0.:cambiar(AVISO)
    elif d>1.1:
     corriendo=corredor
     walk=sim.seek(e,p.p,dt)*(1. if corredor else .56)
   elif e.memory>0. and e.p.distance_to(e.last_seen)>.65:
    corriendo=corredor
    walk=sim.seek(e,e.last_seen,dt)*(.86 if corredor else .48)
   else:
    walk=sim.patrol_heading(e,dt)*.53
   if not p:girar(walk,dt)
  REDOBLE:
   if p:girar(p.p-e.p,dt)
   if tiempo>=duraciones[REDOBLE]:cambiar(LIBRE)
  GOLPE:
   # Comprobar el alcance al bajar la baqueta, una sola vez por arco.
   if tiempo>=.10 and tiempo-dt<.10 and p and d<=1.35 and absf(e.p.y-p.p.y)<.48 and e.p.direction_to(p.p).dot(rumbo)>.58:
    var vida=p.hp
    sim.wound(p,16,e.p-p.p)
    acierto=p.hp<vida
   if tiempo>=duraciones[GOLPE]:cambiar(RECUPERAR)
  AVISO:
   # Fija la dirección para que sea posible esquivar lateralmente.
   if tiempo>=duraciones[AVISO]:
    acierto=false
    cambiar(ESTOCADA if cofrade else EMBESTIDA)
  ESTOCADA:
   # La punta solo hiere al extenderse. Mismo eje que la vara en pantalla.
   if tiempo>=.16 and tiempo-dt<.16 and p and absf(p.p.y-e.p.y)<.48:
    var hacia=p.p-e.p
    var largo=hacia.dot(rumbo)
    if largo>.08 and largo<=PUNTA and absf(hacia.dot(rumbo.cross(Vector3.UP)))<.39:
     var vida=p.hp
     sim.wound(p,sim.Clan.BITE[e.k],-hacia)
     acierto=p.hp<vida
   if tiempo>=duraciones[ESTOCADA]:cambiar(RECUPERAR)
  DESCARGA:
   if tiempo>=duraciones[DESCARGA]:cambiar(RECUPERAR)
  EMBESTIDA:
   if sanitario and contacto(p,e):
    # Sin agarre ni proyectil. El impacto se resuelve una sola vez al tocar.
    sim.wound(p,sim.Clan.PROJECTILE_DAMAGE[sim.Clan.DESCARGA],e.p-p.p,true)
    cambiar(DESCARGA)
   elif tamborilero and p and d<=1.17 and absf(p.p.y-e.p.y)<.48 and e.p.direction_to(p.p).dot(rumbo)>.58:
    acierto=false
    cambiar(GOLPE)
   elif not (tamborilero or sanitario) and contacto(p,e):
    cambiar(AGARRE)
   elif tiempo>=duraciones[EMBESTIDA]:
    cambiar(RECUPERAR)
   else:
    # slide respeta muros, coches y vallas. Nunca se teletransporta al objetivo.
    var velocidad=4.85 if sanitario else (CARRERA if corredor else 3.65)
    e.p=sim.level.slide(e.p,rumbo*dt*velocidad)
  AGARRE:
   if p:girar(p.p-e.p,dt)
   if not contacto(p,e):
    cambiar(RECUPERAR)
   elif tiempo>=duraciones[AGARRE]:
    sim.wound(p,sim.Clan.BITE[e.k],e.p-p.p)
    cambiar(MORDISCO)
  MORDISCO:
   if tiempo>=duraciones[MORDISCO]:cambiar(RECUPERAR)
  RECUPERAR,HERIDO:
   if tiempo<.32:walk=-rumbo*.65
   if tiempo>=duraciones[estado]:
    e.delay=.12 if corredor else .35
    cambiar(LIBRE)
 sim.move_enemy(e,walk,dt,CARRERA if corriendo else 0.)
 if (corredor or sanitario or cofrade) and sim.rescue.closed():e.p=sim.rescue.limit_move(previo,e.p)
