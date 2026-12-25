@tool
extends RefCounted
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
var c
var nivel
func preparar(ciudad,level):
 c=ciudad
 nivel=level
 if nivel.soportales.is_empty():return
 for i in 6:
  var key=["soportal","soportal_persiana","soportal_puerta","soportal_reja","soportal_piedra","soportal_zocalo"][i]
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://noche/soportales.gdshader")
  mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
  mat.set_shader_parameter("estuco",preload("res://andujar/materiales/soportal_estuco.png"))
  mat.set_shader_parameter("caliza",preload("res://andujar/materiales/caliza.png"))
  mat.set_shader_parameter("heat",c.heat)
  mat.set_shader_parameter("noche_cine",1.)
  mat.set_shader_parameter("tipo",i)
  c.material[key]=mat

func box(p:Vector3,u:Vector3,n:Vector3,w:float,d:float,h:float,col:Color,tex="soportal"):
 # p es el centro inferior; 6 caras físicas, ni sprites ni planos cruzados.
 var x=u*w*.5
 var z=n*d*.5
 var y=UP*h
 var a=p-x-z
 var b=p+x-z
 var cc=p+x+z
 var dd=p-x+z
 c.quad(tex,a+y,b+y,b,a,FULL,col)
 c.quad(tex,b+y,cc+y,cc,b,FULL,col*Color(.88,.88,.88))
 c.quad(tex,cc+y,dd+y,dd,cc,FULL,col)
 c.quad(tex,dd+y,a+y,a,dd,FULL,col*Color(.88,.88,.88))
 c.quad(tex,dd+y,cc+y,b+y,a+y,FULL,col)
 c.quad(tex,a,b,cc,dd,FULL,col*Color(.72,.72,.72))

func tubito(a:Vector3,b:Vector3,r:float,col:Color):
 var eje=a.direction_to(b)
 var x=eje.cross(UP).normalized()
 if x.length_squared()<.01:x=Vector3.RIGHT
 var z=eje.cross(x).normalized()
 for i in 6:
  var q=TAU*float(i)/6.
  var t=TAU*float(i+1)/6.
  var d0=(x*cos(q)+z*sin(q))*r
  var d1=(x*cos(t)+z*sin(t))*r
  c.quad("soportal",a+d0,a+d1,b+d1,b+d0,FULL,col)

func foco_rotulo(p:Vector3,u:Vector3,n:Vector3,numero:int)->Vector3:
 var hierro=Color("302c2a")
 var inicio=p-n*.04
 var puntos=[inicio,inicio+n*.08+UP*.065,inicio+n*.19+UP*.075,inicio+n*.28+UP*.025,inicio+n*.31-UP*.035]
 for i in range(puntos.size()-1):tubito(puntos[i],puntos[i+1],.017,hierro)
 var cima=puntos[-1]
 for i in 10:
  var a=TAU*float(i)/10.
  var b=TAU*float(i+1)/10.
  var d0=u*cos(a)+n*sin(a)
  var d1=u*cos(b)+n*sin(b)
  c.quad("soportal",cima+d0*.035,cima+d1*.035,cima+d1*.105-UP*.08,cima+d0*.105-UP*.08,FULL,hierro)
  c.quad("soportal",cima+d0*.105-UP*.08,cima+d1*.105-UP*.08,cima+d1*.106-UP*.095,cima+d0*.106-UP*.095,FULL,hierro)

 # Disco luminoso dentro de la pantalla y foco real de alcance muy corto.
 var emisor=cima-UP*.102
 var bombilla=MeshInstance3D.new()
 bombilla.name="BombillaMisa%02d"%numero
 var disco=CylinderMesh.new()
 disco.top_radius=.079
 disco.bottom_radius=.079
 disco.height=.012
 disco.radial_segments=12
 var emision=StandardMaterial3D.new()
 emision.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 emision.albedo_color=Color("#ffddac")
 emision.emission_enabled=true
 emision.emission=Color("#ffcb83")
 emision.emission_energy_multiplier=1.6
 disco.material=emision
 bombilla.mesh=disco
 bombilla.position=emisor
 bombilla.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 bombilla.visibility_range_end=30.
 bombilla.add_to_group("bombilla_misa")
 c.add_child(bombilla)
 var foco=SpotLight3D.new()
 foco.name="ApliqueMisa%02d"%numero
 foco.position=emisor-UP*.012
 foco.basis=Basis.looking_at((-n*.68-UP*.73).normalized(),UP)
 foco.light_color=Color("#ffd5a0")
 foco.light_energy=1.25
 foco.spot_range=1.50
 foco.spot_angle=55.
 foco.spot_attenuation=1.15
 foco.spot_angle_attenuation=.9
 foco.shadow_enabled=false
 foco.distance_fade_enabled=true
 foco.distance_fade_begin=14.
 foco.distance_fade_length=8.
 foco.add_to_group("aplique_misa")
 c.add_child(foco)
 return foco.position

func construir(s,h):
 var a:Vector3=s.a
 var b:Vector3=s.b
 var u:Vector3=s.u
 var n:Vector3=s.n
 var w:float=s.w
 var depth:float=s.depth
 var H:float=nivel.SOPORTAL_ALTURA
 var mid=(a+b)*.5
 var crema=Color("d7c7ad")
 var zocalo=Color("baab98")
 var moldura=Color("cbbb9f")
 # Fachada alta conservada, con el atlas cortado por la línea del dintel.
 var amount=maxi(1,roundi(w/10.))
 var span=w/amount
 var corte=1.-H/h
 for i in amount:
  var p=a+u*(i+.5)*span
  c.wall("centro",p+UP*H,u,span+.006,h-H,Rect2(.001,.502,.248,.496*corte),Color("e1d3c0"),true)
  c.wall("caliza",p+UP*(h-.32)+n*.06,u,span,.34,FULL,Color("c9b091"))
 # Viga frontal corrida y techo del pasaje (interior real).
 box(mid-n*depth*.5+UP*H,u,n,w,depth+.22,.52,crema)
 box(mid+n*.052+UP*(H-.13),u,n,w,.20,.14,moldura,"soportal_piedra")
 box(mid+n*.09+UP*(H+.44),u,n,w,.26,.12,moldura,"soportal_piedra")
 # Cornisa con modillones cuadrados, inspirada en los soportales fotografiados.
 for i in maxi(1,roundi(w/.86)):
  var p=a+u*(i+.5)*w/float(maxi(1,roundi(w/.86)))+n*.14+UP*(H+.43)
  box(p,u,n,.31,.32,.17,moldura,"soportal_piedra")
 # Pared del fondo, zócalo de piedra y bandas de las puertas.
 var back=mid-n*depth
 c.wall("soportal",back,u,w,H,FULL,crema,true)
 c.wall("soportal_zocalo",back+n*.022,u,w,.57,FULL,zocalo,true)
 c.wall("soportal_piedra",back+n*.026+UP*(H-.16),u,w,.13,FULL,moldura,true)
 # Testeros cierran los laterales del edificio, no los huecos de los pilares.
 for end in [a,b]:
  box(end-n*depth*.5, n,u,depth,.16,H,crema)
 # Pilares cuadrados con basa y capitel moldurados como la referencia.
 for p in s.pilares:
  box(p,u,n,.77,.77,.11,zocalo,"soportal_piedra")
  box(p+UP*.11,u,n,.69,.69,.15,moldura,"soportal_piedra")
  box(p+UP*.26,u,n,.56,.56,H-.58,Color("d9c7a4"),"soportal_piedra")
  box(p+UP*(H-.32),u,n,.65,.65,.16,moldura,"soportal_piedra")
  box(p+UP*(H-.16),u,n,.77,.77,.16,moldura,"soportal_piedra")
 # Los dos accesos del bar están juntos en el vano izquierdo, sin
 # que un pilar interrumpa el cartel (igual que en la fotografía).
 var vano0=(s.pilares[0]+s.pilares[1])*.5-n*(depth-.055)
 for j in 2:
  var p= vano0+u*(-.92 if j==0 else .86)
  var ancho=1.15 if j==0 else 1.38
  var alto=2.33
  box(p+UP*.07,u,n,ancho+.20,.085,alto+.20,moldura,"soportal_piedra")
  var uv=Rect2(1307./1536.,910./1024.,77./1536.,103./1024.)
  c.wall("centro",p+n*.057+UP*.14,u,ancho,alto,uv,Color("d4c8b7"),true)
  for lado in [-1.,1.]:box(p+u*lado*(ancho*.5+.065)+UP*.07,u,n,.11,.12,alto+.20,moldura,"soportal_piedra")
  box(p+UP*(alto+.20),u,n,ancho+.20,.13,.10,moldura,"soportal_piedra")
  box(p+n*.12+UP*.07,u,n,ancho+.12,.23,.05,zocalo,"soportal_piedra")
 # El resto de vanos conserva la sucesión de puertas y persianas.
 for i in range(1,s.pilares.size()-1):
  var p=(s.pilares[i]+s.pilares[i+1])*.5-n*(depth-.055)
  var puerta=i%3!=0
  var ancho=1.30 if puerta else 1.65
  var y=0.07 if puerta else .10
  var alto=2.65 if puerta else 2.45
  box(p+UP*y,u,n,ancho+.25,.085,alto+.20,moldura,"soportal_piedra")
  if puerta and i%3==1:
   c.wall("centro",p+n*.057+UP*(y+.07),u,ancho,alto,Rect2(145./1536.,348./1024.,94./1536.,155./1024.),Color("cab39a"),true)
  else:
   c.wall("soportal_reja" if i%4==0 else "soportal_persiana",p+n*.057+UP*(y+.07),u,ancho,alto,FULL,Color("575454"),true)
  for lado in [-1.,1.]:
   box(p+u*lado*(ancho*.5+.075)+UP*y,u,n,.13,.12,alto+.20,moldura,"soportal_piedra")
  box(p+UP*(y+alto+.13),u,n,ancho+.25,.13,.13,moldura,"soportal_piedra")
  box(p+n*.12+UP*y,u,n,ancho+.12,.23,.05,zocalo,"soportal_piedra")
 # Rótulo de la foto, centrado sobre las dos puertas del primer vano.
 var centro_misa:Vector3=(s.pilares[0]+s.pilares[1])*.5-n*(depth-.16)
 var rotulo:=MeshInstance3D.new()
 rotulo.name="RotuloMisaDeSie7e"
 var tabla:=QuadMesh.new()
 tabla.size=Vector2(3.38,.50)
 var mat:=ShaderMaterial.new()
 mat.shader=preload("res://noche/rotulo_misa.gdshader")
 mat.set_shader_parameter("rotulo",load("res://noche/atrezzo/Calle/RotuloMisaDeSie7e.jpg"))
 mat.set_shader_parameter("heat",c.heat)
 mat.set_shader_parameter("noche_cine",1.)
 tabla.material=mat
 rotulo.mesh=tabla
 rotulo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 rotulo.visibility_range_end=44.
 rotulo.position=centro_misa+UP*2.92
 rotulo.basis=Basis(u,UP,n)
 c.add_child(rotulo)
 # Los cinco focos de la referencia bañan el letrero y su friso.
 var focos:=PackedVector4Array()
 for i in 5:
  var p=centro_misa+u*(-1.36+float(i)*.68)+UP*3.26
  var emisor=foco_rotulo(p,u,n,i)
  focos.append(Vector4(emisor.x,emisor.y,emisor.z,1.18))
 var direccion=(-n*.68-UP*.73).normalized()
 var materiales:Array=[mat]
 for key in ["soportal","soportal_piedra","soportal_persiana","soportal_reja","soportal_puerta","soportal_zocalo","centro"]:
  if c.material.has(key):materiales.append(c.material[key])
 for material in materiales:
  material.set_shader_parameter("focos_misa",focos)
  material.set_shader_parameter("direccion_misa",direccion)
  material.set_shader_parameter("intensidad_misa",1.)
 # Cabezas recortadas físicamente del modelo de farola; suspendidas del techo.
 # Las linternas del techo abren charcos de luz cálida en pared, pilares y yeso.
 if not c.has_meta("faroles_soportal"):c.set_meta("faroles_soportal",PackedVector3Array())
 var faroles:PackedVector3Array=c.get_meta("faroles_soportal")
 for l in s.lamparas:
  if faroles.size()<12:faroles.append(l-UP*.55)
 c.set_meta("faroles_soportal",faroles)
 var lista:=faroles.duplicate();lista.resize(12)
 for key in ["soportal","soportal_piedra","soportal_persiana","soportal_reja","soportal_puerta","soportal_zocalo"]:
  if c.material.has(key):c.material[key].set_shader_parameter("faroles",lista);c.material[key].set_shader_parameter("cuantos_faroles",faroles.size())
 for i in s.lamparas.size():
  var lamp=preload("res://noche/objetos/ollerias/FarolTecho.tscn").instantiate()
  lamp.name="FarolSoportal"+str(i)
  lamp.position=s.lamparas[i]
  lamp.energia_hdr=3.0
  c.add_child(lamp)
