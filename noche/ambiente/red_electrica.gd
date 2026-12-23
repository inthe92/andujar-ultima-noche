extends RefCounted
## Ondulación eléctrica lenta, con fases locales. No apaga ni enciende
## interruptores de Historia y no añade luces ni sombras al render.
const VANO=preload("res://noche/ambiente/tendido.gd")
const FACHADA=preload("res://noche/fachada.gdshader")
const PASO_REBOTE:=.10
var fx
var juego
var tiempo:=0.
var siguiente:=0.
var sellos:Array=[]
var base:PackedByteArray
var mapa:Image
var faroles:Array=[]
var adornos:Array=[]
var misas:Array=[]
var receptores:Array[ShaderMaterial]=[]
var ventanas:Array[ShaderMaterial]=[]
var ultima_actualizacion_usec:=0
var max_actualizacion_usec:=0
var actualizaciones:=0

static func onda(at:Vector3,t:float,grado:float)->float:
 # Frecuencias no conmensurables (periodos 5–11 s), con una caída lenta
 # infrecuente. Valores siempre positivos: no hay destellos ni estrobos.
 var fase=at.x*.41+at.z*.29
 var v=.80+.115*sin(t*.71+fase)+.075*sin(t*1.13+fase*1.63)
 var valle=pow(maxf(0.,sin(t*.19+fase*.61)),6.)
 v-=.15*valle
 return lerpf(1.,clampf(v,.47,1.05),grado)

func pulso(at:Vector3)->float:return onda(at,tiempo,fx.oscilacion_red)

func preparar(ambiente):
 fx=ambiente
 juego=fx.get_parent()
 if not juego.district or not juego.district.sin_farolas:return
 base=juego.district.sin_farolas.get_data()
 mapa=Image.create_from_data(768,768,false,Image.FORMAT_RG8,base)
 # Las fuentes se registran una sola vez; la huella de cada luz se
 # precalcula. Sin recomponer gaussianas ni leer píxeles desde GPU.
 for s in fx.sources:
  if not is_instance_valid(s):continue
  if s.is_in_group("farola_ollerias") or s.is_in_group("aplique_ollerias") or s.is_in_group("farol_soportal"):
   faroles.append(s)
   sello(s.global_position,2.7 if s.is_in_group("farol_soportal") else 4.2,
    .32 if s.is_in_group("farol_soportal") else .48,s,"farol")
  elif s.get_script()==VANO:
   adornos.append(s)
   if s.adorno:sello(s.global_position,3.8,s.encendido*.23,s,"adorno")
  elif s.is_in_group("vehiculo_centro"):
   var nodos=s.get_node_or_null("Modelo/Faros")
   if nodos:
    for f in nodos.get_children():
     if f.get_meta("frontal",false) and f.get_meta("potencia",1.)>0.:
      sello(f.global_position+f.global_basis.z.normalized()*1.5,1.9,.42*float(f.get_meta("potencia",1.)),s,"vehiculo")
  elif s.scene_file_path==fx.WALL:
   sello(s.global_position,3.0,.30,s,"mural")
 # Puntos ambientales pintados previamente, también unidos a esta red.
 for row in [[476,434],[509,640],[540,610],[488,498],[502,521],[490,451],[497,462],[567,582],[553,495]]:
  sello(juego.district.place(row),7.2,.53,null,"ambiente")
 sello(Vector3(2,0,84),4.,.42,null,"ambiente")
 for f in juego.get_tree().get_nodes_in_group("aplique_misa"):
  if not juego.is_ancestor_of(f):continue
  var b=juego.city.get_node_or_null("BombillaMisa"+str(f.name).right(2))
  misas.append([f,b,f.light_energy])
  sello(f.global_position,1.4,.15,f,"misa")
 for m in juego.city.material.values():
  if m is ShaderMaterial:
   if m.shader==FACHADA:ventanas.append(m)
   if m.get_shader_parameter("intensidad_misa")!=null and float(m.get_shader_parameter("intensidad_misa"))>.001:receptores.append(m)
 var rotulo=juego.city.find_child("RotuloMisaDeSie7e",true,false)
 if rotulo and rotulo.mesh and rotulo.mesh.material is ShaderMaterial:receptores.append(rotulo.mesh.material)
 avanzar(0.)

func sello(at:Vector3,radio:float,power:float,fuente,tipo:String):
 var idx:=PackedInt32Array()
 var val:=PackedByteArray()
 var r:=ceili(radio*2.)
 var x0=roundi(at.x)+60;var z0=roundi(at.z)+256
 for x in range(-r,r+1):
  for z in range(-r,r+1):
   if x0+x<0 or x0+x>=768 or z0+z<0 or z0+z>=768:continue
   var intensidad=roundi(255.*power*exp(-float(x*x+z*z)/(radio*radio)))
   if intensidad<1:continue
   idx.append(((z0+z)*768+x0+x)*2)
   val.append(clampi(intensidad,0,255))
 sellos.append([at,fuente,tipo,idx,val])

func fuerza(s)->float:
 var f=s[1]
 if is_instance_valid(f):
  if not f.is_visible_in_tree():return 0.
  if s[2]=="farol":return f.intensidad()*clampf(f.energia_hdr/(3. if f.is_in_group("farol_soportal") else 6.5),0.,1.4)
  if s[2]=="adorno" and (not f.adorno or f.encendido<=0.):return 0.
  if s[2]=="mural":return pulso(f.global_position)*f.modulate.a*f.modulate.r
  return pulso(f.global_position)
 if s[2]!="ambiente":return 0.
 return pulso(s[0])

func avanzar(delta:float):
 if not mapa:return
 tiempo+=maxf(0.,delta)
 for f in faroles:
  if is_instance_valid(f):f.pulso_red=pulso(f.global_position)
 for a in adornos:
  if is_instance_valid(a) and is_instance_valid(a.display):
   a.display.material_override.set_shader_parameter("pulso_red",pulso(a.global_position))
 for par in misas:
  var f=par[0];var b=par[1]
  if not is_instance_valid(f):continue
  var v=pulso(f.global_position)
  f.light_energy=float(par[2])*v
  if is_instance_valid(b):
   b.mesh.material.emission_energy_multiplier=1.6*v
   b.mesh.material.albedo_color=Color("#ffddac")*v
 for m in receptores:
  var datos:PackedVector4Array=m.get_shader_parameter("focos_misa")
  for i in datos.size():
   var p=datos[i]
   p.w=1.18*pulso(Vector3(p.x,p.y,p.z))
   datos[i]=p
  m.set_shader_parameter("focos_misa",datos)
 for m in ventanas:
  m.set_shader_parameter("red_tiempo",tiempo)
  m.set_shader_parameter("red_intensidad",fx.oscilacion_red)
 siguiente-=delta
 if siguiente<=0.:
  siguiente=PASO_REBOTE
  actualizar_rebote()

func actualizar_rebote():
 var ini=Time.get_ticks_usec()
 var bytes=base.duplicate()
 var ojo:Vector3=juego.city.cam.global_position
 # La bruma corta la calle a 48 m. Conservar margen para los reflejos
 # y las huellas fuera de pantalla; evita reconstruir toda la ciudad.
 var alcance=INF
 if fx.environment and fx.environment.fog_enabled:
  alcance=maxf(65.,fx.environment.fog_depth_end+16.)
 for s in sellos:
  var dist=s[0].distance_to(ojo)
  if dist>alcance+8.:continue
  var f=fuerza(s)*(1.-smoothstep(alcance,alcance+8.,dist) if alcance<INF else 1.)
  if f<.005:continue
  var indices:PackedInt32Array=s[3]
  var valores:PackedByteArray=s[4]
  for j in indices.size():
   var i=indices[j]
   var v=clampi(roundi(valores[j]*f),0,255)
   if v>bytes[i]:
    bytes[i]=v
    bytes[i+1]=255 # señal de luz eléctrica, no vibración rápida de llama
 mapa.set_data(768,768,false,Image.FORMAT_RG8,bytes)
 juego.city.heat.update(mapa)
 ultima_actualizacion_usec=Time.get_ticks_usec()-ini
 max_actualizacion_usec=maxi(max_actualizacion_usec,ultima_actualizacion_usec)
 actualizaciones+=1
