extends RefCounted
## Sólo presentación: aviso ritual en el suelo y secuencia posterior al golpe.
## El director/combate fija centro/radio/tiempo; este módulo nunca inflige daño.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const TEX="res://noche/arcade/recursos_propios/area_ritual.png"
const MAX=12
const DURACION_IMPACTO=1.2
const AVISO_INICIO=2
const AVISO_FINAL=5
const IMPACTO_INICIO=6
const IMPACTO_FINAL=23
const CELDA=224.
const CENTRO_Y=140./224.
# Radio de la circunferencia de fuego medido en cada dibujo desproyectado.
# Su tamaño en el suelo se fija a dos veces el radio del ataque, incluso
# cuando el arte de un fotograma contiene un círculo original más pequeño.
const RADIO_PX=[24.,35.,43.,49.,55.,60.,65.,66.,66.,68.,68.,68.,70.,70.,69.,69.,69.,69.,69.,69.,69.,69.,69.,69.]
var efectos:Array=[]
var vista:Node3D
var lote:MultiMeshInstance3D

func montar(parent:Node3D):
 if parent.has_node("AreaRitualArcade"):parent.get_node("AreaRitualArcade").free()
 vista=Node3D.new();vista.name="AreaRitualArcade";parent.add_child(vista)
 var t=Arte.textura(TEX)
 if not t:return
 var q=QuadMesh.new();q.size=Vector2.ONE
 var material=ShaderMaterial.new();material.shader=preload("res://noche/arcade/recursos_propios/area_ritual.gdshader")
 material.set_shader_parameter("atlas",t);q.material=material
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=q
 mm.instance_count=MAX;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(lote)

func indice(id:int)->int:
 for i in efectos.size():
  if efectos[i].id==id:return i
 return -1
func plaza(id:int)->int:
 var i=indice(id)
 if i>=0:return i
 if efectos.size()<MAX:return efectos.size()
 # Nunca esconder una advertencia activa para presentar otra. Si hace falta,
 # reciclar sólo el impacto más antiguo, que ya no causa daño.
 var viejo=-1
 for n in efectos.size():
  if efectos[n].impacto and (viejo<0 or efectos[n].t>efectos[viejo].t):viejo=n
 return viejo
func colocar(i:int,efecto:Dictionary):
 if i==efectos.size():efectos.append(efecto)
 else:efectos[i]=efecto
func iniciar(id:int,at:Vector3,radio:float,duracion:float)->bool:
 if radio<=0. or duracion<=0.:return false
 var i=plaza(id)
 if i<0:return false
 if i<efectos.size() and efectos[i].id==id and not efectos[i].impacto:return true
 colocar(i,{"id":id,"at":at,"radio":radio,"t":0.,"duracion":duracion,"impacto":false,"suelo":at.y,"ajustado":false})
 return true
func impacto(id:int,at:Vector3,radio:float)->bool:
 if radio<=0.:return false
 var i=plaza(id)
 if i<0:return false
 colocar(i,{"id":id,"at":at,"radio":radio,"t":0.,"duracion":DURACION_IMPACTO,"impacto":true,"suelo":at.y,"ajustado":false})
 return true
func actualizar(sim,dt:float):
 if efectos.is_empty():return
 var enemigos={}
 for e in sim.enemies:enemigos[e.id]=e
 for i in range(efectos.size()-1,-1,-1):
  var f=efectos[i]
  f.t+=maxf(0.,dt)
  if f.impacto:
   if f.t>=DURACION_IMPACTO:efectos.remove_at(i);continue
  else:
   var e=enemigos.get(f.id,{})
   if e.is_empty() or e.get("life",0.)<=0. or e.get("jefe_stun",0.)>0. or e.get("charge",0.)<=0.:
    efectos.remove_at(i);continue
  # El aviso permanece en el lugar anunciado; no persigue al jugador.
  if not f.ajustado:
   f.suelo=sim.level.surface(f.at.x,f.at.z,f.at.y+.08);f.ajustado=true
func fotograma(f:Dictionary)->int:
 var frac=clampf(float(f.t)/float(f.duracion),0.,.9999)
 return (IMPACTO_INICIO+int(frac*float(IMPACTO_FINAL-IMPACTO_INICIO+1))) if f.impacto else (AVISO_INICIO+int(frac*float(AVISO_FINAL-AVISO_INICIO+1)))
func opacidad(f:Dictionary)->float:
 if not f.impacto:return 1.
 return 1.-smoothstep(.65,1.,float(f.t)/DURACION_IMPACTO)
func lado(f:Dictionary,k:int)->float:return float(f.radio)*CELDA/RADIO_PX[k]
func render(_p):
 if not is_instance_valid(lote):return
 var mm=lote.multimesh;mm.visible_instance_count=efectos.size()
 for i in efectos.size():
  var f=efectos[i];var k=fotograma(f);var tam=lado(f,k)
  var b=Basis(Vector3.RIGHT,-PI*.5).scaled_local(Vector3(tam,tam,1.))
  var at=Vector3(f.at.x,f.suelo+.045+float(i)*.002,f.at.z-(CENTRO_Y-.5)*tam)
  mm.set_instance_transform(i,Transform3D(b,at))
  mm.set_instance_custom_data(i,Color(float(k)/255.,opacidad(f),0.,1.))
func limpiar():
 efectos.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
