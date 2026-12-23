extends RefCounted
# Build de una partida: experiencia en el suelo, tres ofertas, sin inventario.
const TITULOS=["CAFÉ DOBLE","MALA LECHE","IMÁN DE FERIA","TERCIOS ORBITALES","TAMBOR DEL INFIERNO","ACEITUNAS A PROPULSIÓN","FAROLA AVERIADA","RESACA EXPLOSIVA","BOCADILLO DE EMERGENCIA","PAGA EXTRA"]
const DESCS=["+9% velocidad / +15% ritmo"," +30% daño de tus ataques","+2 m alcance de recogida","Botellas orbitan y golpean","Ondas que barren a los cercanos","Ataques automáticos al más cercano","Descargas encadenadas","Cada cuatro bajas: explosión","Cura 25 y regenera vida"," +25% créditos por baja"]
const COLORES=["#f3ab53","#ff6644","#55e2ff","#e8ca55","#ff598a","#8eea5b","#75aaff","#fa773b","#b1f188","#ffdf7b"]
const MAX_RANGO=5
const MAX_GEMAS=64
const MAX_FX=18
const EVOLUCIONES={3:[2,"BARRA LIBRE"],4:[0,"TAMBOR APOCALÍPTICO"],5:[1,"OLIVAR ORBITAL"],6:[2,"APAGÓN GENERAL"],7:[9,"RESACA NUCLEAR"]}
var rangos:Array[int]=[0,0,0,0,0,0,0,0,0,0]
var evolucionados:Dictionary={}
var nivel:=1
var xp:=0
var gemas:Array=[]
var ofertas:Array[int]=[]
var seleccion:=0
var rng:=RandomNumberGenerator.new()
var reloj:=0.
var acumulado:=0.
var espera:=[0.,0.,0.,0.]
var explosiones:Array=[]
var efectos:Array=[]
var recogidos:=0
var bajas_poder:=0
var bajas_explosion:=0
var aviso:=""
var aviso_t:=0.
var vista:Node3D
var cristales:MultiMeshInstance3D
var orbitas:MultiMeshInstance3D
var beams:Array[MeshInstance3D]=[]
var rings:Array[MeshInstance3D]=[]

func _init():rng.randomize()
func coste()->int:return 8+3*(nivel-1)
func pendiente()->bool:return not ofertas.is_empty()
func credito()->int:return 100+25*rangos[9]
func poder()->float:return 1.+.3*rangos[1]
func buscar_evoluciones():
 for i in EVOLUCIONES:
  if rangos[i]>=MAX_RANGO and rangos[EVOLUCIONES[i][0]]>=3 and not evolucionados.has(i):
   evolucionados[i]=true
   aviso="¡EVOLUCIÓN: %s!"%EVOLUCIONES[i][1]
   aviso_t=4.
func elegir_ofertas():
 if pendiente() or xp<coste():return
 xp-=coste()
 nivel+=1
 var opciones:Array[int]=[]
 for i in rangos.size():
  if rangos[i]<MAX_RANGO:opciones.append(i)
 # La primera elección garantiza al menos un poder activo.
 if nivel==2:
  var poder_inicial=rng.randi_range(3,7)
  ofertas.append(poder_inicial);opciones.erase(poder_inicial)
 while ofertas.size()<3 and not opciones.is_empty():
  var k=rng.randi_range(0,opciones.size()-1)
  ofertas.append(opciones.pop_at(k))
 while ofertas.size()<3:ofertas.append(10+ofertas.size())
 seleccion=0
func titulo(id:int)->String:
 if id<TITULOS.size():return TITULOS[id]
 return ["DOBLE O NADA","CHUPITO DE CAOS","REANIMACIÓN"][id-10]
func descripcion(id:int)->String:
 if id<DESCS.size():return DESCS[id]
 return ["+1.000 créditos","CAOS durante 20 segundos","Vida y armadura al máximo"][id-10]
func color(id:int)->Color:return Color(COLORES[id]) if id<COLORES.size() else Color("#ffdf7b")
func pista(id:int)->String:
 if EVOLUCIONES.has(id):return "EVOLUCIÓN: "+TITULOS[EVOLUCIONES[id][0]]+" NV 3"
 return ""
func rango_texto(id:int)->String:
 if id>=rangos.size():return "BONO"
 return "NIVEL %d / %d"%[rangos[id]+1,MAX_RANGO]
func elegir(pos:int,p,d)->bool:
 if pos<0 or pos>=ofertas.size():return false
 var id=ofertas[pos]
 ofertas.clear()
 if id<rangos.size():
  rangos[id]=mini(MAX_RANGO,rangos[id]+1)
  p.arcade_dano=poder()
  p.arcade_ritmo=1.+.15*rangos[0]
  p.arcade_velocidad=1.+.09*rangos[0]
  if id==8:p.hp=mini(100,p.hp+25)
  aviso="%s · NIVEL %d"%[titulo(id),rangos[id]]
 else:
  match id:
   10:d.zonas.creditos+=1000
   11:d.caos_tiempo=maxf(d.caos_tiempo,20.)
   12:p.hp=100;p.armour=100
  aviso=titulo(id)
 aviso_t=2.8
 buscar_evoluciones()
 elegir_ofertas()
 return true

func baja(p,e):
 var valor=18 if e.get("elite_arcade",false) else (3 if e.k in [2,3,4,5,9,10,11] else 2)
 var at:Vector3=e.get("p",p.p)
 at.y=.30
 if gemas.size()>=MAX_GEMAS:
  # Conservar toda la experiencia aunque se alcance el límite visual.
  gemas[0].xp+=valor
 else:gemas.append({"p":at,"xp":valor,"t":0.})
 if rangos[7]>0:
  bajas_explosion+=1
  if bajas_explosion>= (2 if evolucionados.has(7) else 4):
   bajas_explosion=0
   if explosiones.size()<8:explosiones.append(at)
func recoger_todo():
 for g in gemas:xp+=g.xp;recogidos+=1
 gemas.clear()
 elegir_ofertas()

func dano(sim,d,p,e,cantidad:float):
 if e.life<=0:return
 e.life-=cantidad
 e.flash=.15
 e.awake=true
 if e.life>0:return
 e.dead=.66;e.death=0;e.cut=false
 p.kills+=1;bajas_poder+=1
 d.baja(p,e)
func visibles(sim,origen:Vector3,radio:float)->Array:
 var candidatos=[]
 for e in sim.enemies:
  if e.life<=0 or origen.distance_squared_to(e.p)>radio*radio:continue
  if sim.level.visible(origen+Vector3.UP*.65,e.p+Vector3.UP*.9):candidatos.append(e)
 candidatos.sort_custom(func(a,b):return a.p.distance_squared_to(origen)<b.p.distance_squared_to(origen))
 return candidatos
func fx(a:Vector3,b:Vector3,col:Color,radio=0.):
 if efectos.size()>=MAX_FX:efectos.pop_front()
 efectos.append({"a":a,"b":b,"c":col,"r":radio,"t":.28})
func pulso(sim,d,p,at:Vector3,radio:float,impacto:float,col:Color):
 fx(at,at,col,radio)
 for e in visibles(sim,at,radio):dano(sim,d,p,e,impacto)
func actualizar(sim,d,p,dt):
 if pendiente():return
 reloj+=dt;aviso_t=maxf(0.,aviso_t-dt)
 for e in efectos:e.t-=dt
 while not efectos.is_empty() and efectos[0].t<=0.:efectos.pop_front()
 acumulado+=dt
 if acumulado<.1:return
 var paso=acumulado;acumulado=0.
 var radio=3.6+2.*rangos[2]
 for gem in gemas.duplicate():
  gem.t+=paso
  var dist:float=gem.p.distance_to(p.p+Vector3.UP*.5)
  if dist<radio or gem.t>24.:
   gem.p=gem.p.move_toward(p.p+Vector3.UP*.5,(8.+2.*rangos[2])*paso)
  if gem.p.distance_squared_to(p.p+Vector3.UP*.5)<1.15:
   xp+=gem.xp;recogidos+=1;gemas.erase(gem)
 if rangos[8]>0 and int(reloj)!=int(reloj-paso):p.hp=mini(100,p.hp+rangos[8])
 var fuerza=poder()
 for i in espera.size():espera[i]=maxf(0.,espera[i]-paso)
 if rangos[3]>0 and espera[0]<=0.:
  espera[0]=.48 if evolucionados.has(3) else .65
  var r=2.4+.42*rangos[3]+(1.7 if evolucionados.has(3) else 0.)
  for e in visibles(sim,p.p,r+.65):
   if p.p.distance_to(e.p)>r-1.6:dano(sim,d,p,e,(8.+9.*rangos[3])*fuerza*(2. if evolucionados.has(3) else 1.))
 if rangos[4]>0 and espera[1]<=0.:
  espera[1]=maxf(.65,3.-.39*rangos[4])*(.55 if evolucionados.has(4) else 1.)
  pulso(sim,d,p,p.p,3.+.9*rangos[4]+(3. if evolucionados.has(4) else 0.),(16.+12.*rangos[4])*fuerza*(2. if evolucionados.has(4) else 1.),color(4))
 if rangos[5]>0 and espera[2]<=0.:
  espera[2]=maxf(.28,1.3-.17*rangos[5])
  var cerca=visibles(sim,p.p,18.)
  for i in mini(cerca.size(),rangos[5]+(3 if evolucionados.has(5) else 0)):
   var e=cerca[i]
   fx(p.p+Vector3.UP*.95,e.p+Vector3.UP*.95,color(5))
   dano(sim,d,p,e,(13.+8.*rangos[5])*fuerza)
 if rangos[6]>0 and espera[3]<=0.:
  espera[3]=maxf(.65,3.-.33*rangos[6])
  var cerca=visibles(sim,p.p,14.)
  var a:Vector3=p.p
  for i in mini(cerca.size(),1+rangos[6]+(5 if evolucionados.has(6) else 0)):
   var e=cerca[i]
   fx(a+Vector3.UP*1.1,e.p+Vector3.UP*1.1,color(6))
   a=e.p
   dano(sim,d,p,e,(21.+11.*rangos[6])*fuerza)
 if not explosiones.is_empty():
  var at:Vector3=explosiones.pop_front()
  pulso(sim,d,p,at,2.4+.55*rangos[7]+(3. if evolucionados.has(7) else 0.),(20.+15.*rangos[7])*fuerza,color(7))
 elegir_ofertas()

func material(col:Color)->StandardMaterial3D:
 var m=StandardMaterial3D.new();m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;m.albedo_color=col
 return m
func lote(parent:Node3D,mesh:Mesh,count:int,col:Color)->MultiMeshInstance3D:
 mesh.material=material(col)
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=mesh;mm.instance_count=count;mm.visible_instance_count=0
 var inst=MultiMeshInstance3D.new();inst.multimesh=mm;inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(inst)
 return inst
func montar(parent:Node3D):
 if parent.has_node("PoderesResaca"):parent.get_node("PoderesResaca").free()
 vista=Node3D.new();vista.name="PoderesResaca";parent.add_child(vista)
 var gem=SphereMesh.new();gem.radius=.18;gem.height=.52;gem.radial_segments=4;gem.rings=2
 cristales=lote(vista,gem,MAX_GEMAS,Color("#4de6ff"))
 var botella=CylinderMesh.new();botella.top_radius=.10;botella.bottom_radius=.14;botella.height=.52;botella.radial_segments=6
 orbitas=lote(vista,botella,MAX_RANGO+3,Color("#e6bc42"))
 var cubo=BoxMesh.new();cubo.size=Vector3.ONE
 for i in MAX_FX:
  var n=MeshInstance3D.new();n.mesh=cubo;n.material_override=material(Color.WHITE);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  vista.add_child(n);n.hide();beams.append(n)
 var torus=TorusMesh.new();torus.inner_radius=.93;torus.outer_radius=1.;torus.rings=24;torus.ring_segments=5
 for i in MAX_FX:
  var n=MeshInstance3D.new();n.mesh=torus;n.material_override=material(Color.WHITE);n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  vista.add_child(n);n.hide();rings.append(n)
func render(p):
 if not is_instance_valid(vista):return
 cristales.multimesh.visible_instance_count=gemas.size()
 for i in gemas.size():
  var gem=gemas[i]
  var at:Vector3=gem.p+Vector3.UP*(.09*sin(reloj*3.+i))
  var factor=1.6 if gem.xp>=10 else 1.
  cristales.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,reloj*2.+i).scaled(Vector3.ONE*factor),at))
 var cantidad=rangos[3]+(3 if evolucionados.has(3) else 0)
 orbitas.multimesh.visible_instance_count=cantidad
 for i in cantidad:
  var angle=reloj*2.7+TAU*i/maxi(1,cantidad)
  var r=2.4+.42*rangos[3]+(1.7 if evolucionados.has(3) else 0.)
  var at=p.p+Vector3(cos(angle)*r,.85+.15*sin(angle*2.),sin(angle)*r)
  orbitas.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,-angle),at))
 for i in beams.size():
  var n=beams[i]
  n.visible=i<efectos.size() and efectos[i].r<=0.
  var ring=rings[i]
  ring.visible=i<efectos.size() and efectos[i].r>0.
  if i>=efectos.size():continue
  var e=efectos[i]
  if ring.visible:
   var radio=maxf(.01,e.r*(1.-e.t/.28))
   ring.material_override.albedo_color=e.c
   ring.position=e.a+Vector3.UP*.19;ring.scale=Vector3(radio,.6,radio)
  else:
   n.material_override.albedo_color=e.c
   var a:Vector3=e.a;var b:Vector3=e.b
   n.position=(a+b)*.5
   n.scale=Vector3(.09,.09,maxf(.01,a.distance_to(b)))
   if a.distance_squared_to(b)>.001:n.look_at(b,Vector3.UP)
