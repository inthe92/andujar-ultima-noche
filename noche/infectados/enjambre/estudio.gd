extends Node3D
## Laboratorio separado de Historia. Cadenas de partículas con restricciones,
## separación espacial y distancia firmada analítica a obstáculos sencillos.
@export_range(8,128) var cantidad:=48
const N:=13
const L:=.245
const RADIO:=.118
const CELL:=.36
const DT:=1./30.
const SIDES:=8
const RINGS:=(N-1)*2+1
var puntos:=PackedVector3Array()
var anteriores:=PackedVector3Array()
var radios:=PackedFloat32Array()
var rejilla:Dictionary={}
var vertices:=PackedVector3Array()
var normales:=PackedVector3Array()
var colores:=PackedColorArray()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()
var malla:MeshInstance3D
var piel:ShaderMaterial
var cam:Camera3D
var objetivo:=Vector3(0.,.35,4.)
var tiempo:=0.
var acumulado:=0.
var demo:=false
var prueba:=false
var escena_lista:=false
var etiqueta:Label
var marcador:MeshInstance3D
var rng:=RandomNumberGenerator.new()
var checks:=0
var max_error:=0.
var techo_max:=0.
var cerca:=0
var caja_pos:=Vector3(0.,.43,.2)
var caja_half:=Vector3(1.05,.43,.70)
var pilar_pos:=Vector3(-1.75,0.,-.45)
var pared_pos:=Vector3(2.4,.84,-.35)
var pared_half:=Vector3(.34,.84,1.30)
var cam_pos:=Vector3(5.4,4.0,7.8)
var max_ticks:=0
var total_us:=0
var tics:=0
var dispersion:=false

func _ready():
 demo="--demo-enjambre" in OS.get_cmdline_user_args()
 prueba="--prueba-enjambre" in OS.get_cmdline_user_args()
 if "--96" in OS.get_cmdline_user_args():cantidad=96
 if prueba:
  iniciar()
  var inicio=Time.get_ticks_usec()
  for f in 180:
   objetivo=Vector3(0.,.9,3.8) if f<95 else Vector3(-2.,1.4,-3.4)
   if f==105:dispersar()
   simular()
  var dur=float(Time.get_ticks_usec()-inicio)/180./1000.
  var invalidos=0
  var penetracion=0
  var vecinos=0
  for i in puntos.size():
   if not puntos[i].is_finite():invalidos+=1
   if puntos[i].y<radios[i]-.006:penetracion+=1
   if i%N==0 and puntos[i].distance_to(objetivo)<2.5:vecinos+=1
  print("ENJAMBRE ",cantidad," cadenas · ",puntos.size()," partículas · ms/tick ",dur," error enlace ",max_error," altura máxima ",techo_max," inválidos ",invalidos," suelo ",penetracion," cabezas cerca ",vecinos)
  get_tree().quit(0 if invalidos==0 and penetracion==0 and max_error<.17 else 1)
  return
 construir_escena()
 iniciar()
 construir_malla()
 dibujar()
 escena_lista=true

func iniciar():
 rng.seed=1647
 puntos.resize(cantidad*N);anteriores.resize(cantidad*N);radios.resize(cantidad*N)
 for w in cantidad:
  var centro=Vector3(rng.randf_range(-2.75,2.75),rng.randf_range(.15,.80),rng.randf_range(-5.4,-2.8))
  var fase=rng.randf_range(0.,TAU)
  var direccion=Vector3(cos(fase),0.,sin(fase))
  var r=rng.randf_range(.095,.137)
  for n in N:
   var id=w*N+n
   var pos=centro+direccion*n*L+Vector3(0.,.06*sin(n*.8+fase),0.)
   puntos[id]=pos;anteriores[id]=pos
   radios[id]=r*(.58+.42*sin(PI*float(n+1)/float(N+1))) if n>0 else r*.92

func bloque(p:Vector3,c:Vector3,h:Vector3)->Vector4:
 var v=p-c
 var q=v.abs()-h
 var fuera=q.max(Vector3.ZERO)
 var d=fuera.length()+minf(maxf(q.x,maxf(q.y,q.z)),0.)
 var normal=Vector3.ZERO
 if fuera.length_squared()>.000001:normal=(fuera*Vector3(signf(v.x),signf(v.y),signf(v.z))).normalized()
 elif q.x>=q.y and q.x>=q.z:normal=Vector3(1. if v.x>=0 else -1.,0.,0.)
 elif q.y>=q.z:normal=Vector3(0.,1. if v.y>=0 else -1.,0.)
 else:normal=Vector3(0.,0.,1. if v.z>=0 else -1.)
 return Vector4(normal.x,normal.y,normal.z,d)

func colision_entorno(p:Vector3,r:float)->Vector3:
 p.y=maxf(r,p.y)
 p.x=clampf(p.x,-5.70+r,5.70-r);p.z=clampf(p.z,-6.2+r,6.2-r)
 for b in [[caja_pos,caja_half],[pared_pos,pared_half]]:
  var c=bloque(p,b[0],b[1])
  if c.w<r:p+=Vector3(c.x,c.y,c.z)*(r-c.w)
 var rel=Vector2(p.x-pilar_pos.x,p.z-pilar_pos.z)
 var dist=rel.length()
 if p.y<3.25 and dist<.51+r:
  if dist<.0001:rel=Vector2.RIGHT;dist=1.
  var emp=rel.normalized()*(.51+r-dist)
  p.x+=emp.x;p.z+=emp.y
 p.y=maxf(r,p.y)
 return p

func celda(p:Vector3)->Vector3i:
 return Vector3i(floori(p.x/CELL),floori(p.y/CELL),floori(p.z/CELL))

func separar():
 rejilla.clear()
 for i in puntos.size():
  var k=celda(puntos[i])
  if not rejilla.has(k):rejilla[k]=[]
  rejilla[k].append(i)
 for i in puntos.size():
  var key=celda(puntos[i])
  for x in range(-1,2):
   for y in range(-1,2):
    for z in range(-1,2):
     var k=key+Vector3i(x,y,z)
     if not rejilla.has(k):continue
     for j in rejilla[k]:
      if j<=i or (j/N==i/N and j-i<2):continue
      checks+=1
      var d=puntos[j]-puntos[i]
      var r=(radios[i]+radios[j])*.90
      var d2=d.length_squared()
      if d2>=r*r:continue
      var len=sqrt(maxf(.0000001,d2))
      var corr=d/len*(r-len)*.47 if d2>.0000001 else Vector3.RIGHT*.02
      puntos[i]-=corr;puntos[j]+=corr

func simular():
 tiempo+=DT
 var inicio=Time.get_ticks_usec()
 for i in puntos.size():
  var p=puntos[i]
  var v=(p-anteriores[i])*.82
  var n=i%N
  var w=i/N
  var delta=objetivo-p
  var dir=delta.normalized()
  var lateral=Vector3(dir.z,0.,-dir.x)
  # Una pequeña ondulación lateral alterna y la cabeza tira del cuerpo.
  var reptar=(dir*(2.5 if n==0 else .44)+lateral*sin(tiempo*5.2+n*.86+w*1.63)*(.85 if n==0 else .32))
  if n==0:
   var delante=p+Vector3(dir.x,0.,dir.z)*.3
   var proy=colision_entorno(delante,radios[i])
   if (proy-delante).length_squared()>.003 and p.y<1.8:reptar.y+=2.9
  # Cada partícula tiende al objetivo sin que se imponga una ruta prefabricada.
  var g=Vector3(0.,-3.5,0.)
  anteriores[i]=p
  puntos[i]=p+v.limit_length(.22)+reptar*DT*.34+g*DT*DT
 # PBD: se conserva la separación entre nodos, no hay cuerpos rígidos.
 for iter in 3:
  for w in cantidad:
   for n in range(N-1):
    var i=w*N+n
    var d=puntos[i+1]-puntos[i]
    var longitud=d.length()
    if longitud<.0001:continue
    var corr=d*((longitud-L)/longitud)*.5
    puntos[i]+=corr;puntos[i+1]-=corr
  if iter==1:separar()
  for i in puntos.size():puntos[i]=colision_entorno(puntos[i],radios[i])
 for i in puntos.size():
  techo_max=maxf(techo_max,puntos[i].y)
  if i%N!=N-1:max_error=maxf(max_error,absf(puntos[i].distance_to(puntos[i+1])-L))
 tics+=1
 var us=Time.get_ticks_usec()-inicio
 total_us+=us;max_ticks=maxi(max_ticks,us)

func dispersar():
 for i in puntos.size():
  var delta=puntos[i]-objetivo
  if delta.length()<3.4:
   anteriores[i]=puntos[i]-(delta.normalized()*.20+Vector3.UP*.13)
 dispersion=true

func construir_malla():
 malla=MeshInstance3D.new();malla.name="PielContinua";add_child(malla)
 piel=ShaderMaterial.new();piel.shader=preload("res://noche/infectados/enjambre/piel.gdshader")
 malla.material_override=piel
 var nv=cantidad*RINGS*SIDES
 vertices.resize(nv);normales.resize(nv);colores.resize(nv);uv.resize(nv)
 rng.seed=874
 for w in cantidad:
  var tono=Color(.32+rng.randf()*.12,.09+rng.randf()*.06,.06+rng.randf()*.04)
  for n in RINGS:
   for j in SIDES:
    var i=(w*RINGS+n)*SIDES+j
    colores[i]=tono.darkened(.24 if j in [3,4,5] else 0.)
    uv[i]=Vector2(float(j)/SIDES,float(n)*.5)
    if n<RINGS-1:
     var a=i;var b=(w*RINGS+n)*SIDES+(j+1)%SIDES
     indices.append_array(PackedInt32Array([a,a+SIDES,b,b,a+SIDES,b+SIDES]))
 # No hay objetos individuales para cada punto: una única malla dinámica.
func dibujar():
 for w in cantidad:
  var base=w*N
  var side=Vector3.ZERO
  for n in RINGS:
   var nu=float(n)*.5
   var i=mini(N-2,int(nu))
   var f=nu-i
   var p0=puntos[base+maxi(0,i-1)]
   var p1=puntos[base+i]
   var p2=puntos[base+i+1]
   var p3=puntos[base+mini(N-1,i+2)]
   var pos=p1.cubic_interpolate(p2,p0,p3,f)
   var eje=(p1.cubic_interpolate(p2,p0,p3,minf(1.,f+.05))-p1.cubic_interpolate(p2,p0,p3,maxf(0.,f-.05))).normalized()
   if eje.length_squared()<.001:eje=Vector3.BACK
   # Transporte paralelo: la sección no se retuerce al pasar por una vertical.
   side=side.slide(eje).normalized()
   if side.length_squared()<.01:side=eje.cross(Vector3.UP).normalized()
   if side.length_squared()<.01:side=eje.cross(Vector3.RIGHT).normalized()
   var up=side.cross(eje).normalized()
   var r=lerpf(radios[base+i],radios[base+i+1],f)
   r*=lerpf(.08,1.,smoothstep(0.,1.4,nu))*lerpf(.06,1.,smoothstep(0.,2.2,float(N-1)-nu))
   r*=.96+.04*cos(nu*TAU)
   pos=colision_entorno(pos,r)
   for j in SIDES:
    var jv=(w*RINGS+n)*SIDES+j
    var ang=TAU*float(j)/SIDES
    var norm=side*cos(ang)+up*sin(ang)
    vertices[jv]=pos+norm*r
    normales[jv]=norm
 var arr=[];arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=vertices;arr[Mesh.ARRAY_NORMAL]=normales;arr[Mesh.ARRAY_COLOR]=colores
 arr[Mesh.ARRAY_TEX_UV]=uv;arr[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 malla.mesh=mesh

func caja(pos:Vector3,size:Vector3,col:Color,rough:=.73):
 var m=MeshInstance3D.new()
 var b=BoxMesh.new();b.size=size;m.mesh=b;m.position=pos
 var mat=StandardMaterial3D.new();mat.albedo_color=col;mat.roughness=rough
 m.material_override=mat;add_child(m);return m
func luz(pos:Vector3,color:Color,energia:float,alcance:float):
 var l=OmniLight3D.new();l.position=pos;l.light_color=color;l.light_energy=energia;l.omni_range=alcance
 l.shadow_enabled=true;add_child(l)
func construir_escena():
 var env=WorldEnvironment.new();env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("#10141a")
 env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.environment.ambient_light_color=Color("#7e91ad");env.environment.ambient_light_energy=.30
 env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 add_child(env)
 caja(Vector3(0.,-.09,0.),Vector3(11.6,.18,12.6),Color("#343838"),.58)
 caja(Vector3(0.,1.5,-6.3),Vector3(12.,3.,.24),Color("#323537"))
 caja(Vector3(-5.85,1.5,0.),Vector3(.25,3.,12.6),Color("#373b3a"))
 caja(caja_pos,caja_half*2.,Color("#554c44"))
 caja(pared_pos,pared_half*2.,Color("#3c4141"))
 var poste=MeshInstance3D.new()
 var cyl=CylinderMesh.new();cyl.top_radius=.51;cyl.bottom_radius=.51;cyl.height=3.25;cyl.radial_segments=12
 poste.mesh=cyl;poste.position=pilar_pos+Vector3.UP*1.625
 var piedra=StandardMaterial3D.new();piedra.albedo_color=Color("#555252");piedra.roughness=.86
 poste.material_override=piedra;add_child(poste)
 for x in range(-5,6):
  caja(Vector3(x,-.004,0.),Vector3(.012,.008,12.),Color("#202526"))
 for z in range(-6,7):
  caja(Vector3(0.,-.004,z),Vector3(11.4,.008,.012),Color("#202526"))
 luz(Vector3(-3.9,2.6,1.6),Color("#ffac72"),5.,8.)
 luz(Vector3(3.2,3.4,-3.5),Color("#80b4ff"),5.,9.)
 luz(Vector3(1.,2.,6.1),Color("#f2d6aa"),3.,7.)
 marcador=MeshInstance3D.new()
 var bola=SphereMesh.new();bola.radius=.11;bola.height=.22;marcador.mesh=bola
 var rojo=StandardMaterial3D.new();rojo.albedo_color=Color("#e8a77a");rojo.emission_enabled=true;rojo.emission=Color("#eb7832");rojo.emission_energy_multiplier=1.5;marcador.material_override=rojo;add_child(marcador)
 cam=Camera3D.new();cam.position=cam_pos;cam.fov=59.;add_child(cam);cam.look_at(Vector3(0.,.25,-.4));cam.current=true
 var canvas=CanvasLayer.new();add_child(canvas)
 etiqueta=Label.new();etiqueta.position=Vector2(20,18);etiqueta.add_theme_font_size_override("font_size",19);canvas.add_child(etiqueta)
func _process(dt):
 if not escena_lista:return
 acumulado+=minf(dt,.1)
 if demo:
  var t=tiempo
  objetivo=Vector3(.6*sin(t*.55),.55,3.1)
  if t>3.7:objetivo=Vector3(-2.8,1.5,-.4)
  if t>7.5:objetivo=Vector3(2.7,.6,3.0)
  if t>8.6 and not dispersion:dispersar()
 else:
  var d=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0.,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
  objetivo+=d.normalized()*dt*3.5
  objetivo.x=clampf(objetivo.x,-5.1,5.1);objetivo.z=clampf(objetivo.z,-5.8,5.8)
  objetivo.y=1.45 if Input.is_physical_key_pressed(KEY_E) else .55
  if Input.is_action_just_pressed("ui_accept"):dispersar()
  if Input.is_physical_key_pressed(KEY_R):iniciar()
 while acumulado>=DT:
  acumulado-=DT;simular()
 dibujar();marcador.position=objetivo
 etiqueta.text="ENJAMBRE  ·  %d cadenas / %d partículas   |   %.1f ms de física\nWASD objetivo   E altura   ESPACIO dispersar" % [cantidad,puntos.size(),float(total_us)/maxi(1,tics)/1000.]
 if demo:
  etiqueta.text="ENJAMBRE / ESTUDIO 01   ·   %d organismos   ·   %d partículas" % [cantidad,puntos.size()]
  var cerca_cam=smoothstep(1.7,5.1,tiempo)*(1.-smoothstep(9.9,12.,tiempo))
  var encuadre=Vector3(0.,.3,-.4).lerp(Vector3(-.85,.75,-.1),cerca_cam)
  cam.position=cam_pos.lerp(Vector3(3.6,2.4,4.6),cerca_cam)
  cam.look_at(encuadre)
  if tiempo>12.:get_tree().quit()
