extends RefCounted
## Lo que se ve del Puente Romano. Lee las tablas de puente.gd y usa las mismas
## piezas que el Santuario; aquí sólo está lo suyo: ojos, tajamares y pretiles.
const Nivel=preload("res://noche/arcade/puente.gd")
const B=preload("res://noche/arcade/santuario_obra.gd")
const DIR="res://noche/arcade/santuario/"
const MIO="res://noche/arcade/puente/"
# Cuánto llena cada dibujo de su celda: ribera y objetos.
const MEDIDAS=[[.932,.984,.957,.609,.984,.984,.812,.596],[.516,.699,.967,.824,.652,.984]]
const UP=Vector3.UP
const O=Nivel.ORIGEN
const M=Nivel.MEDIO
const PASOS=14 # dovelas por arco
static func roja(k:=1.,capa:=B.SILLAR)->Color:return B.tinta(Color(1.10,1.02,1.12)*k if capa==B.SILLAR else Color(k,k,k),capa)
static func v(x:float,y:float,z:float)->Vector3:return Vector3(x+O.x,y,z)
static func montar(l)->Node3D:
 var raiz=Node3D.new();raiz.name="Puente"
 var calor=B.mapa_calor(l);raiz.set_meta("calor",calor);var teja=Color(.95,.68,.61)
 var piel={"losas":load(DIR+"losas.png"),"hierba":load(DIR+"hierba.png"),"tierra":load(MIO+"arena.webp"),"granito":load(DIR+"granito.png"),"calzada":load(MIO+"calzada.webp"),"orilla":load(B.ORILLA),"lava":Nivel.LAVA,"tinte":Color(1.,.86,.76),"grano_tierra":5.6}
 B.poner(raiz,"Relieve",B.relieve(l),B.material(preload("res://noche/arcade/santuario_suelo.gdshader"),calor,piel))
 # Dos carriles, cada uno con sus rodadas de carro.
 piel.carril=M;B.poner(raiz,"Tablero",calzada(),B.material(preload("res://noche/arcade/santuario_suelo.gdshader"),calor,piel))
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 puente(st);pretiles(st);ojos_de_buey(st);escombro(st,l);ponton(st);B.casas(st,l,1);B.penas(st,l,teja);B.banderines(st,l,TIRAS)
 var obra=B.material(preload("res://noche/arcade/santuario_obra.gdshader"),calor,{"lamina":preload("res://andujar/materiales/tejas.png"),"tablones":preload("res://andujar/materiales/tablones.png"),"sillares":load(MIO+"sillares.webp"),"zocalo":load(MIO+"zocalo.webp"),"granito":load(DIR+"granito.png"),"lava":Nivel.LAVA,"cauce":Nivel.CAUCE})
 B.poner(raiz,"Obra",st.commit(),obra);piedras(raiz,l,B.material(preload("res://noche/arcade/santuario_suelo.gdshader"),calor,piel),obra.duplicate())
 B.fachadas(raiz,l,calor,MIO+"casas.webp")
 B.farolas(raiz,l)
 raiz.add_child(B.monte(l,calor,{"monte":load(MIO+"arboles.webp"),"carretas":load(MIO+"objetos.webp"),"tibio":Vector3(1.42,1.02,.66)},MEDIDAS,false))
 return raiz
const TIRAS=[[Vector2(-56.5,-9),7.,Vector2(-48.6,-5.6),4.1],[Vector2(-48.6,-5.6),4.1,Vector2(-48.6,5.6),4.1],[Vector2(-48.6,5.6),4.1,Vector2(-56.5,9),7.],[Vector2(48,-5.6),4.1,Vector2(48,5.6),4.1],[Vector2(48,5.6),4.1,Vector2(56,10),7.],[Vector2(48,-5.6),4.1,Vector2(56,-9),7.]]
# Alto del intradós en x, dentro de un ojo: medio punto o rebajado según su flecha.
static func intrados(o:Array,x:float)->float:
 var a:float=(o[1]-o[0])*.5;var f:float=o[3];var r=(a*a+f*f)/(2.*f);var d=x-(o[0]+a)
 return o[2]+f-r+sqrt(maxf(0.,r*r-d*d))
static func corte(o:Array,i:int,n:=PASOS)->float:
 # Pasos por ángulo: más tupidos cerca de los arranques.
 return (o[0]+o[1])*.5-cos(PI*i/n)*(o[1]-o[0])*.5
# Trozos de puente arrancados que levitan: calzada por arriba, roca y brasa por debajo
# y cascotes alrededor. Cabecean unos centímetros, cada uno a su aire.
static func piedras(raiz:Node3D,l,suelo:ShaderMaterial,obra:ShaderMaterial):
 var rng=RandomNumberGenerator.new();rng.seed=1809
 var tapa=SurfaceTool.new();tapa.begin(Mesh.PRIMITIVE_TRIANGLES);var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for r in Nivel.PIEDRAS:
  var fase=Vector2(rng.randf(),0);tapa.set_uv2(fase);st.set_uv2(fase);tapa.set_color(Color(0,0,1))
  var c=v(r[0],r[3],r[1]);var n=11;var borde=[];var hueco:float=r[3]-l.cota(c.x,c.z);var hondo:float=clampf(hueco*.45,.7,1.35*float(r[2]))
  var giro=rng.randf()*TAU
  for k in n:borde.append(Vector2.from_angle(giro+TAU*k/n)*float(r[2])*rng.randf_range(.99,1.07))
  # Dos hiladas de sillares, junta encendida y la roca que se vino con ellos.
  var anillos=[[1.05,.02],[1.05,-.24],[1.,-.26],[.99,-.82],[.93,-.90],[.86,-.95-hondo*.22],[.55,-.95-hondo*.60],[.0,-.95-hondo]]
  for k in n:
   var a:Vector2=borde[k];var b:Vector2=borde[(k+1)%n]
   for q in [Vector2.ZERO,a,b]:tapa.set_normal(UP);tapa.add_vertex(c+Vector3(q.x,.01,q.y))
   for j in anillos.size()-1:
    var s:Array=anillos[j];var t:Array=anillos[j+1];var tono=rng.randf_range(.8,1.12)
    var col=roja([1.75,1.1,1.35][j]*tono) if j<3 else (B.tinta(Color(1.,.42,.12)*rng.randf_range(.75,1.1),B.BRASA) if j==3 else B.tinta(Color(1.7,1.35,1.2)*tono,9))
    B.plano(st,c+Vector3(a.x*s[0],s[1],a.y*s[0]),c+Vector3(b.x*s[0],s[1],b.y*s[0]),c+Vector3(b.x*t[0],t[1],b.y*t[0]),c+Vector3(a.x*t[0],t[1],a.y*t[0]),col)
   # Venas encendidas que bajan por la roca.
   if k%3==0:
    var o=c+Vector3(a.x*.90,-.92,a.y*.90);var f=c+Vector3(a.x*.57,-.95-hondo*.60,a.y*.57);B.viga(st,o,f,.06,B.tinta(Color(1.,.36,.08),B.BRASA))
  # Cascotes sueltos que la acompañan, por debajo del borde: no son suelo.
  for k in 5:
   var a=giro+k*TAU/5.+rng.randf()*.6;var d:float=r[2]*rng.randf_range(1.12,1.38);var y:float=r[3]-rng.randf_range(.7,1.2+hondo*.5);var g=rng.randf_range(.10,.26);st.set_uv2(Vector2(rng.randf(),0))
   B.bloque(st,Vector2(r[0]+cos(a)*d,r[1]+sin(a)*d),Vector2(g,g*.8),rng.randf()*PI,y,y+g*1.4,roja(rng.randf_range(.7,1.05)))
 suelo.set_shader_parameter("flota",.06);obra.set_shader_parameter("flota",.06)
 B.poner(raiz,"Piedras",tapa.commit(),suelo);B.poner(raiz,"PiedrasRoca",st.commit(),obra)
static func calzada()->ArrayMesh:
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var h:Rect2=Nivel.BOQUETE
 var x=-Nivel.LARGO-1.5
 while x<Nivel.LARGO+1.5:
  var b=x+1.
  if absf(x-h.position.x)<1. and x<h.position.x:b=h.position.x
  elif absf(x-h.end.x)<1. and x<h.end.x:b=h.end.x
  var roto=x>=h.position.x-.01 and b<=h.end.x+.01
  var hasta:float=h.position.y if roto else M
  st.set_color(Color(0,0,1))
  for q in [[x,-M],[b,-M],[x,hasta],[b,-M],[b,hasta],[x,hasta]]:st.set_normal(UP);st.add_vertex(v(q[0],Nivel.rasante(q[0])+.01,q[1]))
  x=b
 return st.commit()
static func puente(st):
 var pilas:Array=Nivel.pilas();var oscuro=roja(.80)
 for lado in [-1.,1.]:
  var z:float=lado*(M-.1)
  # Ojos: tímpano desde el arco hasta la rasante y, encima, el anillo de dovelas.
  for k in Nivel.OJOS.size():
   var o:Array=Nivel.OJOS[k];var hundido:bool=k==Nivel.HUNDIDO and lado>0.
   for i in PASOS:
    if hundido and i>2 and i<PASOS-2:continue
    var a=corte(o,i);var b=corte(o,i+1);var ya=intrados(o,a);var yb=intrados(o,b)
    B.plano(st,v(a,Nivel.rasante(a),z),v(b,Nivel.rasante(b),z),v(b,yb,z),v(a,ya,z),roja())
    # Dovela a dovela, alternando el tono, un dedo por fuera del paño.
    var c=Vector2((o[0]+o[1])*.5,o[2]+o[3]-(pow((o[1]-o[0])*.5,2.)+o[3]*o[3])/(2.*o[3]))
    var g=.95 if o[1]-o[0]<10. else 1.15;var ua=(Vector2(a,ya)-c).normalized()*g;var ub=(Vector2(b,yb)-c).normalized()*g;var zz=z+lado*.07
    B.plano(st,v(a+ua.x,minf(ya+ua.y,Nivel.rasante(a)-.1),zz),v(b+ub.x,minf(yb+ub.y,Nivel.rasante(b)-.1),zz),v(b,yb,zz),v(a,ya,zz),roja([1.28,.98][i%2]))
  # Pilas, con su arquillo de desagüe calado de lado a lado.
  for k in pilas.size():
   var a:float=pilas[k][0];var b:float=pilas[k][1];var m=(a+b)*.5
   var trozos=[[a,b,-1.,99.]]
   if k in Nivel.ARQUILLOS:trozos=[[a,m-.46,-1.,99.],[m+.46,b,-1.,99.],[m-.46,m+.46,-1.,5.9],[m-.46,m+.46,7.75,99.]]
   for t in trozos:
    var y1a=minf(t[3],Nivel.rasante(t[0]));var y1b=minf(t[3],Nivel.rasante(t[1]))
    B.plano(st,v(t[0],y1a,z),v(t[1],y1b,z),v(t[1],t[2],z),v(t[0],t[2],z),roja())
   # Zócalo de crecidas, más negro y un poco salido.
   B.plano(st,v(a-.05,3.7,z+lado*.12),v(b+.05,3.7,z+lado*.12),v(b+.05,-1.,z+lado*.12),v(a-.05,-1.,z+lado*.12),roja(1.,9))
   B.plano(st,v(a-.05,3.7,z+lado*.12),v(b+.05,3.7,z+lado*.12),v(b+.05,3.82,z),v(a-.05,3.82,z),roja(1.1))
  # Cornisa corrida bajo el pretil.
  var x=-Nivel.LARGO
  while x<Nivel.LARGO:
   var b=minf(x+4.,Nivel.LARGO)
   if not(lado>0. and b>Nivel.BOQUETE.position.x and x<Nivel.BOQUETE.end.x):
    var ya=Nivel.rasante(x);var yb=Nivel.rasante(b);var zf=lado*(M+.34)
    B.plano(st,v(x,ya+.02,zf),v(b,yb+.02,zf),v(b,yb-.26,zf),v(x,ya-.26,zf),roja(1.16));B.plano(st,v(x,ya-.26,zf),v(b,yb-.26,zf),v(b,yb-.42,z),v(x,ya-.42,z),roja(.7))
    B.plano(st,v(x,ya+.02,zf),v(b,yb+.02,zf),v(b,yb+.02,z),v(x,ya+.02,z),roja(1.2))
   x=b
 # Bóvedas por dentro y caras interiores de las pilas.
 var zc:float=M-.1
 for k in Nivel.OJOS.size():
  var o:Array=Nivel.OJOS[k];var fin:float=Nivel.BOQUETE.position.y if k==Nivel.HUNDIDO else zc
  for i in PASOS:
   var a=corte(o,i);var b=corte(o,i+1);var hasta=zc if k!=Nivel.HUNDIDO or i<=2 or i>=PASOS-2 else fin+.25*((i*5)%3)-.2
   B.plano(st,v(a,intrados(o,a),-zc),v(b,intrados(o,b),-zc),v(b,intrados(o,b),hasta),v(a,intrados(o,a),hasta),oscuro)
   # Rotura: relleno a la vista, a dientes.
   if k==Nivel.HUNDIDO and i>2 and i<PASOS-2:B.plano(st,v(a,Nivel.rasante(a),hasta),v(b,Nivel.rasante(b),hasta),v(b,intrados(o,b),hasta),v(a,intrados(o,a),hasta),B.tinta(Color(.90,.70,.62),B.GRANITO))
  if k==Nivel.HUNDIDO:
   for i in [3,PASOS-2]:
    var a=corte(o,i);B.plano(st,v(a,Nivel.rasante(a),fin-.4),v(a,Nivel.rasante(a),zc),v(a,intrados(o,a),zc),v(a,intrados(o,a),fin-.4),B.tinta(Color(.90,.70,.62),B.GRANITO))
  for x in [o[0],o[1]]:B.plano(st,v(x,o[2],-zc),v(x,o[2],zc),v(x,-1.,zc),v(x,-1.,-zc),oscuro)
 for k in Nivel.ARQUILLOS:
  var m:float=(pilas[k][0]+pilas[k][1])*.5
  for x in [m-.46,m+.46]:B.plano(st,v(x,7.75,-zc),v(x,7.75,zc),v(x,5.9,zc),v(x,5.9,-zc),roja(.6))
  for y in [5.9,7.75]:B.plano(st,v(m-.46,y,-zc),v(m+.46,y,-zc),v(m+.46,y,zc),v(m-.46,y,zc),roja(.9 if y<6. else .5))
  # Medio punto del arquillo.
  for lado in [-1.,1.]:
   var z:float=lado*(zc+.03);st.set_color(roja())
   for i in 6:
    for s in [-1.,1.]:
     var a0=PI*.5*i/6.;var a1=PI*.5*(i+1)/6.
     for q in [Vector2(.46,.46),Vector2(cos(a0),sin(a0))*.46,Vector2(cos(a1),sin(a1))*.46]:st.set_uv(Vector2(m+s*q.x,-7.3-q.y));st.add_vertex(v(m+s*q.x,7.3+q.y,z))
 for k in Nivel.TAJAMARES:tajamar(st,(pilas[k][0]+pilas[k][1])*.5,(pilas[k][1]-pilas[k][0])*.5)
# Aguas arriba, espolón en ángulo; aguas abajo, espalda de cuatro caras. Los dos con
# sombrerete en pendiente y la hierba que les crece encima.
static func tajamar(st,m:float,a:float):
 var y=6.;var z0:float=M-.1
 for lado in [-1.,1.]:
  var planta=[Vector2(-a,0),Vector2(0,a*1.02),Vector2(a,0)] if lado<0. else [Vector2(-a,0),Vector2(-a*.72,a*.62),Vector2(-a*.26,a*.92),Vector2(a*.26,a*.92),Vector2(a*.72,a*.62),Vector2(a,0)]
  for i in planta.size()-1:
   var p:Vector2=planta[i];var q:Vector2=planta[i+1];var w=1.05
   B.plano(st,v(m+p.x,y,lado*(z0+p.y)),v(m+q.x,y,lado*(z0+q.y)),v(m+q.x,3.8,lado*(z0+q.y)),v(m+p.x,3.8,lado*(z0+p.y)),roja(.96))
   B.plano(st,v(m+p.x*w,3.8,lado*(z0+p.y*w)),v(m+q.x*w,3.8,lado*(z0+q.y*w)),v(m+q.x*w,-1.,lado*(z0+q.y*w)),v(m+p.x*w,-1.,lado*(z0+p.y*w)),roja(1.,9))
   var e=1.1
   B.plano(st,v(m+p.x*e,y+.2,lado*(z0+p.y*e)),v(m+q.x*e,y+.2,lado*(z0+q.y*e)),v(m+q.x*e,y-.06,lado*(z0+q.y*e)),v(m+p.x*e,y-.06,lado*(z0+p.y*e)),roja(1.15))
   B.plano(st,v(m+p.x*.2,y+1.15,lado*z0),v(m+q.x*.2,y+1.15,lado*z0),v(m+q.x*e,y+.2,lado*(z0+q.y*e)),v(m+p.x*e,y+.2,lado*(z0+p.y*e)),B.tinta(Color(.60,.62,.38),B.GRANITO))
static func pretiles(st):
 for lado in [-1.,1.]:
  var x=-Nivel.LARGO;var k=0
  while x<Nivel.LARGO-.01:
   var b=minf(x+2.,Nivel.LARGO);var z:float=lado*(M+.02);k+=1
   if not Nivel.HUECOS.any(func(h):return h[0]==lado and b>h[1]+.05 and x<h[2]-.05):
    var y=Nivel.rasante((x+b)*.5);var mella:float=.0 if (k*7)%11 else .3
    B.bloque(st,Vector2((x+b)*.5,z),Vector2((b-x)*.5,.2),0.,y-.12,y+.84-mella,roja(1.04-.10*(k%3)))
    if mella==0.:B.bloque(st,Vector2((x+b)*.5,z),Vector2((b-x)*.5-.02,.27),0.,y+.84,y+1.,roja(1.22-.12*(k%2)))
   else:
    # Donde falta el pretil queda la primera hilada, a trozos.
    var y=Nivel.rasante((x+b)*.5)
    if not(lado>0. and b>Nivel.BOQUETE.position.x and x<Nivel.BOQUETE.end.x):B.bloque(st,Vector2(x+.35,z),Vector2(.32,.2),.2,y-.1,y+.22,roja(.95))
   x=b
 # Pilares en los estribos y dos poyos sobre la pila grande, como los de verdad.
 for q in [[-43.,-1.],[-43.,1.],[43.,-1.],[43.,1.]]:
  var y=Nivel.rasante(q[0]);B.bloque(st,Vector2(q[0],q[1]*(M+.05)),Vector2(.5,.5),0.,y-2.,y+1.9,roja(1.02));B.bloque(st,Vector2(q[0],q[1]*(M+.05)),Vector2(.62,.62),0.,y+1.9,y+2.1,roja(1.22))
  B.torno(st,v(q[0],y+2.1,q[1]*(M+.05)),[[.40,0],[.52,.24],[.40,.56],[0.,.74]],8,B.tinta(Color(1.1,.72,.6),B.GRANITO),1.)
 for lado in [-1.,1.]:
  for x in [8.,24.9]:var y=Nivel.rasante(x);B.bloque(st,Vector2(x,lado*(M+.18)),Vector2(.62,.42),0.,5.,y+1.28,roja(1.06),roja(1.24))
# Foco empotrado: aro de acero, junta negra y el cristal encendido.
static func ojos_de_buey(st):
 for q in Nivel.ojos_de_buey():
  var y:float=Nivel.rasante(q.x)
  for aro in [[.23,.018,B.tinta(Color("8d8a86"),B.LISO)],[.185,.022,B.tinta(Color("1a1512"),B.LISO)],[.16,.026,B.tinta(Color(1.,.55,.18),B.BRASA)],[.09,.030,B.tinta(Color(1.,.84,.50),B.BRASA)]]:
   st.set_color(aro[2]);st.set_uv(Vector2.ZERO)
   for i in 14:
    for k in [-1,i,i+1]:st.add_vertex(v(q.x,y+aro[1],q.y)+(Vector3.ZERO if k<0 else Vector3(cos(TAU*k/14.),0,sin(TAU*k/14.))*float(aro[0])))
# Lo que se vino abajo: sillares del arco hundido repartidos por la rampa.
static func escombro(st,l):
 var rng=RandomNumberGenerator.new();rng.seed=14
 for i in 74:
  var z=rng.randf_range(1.6,25.);var x=.5+rng.randf_range(-1.,1.)*(2.4+rng.randf()*2.6);var h:float=l.cota(x+O.x,z);var q=Vector2(rng.randf_range(.22,.62),rng.randf_range(.2,.42))
  var camino=absf(x-.5)<2.5;var sale=.10 if camino else rng.randf_range(.2,.55)
  B.bloque(st,Vector2(x,z),q,rng.randf()*PI,h-.6,h+sale,roja(rng.randf_range(.72,1.16)))
 for i in 22:
  # Y a los lados del vado y del azud, cantos grandes.
  var c=[[-22.5,-14.],[-22.5,16.],[18.,28.]][i%3];var x:float=c[0]+rng.randf_range(-6.,6.)*(1.4 if i%3==2 else .7);var z:float=c[1]+(2.5 if i%2 else -2.5)+rng.randf_range(-.5,.5);var h:float=l.cota(x+O.x,z)
  B.bloque(st,Vector2(x,z),Vector2(rng.randf_range(.3,.7),rng.randf_range(.3,.6)),rng.randf()*PI,h-.8,maxf(h,Nivel.LAVA)+rng.randf_range(.1,.35),B.tinta(Color(.9,.8,.72)*rng.randf_range(.8,1.1),B.GRANITO))
static func ponton(st):
 var r:Rect2=Nivel.PONTON;var y:float=Nivel.PONTON_ALTO;var x=r.position.x;var k=0
 while x<r.end.x-.2:
  B.bloque(st,Vector2(x+.29,r.get_center().y+.08*((k*3)%3-1)),Vector2(.27,r.size.y*.5),0.,y-.12,y,B.tinta(Color(1.,.9,.78)*(.8+.1*(k%3)),B.MADERA));x+=.6;k+=1
 for z in [r.position.y+.4,r.end.y-.4]:B.bloque(st,Vector2(r.get_center().x,z),Vector2(r.size.x*.5,.12),0.,y-.38,y-.12,B.tinta(Color("8a6848"),B.MADERA))
 # Pies derechos, una cuerda y barcazas donde apoya.
 for i in 5:
  var px:float=r.position.x+.3+i*(r.size.x-.6)/4.
  for z in [r.position.y-.08,r.end.y+.08]:
   B.bloque(st,Vector2(px,z),Vector2(.13,.13),.2*i,-.4,y+1.-.15*((i*3)%2),B.tinta(Color("7a5a40"),B.MADERA))
   if i<4 and not(i==2 and z>r.position.y):
    var q:float=px+(r.size.x-.6)/4.;var ant=v(px,y+.8,z)
    for j in range(1,6):var p=v(lerpf(px,q,j/5.),y+.8-sin(PI*j/5.)*.28,z);B.viga(st,ant,p,.03,B.tinta(Color("4a3826"),B.LISO));ant=p
