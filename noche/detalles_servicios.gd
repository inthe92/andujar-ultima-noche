@tool
extends RefCounted
# Accesorios de servicio discretos. Geometría métrica agrupada en los lotes de ciudad.
# La máscara alfa de los colores de vértice codifica desgaste, nunca transparencia.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const SKINS={"casas":0,"comercio":1,"galeria":2,"tienda":3,"central":6,"cafe":7,"aulas":0,"asilo":0}
var ciudad
var nivel
var recuento:Dictionary={}
var detalles:Array=[]
func preparar(c,l):
 ciudad=c
 nivel=l
 recuento={"aire":0,"caja":0,"cableado":0,"antena":0}
 detalles.clear()
 var m=ShaderMaterial.new()
 m.shader=preload("res://noche/detalles_servicios.gdshader")
 m.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 m.set_shader_parameter("heat",ciudad.heat)
 m.set_shader_parameter("noche_cine",1.)
 ciudad.material["servicio_fachada"]=m
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 ciudad.quad("servicio_fachada",a,b,c,d,FULL,col)
func caja(p:Vector3,u:Vector3,n:Vector3,w:float,h:float,depth:float,col:Color):
 var x=u*w*.5
 var y=UP*h*.5
 var z=n*depth*.5
 var a=p-x-z-y
 var b=p+x-z-y
 var c=p+x+z-y
 var d=p-x+z-y
 quad(d,c,c+y*2.,d+y*2.,col)
 quad(a,b,c,d,col.darkened(.24))
 quad(a+y*2.,b+y*2.,c+y*2.,d+y*2.,col.lightened(.07))
 quad(a,d,d+y*2.,a+y*2.,col.darkened(.1))
 quad(b,c,c+y*2.,b+y*2.,col.darkened(.1))
func tubo(puntos:Array,radio:float,ref:Vector3,col:Color,lados:int=6):
 if puntos.size()<2:return
 var anillos:Array=[]
 for i in puntos.size():
  var p:Vector3=puntos[i]
  var eje:Vector3=(puntos[mini(i+1,puntos.size()-1)]-puntos[maxi(i-1,0)]).normalized()
  if eje.length_squared()<.0001:eje=UP
  var x=(ref-eje*ref.dot(eje)).normalized()
  if x.length_squared()<.0001:x=eje.cross(Vector3.RIGHT).normalized()
  if x.length_squared()<.0001:x=eje.cross(Vector3.FORWARD).normalized()
  var z=eje.cross(x).normalized()
  var ring:Array[Vector3]=[]
  for j in lados:
   var a=TAU*float(j)/lados
   ring.append(p+radio*(x*cos(a)+z*sin(a)))
  anillos.append(ring)
 for i in range(anillos.size()-1):
  for j in lados:
   var k=(j+1)%lados
   quad(anillos[i][j],anillos[i][k],anillos[i+1][k],anillos[i+1][j],col)
func disco(p:Vector3,u:Vector3,r:float,col:Color,lados:int=12):
 for i in lados:
  var a=TAU*float(i)/lados
  var b=TAU*float(i+1)/lados
  quad(p,p+r*(u*cos(a)+UP*sin(a)),p+r*(u*cos(b)+UP*sin(b)),p,col)
func anillo(p:Vector3,u:Vector3,r:float,grosor:float,col:Color,lados:int=12):
 for i in lados:
  var a=TAU*float(i)/lados
  var b=TAU*float(i+1)/lados
  var d0=u*cos(a)+UP*sin(a)
  var d1=u*cos(b)+UP*sin(b)
  quad(p+d0*r,p+d1*r,p+d1*(r-grosor),p+d0*(r-grosor),col)
func anota(tipo:String,p:Vector3):
 recuento[tipo]+=1
 detalles.append({"tipo":tipo,"p":p})
func aire(p:Vector3,u:Vector3,n:Vector3,seed:float):
 # p es el centro del soporte en el plano del muro.
 var col=Color(.62,.60,.54,.88) if seed>.45 else Color(.60,.62,.59,.87)
 var metal=Color(.30,.32,.31,.64)
 var negro=Color(.06,.07,.07,.91)
 var cuerpo=p+n*.17
 caja(cuerpo,u,n,.72,.48,.30,col)
 var frente=p+n*.322
 var centro=frente-u*.093
 # Hueco oscuro, aspas de forma real, aro y rejilla delante del rotor.
 disco(centro+n*.009,u,.205,negro,12)
 for i in 4:
  var a=PI*.5*float(i)+.12
  var radial=u*cos(a)+UP*sin(a)
  var tangent=-u*sin(a)+UP*cos(a)
  var p0=centro+n*.015+radial*.036
  var p1=p0+radial*.055+tangent*.09
  var p2=centro+n*.015+radial*.17+tangent*.04
  var p3=centro+n*.015+radial*.149-tangent*.026
  quad(p0,p1,p2,p3,Color(.23,.24,.23,.74))
 disco(centro+n*.018,u,.038,metal,8)
 anillo(centro+n*.024,u,.219,.021,col.darkened(.10))
 for i in range(-4,5):
  var y=float(i)*.041
  var ancho=sqrt(maxf(0.,.188*.188-y*y))*2.
  if ancho>.02:
   caja(centro+UP*y+n*.030,u,n,ancho,.010,.012,metal.darkened(.14))
 for i in [-1,1]:
  caja(centro+u*float(i)*.072+n*.036,u,n,.009,.29,.010,metal)
 # Franja lateral con rejillas de condensación y tapón.
 for i in 6:
  caja(frente+u*.242+UP*(float(i)*.048-.12),u,n,.12,.016,.011,negro.lightened(.10))
 caja(frente+u*.25-UP*.185,u,n,.10,.018,.014,Color(.31,.28,.24,.95))
 for x in [-.24,.24]:
  var q=p+u*float(x)-UP*.25
  caja(q+n*.145,u,n,.047,.045,.29,metal)
  tubo([q+n*.025-UP*.13,q+n*.025,q+n*.25+UP*.02],.023,u,metal,4)
 # Goma negra y conducto de condensado que regresan al muro.
 var salida=p+u*.355-UP*.11
 tubo([salida+n*.17,salida+u*.056+n*.13,salida+u*.07+n*.052,salida+u*.07-UP*.17+n*.046,salida+u*.07-UP*.19+n*.01],.015,u,negro,5)
 anota("aire",p)
func cuadro(p:Vector3,u:Vector3,n:Vector3,seed:float):
 var metal=Color(.40,.42,.39,.69) if seed>.4 else Color(.52,.49,.42,.73)
 var negro=Color(.13,.14,.13,.8)
 caja(p+n*.061,u,n,.29,.39,.102,metal.darkened(.13))
 caja(p+n*.121,u,n,.27,.363,.04,metal)
 # Cerradura, placa sin texto legible, junta de la tapa.
 caja(p+n*.145+u*.103,u,n,.022,.055,.018,negro)
 caja(p+n*.144+UP*.095,u,n,.065,.060,.013,Color(.58,.47,.12,.90))
 caja(p+n*.14-UP*.138,u,n,.19,.014,.013,negro.lightened(.11))
 anota("caja",p)
func cableado(p:Vector3,u:Vector3,n:Vector3,largo:float):
 var col=Color(.12,.12,.11,.73)
 var path=[p+n*.047,p+n*.047+UP*.32,p+n*.048+UP*.48,p+n*.050+UP*.53+u*.18,p+n*.046+UP*.53+u*largo,p+n*.026+UP*.53+u*largo]
 tubo(path,.018,u,col,5)
 for dx in [.23,largo*.67]:
  caja(p+UP*.53+u*float(dx)+n*.035,u,n,.040,.045,.047,Color(.29,.29,.26,.56))
 tubo([p+n*.061,p+n*.045-UP*.25,p+n*.015-UP*.28],.022,u,col.darkened(.10),5)
 anota("cableado",p)
func antena(p:Vector3,u:Vector3,n:Vector3,seed:float):
 # Mástil anclado al canto de cornisa. Ningún tejado transitable nuevo.
 var metal=Color(.43,.45,.43,.65)
 var oscuro=Color(.21,.23,.22,.52)
 var dir=(u*.82+n*(seed-.5)*.8).normalized()
 var lateral=dir.cross(UP)
 var base=p-n*.07-UP*.18
 var top=base+UP*(1.55+seed*.38)
 tubo([base,top],.026,u,metal,6)
 # Pie y abrazadera visibles ante la cornisa.
 caja(base+n*.046+UP*.065,u,n,.17,.19,.11,oscuro)
 var centro=top-UP*.20
 tubo([centro-dir*.55,centro+dir*.54],.017,UP,metal,5)
 for i in 5:
  var x=-.48+float(i)*.228
  var w=.31-.025*float(i)
  tubo([centro+dir*x-lateral*w,centro+dir*x+lateral*w],.011,UP,metal,4)
 var fin=centro-dir*.54
 tubo([fin+UP*.20-lateral*.31,fin+UP*.20+lateral*.31],.016,UP,oscuro,4)
 tubo([fin-UP*.16,fin+UP*.23],.014,u,oscuro,4)
 tubo([base+n*.025,base+n*.025+UP*.54,base+n*.025+UP*.80+u*.10,centro],.009,u,oscuro,4)
 anota("antena",p)
func fachada(a:Vector3,b:Vector3,h:float,skin:String,title:String):
 if not SKINS.has(skin) or h<6.2:return
 var w=a.distance_to(b)
 if w<6.2:return
 var u=a.direction_to(b)
 var n=u.cross(UP)
 var amount=maxi(1,roundi(w/10.))
 var span=w/amount
 for i in amount:
  var panel:int=SKINS[skin]
  if skin in ["tienda","comercio","galeria"] and i%2:panel=3 if panel!=3 else 2
  var origin=a+u*(float(i)*span)
  var p=origin+u*span*.5
  var s=absf(sin(p.x*.631+p.z*.217))
  # Huecos ciegos entre ventanas reales del atlas. Nunca frente a un toldo.
  if panel in [0,1,3] and span>=8.25 and h>=8.1 and s>.36:
   var fx=.653 if panel==0 or panel==3 else .333
   var fy=.58 if panel==0 else .60 if panel==1 else .61
   var at=origin+u*(fx*span)+UP*(fy*h)
   aire(at,u,n,s)
  # Acometidas bajas en la franja lateral de tiendas/viviendas sin rótulos.
  if panel in [0,1,3,6] and span>=7.0 and s>.51 and title=="":
   var fx=.065 if i>0 or amount==1 else .935
   var at=origin+u*(fx*span)+UP*1.40
   cuadro(at,u,n,s)
   # Evitar conducir hacia el paño acristalado: el cable busca el lado ciego.
   var direccion=-u if fx<.5 else u
   cableado(at+UP*.20,n,direccion,.31)
  if skin in ["casas","comercio","tienda","galeria","cafe"] and span>=8.0 and s>.67:
   var x=.21+.10*s
   antena(origin+u*(x*span)+UP*h,u,n,s)
