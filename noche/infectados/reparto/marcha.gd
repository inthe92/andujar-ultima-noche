extends RefCounted
# Dos segmentos por pierna. Las longitudes y el ángulo inicial vienen de la
# malla en reposo, que ya trae un pie adelantado y el otro de puntillas.
class Pierna:
 var muslo:int
 var rodilla:int
 var pie:int
 var cadera:Vector3
 var femur:Vector3
 var tibia:Vector3
 var largo:float
 var corto:float
 var giro_bota:Quaternion

 func _init(huesos,indices,lado,inclinado):
  muslo=indices["Muslo"+lado]
  rodilla=indices["Pierna"+lado]
  pie=indices["Pie"+lado]
  cadera=huesos.get_bone_rest(muslo).origin
  femur=huesos.get_bone_rest(rodilla).origin
  tibia=huesos.get_bone_rest(pie).origin
  largo=femur.length()
  corto=tibia.length()
  giro_bota=Quaternion(Vector3.RIGHT,-.31 if inclinado else 0.)

 func apoyar(huesos,pelvis,giro,objetivo,punta):
  var hacia=objetivo-pelvis-giro*cadera
  var d=clampf(hacia.length(),.38,largo+corto-.001)
  var eje=hacia.normalized()
  var delante=Vector3.BACK.slide(eje).normalized()
  var a=(largo*largo-corto*corto+d*d)/(2.*d)
  var articulacion=eje*a+delante*sqrt(maxf(0.,largo*largo-a*a))
  var q1=Quaternion(femur.normalized(),articulacion.normalized())
  var q2=Quaternion(tibia.normalized(),(eje*d-articulacion).normalized())
  huesos.set_bone_pose_rotation(muslo,giro.inverse()*q1)
  huesos.set_bone_pose_rotation(rodilla,q1.inverse()*q2)
  huesos.set_bone_pose_rotation(pie,q2.inverse()*Quaternion(Vector3.RIGHT,punta)*giro_bota)

var piernas=[]
var centro:Vector3
var ultimo=Vector3.ZERO
var rumbo=Vector3.BACK
var reloj=-1.
var ciclo=0.
var peso=0.
var carrera=0.
var giro_cabeza=0.
var balanceo=0.
var vaiven=0.
var cofrade=false
var pelvis:int

func _init(huesos,indices):
 cofrade=indices.has("ManoI")
 pelvis=indices.Pelvis
 centro=huesos.get_bone_rest(pelvis).origin
 piernas=[Pierna.new(huesos,indices,"D",false),Pierna.new(huesos,indices,"I",not cofrade)]

func avanzar(actor,e,t):
 var huesos=actor.huesos
 var dt=clampf(t-reloj,0.,.1)
 var delta=e.p-ultimo
 delta.y=0.
 var metros=delta.length()
 if reloj<0. or metros>.85:
  ciclo=fposmod(e.phase/TAU,1.)
  metros=0.
  peso=0.
  carrera=0.
  rumbo=actor.basis.z
 ultimo=e.p
 reloj=t
 # El ciclo usa la distancia recorrida, también al ser empujado hacia atrás.
 var velocidad=metros/maxf(.001,dt)
 carrera=move_toward(carrera,smoothstep(1.7,4.7,velocidad),dt*8.)
 var longitud=lerpf(1.09 if cofrade else 1.26,2.52,carrera)
 var objetivo=0.
 if metros>.0001 and not e.awake:
  var dir_local=actor.basis.inverse()*delta
  objetivo=clampf(rad_to_deg(atan2(dir_local.x,dir_local.z)),-24.,24.)
 giro_cabeza=lerpf(giro_cabeza,objetivo,1.-exp(-dt*10.))
 if metros>.0001:
  rumbo=rumbo.lerp(delta/metros,minf(1.,dt*23.))
  ciclo=fposmod(ciclo+metros/(longitud*actor.modelo.scale.x),1.)
 if dt>0.:peso=move_toward(peso,1. if metros>.0001 else 0.,dt*9.)
 var eje=actor.basis.inverse()*rumbo
 var fase=TAU*ciclo
 var aire=sin(t*2.35+e.id)
 # El peso cae sobre la pierna de apoyo. El segundo paso es más corto y bajo.
 balanceo=sin(fase-.35)*peso
 vaiven=cos(fase-.42)*peso
 var a=e.mordisco
 var gesto=a.fraccion()
 var carga=0.
 var avance=0.
 match a.estado:
  a.AVISO:carga=smoothstep(.04,.9,gesto)
  a.EMBESTIDA,a.ESTOCADA:
   carga=1.-smoothstep(.0,.32,gesto)
   avance=sin(PI*gesto)
  a.HERIDO:carga=.72*sin(PI*sqrt(gesto))
 var ladeo=(.046-.023*carrera)*balanceo+.009*aire+.026*carga
 var giro=Quaternion.from_euler(Vector3(0.,-.092*vaiven,.046*balanceo))
 var altura=-.056-.022*peso*cos(2.*fase)+.006*aire
 altura-=carrera*(.032+.021*cos(2.*fase-.91))+.063*carga+.038*avance
 var raiz=centro+Vector3(ladeo,altura,-.055*carga+.044*avance)
 huesos.set_bone_pose_position(pelvis,raiz)
 huesos.set_bone_pose_rotation(pelvis,giro)
 for i in 2:
  var s=2.*i-1.
  var u=fposmod(ciclo+.5*i,1.)
  var apoyo=lerpf(.55 if i==0 else .51,.31,carrera)
  var vuelo=clampf((u-apoyo)/(1.-apoyo),0.,1.)
  var recorrido=apoyo*.5-u if u<apoyo else apoyo*(smoothstep(0.,1.,vuelo)-.5)
  var arco=sin(PI*vuelo)*peso
  var tobillo=Vector3(centro.x+.139*s,.143 if i==0 or cofrade else .113,centro.z-.08*s*(1.-peso))
  tobillo+=eje*recorrido*longitud*peso
  tobillo.y+=arco*lerpf(.10 if i==0 else .045,.235,carrera)
  var punta=arco*(.28-.45*vuelo+carrera*.72*(1.-vuelo))
  piernas[i].apoyar(huesos,raiz,giro,tobillo,punta)
 return cos(fase-.72)*peso
