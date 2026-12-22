@tool
extends RefCounted
# Portales de vivienda cerrados: relieve sobre el panel residencial real del atlas.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const METAL=Color(.42,.42,.39,.69)
const NEGRO=Color(.10,.12,.12,.8)
const BRONCE=Color(.45,.32,.18,.62)
const MADERA=Color(.29,.16,.10,.82)
var c
var nivel
var recuento:Dictionary={}
var detalles:Array=[]
func preparar(ciudad,level):
 c=ciudad
 nivel=level
 recuento={"portales":0,"telefonillos":0,"buzones":0,"numeros":0}
 detalles.clear()
 var m=ShaderMaterial.new()
 m.shader=preload("res://noche/detalles_servicios.gdshader")
 m.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 m.set_shader_parameter("heat",c.heat)
 m.set_shader_parameter("noche_cine",1.)
 c.material["portal_herreria"]=m
 # El mismo material que el muro, sin recalcular el relieve de sus balcones.
 # Mantener textura, patina y luz de las puertas ya presentes.
 var puerta=c.facade_material("centro")
 puerta.set_shader_parameter("residencial",false)
 c.material["portal_madera"]=puerta
func q(a:Vector3,b:Vector3,d:Vector3,e:Vector3,col:Color):
 c.quad("portal_herreria",a,b,d,e,FULL,col)
func caja(p:Vector3,u:Vector3,n:Vector3,w:float,h:float,depth:float,col:Color):
 var x=u*w*.5
 var y=UP*h*.5
 var z=n*depth*.5
 var a=p-x-z-y
 var b=p+x-z-y
 var d=p-x+z-y
 var f=p+x+z-y
 q(d,f,f+y*2.,d+y*2.,col)
 q(a,d,d+y*2.,a+y*2.,col.darkened(.13))
 q(b,f,f+y*2.,b+y*2.,col.darkened(.13))
 q(a+y*2.,b+y*2.,f+y*2.,d+y*2.,col.lightened(.09))
 q(a,b,f,d,col.darkened(.20))
func arco(p:Vector3,u:Vector3,n:Vector3,r:float,grosor:float,col:Color):
 # Tirador de forja en una anilla facetada.
 for i in 12:
  var a=TAU*float(i)/12.
  var b=TAU*float(i+1)/12.
  var dr=u*cos(a)+UP*sin(a)
  var ds=u*cos(b)+UP*sin(b)
  var d0=p+dr*r
  var d1=p+ds*r
  q(d0,d1,p+ds*(r-grosor),p+dr*(r-grosor),col)
  q(d0,d1,d1-n*.013,d0-n*.013,col.darkened(.1))
func anota(tipo:String,p:Vector3):
 recuento[tipo]+=1
 detalles.append({"tipo":tipo,"p":p})
func at(a:Vector3,u:Vector3,n:Vector3,w:float,h:float,px:float,py:float,depth:float=0.)->Vector3:
 # Mismo recorte exacto de arquitectura.gd: .001,.002,.248,.496.
 return a+u*w*((px/1536.-.001)/.248)+UP*h*(1.-(py/1024.-.002)/.496)+n*depth
func cara_puerta(a:Vector3,u:Vector3,n:Vector3,w:float,h:float,x0:float,x1:float,y0:float,y1:float,tinta:Color):
 var tl=at(a,u,n,w,h,x0,y0,.045)
 var tr=at(a,u,n,w,h,x1,y0,.045)
 var br=at(a,u,n,w,h,x1,y1,.045)
 var bl=at(a,u,n,w,h,x0,y1,.045)
 var uv=Rect2(x0/1536.,y0/1024.,(x1-x0)/1536.,(y1-y0)/1024.)
 c.quad("portal_madera",tl,tr,br,bl,uv,tinta)
 q(tl-n*.045,tl,bl,bl-n*.045,MADERA)
 q(tr-n*.045,tr,br,br-n*.045,MADERA)
 q(tl-n*.045,tr-n*.045,tr,tl,MADERA)
 q(bl-n*.045,br-n*.045,br,bl,MADERA)
func puerta(a:Vector3,u:Vector3,n:Vector3,w:float,h:float,tinta:Color,s:float):
 # Cada hoja conserva exactamente la talla original; junta y cerrajería separadas.
 cara_puerta(a,u,n,w,h,149.,191.,352.,505.,tinta)
 cara_puerta(a,u,n,w,h,193.,235.,352.,505.,tinta)
 var p=at(a,u,n,w,h,192.,429.)
 var alto=h*153./(1024.*.496)
 caja(p+n*.033,u,n,.027,alto,.065,NEGRO)
 for x in [171.,213.]:
  var pos=at(a,u,n,w,h,float(x),423.,.064)
  caja(pos+UP*.039,u,n,.075,.10,.018,BRONCE.darkened(.12))
  arco(pos+n*.015,u,n,.049,.015,BRONCE)
  caja(pos+UP*.010+n*.014,u,n,.029,.030,.024,BRONCE)
 var cerradura=at(a,u,n,w,h,185.,445.,.062)
 caja(cerradura,u,n,.057,.086,.016,BRONCE)
 caja(cerradura+n*.012,u,n,.009,.025,.010,NEGRO)
 var umbral=at(a,u,n,w,h,192.,505.,.053)
 var ancho=w*86./(1536.*.248)
 caja(umbral,u,n,ancho+.08,.055,.16,Color(.55,.48,.37,.70))
 anota("portales",p)
 if s>.40 and w>=6.5:
  # Ranura de correo antigua en una banda de madera de la hoja; no buzón
  # exento que invada la acera, ni etiqueta identificable.
  var mail=at(a,u,n,w,h,213.,453.,.064)
  caja(mail,u,n,.30,.080,.035,BRONCE)
  caja(mail+n*.022,u,n,.247,.023,.014,NEGRO)
  caja(mail+n*.030+UP*.016,u,n,.252,.013,.012,BRONCE.lightened(.18))
  anota("buzones",mail)
func telefonillo(p:Vector3,u:Vector3,n:Vector3,s:float):
 var col=METAL if s>.48 else Color(.60,.54,.42,.86)
 caja(p+n*.035,u,n,.15,.25,.056,col.darkened(.21))
 caja(p+n*.068,u,n,.138,.235,.029,col)
 for j in 4:
  caja(p+n*.088+UP*(.045+float(j)*.016),u,n,.096,.008,.007,NEGRO)
 for i in 3:
  var y=-.035-float(i)*.029
  caja(p+UP*y+u*.036+n*.088,u,n,.023,.020,.013,METAL.lightened(.14))
  caja(p+UP*y-u*.025+n*.085,u,n,.060,.013,.008,Color(.57,.53,.42,.65))
 anota("telefonillos",p)
func numero(p:Vector3,u:Vector3,n:Vector3,s:float):
 # Numeración ambientada y ficticia, no un registro catastral: motivo cerámico.
 var digitos=["abcdef","bc","abged","abgcd","fgbc","afgcd","afgecd","abc","abcdefg","abfgcd"]
 var digit=clampi(1+floori(s*9.),1,9)
 caja(p+n*.023,u,n,.14,.18,.033,Color(.58,.52,.45,.82))
 caja(p+n*.044,u,n,.118,.158,.014,Color(.72,.68,.56,.87))
 var x=.033
 var y=.054
 var grosor=.013
 var segmentos={"a":[0.,y,x*2.,grosor],"g":[0.,0.,x*2.,grosor],"d":[0.,-y,x*2.,grosor],"f":[-x,y*.5,grosor,y],"b":[x,y*.5,grosor,y],"e":[-x,-y*.5,grosor,y],"c":[x,-y*.5,grosor,y]}
 for seg in digitos[digit]:
  var d=segmentos[seg]
  caja(p+n*.057+u*d[0]+UP*d[1],u,n,d[2],d[3],.008,Color(.13,.21,.31,.89))
 anota("numeros",p)
func fachada(a:Vector3,b:Vector3,h:float,skin:String,title:String):
 # El panel 0 es el único de viviendas con una puerta de madera sin escaparate.
 # No usar el mismo panel en aulas/asilo; no intervenir edificios rotulados.
 if skin!="casas" or title!="" or h<6.2:return
 var w=a.distance_to(b)
 var amount=maxi(1,roundi(w/10.))
 var span=w/amount
 if span<6.2:return
 var u=a.direction_to(b)
 var n=u.cross(UP)
 for i in amount:
  var origin=a+u*(span*float(i))
  var s=absf(sin(origin.x*.741+origin.z*.219))
  var tinta=Color("f7e9dc") if i%2==0 else Color("deccbb")
  puerta(origin,u,n,span,h,tinta,s)
  # Jambas del portal a ambos lados: entre puerta y ventanas; elegir sólo un
  # lado de muro ciego y sobre el zócalo, nunca sobre los cristales de las ventanas.
  var px=269. if s>.52 else 112.
  var pos=at(origin,u,n,span,h,px,424.)
  pos.y=clampf(pos.y,1.24,1.58)
  if s>.22:
   telefonillo(pos,u,n,s)
   if s>.34:numero(pos+UP*.34,u,n,s)
