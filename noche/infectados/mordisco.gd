extends RefCounted
# Estado exclusivo de los agentes infectados de Historia. Los tiempos se
# consumen en la simulación, nunca en el render ni en el reloj de animación.
enum { LIBRE, AVISO, EMBESTIDA, AGARRE, MORDISCO, RECUPERAR, HERIDO }
const DURACION=[0.,.42,.34,.40,.22,1.05,.43]
const ALCANCE=1.84
const CONTACTO=.89
var estado=LIBRE
var tiempo=0.
var rumbo=Vector3.BACK
var mujer=false

func _init(female):
 mujer=female

func cambiar(fase):
 estado=fase
 tiempo=0.

func sujeta():
 return estado in [AGARRE,MORDISCO]

func fraccion():
 return clampf(tiempo/DURACION[estado],0.,1.) if estado!=LIBRE else 0.

func altura():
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
 tiempo+=dt
 if e.flash>0. and estado!=HERIDO:cambiar(HERIDO)
 if p:
  e.last_seen=p.p
  e.memory=3.
  e.awake=true
 var walk=Vector3.ZERO
 match estado:
  LIBRE:
   if p:
    var dir=(p.p-e.p)*Vector3(1,0,1)
    girar(dir,dt)
    if d<=ALCANCE and absf(e.p.y-p.p.y)<.48 and rumbo.dot(dir.normalized())>.93:
     if p.safe<=0. and e.delay<=0.:cambiar(AVISO)
    elif d>1.1:
     walk=sim.seek(e,p.p,dt)*.56
   elif e.memory>0. and e.p.distance_to(e.last_seen)>.65:
    walk=sim.seek(e,e.last_seen,dt)*.48
   else:
    walk=sim.patrol_heading(e,dt)*.53
   if not p:girar(walk,dt)
  AVISO:
   # Fija la dirección para que sea posible esquivar lateralmente.
   if tiempo>=DURACION[AVISO]:cambiar(EMBESTIDA)
  EMBESTIDA:
   if contacto(p,e):
    cambiar(AGARRE)
   elif tiempo>=DURACION[EMBESTIDA]:
    cambiar(RECUPERAR)
   else:
    # slide respeta muros, coches y vallas. Nunca se teletransporta al objetivo.
    e.p=sim.level.slide(e.p,rumbo*dt*3.65)
  AGARRE:
   if p:girar(p.p-e.p,dt)
   if not contacto(p,e):
    cambiar(RECUPERAR)
   elif tiempo>=DURACION[AGARRE]:
    sim.wound(p,sim.Clan.BITE[e.k],e.p-p.p)
    cambiar(MORDISCO)
  MORDISCO:
   if tiempo>=DURACION[MORDISCO]:cambiar(RECUPERAR)
  RECUPERAR,HERIDO:
   if tiempo<.32:walk=-rumbo*.65
   if tiempo>=DURACION[estado]:
    e.delay=.35
    cambiar(LIBRE)
 sim.move_enemy(e,walk,dt)
