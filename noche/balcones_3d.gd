@tool
extends RefCounted
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const PIEDRA=Color("a8957d")
const FORJA=Color("292925")
const VERDE=Color("3d4d40")
const TERRACOTA=Color("875537")
var c
var nivel
var stats={"balcones":0,"marcos":0,"miradores":0,"macetas":0}
func preparar(ciudad,level):
 c=ciudad;nivel=level
 stats={"balcones":0,"marcos":0,"miradores":0,"macetas":0}
 nivel.relieve_fachadas=stats
 # Un único material para piedra, forja, madera y vegetación. La máscara
 # alfa de vértice codifica la clase superficial; no se usa transparencia.
 var m=ShaderMaterial.new()
 m.shader=preload("res://noche/balcones_3d.gdshader")
 m.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 m.set_shader_parameter("atlas",ciudad.atlas["centro"])
 m.set_shader_parameter("heat",ciudad.heat)
 m.set_shader_parameter("noche_cine",1.)
 ciudad.material["balcon_relieve"]=m
 # El mirador usa el propio atlas en la cara delantera real; no se borra
 # la textura de esta malla, sólo la que quedaba en el muro.
 var mirador=ciudad.facade_material("centro")
 mirador.set_shader_parameter("relieve_arq",false)
 ciudad.material["mirador_3d"]=mirador
func cara(tipo:String,a:Vector3,b:Vector3,d:Vector3,e:Vector3,uv:Rect2,col:Color):
 var i=["balcon_piedra","balcon_forja","balcon_madera","balcon_hoja"].find(tipo)
 var tinta=Color(col.r,col.g,col.b,1.-float(i)/3.)
 c.quad("balcon_relieve",a,b,d,e,uv,tinta)
func at(p:Vector3,u:Vector3,n:Vector3,span:float,h:float,x:float,y:float,depth:float=0.)->Vector3:
 return p+u*((x/384.-.5)*span)+UP*(h*(1.-y/512.))+n*depth
func box(typ:String,p:Vector3,u:Vector3,n:Vector3,w:float,h:float,d:float,col:Color):
 if w<.002 or h<.002 or d<.002:return
 var x=u*w*.5;var y=UP*h*.5;var z=n*d*.5
 var a=p-x-y-z;var b=p+x-y-z;var f=p+x-y+z;var d0=p-x-y+z
 var t=y*2.
 cara(typ,a,b,b+t,a+t,FULL,col);cara(typ,b,f,f+t,b+t,FULL,col)
 cara(typ,f,d0,d0+t,f+t,FULL,col);cara(typ,d0,a,a+t,d0+t,FULL,col)
 cara(typ,a+t,b+t,f+t,d0+t,FULL,col)
 cara(typ,d0,f,b,a,FULL,col.darkened(.16))
func barra(a:Vector3,b:Vector3,r:float,col:Color,ref:Vector3):
 var d=a.direction_to(b)
 if d.length_squared()<.001:return
 var x=(ref-d*ref.dot(d)).normalized()
 if x.length_squared()<.01:x=d.cross(UP).normalized()
 if x.length_squared()<.01:x=d.cross(Vector3.RIGHT).normalized()
 var y=d.cross(x).normalized()
 var ps=[(x+y)*r,(x-y)*r,(-x-y)*r,(-x+y)*r]
 for i in 4:
  var j=(i+1)%4
  cara("balcon_forja",a+ps[i],a+ps[j],b+ps[j],b+ps[i],FULL,col)
func marco(p:Vector3,u:Vector3,n:Vector3,w:float,h:float,x0:float,x1:float,y0:float,y1:float,moderno:bool=false):
 var a=at(p,u,n,w,h,x0,y0,.045)
 var b=at(p,u,n,w,h,x1,y1,.045)
 var ancho=(x1-x0)*w/384.
 var alto=(y1-y0)*h/512.
 if ancho<.25 or alto<.35:return
 var gr=clampf(ancho*.075,.065,.125)
 var color=Color("666462") if moderno else PIEDRA
 var typ="balcon_madera" if moderno else "balcon_piedra"
 var mid=(a+b)*.5
 for side in [-1.,1.]:
  box(typ,mid+u*side*(ancho*.5+gr*.23),u,n,gr,alto,.075 if moderno else .105,color)
 box(typ,mid+UP*(alto*.5+gr*.22),u,n,ancho+gr*1.65,gr*1.10,.10 if moderno else .145,color.lightened(.045))
 box(typ,mid-UP*(alto*.5),u,n,ancho+gr*1.65,gr*.7,.13,color.darkened(.06))
 stats.marcos+=1
func barandilla(a:Vector3,b:Vector3,u:Vector3,n:Vector3,alto:float,col:Color,ornate:bool):
 var width=a.distance_to(b)
 var count=maxi(3,roundi(width/.21))
 barra(a+UP*.055,b+UP*.055,.016,col,n)
 barra(a+UP*alto,b+UP*alto,.025,col.lightened(.07),n)
 for i in range(count+1):
  var at0=a.lerp(b,float(i)/count)
  barra(at0+UP*.06,at0+UP*alto,.019 if i==0 or i==count else .010,col,n)
 # Detalle de rombos de forja en módulos separados, nunca un patrón pegado.
 if ornate:
  var repeats=maxi(1,floori(width/.77))
  for j in repeats:
   var mid=a.lerp(b,(float(j)+.5)/repeats)
   var dir=a.direction_to(b)
   var dx=minf(width/float(repeats)*.25,.18)
   var y=alto*.48
   var r0=mid-dir*dx+UP*y
   var r1=mid+UP*(y+alto*.21)
   var r2=mid+dir*dx+UP*y
   var r3=mid+UP*(y-alto*.21)
   for pair in [[r0,r1],[r1,r2],[r2,r3],[r3,r0]]:
    barra(pair[0],pair[1],.010,col,n)
func jardinera(p:Vector3,u:Vector3,n:Vector3,seed:float):
 box("balcon_madera",p+UP*.095,u,n,.35,.19,.24,TERRACOTA)
 for i in 3:
  var mid=p+u*(float(i)-1.)*.105+UP*(.24+.03*sin(seed+i*3.))
  var s=.11
  # Hojas fijas cruzadas, sin billboards que sigan al jugador.
  cara("balcon_hoja",mid-u*s,mid+n*.11,mid+u*s,mid-u*s,FULL,Color("3c5832"))
  cara("balcon_hoja",mid-n*s,mid+UP*.14,mid+n*s,mid-n*s,FULL,Color("536a39"))
  box("balcon_hoja",mid+UP*.075,u,n,.072,.077,.069,Color("9e292d"))
 stats.macetas+=1
func balcon(p:Vector3,u:Vector3,n:Vector3,w:float,h:float,x0:float,x1:float,y_top:float,y_base:float,ornate:bool,plantas:bool):
 var left=at(p,u,n,w,h,x0,y_base,.06)
 var right=at(p,u,n,w,h,x1,y_base,.06)
 var width=left.distance_to(right)
 if width<.65:return
 var depth=clampf(width*.30,.47,.77)
 var alto=clampf((y_base-y_top)*h/512.,.76,1.15)
 var mid=(left+right)*.5
 var slab=.115
 box("balcon_piedra",mid+n*depth*.5-UP*slab*.5,u,n,width+.13,slab,depth+.13,PIEDRA)
 box("balcon_piedra",mid+n*(depth+.032)-UP*.029,u,n,width+.16,.063,.071,PIEDRA.lightened(.08))
 # Ménsulas sólidas pequeñas por debajo del vuelo.
 var supports=maxi(2,roundi(width/1.5))
 for i in supports:
  var center=left.lerp(right,(float(i)+.5)/supports)
  var a=center-u*.10-UP*.10;var b=center+u*.10-UP*.10
  var a2=a+n*(depth*.72);var b2=b+n*(depth*.72)
  var low_a=a-UP*.165;var low_b=b-UP*.165
  cara("balcon_piedra",a,a2,low_a,low_a,FULL,PIEDRA)
  cara("balcon_piedra",b,low_b,b2,b2,FULL,PIEDRA)
  cara("balcon_piedra",a2,b2,low_b,low_a,FULL,PIEDRA.darkened(.12))
 var a=left+n*(depth-.015);var b=right+n*(depth-.015)
 barandilla(a,b,u,n,alto,FORJA,ornate)
 barandilla(left,a,n,u,alto,FORJA,false)
 barandilla(b,right,n,u,alto,FORJA,false)
 if plantas:
  jardinera(a+u*.19-n*.16,u,n,p.x)
  if width>1.3:jardinera(b-u*.19-n*.16,u,n,p.z)
 stats.balcones+=1
func mirador(p:Vector3,u:Vector3,n:Vector3,w:float,h:float):
 var a=at(p,u,n,w,h,118.,310.,.03)
 var b=at(p,u,n,w,h,271.,310.,.03)
 var top=at(p,u,n,w,h,118.,27.,.03)
 var deep=.58
 var uv=Rect2((1152.+118.)/1536.,(512.+27.)/1024.,153./1536.,283./1024.)
 c.quad("mirador_3d",top+n*deep,top+(b-a)+n*deep,b+n*deep,a+n*deep,uv,Color.WHITE)
 # Laterales acristalados, muestreo de dos columnas reales del mirador.
 var side_uv=Rect2((1152.+128.)/1536.,(512.+49.)/1024.,40./1536.,257./1024.)
 c.quad("mirador_3d",top,top+n*deep,a+n*deep,a,side_uv,Color("c5c6b8"))
 c.quad("mirador_3d",top+(b-a)+n*deep,top+(b-a),b,b+n*deep,side_uv,Color("c5c6b8"))
 var width=a.distance_to(b)
 box("balcon_madera",(a+b)*.5+n*deep*.5-UP*.10,u,n,width+.12,.19,deep+.08,VERDE)
 box("balcon_madera",(top+top+b-a)*.5+n*deep*.5+UP*.06,u,n,width+.16,.20,deep+.12,VERDE)
 for frac in [0.,.333,.667,1.]:
  var x=a.lerp(b,frac)+n*(deep+.025)
  box("balcon_madera",x+UP*(top.y-a.y)*.5,u,n,.073,top.y-a.y,.072,VERDE)
 for y in [150.,285.]:
  var p0=at(p,u,n,w,h,118.,y,deep+.025)
  box("balcon_madera",p0+u*width*.5,u,n,width+.09,.08,.105,VERDE)
 stats.miradores+=1
func panel(p:Vector3,u:Vector3,n:Vector3,w:float,h:float,skin:int):
 if w<2.8 or h<4.2:return
 var xs=[34.,149.,266.]
 var windows=[44.,160.,275.]
 match skin:
  0:
   for row in [[33.,143.,95.,141.],[165.,276.,231.,278.]]:
    for j in 3:
     marco(p,u,n,w,h,windows[j],windows[j]+61.,row[0],row[1])
     balcon(p,u,n,w,h,xs[j],xs[j]+84.,row[2],row[3],true,true)
  1:
   for row in [[18.,110.,70.,107.],[130.,225.,184.,221.],[246.,345.,301.,340.]]:
    for j in 3:
     marco(p,u,n,w,h,windows[j],windows[j]+61.,row[0],row[1])
     balcon(p,u,n,w,h,xs[j]+5.,xs[j]+86.,row[2],row[3],true,false)
  2:
   for row in [[39.,108.,74.,108.],[153.,222.,188.,222.],[267.,337.,303.,337.]]:
    for j in 3:marco(p,u,n,w,h,windows[j]+9.,windows[j]+83.,row[0],row[1],true)
    balcon(p,u,n,w,h,25.,356.,row[2],row[3],false,false)
  3:
   for row in [[28.,116.,77.,116.],[140.,229.,190.,229.],[255.,344.,305.,344.]]:
    for j in 3:
     marco(p,u,n,w,h,windows[j]+1.,windows[j]+67.,row[0],row[1])
     balcon(p,u,n,w,h,xs[j]-1.,xs[j]+91.,row[2],row[3],true,false)
  4:
   for row in [[42.,146.],[165.,272.]]:
    for j in 3:marco(p,u,n,w,h,windows[j],windows[j]+66.,row[0],row[1])
   balcon(p,u,n,w,h,20.,365.,265.,305.,true,false)
  6:
   # Oficinas: marcos estructurales corridos, sin inventar balcones.
   for row in [[56.,123.],[182.,250.],[311.,363.]]:
    marco(p,u,n,w,h,18.,368.,row[0],row[1],true)
    for i in 11:
     var x=at(p,u,n,w,h,19.+float(i)*34.8,(row[0]+row[1])*.5,.087)
     box("balcon_madera",x,u,n,.036,(row[1]-row[0])*h/512.,.045,Color("68665e"))
  7:
   for row in [[53.,162.,126.,161.],[190.,295.,262.,298.]]:
    for xy in [[17.,102.,40.,96.],[281.,369.,304.,358.]]:
     marco(p,u,n,w,h,xy[2],xy[3],row[0],row[1])
     balcon(p,u,n,w,h,xy[0],xy[1],row[2],row[3],true,false)
   mirador(p,u,n,w,h)
