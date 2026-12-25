@tool
extends RefCounted

const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
const SKINS={"casas":0,"comercio":1,"galeria":2,"tienda":3,"colegio":4,"convento":5,"central":6,"cafe":7,"aulas":0,"asilo":0}
var l
var c
var toldos=preload("res://noche/toldos.gd").new()
var galeria=preload("res://noche/soportales.gd").new()
var drenajes=preload("res://noche/canalones.gd").new()
var relieve=preload("res://noche/balcones_3d.gd").new()
var servicios=preload("res://noche/detalles_servicios.gd").new()
var pavimentos_detalle=preload("res://noche/detalles_pavimento.gd").new()
var alcorques=preload("res://noche/alcorques.gd").new()
var senales=preload("res://noche/senales_trafico.gd").new()
var papeles=preload("res://noche/ambiente/papeles_viento.gd").new()
var charcos=preload("res://noche/charcos.gd").new()
var portales=preload("res://noche/detalles_portales.gd").new()

func point(e,n):
 return l.v(l.pt(e,n))

func build(level,town):
 l=level
 c=town
 c.atlas["centro"]=preload("res://andujar/atlas/centro.png")
 c.cam.far=156.
 lighting()
 toldos.preparar(c)
 galeria.preparar(c,l)
 drenajes.preparar(c,l)
 relieve.preparar(c,l)
 servicios.preparar(c,l)
 portales.preparar(c,l)
 pavimentos_detalle.preparar(c,l)
 l.pavimentos.clear()
 ground()
 for edge in l.edges:
  facade(edge[0],edge[1],edge[2],edge[3],edge[4])
  drenajes.fachada(edge[0],edge[1],edge[2],edge[3],edge[4])
  servicios.fachada(edge[0],edge[1],edge[2],edge[3],edge[4])
  portales.fachada(edge[0],edge[1],edge[2],edge[3],edge[4])
 arch()
 l.servicios_fachada=servicios.recuento.duplicate()
 l.aceras.construir(c)
 l.detalles_pavimento=pavimentos_detalle.construir()
 l.posiciones_pavimento=pavimentos_detalle.detalles.duplicate()
 alcorques.preparar(c,l)
 l.alcorques_urbanos=alcorques.construir()
 l.posiciones_alcorques=alcorques.posiciones.duplicate()
 senales.preparar(c,l,toldos.huellas)
 l.senales_trafico=senales.construir()
 l.posiciones_senales=senales.posiciones.duplicate()
 l.papeles_viento=papeles.construir(c,l)
 l.posiciones_papeles=papeles.posiciones.duplicate()
 charcos.preparar(c,l)
 l.charcos_localizados=charcos.construir()
 l.posiciones_charcos=charcos.posiciones.duplicate()
 l.detalles_portales=portales.recuento.duplicate()
 l.posiciones_portales=portales.detalles.duplicate()
 l.posiciones_servicios=servicios.detalles.duplicate()

func lighting():
 var im=Image.create(768,768,false,Image.FORMAT_RG8)
 for f in l.fires:heat(im,f[0],f[1]*1.55/1.66,1.)
 l.sin_farolas=im.duplicate() # base inmutable: sólo fuego natural
 # Luz indirecta sin crear un foco por bombilla.
 if l.patrol_car and l.patrol_car.is_inside_tree():
  var scene=l.patrol_car.get_parent()
  for span in scene.get_node("Centro/Tendidos").get_children():
   if span.adorno:heat(im,span.global_position,3.8,span.encendido*.23)
  for car in scene.get_tree().get_nodes_in_group("vehiculo_centro"):
   if scene.is_ancestor_of(car) and car.has_node("Barrera/Limite"):
    var faros=car.get_node_or_null("Modelo/Faros")
    if not faros:continue
    for faro in faros.get_children():
     if not faro.get_meta("frontal",false) or faro.get_meta("potencia",1.)<=0.:continue
     var direccion:Vector3=faro.global_basis.z.normalized()
     var p:Vector3=faro.global_position+direccion*1.5
     heat(im,p,1.9,.42*float(faro.get_meta("potencia",1.)))
 for row in [[476,434],[509,640],[540,610],[488,498],[502,521],[490,451],[497,462],[567,582],[553,495]]:
  heat(im,l.place(row),7.2,.53)
 heat(im,Vector3(2,0,84),4.,.42)
 for s in l.soportales:
  for p in s.lamparas:heat(im,p,2.7,.32)
 for pos in l.lamps:heat(im,pos,4.2,.48)
 c.heat=ImageTexture.create_from_image(im)

static func heat(im,p,r,power):
 var bounds=Rect2i(Vector2i.ZERO,im.get_size())
 var width=ceili(r*2.)
 for x in range(-width,width+1):
  for z in range(-width,width+1):
   var at=Vector2i(roundi(p.x)+60+x,roundi(p.z)+256+z)
   if not bounds.has_point(at):continue
   var val=power*exp(-float(x*x+z*z)/(r*r))
   if val>im.get_pixelv(at).r:im.set_pixelv(at,Color(val,.5+.48*sin(p.x*3.1),0))

func paving(tex,p,u,w,d,h,tint="ffffff",unit=3.):
 l.pavimentos.append([p,u,w*.5,d*.5,h])
 c.horizontal(tex,p+UP*h,w,d,atan2(u.z,u.x),Rect2(0,0,w/unit,d/unit),Color(tint))

func ground():
 # Distinct pavement fields on the axis of each square.
 for x in range(-64,105,24):
  for z in range(-104,121,24):
   if not l.arcade_isla:
    paving("adoquin",Vector3(x+12,0,z+12),Vector3.RIGHT,24,24,-.02,"c6b8ad",4.)
    continue
   # En Arcade la ciudad es una isla: el enlosado no asoma más allá de las casas.
   l.pavimentos.append([Vector3(x+12,0,z+12),Vector3.RIGHT,12.,12.,-.02])
   for i in 9:
    var losa=Vector3(x+4+8*(i%3),-.02,z+4+8*(i/3))
    var pie=PackedVector2Array([l.xy(losa)+Vector2(-4,-4),l.xy(losa)+Vector2(4,-4),l.xy(losa)+Vector2(4,4),l.xy(losa)+Vector2(-4,4)])
    if not Geometry2D.intersect_polygons(pie,l.rings[0]).is_empty():c.horizontal("adoquin",losa,8,8,0.,Rect2(0,0,2,2),Color("c6b8ad"))
 var u=Vector3(1,0,.165).normalized()
 var n=u.cross(UP)
 var plaza=point(479,463)
 paving("marmol",plaza,u,45.,58.,.0,"ded3c5",4.)
 for sign_ in [-1,1]:
  for j in range(-2,3):
   var t=plaza+u*sign_*8.8+n*j*9.5
   paving("baldosa",t,u,11.8,8.35,.012,"b8a799",3.)
   for i in [-1,1]:
    paving("marmol",t+u*i*5.7,u,.17,8.2,.018,"82594a")
  var pad=point(476.9,439)+u*sign_*9.
  paving("adoquin",pad,u,6.6,4.7,.023,"584b48")
 var centre=point(508.2,524.)
 u=Vector3(.8,0,-.6)
 n=u.cross(UP)
 paving("marmol",centre,u,61.,38.,.002,"ddd1bd",3.7)
 for i in range(-5,6):
  paving("marmol",centre+u*i*4.4,u,.23,37.,.013,"975947")
 for j in range(-3,4):
  paving("marmol",centre+n*j*4.4,u,51.,.22,.014,"9b6551")
 paving("marmol",centre,n,4.,35.,.019,"f5ddbd")
 for row in [[500,536,7,9],[511,545,9,7],[492,525,6,6],[516,517,7,10],[522,529,7,8],[511,505,6,7]]:
  var x=l.place(row)
  var dir=u if row[1]>490 else Vector3(.94,0,.342)
  paving("baldosa",x,dir,row[2],row[3],.026,"385d23",2.5)
  for i in row[2]:
   for j in row[3]:
    var slab=x+dir*(i-(row[2]-1)*.5)+dir.cross(UP)*(j-(row[3]-1)*.5)
    paving("marmol",slab,dir,.64,.65,.031,"afa886")
 # North garden. Leave a walk between the beds and the tower.
 var axis=Vector3(1,0,.12).normalized()
 for x in [-9.,2.,13.]:
  var bed=Vector3(x,0,84.+x*.12)
  paving("marmol",bed,axis,8.,6.,.026,"bcae85")
  paving("baldosa",bed,axis,7.56,5.56,.032,"42602e",1.3)
  paving("marmol",bed,axis,2.4,6.,.036,"baab92")
 # Pedestrian paving continues through the bends along Ollerías.
 var i=0
 for line in l.road:
  if line[0] not in ["OLLERÍAS","HOYO","TRUCO","VALENCIANA","ARCO DE CORREOS"]:continue
  var a=l.v(line[1])
  var b=l.v(line[2])
  var dir=a.direction_to(b)
  var w=6.5 if line[0]=="OLLERÍAS" else 4.7
  var texture="marmol" if line[0] in ["OLLERÍAS","ARCO DE CORREOS"] else "asfalto"
  paving(texture,(a+b)*.5,dir,a.distance_to(b)+.7,w,l.aceras.CALZADA if texture=="asfalto" else .004+i*.001,"c9bfad")
  if texture!="asfalto":
   for sign_ in [-1,1]:
    paving("marmol",(a+b)*.5+dir.cross(UP)*sign_*(w*.5-.24),dir,a.distance_to(b),.14,.033+i*.001,"94867a")
  i+=1

func facade(a,b,h,skin,title):
 var u=a.direction_to(b)
 var n=u.cross(UP)
 var mid=(a+b)*.5
 var w=a.distance_to(b)
 if skin=="colegio" and title=="CAPITÁN CORTÉS":
  for s in l.soportales:
   if s.a.is_equal_approx(a):
    galeria.construir(s,h)
    var cantidad=maxi(1,roundi(w/10.))
    var ancho=w/cantidad
    for i in cantidad:relieve.panel(a+u*(i+.5)*ancho,u,n,ancho,h,4)
    paving("baldosa",mid-n*s.depth*.5,u,w,s.depth,.038,"c1b6a6",1.4)
    plaque(mid+n*.18+UP*(l.SOPORTAL_ALTURA+.33),u,n,title)
    return
 match skin:
  "paso","correos":return
  "corte":
   barrier(mid,u,n,w,title)
   return
  "palacio":
   if l.has_roof:
    # Keep the original atlas aligned, leaving a gap only at the scaffold.
    var cut=1.-l.Roof.HEIGHT/h
    c.wall("palacio",mid,u,w,l.Roof.HEIGHT,Rect2(0,cut,1,1.-cut))
    for span in [[-w*.5,l.Roof.LEFT],[l.Roof.LADDER,w*.5]]:
     var width=span[1]-span[0]
     var base=mid-u*(span[0]+span[1])*.5+UP*l.Roof.HEIGHT
     c.wall("palacio",base,u,width,h-l.Roof.HEIGHT,Rect2(.5-span[1]/w,0,width/w,cut),Color.WHITE,true)
   else:
    c.wall("palacio",mid,u,w,h,FULL)
   for j in [-1,1]:
    c.wall("sillar",mid+u*j*w*.493+n*.09,u,.53,h*.83,FULL)
   return
  "san_miguel":
   var foot=a+u*(w*.305)
   c.wall("san_miguel",(foot+b)*.5,u,w*.695,h,Rect2(.305,0,.695,1))
   var back=a-n*9.3
   for edge in l.edges:
    if edge[3]=="torre" and edge[1].is_equal_approx(a):back=edge[0]
   campanario([a,foot,foot+back-a,back],h)
   return
  "torre":return
  "capilla":
   c.wall("capilla",mid,u,w,h,FULL)
   return
  "sillar","piedra":
   c.wall("sillar",mid,u,w,h,FULL,Color("bc9576"))
   for i in maxi(1,roundi(w/4.)):
    c.wall("caliza",a+u*i*4.+n*.06,u,.41,h,FULL,Color("b38762"))
  _:
   var id=SKINS[skin]
   var amount=maxi(1,roundi(w/10.))
   var span=w/amount
   for i in amount:
    var panel=id
    if skin in ["tienda","comercio","galeria"] and i%2:panel=3 if id!=3 else 2
    var p=a+u*(i+.5)*span
    var ink=Color("f7e9dc") if i%2==0 else Color("deccbb")
    var uv=Rect2((panel%4)*.25+.001,(panel/4)*.5+.002,.248,.496)
    c.wall("centro",p,u,span+.006,h,uv,ink)
    toldos.panel(p,u,n,span,h,panel,ink,i,amount,title=="EL BUEN AROMA")
    relieve.panel(p,u,n,span,h,panel)
    c.wall("caliza",p+UP*(h-.32)+n*.06,u,span,.34,FULL,Color("c9b091"))
    if skin=="colegio":
     for offset in [-1.,0.,1.]:
      var post=p+n*.095+u*offset*span/3.-u*span/6.
      c.wall("caliza",post,u,.32,3.6,FULL,Color("bc9874"))
      c.wall("caliza",post+UP*2.8,u,.6,.28,FULL)
 if title!="":
  var placa=mid+n*.15+UP*3.18
  if title=="EL BUEN AROMA" and skin=="cafe":
   # Friso de pared por encima del borde superior de los cristales.
   var borde_cristal=h*(1.-396./512.)
   placa=mid+n*.085+UP*(borde_cristal+.12+4.0*428./1359.*.5)
  plaque(placa,u,n,title)

func plaque(p,u,n,title):
 # El rótulo original de la cafetería se sustituye únicamente en su punto.
 # Se conserva el identificador de mapa EL BUEN AROMA.
 if title=="EL BUEN AROMA":
  var sign:=MeshInstance3D.new()
  sign.name="RotuloDulceAroma"
  var tabla:=QuadMesh.new()
  tabla.size=Vector2(4.0,4.0*428./1359.)
  var mat:=ShaderMaterial.new()
  mat.shader=preload("res://noche/rotulo_cafe.gdshader")
  mat.set_shader_parameter("rotulo",load("res://noche/atrezzo/Calle/RotuloDulceAroma.jpg"))
  mat.set_shader_parameter("heat",c.heat)
  mat.set_shader_parameter("noche_cine",1.)
  tabla.material=mat
  sign.mesh=tabla
  sign.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  sign.visibility_range_end=44.
  sign.position=p+n*.035
  sign.basis=Basis(u,UP,n)
  c.add_child(sign)
  return
 var width=clampf(title.length()*.33+1.1,2.7,7.5)
 var color=Color("124587") if title=="BBVA" else Color("33212a")
 c.wall("caliza",p-UP*.52,u,width+.14,1.03,FULL,Color("d8b576"))
 c.wall("",p-UP*.46+n*.025,u,width,.92,Rect2(),color)
 var label=Label3D.new()
 label.text=title
 label.font_size=42
 label.pixel_size=.011
 label.modulate=Color("fff0c3")
 label.outline_size=5
 label.position=p+n*.047
 label.basis=Basis(u,UP,n)
 label.visibility_range_end=44.
 c.add_child(label)

func barrier(p,u,n,w,title):
 # Physical ends are distinct from the original frontages beyond each cut.
 var rear=p-n*11.
 c.wall("centro",rear,u,w+5.,12.,Rect2(.001,.002,.248,.496),Color("86776e"))
 for sign_ in [-1,1]:
  c.wall("centro",p+u*sign_*w*.5-n*5.55,n,11.1,12.,Rect2(.251,.002,.248,.496),Color("a99d88"))
 c.wall("ladrillo",p,u,w,1.03,FULL,Color("887c75"))
 for j in ceili(w/.22):
  var post=p+u*(j*.22-w*.5)
  c.wall("",post,u,.054,3.07,Rect2(),Color("272638"))
 for y in [1.,2.52,2.86]:
  c.wall("",p+UP*y+n*.036,u,w,.11,Rect2(),Color("503734"))
 for i in floori(w/.6):
  c.wall("",p+UP*.72+u*((i+.5)*.6-w*.5)+n*.041,u,.6,.18,Rect2(),Color("ecb54c") if i%2 else Color("241625"))
 plaque(p+UP*2.04+n*.1,u,n,title)

func arch():
 var passages=l.edges.filter(func(e):return e[3]=="paso")
 var a=passages[0][1]
 var b=passages[1][0]
 var rear_a=passages[0][0]
 var rear_b=passages[1][1]
 var centre=(a+b)*.5
 var rear=(rear_a+rear_b)*.5
 var u=a.direction_to(b)
 var width=a.distance_to(b)
 var span=width/.195
 var h=span*.344
 for end in [centre,rear]:
  c.wall("correos",end,u,span,h,FULL)
 for j in 2:
  var ta=a if j==0 else b
  var tb=rear_a if j==0 else rear_b
  c.wall("sillar",(ta+tb)*.5,ta.direction_to(tb),ta.distance_to(tb),h*.26,FULL,Color("c49579"))
  var outer=u*(span-width)*.5*(-1 if j==0 else 1)
  c.wall("centro",(ta+tb)*.5+outer,ta.direction_to(tb),ta.distance_to(tb),h*.82,Rect2(.001,.002,.248,.496))
 for j in 20:
  var x=u*cos(j*PI/20.)+UP*sin(j*PI/20.)
  var y=u*cos((j+1)*PI/20.)+UP*sin((j+1)*PI/20.)
  var start=x*width*.5+UP*h*.24
  var stop=y*width*.5+UP*h*.24
  c.quad("sillar",centre+start,centre+stop,rear+stop,rear+start,FULL,Color("ceb392"))

# Closed stepped courses share vertices even when the perimeter is edited.
func campanario(base,h):
 c.material["san_miguel"].set_shader_parameter("arenisca",true)
 c.atlas["bronce"]=preload("res://andujar/atlas/objetos_centro.png")
 var center=(base[0]+base[2])*.5
 var prev=base
 var low=0.
 for row in [[.535,1.,.026,.466,.254,.53],[.557,1.04,.034,.446,.238,.016],[.711,.88,.043,.295,.222,.145],[.73,.93,.045,.276,.218,.014],[.838,.76,.061,.167,.2,.102],[.855,.82,.057,.147,.206,.014]]:
  var top=[]
  for p in base:top.append(center+(p-center)*row[1]+UP*h*row[0])
  for i in 4:
   var j=(i+1)%4
   var rise=UP*(row[0]-low)*h
   var x=top[i]-rise
   var y=top[j]-rise
   if low>0.:c.quad("sillar",prev[i],prev[j],y,x,FULL,Color("be8666"))
   c.quad("san_miguel",top[i],top[j],y,x,Rect2(row[2],row[3],row[4],row[5]),Color("ffdfce"))
   if row[0] in [.711,.838]:
    var dir=x.direction_to(y)
    var normal=dir.cross(UP)
    var size=1.96 if row[0]==.711 else 1.55
    for t in [.29,.71]:
     c.wall("bronce",x.lerp(y,t)+normal*.08+rise*.23,dir,size*.79,size,Rect2(51./1774,448./887,341./1774,432./887))
  prev=top
  low=row[0]
 var apex=center+UP*h*.978
 for i in 4:
  c.quad("san_miguel",apex,apex,prev[(i+1)%4],prev[i],Rect2(.135,.076,.05,.058),Color("bc7658"))
 for dir in [Vector3.RIGHT,Vector3.BACK]:
  c.wall("",apex,dir,.13,1.38,FULL,Color("c68a53"))
  c.wall("",apex+UP*.84,dir,.94,.13,FULL,Color("c68a53"))
