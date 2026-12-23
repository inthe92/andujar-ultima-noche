extends RefCounted
# Ragdoll posicional: articulaciones sin motores, gravedad, longitudes rígidas,
# fricción en contactos y restricciones de anatomía. Usa el suelo/navegación
# de Centro, no necesita duplicar la ciudad en el servidor físico.
const DT:=1./60.
const TIEMPO:=1.15
var sk:Skeleton3D
var actor:Node3D
var p:=PackedVector3Array()
var prev:=PackedVector3Array()
var radios:=PackedFloat32Array()
var inicio:=PackedVector3Array()
var bases:Array[Basis]=[]
var padres:=PackedInt32Array()
var hijos:Array=[]
var enlaces:Array=[]
var limites:Array=[]
var no_solapar:Array=[]
var por_nombre:Dictionary={}
var extremos:Dictionary={}
var t:=0.
var pasos:=0
var ultimo:=0.
var saldo:=0.
var suelo_contactos:=0
var max_error:=0.
var suelo_base:=0.
var estado_final:=false

func _init(a:Node3D,s:Skeleton3D,tiempo:float,e,level):
 actor=a;sk=s;ultimo=tiempo
 suelo_base=e.p.y
 var cantidad=sk.get_bone_count()
 for i in cantidad:
  por_nombre[sk.get_bone_name(i)]=i
  var x=sk.global_transform*sk.get_bone_global_pose(i)
  p.append(x.origin);bases.append(x.basis.orthonormalized())
  padres.append(sk.get_bone_parent(i));hijos.append([])
  radios.append(radio(sk.get_bone_name(i)))
 for i in cantidad:
  var parent=padres[i]
  if parent>=0:
   hijos[parent].append(i);unir(parent,i)
 # Añadir mano, bota y coronilla como contactos aunque no haya hueso terminal.
 for i in cantidad:
  if not hijos[i].is_empty():continue
  var n=sk.get_bone_name(i)
  var dir:Vector3
  var distancia=.16
  if n.begins_with("Pie"):dir=bases[i]*Vector3(0.,-.07,.18);distancia=.18
  elif n=="Cabeza":dir=bases[i]*Vector3(0.,.20,.04);distancia=.19
  else:
   var parent=padres[i]
   dir=(p[i]-p[parent]).normalized() if parent>=0 else Vector3.DOWN
   if n.begins_with("Antebrazo"):distancia=.29
   else:distancia=.12
  var j=p.size()
  p.append(p[i]+dir.normalized()*distancia)
  radios.append(.078 if n=="Cabeza" else .053)
  extremos[i]=j;hijos[i].append(j);unir(i,j)
 # Rigidizar pelvis y caja torácica, no unir extremidades como una tabla.
 for partes in [["Pelvis","MusloI","MusloD","Pecho"],["Pecho","BrazoI","BrazoD","Cabeza"]]:
  for i in partes.size():
   for j in range(i+1,partes.size()):
    if por_nombre.has(partes[i]) and por_nombre.has(partes[j]):unir(por_nombre[partes[i]],por_nombre[partes[j]])
 for lado in ["I","D"]:
  limitar("Muslo"+lado,"Pierna"+lado,"Pie"+lado,.47)
  limitar("Brazo"+lado,"Antebrazo"+lado,"Mano"+lado,.22)
  for n in ["Pierna"+lado,"Pie"+lado]:
   for centro in ["Cabeza","Pecho","Pelvis"]:
    no_solapar.append([por_nombre[n],por_nombre[centro],radios[por_nombre[n]]+radios[por_nombre[centro]]+.055])
 for i in ["PiernaI","PieI","BrazoI","AntebrazoI"]:
  var j=i.trim_suffix("I")+"D"
  no_solapar.append([por_nombre[i],por_nombre[j],(radios[por_nombre[i]]+radios[por_nombre[j]])*.85])
 inicio=p.duplicate()
 prev=p.duplicate()
 # Inercia discreta, no una animación ni un empujón teatral.
 var impulso=Vector3.ZERO
 if e.has("mordisco"):impulso=-e.mordisco.rumbo*.38
 var lateral=Vector3(impulso.z,0.,-impulso.x)*(1. if e.id%2==0 else -1.)
 for i in p.size():
  var altura=clampf((p[i].y-suelo_base)/1.7,0.,1.)
  prev[i]=p[i]-(impulso*(.25+.75*altura)+lateral*.85*altura+Vector3.DOWN*.21*altura)*DT

func radio(n:String)->float:
 if n=="Pelvis":return .18
 if n=="Pecho" or n=="Columna":return .18
 if n=="Cabeza":return .115
 if n.begins_with("Muslo"):return .10
 if n.begins_with("Pierna"):return .085
 if n.begins_with("Pie"):return .095
 if n.begins_with("Brazo"):return .087
 return .065

func unir(i:int,j:int):
 if i==j:return
 for q in enlaces:
  if (q[0]==i and q[1]==j) or (q[0]==j and q[1]==i):return
 enlaces.append([i,j,p[i].distance_to(p[j])])

func limitar(a:String,b:String,c:String,minimo:float):
 if not por_nombre.has(a) or not por_nombre.has(b):return
 var i=por_nombre[a];var j=por_nombre[b]
 var k=por_nombre.get(c,extremos.get(j,-1))
 if k<0:return
 var longitud=p[i].distance_to(p[j])+p[j].distance_to(p[k])
 limites.append([i,k,longitud*minimo,longitud*.995])

func peso(i:int)->float:
 if i<sk.get_bone_count():
  var n=sk.get_bone_name(i)
  if n in ["Pelvis","Pecho","Columna"]:return .55
  if n.begins_with("Muslo"):return .80
 return 1.

func distancia(i:int,j:int,l:float,fuerza:=1.):
 var d=p[j]-p[i];var longi=d.length()
 if longi<.00001:return
 var wi=peso(i);var wj=peso(j)
 var corr=d*((longi-l)/longi)*fuerza/(wi+wj)
 p[i]+=corr*wi;p[j]-=corr*wj

func contacto(i:int,level,antes:Vector3,ajustar:bool):
 var q=p[i]
 var r=radios[i]
 var suelo=level.surface(q.x,q.z,q.y)+r
 if q.y<suelo:
  q.y=suelo
  # Suprime velocidad hacia el suelo; mantiene parte de la tangencial.
  var v=q-prev[i]
  if ajustar:prev[i]=q-Vector3(v.x*.73,maxf(0.,v.y*.04),v.z*.73)
  suelo_contactos+=1
 if level.blocked(q,r*.65):
  var opciones=[Vector3(antes.x,q.y,q.z),Vector3(q.x,q.y,antes.z),Vector3(antes.x,q.y,antes.z)]
  for o in opciones:
   if not level.blocked(o,r*.65):
    q=o;break
  if level.blocked(q,r*.65) and not level.blocked(antes,r*.65):q=antes
 p[i]=q

func avanzar(level,cuantos:int):
 for paso in cuantos:
  var old=p.duplicate()
  for i in p.size():
   var v=(p[i]-prev[i])*.993
   prev[i]=p[i]
   p[i]+=v.limit_length(.24)+Vector3.DOWN*9.81*DT*DT
  for iter in 8:
   for q in enlaces:distancia(q[0],q[1],q[2])
   for q in limites:
    var d=p[q[0]].distance_to(p[q[1]])
    if d<q[2]:distancia(q[0],q[1],q[2],.80)
    elif d>q[3]:distancia(q[0],q[1],q[3],.65)
   for q in no_solapar:
    if p[q[0]].distance_to(p[q[1]])<q[2]:distancia(q[0],q[1],q[2],.80)
   for i in p.size():contacto(i,level,old[i],iter==7)
  pasos+=1;t+=DT
  # Error final de longitud para diagnóstico, sin acumular error previo.
  max_error=0.
  for q in enlaces:max_error=maxf(max_error,absf(p[q[0]].distance_to(p[q[1]])-q[2]))
 aplicar()

func marco(posiciones:PackedVector3Array,a:String,b:String,c:String)->Basis:
 var i=por_nombre[a];var j=por_nombre[b];var k=por_nombre[c]
 var x=(posiciones[i]-posiciones[j]).normalized()
 var y=(posiciones[k]-(posiciones[i]+posiciones[j])*.5).slide(x).normalized()
 if x.length_squared()<.001 or y.length_squared()<.001:return Basis.IDENTITY
 return Basis(x,y,x.cross(y).normalized()).orthonormalized()

func aplicar():
 var inv=sk.global_transform.affine_inverse()
 var cantidad=sk.get_bone_count()
 var orientaciones:Array[Basis]=[]
 for i in cantidad:
  var nombre=sk.get_bone_name(i)
  var rot=bases[i]
  var parent=padres[i]
  if parent>=0:rot=orientaciones[parent]*bases[parent].inverse()*bases[i]
  if nombre=="Pelvis":
   rot=marco(p,"MusloI","MusloD","Pecho")*marco(inicio,"MusloI","MusloD","Pecho").inverse()*bases[i]
  elif nombre=="Pecho":
   rot=marco(p,"BrazoI","BrazoD","Cabeza")*marco(inicio,"BrazoI","BrazoD","Cabeza").inverse()*bases[i]
  elif not hijos[i].is_empty():
   var j=hijos[i][0]
   var antes=rot*bases[i].inverse()*(inicio[j]-inicio[i])
   var ahora=p[j]-p[i]
   if antes.length_squared()>.00001 and ahora.length_squared()>.00001:
    rot=Basis(Quaternion(antes.normalized(),ahora.normalized()))*rot
  orientaciones.append(rot.orthonormalized())
  # Transformación mundial reconstruida a partir de las posiciones físicas.
  # Se mantiene la escala del modelo y no se gira ni teletransporta el nodo raíz.
  var global=Transform3D(rot*sk.global_basis.get_scale().x,p[i])
  var local=inv*global
  sk.set_bone_global_pose(i,local)

func actualizar(g,e,fin:bool)->bool:
 var delta=clampf(g.sim.timer-ultimo,0.,.13)
 ultimo=g.sim.timer
 saldo+=delta
 var ticks=maxi(0,floori(saldo/DT+.0001))
 if fin:ticks=maxi(ticks,ceili((TIEMPO-t)/DT-.001))
 ticks=mini(ticks,maxi(0,ceili((TIEMPO-t)/DT-.001)))
 saldo=maxf(0.,saldo-ticks*DT)
 if ticks>0:avanzar(g.district,ticks)
 if t>=TIEMPO-.001 or fin:
  estado_final=true
  return true
 return false
