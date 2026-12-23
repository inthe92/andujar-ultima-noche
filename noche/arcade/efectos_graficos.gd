extends RefCounted
# Cosmética independiente y acotada. Una textura, un MultiMesh, sin luces.
const CAP=18
const IMPACTO=0
const EXPLOSION=1
const HUMO=2
const DURACIONES=[.43,1.05,.65]
const TEX="res://noche/arcade/recursos_propios/efectos_originales.png"
var activos:Array=[]
var lote:MultiMeshInstance3D
func montar(parent:Node3D):
 if parent.has_node("EfectosGraficosArcade"):parent.get_node("EfectosGraficosArcade").free()
 limpiar()
 var tex=load(TEX) as Texture2D
 if not tex:return
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/efectos_graficos.gdshader")
 mat.set_shader_parameter("atlas",tex);quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true
 mm.mesh=quad;mm.instance_count=CAP;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="EfectosGraficosArcade"
 lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(lote)
func limpiar():
 activos.clear()
 if is_instance_valid(lote):lote.multimesh.visible_instance_count=0
func crear(at:Vector3,tipo:int,tam:float):
 if tipo<0 or tipo>=DURACIONES.size():return
 if activos.size()>=CAP:
  # Conservar una explosión importante antes que otra chispa pequeña.
  var i=activos.find_custom(func(e):return e.tipo==IMPACTO)
  if i<0 and tipo==IMPACTO:return
  activos.remove_at(maxi(0,i))
 activos.append({"p":at,"tipo":tipo,"tam":tam,"t":0.})
func actualizar(dt:float):
 for f in activos:f.t+=dt
 for i in range(activos.size()-1,-1,-1):
  if activos[i].t>=DURACIONES[activos[i].tipo]:activos.remove_at(i)
static func cuadro(tipo:int,t:float)->int:
 if tipo==IMPACTO:
  # Primer destello de la hoja seguido de las chispas (fila 4).
  if t<.05:return 0
  return 21+clampi(int((t-.05)/.38*7.),0,6)
 if tipo==EXPLOSION:
  if t<.70:return 14+clampi(int(t/.70*7.),0,6)
  return 11+clampi(int((t-.70)/.35*3.),0,2)
 return 7+clampi(int(t/.65*7.),0,6)
func render(p):
 if not is_instance_valid(lote):return
 var i=0
 for e in activos:
  if Vector3(p.p).distance_squared_to(e.p)>45.*45.:continue
  var hacia:Vector3=p.p-e.p
  var scale_:float=e.tam*(1.+.12*clampf(e.t/DURACIONES[e.tipo],0.,1.))
  var base=Basis(Vector3.UP,atan2(hacia.x,hacia.z)).scaled_local(Vector3(scale_,scale_,1.))
  lote.multimesh.set_instance_transform(i,Transform3D(base,e.p))
  var alpha=1.-smoothstep(DURACIONES[e.tipo]*.68,DURACIONES[e.tipo],e.t)
  lote.multimesh.set_instance_custom_data(i,Color(float(cuadro(e.tipo,e.t))/255.,alpha,0.,1.))
  i+=1
 lote.multimesh.visible_instance_count=i
