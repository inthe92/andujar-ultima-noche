extends RefCounted
# Dinámica articulada sobre el suelo del Centro. Cada segmento conserva su
# longitud y la malla original. Los ángulos se integran a paso fijo.
const PASO=1./60.
const ARRIBA=Vector3.UP
const PLANO=Vector3(1,0,1)
var raiz:Node3D
var piel:Skeleton3D
var partes=[]
var velocidad=Vector3.ZERO
var giro=0.
var acumulado=0.
var activo=false
var reposo=0.
var altura=0.
var contacto=false

class Articulacion:
 var indice:int
 var base:Quaternion
 var vertical:Vector3
 var elevar:Vector3
 var extremo:Vector3
 var radio:float
 var limite:float
 var angulo=0.
 var alza=0.
 var impulso=0.
 var salto=0.

 func integrar(esqueleto,dt):
  # Fricción de apoyo y límite angular independiente por articulación.
  angulo+=impulso*dt
  if absf(angulo)>limite:
   angulo=clampf(angulo,-limite,limite)
   impulso*=-.18
  impulso*=exp(-5.4*dt)
  if salto!=0. or alza>0.:
   salto-=19.*dt
   alza+=salto*dt
   if alza<=0.:
    alza=0.
    salto=-salto*.18 if salto< -1.2 else 0.
   elif alza>.33:
    alza=.33
    salto=0.
  esqueleto.set_bone_pose_rotation(indice,Quaternion(vertical,angulo)*Quaternion(elevar,alza)*base)
  return absf(impulso)>.04 or salto!=0. or alza>0.

func _init(actor:Node3D,esqueleto:Skeleton3D):
 raiz=actor
 piel=esqueleto
 altura=actor.position.y
 agregar("Pecho","Cabeza",.27,.14)
 agregar("Cabeza","",.21,.46)
 for lado in ["I","D"]:
  agregar("Brazo"+lado,"Antebrazo"+lado,.15,.78)
  agregar("Antebrazo"+lado,"Mano"+lado,.13,.86)
  agregar("Muslo"+lado,"Pierna"+lado,.18,.44)
  agregar("Pierna"+lado,"Pie"+lado,.14,.42)

func agregar(nombre,hijo,radio,limite):
 var i=piel.find_bone(nombre)
 if i<0:return
 var a=Articulacion.new()
 a.indice=i
 a.radio=radio
 a.limite=limite
 a.base=piel.get_bone_pose_rotation(i)
 var superior=piel.get_bone_parent(i)
 var marco=piel.global_basis.orthonormalized()
 if superior>=0:marco*=piel.get_bone_global_pose(superior).basis.orthonormalized()
 var fin=piel.find_bone(hijo) if hijo!="" else -1
 a.extremo=piel.get_bone_pose_position(fin) if fin>=0 else (Vector3.UP*.15 if nombre=="Cabeza" else Vector3.DOWN*.36)
 a.vertical=marco.inverse()*ARRIBA
 a.elevar=(a.base*a.extremo).cross(a.vertical).normalized()
 if a.elevar.length_squared()<.5:a.elevar=Vector3.RIGHT
 partes.append(a)

func asentar():
 # Último rebote al tocar suelo tras la animación. El agente inicial ya está en reposo.
 for a in partes:
  if a.radio<.19:a.salto=.82 if a.indice%2==0 else .6
 activo=true

func punto(a):
 return piel.global_transform*piel.get_bone_global_pose(a.indice)

func empujar(p):
 var pie=p.p*PLANO
 var paso=p.v*PLANO
 if paso.length_squared()<.025 or absf(p.p.y-raiz.global_position.y)>.48:
  contacto=false
  return
 var sentido=paso.normalized()
 var fuerza=minf(paso.length(),3.6)
 var impacto=0.
 for a in partes:
  var hueso=punto(a)
  var base=hueso.origin*PLANO
  var punta=(hueso*a.extremo)*PLANO
  var cerca=base if base.is_equal_approx(punta) else Geometry3D.get_closest_point_to_segment(pie,base,punta)
  var distancia=cerca.distance_to(pie)
  if distancia>=a.radio+.22:continue
  var presion=1.-distancia/(a.radio+.22)
  var brazo=cerca-base
  if brazo.length_squared()<.001:brazo=(punta-base)*.4
  var par=brazo.cross(sentido).y
  a.impulso=clampf(a.impulso+par*fuerza*presion*1.35,-4.2,4.2)
  if not contacto:a.salto=maxf(a.salto,minf(2.4,.8*fuerza))
  impacto=maxf(impacto,presion)
 contacto=impacto>0.
 if not contacto:return
 velocidad=(velocidad+sentido*(fuerza*.038*impacto)).limit_length(.86)
 var palanca=pie-raiz.global_position*PLANO
 giro=clampf(giro+palanca.cross(sentido).y*fuerza*.11*impacto,-2.,2.)
 activo=true
 reposo=0.

func paso_fisico(nivel):
 var delta=velocidad*PASO
 var origen=raiz.global_position
 var destino=nivel.slide(origen,delta)
 # Evitar que la cabeza o las botas crucen una fachada al girar.
 var rotacion=giro*PASO
 for a in partes:
  var punto_final=punto(a)*a.extremo
  var proyectado=destino+(punto_final-origen).rotated(ARRIBA,rotacion)
  if nivel.blocked(proyectado,.085) and not nivel.blocked(punto_final,.085):
   velocidad=Vector3.ZERO
   giro=0.
   rotacion=0.
   destino=origen
   break
 destino.y=altura
 raiz.global_position=destino
 raiz.rotate_y(rotacion)
 velocidad*=exp(-5.8*PASO)
 giro*=exp(-6.2*PASO)
 var moviendo=velocidad.length_squared()>.0004 or absf(giro)>.025
 for a in partes:
  if a.integrar(piel,PASO):moviendo=true
 reposo=0. if moviendo else reposo+PASO
 if reposo>.22:
  activo=false
  velocidad=Vector3.ZERO
  giro=0.

func avanzar(p,nivel,dt):
 if not activo and (p.p.distance_squared_to(raiz.global_position)>4. or (p.v*PLANO).length_squared()<.025):
  contacto=false
  return
 acumulado+=minf(dt,.08)
 while acumulado>=PASO:
  acumulado-=PASO
  empujar(p)
  if activo:paso_fisico(nivel)
