extends RefCounted
# Estado de los infectados 3D de Historia. Los tiempos se
# consumen en la simulación, nunca en el render ni en el reloj de animación.
enum { LIBRE, AVISO, EMBESTIDA, AGARRE, MORDISCO, RECUPERAR, HERIDO, REDOBLE, GOLPE, DESCARGA, ESTOCADA, LEVANTAR, DERRIBADO }
const DURACION=[0.,.42,.34,.40,.22,1.05,.43]
const RAPIDO=[0.,.24,.32,.28,.18,.72,.26]
const TAMBOR=[0.,.48,.33,0.,0.,.95,.28,.66,.29]
const PALAS=[0.,.66,.47,0.,0.,1.34,.46,0.,0.,.32]
const BASTON=[0.,.71,0.,0.,0.,1.16,.45,0.,0.,0.,.47]
const PUNTA=1.84
const ALTURA_COFRADE=3.
const ESCALA_COFRADE=ALTURA_COFRADE/2.
const VIDA_COFRADE=170.
const ALCANCE_COFRADE=2.35
const VIDA_TAMBOR=145.
const TRAJES=[0,1,2,6,7,8]
const VIDA=90.
const TIEMPO_LEVANTAR=2.85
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
var invulnerable_reaccion=0.
var duracion_herido=.26
enum Zona { TRONCO, CABEZA, BRAZO_D, BRAZO_I, PIERNA_D, PIERNA_I }
const TIEMPO_DERRIBO:=3.15
var zona_impacto:=Zona.TRONCO
var golpe_visual:=0.
var duracion_golpe:=.34
var direccion_impacto:=Vector3.ZERO
var impulso:=Vector3.ZERO
var lado_caida:=1.
var caida_compacta:=false
var direccion_derribo:=Vector3.ZERO

func zona_contacto(contacto:Vector3,origen:Vector3)->int:
 var rel=contacto-origen
 var normal=rel.y/maxf(.25,altura())
 var lateral=rel.dot(Vector3(rumbo.z,0.,-rumbo.x))
 var escala=ESCALA_COFRADE if cofrade else 1.
 if normal>.79 and absf(lateral)<.27*escala:return Zona.CABEZA
 if normal<.47:return Zona.PIERNA_D if lateral<0. else Zona.PIERNA_I
 if normal<.84 and absf(lateral)>.21*escala:return Zona.BRAZO_D if lateral<0. else Zona.BRAZO_I
 return Zona.TRONCO

func caida_viva()->float:
 if estado!=DERRIBADO:return 0.
 var u=fraccion()
 return smoothstep(0.,.19,u)*(1.-smoothstep(.61,1.,u))

func desplazamiento_caido()->Vector3:
 return Vector3.ZERO if caida_compacta else (rumbo*.12+Vector3(rumbo.z,0.,-rumbo.x)*lado_caida*.37)*caida_viva()*(ESCALA_COFRADE if cofrade else 1.)

func intensidad_golpe()->float:
 if golpe_visual<=0.:return 0.
 var u=clampf(1.-golpe_visual/duracion_golpe,0.,1.)
 return sin(PI*sqrt(u))

func desplazar_impacto(sim,e,dt:float)->void:
 if impulso.length_squared()<.001:return
 var previo:Vector3=e.p
 e.p=sim.desplazar_infectado(e,impulso*dt)
 if (corredor or sanitario or cofrade) and sim.rescue and sim.rescue.closed():e.p=sim.rescue.limit_move(previo,e.p)
 impulso=impulso.move_toward(Vector3.ZERO,dt*8.)

# Un disparo fuerte o a cabeza provoca un retroceso mayor. Una sucesión
# de golpes no reinicia la animación ni cancela toda acción indefinidamente.
func reaccionar(dano,cabeza,fuerte,e,zona:int=Zona.TRONCO,direccion:Vector3=Vector3.ZERO):
 if estado==LEVANTAR:return
 var contundente=cabeza or fuerte or dano>=40.
 zona_impacto=zona
 direccion_impacto=(direccion*Vector3(1.,0.,1.)).normalized()
 duracion_golpe=.43 if contundente else .29
 golpe_visual=duracion_golpe
 # Los impactos sucesivos pueden mover la extremidad, pero no reinician el derribo.
 if estado==DERRIBADO or invulnerable_reaccion>0.:return
 if direccion_impacto.length_squared()>.001:
  impulso=direccion_impacto*(2.5 if contundente else 1.65)*(.58 if cofrade else 1.)
 var pierna=zona in [Zona.PIERNA_D,Zona.PIERNA_I]
 if pierna and e.get("reparto",false) and not tamborilero:
  lado_caida=-1. if zona==Zona.PIERNA_D else 1.
  caida_compacta=false
  direccion_derribo=direccion_impacto
  invulnerable_reaccion=TIEMPO_DERRIBO+.72
  cambiar(DERRIBADO)
  e.delay=maxf(e.delay,.28)
  return
 if not contundente and estado not in [LIBRE,AVISO,AGARRE]:return
 duracion_herido=.43 if contundente else .18
 invulnerable_reaccion=duracion_herido+(.52 if corredor else .42)
 cambiar(HERIDO)
 e.delay=maxf(e.delay,.18)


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
 if estado==LEVANTAR:return clampf(tiempo/TIEMPO_LEVANTAR,0.,1.)
 if estado==DERRIBADO:return clampf(tiempo/TIEMPO_DERRIBO,0.,1.)
 return clampf(tiempo/(duracion_herido if estado==HERIDO else duraciones[estado]),0.,1.) if estado!=LIBRE else 0.

func altura():
 if estado==LEVANTAR:return lerpf(.99,1.8,smoothstep(.43,.91,fraccion()))
 var normal=ALTURA_COFRADE if cofrade else (1.84 if tamborilero else (1.72 if mujer else 1.85)-(.22 if sujeta() else .05))
 return lerpf(normal,(.96 if caida_compacta else .58)*(ESCALA_COFRADE if cofrade else 1.),caida_viva())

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
 if estado==LEVANTAR:
  # No se desplaza, agarra o hiere durante la incorporación. Sí recibe daño.
  e.awake=true
  if p:e.last_seen=p.p;e.memory=4.5
  if tiempo>=TIEMPO_LEVANTAR:
   cambiar(LIBRE)
   e.delay=.18
  return
 golpe_visual=maxf(0.,golpe_visual-dt)
 if tamborilero:espera_redoble=maxf(0.,espera_redoble-dt)
 invulnerable_reaccion=maxf(0.,invulnerable_reaccion-dt)
 desplazar_impacto(sim,e,dt)
 if estado==DERRIBADO:
  if tiempo<=dt+.0001:
   var lateral=Vector3(rumbo.z,0.,-rumbo.x)*lado_caida*(ESCALA_COFRADE if cofrade else 1.)
   caida_compacta=sim.level.blocked(e.p+lateral*.71,.28) or sim.level.blocked(e.p+lateral*1.02,.28) or sim.level.blocked(e.p-lateral*.62,.28)
  e.awake=true
  if p:e.last_seen=p.p;e.memory=4.5
  if tiempo>=TIEMPO_DERRIBO:
   cambiar(LIBRE)
   e.delay=.24
  return
 # Compatibilidad de las pruebas/actores antiguos que disparan flash.
 if e.flash>0. and not e.has("golpes") and estado!=HERIDO:reaccionar(25.,false,false,e)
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
    elif d<=(2.65 if sanitario else (ALCANCE_COFRADE if cofrade else ALCANCE)) and absf(e.p.y-p.p.y)<.48 and rumbo.dot(dir.normalized())>.93 and sim.despejado_infectado(e,p.p):
     if p.safe<=0. and e.delay<=0.:cambiar(AVISO)
    elif d>1.1:
     corriendo=corredor
     walk=sim.seek(e,p.p,dt)*(1. if corredor else .56)
   elif e.memory>0. and e.p.distance_to(e.last_seen)>.65:
    corriendo=corredor
    walk=sim.seek(e,e.last_seen,dt)*(.86 if corredor else .48)
   else:
    walk=sim.patrol_heading(e,dt)*.53
   if walk.length_squared()>.01:girar(walk,dt)
  REDOBLE:
   if p:girar(p.p-e.p,dt)
   if tiempo>=duraciones[REDOBLE]:cambiar(LIBRE)
  GOLPE:
   # Comprobar el alcance al bajar la baqueta, una sola vez por arco.
   if tiempo>=.10 and tiempo-dt<.10 and p and d<=1.35 and absf(e.p.y-p.p.y)<.48 and e.p.direction_to(p.p).dot(rumbo)>.58 and sim.despejado_infectado(e,p.p):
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
    if largo>.08 and largo<=ALCANCE_COFRADE and absf(hacia.dot(rumbo.cross(Vector3.UP)))<.39*ESCALA_COFRADE and sim.despejado_infectado(e,p.p):
     var vida=p.hp
     sim.wound(p,sim.Clan.BITE[e.k],-hacia)
     acierto=p.hp<vida
   if tiempo>=duraciones[ESTOCADA]:cambiar(RECUPERAR)
  DESCARGA:
   if tiempo>=duraciones[DESCARGA]:cambiar(RECUPERAR)
  EMBESTIDA:
   if sanitario and contacto(p,e) and sim.despejado_infectado(e,p.p):
    # Sin agarre ni proyectil. El impacto se resuelve una sola vez al tocar.
    sim.wound(p,sim.Clan.PROJECTILE_DAMAGE[sim.Clan.DESCARGA],e.p-p.p,true)
    cambiar(DESCARGA)
   elif tamborilero and p and d<=1.17 and absf(p.p.y-e.p.y)<.48 and e.p.direction_to(p.p).dot(rumbo)>.58 and sim.despejado_infectado(e,p.p):
    acierto=false
    cambiar(GOLPE)
   elif not (tamborilero or sanitario) and contacto(p,e) and sim.despejado_infectado(e,p.p):
    cambiar(AGARRE)
   elif tiempo>=duraciones[EMBESTIDA]:
    cambiar(RECUPERAR)
   else:
    # slide respeta muros, coches y vallas. Nunca se teletransporta al objetivo.
    var velocidad=4.85 if sanitario else (CARRERA if corredor else 3.65)
    var at=e.p
    e.p=sim.desplazar_infectado(e,rumbo*dt*velocidad)
    if sim.es_historia() and e.p.distance_squared_to(at)<.00001:cambiar(RECUPERAR)
  AGARRE:
   if p:girar(p.p-e.p,dt)
   if not contacto(p,e) or not sim.despejado_infectado(e,p.p):
    cambiar(RECUPERAR)
   elif tiempo>=duraciones[AGARRE]:
    sim.wound(p,sim.Clan.BITE[e.k],e.p-p.p)
    cambiar(MORDISCO)
  MORDISCO:
   if tiempo>=duraciones[MORDISCO]:cambiar(RECUPERAR)
  RECUPERAR,HERIDO:
   if tiempo<.32 and (estado!=HERIDO or direccion_impacto.is_zero_approx()):walk=-rumbo*.65
   if tiempo>=(duracion_herido if estado==HERIDO else duraciones[estado]):
    e.delay=.12 if corredor else .35
    cambiar(LIBRE)
 sim.move_enemy(e,walk,dt,CARRERA if corriendo else 0.)
 if (corredor or sanitario or cofrade) and sim.rescue.closed():e.p=sim.rescue.limit_move(previo,e.p)
