extends RefCounted
# Tejados del Arcade: salen de los contornos y alturas de las fachadas, no de una
# maqueta aparte. Cada edificio lleva la cubierta que le toca: teja a dos o más
# aguas con sus aleros y cumbreras, azotea con pretil en los bloques modernos y la
# del Ayuntamiento tras su balaustrada. Y todo se recorre: tablas sobre las calles,
# rampas entre alturas y propulsores desde la acera. La Historia no crea este módulo.
const Monumentos=preload("res://noche/monumentos.gd")
const UP=Vector3.UP
const FONDO=13. # fondo de un edificio cuyo contorno sólo da la fachada
const PENDIENTE=.36
const CUMBRE=6.6 # lo más que sube un faldón, medido en planta desde su alero
const ALERO=.45
const BORDILLO=.2 # tope invisible del alero: andando no te caes, saltando sí
const PASO=.42 # escalón que se sube sin saltar
const PRETIL=.8 # la fachada sube esto por encima del suelo de una azotea
const BALAUSTRE=.95
const PLANAS=["galeria","central","piedra"]
const VUELO=26. # hasta dónde siguen las calles cortadas, fuera del mapa
const CELDA=8.
const PIE=.34
const GRAVEDAD=21.5
const SALTO=1.2 # desnivel que se salva de un brinco
const TABLA=.62 # medio ancho
const LUZ=13.5 # calle más ancha que cruza una tabla
const MAX_TABLAS=16
const MAX_SUBIDAS=9
const RED=3. # separación de la malla de caminos
const TINTAS=[Color("ffffff"),Color("e9d8cf"),Color("fff0dc"),Color("e0cfc6"),Color("f4e4d4"),Color("ead0c0")]
enum {TEJA,PLANA,PALACIO}
# Capas de andujar/materiales/tejas.png y, detrás, lo que no lleva lámina.
enum {ROJA,VIEJA,RASILLA,CAL,MADERA,LISO}
# "ejes" son los aleros: punto y normal hacia dentro. La cubierta es, en cada sitio,
# el faldón más bajo de todos; sin ejes es una azotea llana.
var lista:Array=[] # {"pol","caja","tri","h","cima","ejes","tipo","capa","tinta",…}
var celdas:={}
var bordes:Array=[] # {"a","b","i","o","calle","y0","y1","z0","z1","alero"}
var chimeneas:Array=[]
var casetones:Array=[]
var linderos:={} # pareja de cubiertas -> metros que se pasan andando y de un salto
var tablas:Array=[] # {"p":[Vector3…],"caja","de","a"}
var subidas:Array=[] # {"p","v","vy","meta"}
var nodos:Dictionary={} # id de la red -> componente
var arriba:Array[Vector3]=[]
var nivel
static func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
static func v(p:Vector2,h:float)->Vector3:return Vector3(p.x,h,p.y)

func preparar(l):
 nivel=l
 for x in [lista,celdas,bordes,chimeneas,casetones,tablas,subidas,nodos,arriba,linderos]:x.clear()
 var calles:Array=[l.rings[0]]
 for e in l.edges:
  if e[3]!="corte":continue
  # Las calles cortadas siguen más allá de la barrera: ahí no hay tejado.
  var a=xy(e[0]);var b=xy(e[1]);var u=(b-a).normalized();var fuera=Vector2(u.y,-u.x)
  calles.append(PackedVector2Array([a,b,b+fuera*VUELO,a+fuera*VUELO]))
 var torre=huella_torre(l)
 if not torre.is_empty():calles.append(torre)
 arco(l)
 # Las manzanas interiores son su propio contorno.
 for j in range(1,l.rings.size()):
  var alto=INF;var plana=false
  for e in l.edges:
   if l.rings[j].has(xy(e[0])) and l.rings[j].has(xy(e[1])):alto=minf(alto,e[2]);plana=plana or e[3] in PLANAS
  sumar(l.rings[j],[],lista.size(),{"h":alto-(PRETIL if plana else 0.),"tipo":PLANA if plana else TEJA})
 var n:int=l.rings[0].size()
 for i in n:
  var e=l.edges[i]
  if e[3] in ["corte","torre","paso"]:continue
  var a=xy(e[0]);var b=xy(e[1])
  var pa=esquina(l,i,(i+n-1)%n,a);var pb=esquina(l,i,(i+1)%n,b)
  if e[3]=="palacio":
   # La trasera sigue la azotea que ya tenía el Ayuntamiento, que no es paralela.
   var o=fuera_de(e);pa=a+o*l.Roof.rear((l.Roof.FRAME.inverse()*e[0]).x);pb=b+o*l.Roof.rear((l.Roof.FRAME.inverse()*e[1]).x)
  var tipo:int=PALACIO if e[3]=="palacio" else PLANA if e[3] in PLANAS else TEJA
  var alto:float=Monumentos.cota(l,e)
  sumar(PackedVector2Array([a,b,pb,pa]),calles,i,{"h":alto-(PRETIL if tipo==PLANA else 0.),"tipo":tipo,"frente":[a,b],"trasera":[pb,pa],"noble":e[3] in ["capilla","san_miguel","correos"],"humo":not e[3] in ["capilla","san_miguel"]})
 # Al fondo de cada calle cortada hay una casa: que también tenga tejado.
 for e in l.edges:
  if e[3]!="corte":continue
  var o=fuera_de(e);var a=xy(e[0])+o*11.;var b=xy(e[1])+o*11.;var u=(b-a).normalized()*2.5
  sumar(PackedVector2Array([a-u,b+u,b+u+o*9.,a-u+o*9.]),[l.rings[0]]+([torre] if not torre.is_empty() else []),lista.size(),{"h":Monumentos.CORTE,"tipo":TEJA,"frente":[a-u,b+u],"trasera":[b+u+o*9.,a-u+o*9.],"pintada":true})
 for i in lista.size():
  var r:Rect2=lista[i].caja
  for x in range(floori(r.position.x/CELDA),floori(r.end.x/CELDA)+1):
   for z in range(floori(r.position.y/CELDA),floori(r.end.y/CELDA)+1):
    var k=Vector2i(x,z)
    if not celdas.has(k):celdas[k]=[]
    celdas[k].append(i)
 for i in lista.size():
  if lista[i].tipo==TEJA:faldones(i)
 rematar(l)
 l.tejados=self
 for o in Monumentos.estorbos(l):l.index_wall(xy(o[0]),xy(o[0]),o[1],o[2])
 tender(l)
 colocar_casetones(l)
 colocar_chimeneas(l)
 tejer(l)

# Vértice trasero compartido por dos fachadas contiguas; en un corte, recto.
func esquina(l,i:int,j:int,p:Vector2)->Vector2:
 var o=fuera_de(l.edges[i])
 if l.edges[j][3] in ["corte","paso"]:return p+o*FONDO
 var m=(o+fuera_de(l.edges[j]))
 if m.length()<.35:return p+o*FONDO
 m=m.normalized()
 return p+m*minf(FONDO/maxf(.3,m.dot(o)),FONDO*1.7)
static func fuera_de(e)->Vector2:
 var u=(xy(e[1])-xy(e[0])).normalized()
 return Vector2(u.y,-u.x)
static func huella_torre(l)->PackedVector2Array:
 for e in l.edges:
  if e[3]!="san_miguel":continue
  var a=xy(e[0]);var pie=a.lerp(xy(e[1]),Monumentos.TORRE);var atras=Vector2.ZERO
  for t in l.edges:
   if t[3]=="torre" and t[1].is_equal_approx(e[0]):atras=xy(t[0])-a
  if atras!=Vector2.ZERO:return PackedVector2Array([a,pie,pie+atras,a+atras])
 return PackedVector2Array()
# Sobre el Arco de Correos se cruza de un lado a otro: es el cuerpo alto de los tres.
func arco(l):
 var d=Monumentos.correos(l)
 if d.is_empty():return
 var i=xy(d.u)*d.izquierda;var j=xy(d.u)*d.derecha
 sumar(PackedVector2Array([xy(d.ra)-i,xy(d.a)-i,xy(d.b)+j,xy(d.rb)+j]),[],0,{"h":d.cuerpo,"tipo":TEJA,"noble":true,"base":d.cuerpo-2.})

func sumar(pol:PackedVector2Array,quitar:Array,semilla:int,datos:Dictionary):
 var trozos:Array=[pol]
 for corte in quitar+lista.map(func(t):return t.pol):
  var sig:Array=[]
  for t in trozos:
   for r in Geometry2D.clip_polygons(t,corte):
    if not Geometry2D.is_polygon_clockwise(r) or trozos.size()==1:sig.append(r)
  trozos=sig
 for t in trozos:
  var tri=Geometry2D.triangulate_polygon(t)
  if tri.is_empty():continue
  var area=0.;var caja=Rect2(t[0],Vector2.ZERO)
  for i in t.size():area+=t[i].cross(t[(i+1)%t.size()])*.5;caja=caja.expand(t[i])
  if absf(area)<3.:continue
  var vieja:bool=datos.tipo==TEJA and semilla%4==3 and not datos.get("noble",false)
  lista.append({"pol":t,"caja":caja,"h":float(datos.h),"cima":float(datos.h),"ejes":[],"tri":tri,"tipo":datos.tipo,
   "capa":VIEJA if vieja else ROJA if datos.tipo==TEJA else RASILLA,"tinta":TINTAS[posmod(semilla*5+2,TINTAS.size())],
   "alero":.16 if datos.get("noble",false) else ALERO,"base":float(datos.get("base",-INF)),"humo":datos.get("humo",true),"pintada":datos.get("pintada",false),"frente":datos.get("frente",[]),"trasera":datos.get("trasera",[])})

func en(q:Vector2)->int:
 for i in celdas.get(Vector2i((q/CELDA).floor()),[]):
  if lista[i].caja.has_point(q) and Geometry2D.is_point_in_polygon(q,lista[i].pol):return i
 return -1
# Altura de la cubierta i en ese punto.
func suelo(i:int,q:Vector2)->float:
 var t:Dictionary=lista[i];var ejes:Array=t.ejes
 if ejes.is_empty():return t.h
 var d:float=CUMBRE
 for r:Array in ejes:
  var x:float=(q-r[0]).dot(r[1])
  if x<d:d=x
 return t.h+maxf(d,0.)*PENDIENTE
# Lado de fuera de una arista, sin suponer el sentido del contorno.
static func afuera(pol:PackedVector2Array,a:Vector2,b:Vector2)->Vector2:
 var n=Vector2((b-a).y,-(b-a).x).normalized()
 return -n if Geometry2D.is_point_in_polygon((a+b)*.5+n*.03,pol) else n

# Hay alero donde la cubierta da a la calle, al vacío o a la trasera de su casa. En
# las medianeras no: ahí la cumbrera sigue o queda un hastial.
func faldones(i:int):
 var t=lista[i];var ejes:Array=[]
 for k in t.pol.size():
  var a:Vector2=t.pol[k];var b:Vector2=t.pol[(k+1)%t.pol.size()]
  if a.distance_to(b)<.6:continue
  var n=afuera(t.pol,a,b);var libre=0
  for f in [.1,.3,.5,.7,.9]:
   if en(a.lerp(b,f)+n*.15)<0:libre+=1
  if libre<3 and not sobre_recta(a,b,t.trasera) and not sobre_recta(a,b,t.frente):continue
  if ejes.any(func(r):return r[1].dot(-n)>.985 and absf((a-r[0]).dot(r[1]))<.3):continue
  # Un alero que deja parte del edificio detrás no es de esta cubierta.
  var fondo=0.
  for q in t.pol:fondo=minf(fondo,(q-a).dot(-n))
  if fondo<-.6:continue
  ejes.append([a,-n])
 t.ejes=ejes
 var cima=0.
 for q in t.pol:cima=maxf(cima,suelo(i,q))
 for f in facetas(i):
  for q in f.pol:cima=maxf(cima,suelo(i,q))
 t.cima=cima
static func sobre_recta(a:Vector2,b:Vector2,r:Array)->bool:
 if r.is_empty():return false
 return a.distance_to(Geometry2D.get_closest_point_to_segment_uncapped(a,r[0],r[1]))<.12 and b.distance_to(Geometry2D.get_closest_point_to_segment_uncapped(b,r[0],r[1]))<.12
# Los faldones exactos: cada eje, donde es el más bajo. El último, la meseta.
func facetas(i:int)->Array:
 var t=lista[i];var ejes:Array=t.ejes;var salida:Array=[]
 for k in range(ejes.size()+1):
  var trozos:Array=[t.pol]
  for j in range(ejes.size()+1):
   if j==k:continue
   # d_j-d_k>=0, con la meseta como un plano a CUMBRE metros.
   var g:Vector2=(ejes[j][1] if j<ejes.size() else Vector2.ZERO)-(ejes[k][1] if k<ejes.size() else Vector2.ZERO)
   var c:float=(-ejes[j][0].dot(ejes[j][1]) if j<ejes.size() else CUMBRE)-(-ejes[k][0].dot(ejes[k][1]) if k<ejes.size() else CUMBRE)
   if g.length()<1e-4:
    if c<0.:trozos.clear()
    continue
   var u=g.normalized();var o=-u*c/g.length();var w=Vector2(-u.y,u.x)*400.
   # El recorte se centra en la pieza para no perder precisión.
   o+=Vector2(-u.y,u.x)*(t.caja.get_center()-o).dot(Vector2(-u.y,u.x))
   var medio=PackedVector2Array([o-w,o+w,o+w+u*400.,o-w+u*400.]);var sig:Array=[]
   for z in trozos:sig.append_array(Geometry2D.intersect_polygons(z,medio))
   trozos=sig
  for z in trozos:
   if z.size()>2:salida.append({"pol":z,"k":k if k<ejes.size() else -1})
 return salida
# Hacia dónde mira la cubierta en ese punto.
func normal_en(p:Vector3)->Vector3:
 var q=xy(p);var i=en(q)
 if i<0 or tabla_en(p)>-INF:return UP
 var d=CUMBRE;var n=Vector2.ZERO
 for r in lista[i].ejes:
  var x:float=(q-r[0]).dot(r[1])
  if x<d:d=x;n=r[1]
 return Vector3(-n.x*PENDIENTE,1.,-n.y*PENDIENTE).normalized()

# Puntos de la arista donde la cubierta i cambia de faldón.
func quiebros(i:int,a:Vector2,b:Vector2,cortes:Array):
 var ejes:Array=lista[i].ejes
 for j in ejes.size()+1:
  for k in j:
   var g:Vector2=(ejes[j][1] if j<ejes.size() else Vector2.ZERO)-ejes[k][1]
   var c:float=(-ejes[j][0].dot(ejes[j][1]) if j<ejes.size() else CUMBRE)+ejes[k][0].dot(ejes[k][1])
   var m:float=g.dot(b-a)
   if absf(m)<1e-5:continue
   var s:float=-(g.dot(a)+c)/m
   if s>.001 and s<.999:cortes.append(s)
# Cada canto se parte según lo que tenga al otro lado: calle, vacío u otro tejado.
func rematar(l):
 for i in lista.size():
  var t=lista[i]
  for k in t.pol.size():
   var a:Vector2=t.pol[k];var b:Vector2=t.pol[(k+1)%t.pol.size()]
   var largo=a.distance_to(b)
   if largo<.02:continue
   var lado=afuera(t.pol,a,b)*.12
   var cortes:Array=[0.,1.];var pasos=maxi(1,ceili(largo/.75))
   for s in range(1,pasos):cortes.append(float(s)/pasos)
   quiebros(i,a,b,cortes)
   var franja=Rect2(a,Vector2.ZERO).expand(b).grow(.3)
   for j in lista.size():
    if j!=i and lista[j].caja.intersects(franja):quiebros(j,a,b,cortes)
   cortes.sort()
   var tramo:Array=[] # [s0,s1,vecino,calle,y0,y1,z0,z1]
   var s0=0.
   for s1 in cortes:
    if (s1-s0)*largo<.02 and s1<1.:continue
    if s1<=s0:continue
    var p=a.lerp(b,s0);var q=a.lerp(b,s1);var m=(p+q)*.5+lado;var o=en(m);var calle:bool=o<0 and l.inside(m)
    var fila=[s0,s1,o,calle,suelo(i,p),suelo(i,q),suelo(o,p) if o>=0 else 0.,suelo(o,q) if o>=0 else 0.]
    s0=s1
    if o>=0:
     var clave=Vector2i(mini(i,o),maxi(i,o));var salto=absf((fila[4]+fila[5]-fila[6]-fila[7])*.5)
     linderos[clave]=linderos.get(clave,Vector2.ZERO)+Vector2(p.distance_to(q) if salto<PASO else 0.,p.distance_to(q) if salto<SALTO else 0.)
    if not tramo.is_empty() and tramo[2]==o and tramo[3]==calle and recto(tramo,fila,4) and recto(tramo,fila,6):
     tramo[1]=fila[1];tramo[5]=fila[5];tramo[7]=fila[7]
     continue
    if not tramo.is_empty():canto(a.lerp(b,tramo[0]),a.lerp(b,tramo[1]),i,tramo)
    tramo=fila
   if not tramo.is_empty():canto(a.lerp(b,tramo[0]),a.lerp(b,tramo[1]),i,tramo)
 # Las fachadas dejan de ser muros infinitos: acaban en su cornisa.
 for e in l.edges:
  if e[3] in ["corte","torre","paso"]:continue
  for x in range(floori(minf(e[0].x,e[1].x)/8.),floori(maxf(e[0].x,e[1].x)/8.)+1):
   for z in range(floori(minf(e[0].z,e[1].z)/8.),floori(maxf(e[0].z,e[1].z)/8.)+1):
    for w in l.cells.get(Vector2i(x,z),[]):
     if w[4]==null and w[2]==0. and w[0]==xy(e[0]) and w[1]==xy(e[1]):w[3]=Monumentos.cota(l,e)-(.05 if e[3] not in PLANAS else 0.)
static func recto(a:Array,b:Array,k:int)->bool:
 return absf((a[k+1]-a[k])/(a[1]-a[0])-(b[k+1]-b[k])/(b[1]-b[0]))*(b[1]-a[0])<.02 and absf(a[k+1]-b[k])<.01
func canto(a:Vector2,b:Vector2,i:int,f:Array):
 var t=lista[i];var y0:float=f[4];var y1:float=f[5];var z0:float=f[6];var z1:float=f[7]
 if a.distance_to(b)<.05:return
 if f[2]>=0:
  if (y0-z0)*(y1-z1)<-1e-4:
   # Las dos cubiertas se cruzan: cada una remata su parte.
   var s:float=(y0-z0)/((y0-z0)-(y1-z1));var m=a.lerp(b,s);var y=lerpf(y0,y1,s)
   canto(a,m,i,[0.,1.,f[2],false,y0,y,z0,y]);canto(m,b,i,[0.,1.,f[2],false,y,y1,y,z1]);return
  if maxf(y0-z0,y1-z1)<.02:return
 var llano:bool=t.tipo!=TEJA
 bordes.append({"a":a,"b":b,"i":i,"o":f[2],"calle":f[3],"y0":y0,"y1":y1,"z0":z0,"z1":z1,"alero":f[2]<0 and not llano and maxf(y0,y1)<t.h+.05})
 if f[2]<0 and not f[3]:
  # Por fuera del mapa no se cae nadie: ese borde no se salta.
  nivel.index_wall(a,b,0.,100.,null,t.base);return
 var largo=a.distance_to(b);var piezas:int=1 if llano or absf(y1-y0)<.02 else ceili(largo/1.5)
 for k in piezas:
  var p=float(k)/piezas;var q=float(k+1)/piezas;var ya=lerpf(y0,y1,p);var yb=lerpf(y0,y1,q)
  if f[3]:
   nivel.index_wall(a.lerp(b,p),a.lerp(b,q),0.,maxf(ya,yb)+(PRETIL if t.tipo==PLANA else BALAUSTRE if t.tipo==PALACIO else BORDILLO),null,t.base)
  elif maxf(ya-lerpf(z0,z1,p),yb-lerpf(z0,z1,q))>PASO:
   nivel.index_wall(a.lerp(b,p),a.lerp(b,q),0.,minf(ya,yb)-(.05 if absf(ya-yb)<.02 else .25),null,t.base)

# Caja de escalera de las azoteas: rompe la losa y da dónde cubrirse.
func colocar_casetones(l):
 var rng=RandomNumberGenerator.new();rng.seed=1912
 for i in lista.size():
  var t=lista[i]
  if t.tipo!=PLANA:continue
  var faltan=clampi(int(t.caja.get_area()/260.),1,3)
  var giro:float=(xy(l.edges[0][1])-xy(l.edges[0][0])).angle() if t.frente.is_empty() else (t.frente[1]-t.frente[0]).angle()
  for k in 60:
   if faltan<=0:break
   var q=t.caja.position+Vector2(rng.randf(),rng.randf())*t.caja.size
   if en(q)!=i or not hueco(q,i,2.7) or cerca_de_tabla(q,3.4) or casetones.any(func(c):return c.q.distance_to(q)<9.):continue
   casetones.append({"q":q,"h":t.h,"alto":2.35,"giro":giro,"antena":rng.randf()<.7});faltan-=1
 for c in casetones:l.index_wall(c.q,c.q,1.42,c.h+c.alto)
func colocar_chimeneas(l):
 var rng=RandomNumberGenerator.new();rng.seed=1808
 for i in lista.size():
  var t=lista[i]
  if t.tipo==PALACIO or not t.humo:continue
  var cuantas=clampi(int(t.caja.get_area()/110.),1,4)
  for k in cuantas*6:
   if cuantas<=0:break
   var q=t.caja.position+Vector2(rng.randf(),rng.randf())*t.caja.size
   if en(q)!=i or chimeneas.any(func(c):return c.q.distance_to(q)<5.) or not hueco(q,i,1.7) or cerca_de_tabla(q,2.6):continue
   var giro:float=rng.randf()*TAU if t.ejes.is_empty() else t.ejes[0][1].angle()
   chimeneas.append({"q":q,"h":suelo(i,q),"alto":rng.randf_range(1.1,1.7),"giro":giro});cuantas-=1
 for c in chimeneas:l.index_wall(c.q,c.q,.42,c.h+c.alto)

# --- Tablas, rampas y propulsores ---------------------------------------------
func apuntar(puntos:Array,de:int,a:int):
 var caja=Rect2(xy(puntos[0]),Vector2.ZERO)
 for p in puntos:caja=caja.expand(xy(p))
 tablas.append({"p":puntos,"caja":caja.grow(1.),"de":de,"a":a})
# Lo que sube una tabla para salvar el borde: el alero, el pretil o la balaustrada.
func labio(i:int)->float:return [.5,PRETIL+.07,1.32][lista[i].tipo]
# De dentro afuera, el arranque de una tabla en el borde q que mira hacia n.
func cabo(i:int,q:Vector2,n:Vector2)->Array:
 var y:float=lista[i].h+labio(i);var fin=v(q+n*.4,y)
 if lista[i].tipo==TEJA:return [v(q-n*1.32,y),fin]
 return [v(q-n*(.55+labio(i)/.47),lista[i].h),v(q-n*.55,y),fin]
func tender(l):
 var hechas:={}
 # Rampas: del tejado bajo al alto contiguo, una por pareja que no se pase andando.
 for b in bordes:
  if b.o<0:continue
  var clave=Vector2i(mini(b.i,b.o),maxi(b.i,b.o))
  if hechas.has(clave) or linderos.get(clave,Vector2.ZERO).x>1.2 or b.a.distance_to(b.b)<1.8:continue
  var n:Vector2=afuera(lista[b.i].pol,b.a,b.b)
  for f in [.5,.3,.7,.15,.85]:
   var q:Vector2=b.a.lerp(b.b,f);var cima:float=lerpf(b.y0,b.y1,f)+.07;var alto=cima-lerpf(b.z0,b.z1,f);var fondo=0.
   for k in 4:fondo=.55+maxf(alto,.1)/.62;alto=cima-suelo(b.o,q+n*fondo)
   if alto<=.35 or alto>4.6 or en(q+n*.3)!=b.o or en(q-n*.3)!=b.i or en(q+n*fondo*.5)!=b.o:continue
   if not hueco(q+n*(fondo+.9),b.o,1.) or not hueco(q-n*1.3,b.i,.9) or cerca_de_tabla(q,3.):continue
   apuntar([v(q+n*fondo,cima-alto),v(q+n*.5,cima),v(q-n*.6,maxf(cima,suelo(b.i,q-n*.6)+.03))],b.o,b.i);hechas[clave]=true;break
 # Tablas de lado a lado de la calle. Primero las que unen manzanas sueltas.
 var candidatas:Array=[]
 for b in bordes:
  if not b.calle or absf(b.y1-b.y0)>.02:continue
  var u:Vector2=(b.b-b.a).normalized();var n=afuera(lista[b.i].pol,b.a,b.b);var largo:float=b.a.distance_to(b.b)
  var s=1.6
  while s<largo-1.6:
   var q:Vector2=b.a+u*s;s+=2.
   var de:int=b.i
   if en(q-n*.4)!=de or absf(suelo(de,q)-lista[de].h)>.05:continue
   var x=1.;var otro=-1
   while x<LUZ and otro<0:x+=.25;otro=en(q+n*x)
   if otro<0 or otro==de or x<3.:continue
   # La acera de enfrente, ajustada: el borde contrario queda a esa distancia.
   while en(q+n*(x-.05))==otro:x-=.05
   var c=q+n*x
   if absf(suelo(otro,c)-lista[otro].h)>.25:continue
   var ha:float=lista[de].h+labio(de);var hb:float=lista[otro].h+labio(otro)
   var pie:Vector2=xy(cabo(de,q,n)[0])-n*.5;var fin:Vector2=xy(cabo(otro,c,-n)[0])+n*.5
   if absf(ha-hb)/x>.42 or not hueco(pie,de,.9) or not hueco(fin,otro,.9):continue
   if not l.inside(q+n*x*.5) or not frontal(c,n):continue
   candidatas.append({"q":q,"n":n,"x":x,"de":de,"a":otro,"nota":x+absf(ha-hb)*2.})
 candidatas.sort_custom(func(a,b):return a.nota<b.nota)
 for vuelta in 2:
  for c in candidatas:
   if tablas.size()>=MAX_TABLAS+hechas.size():break
   if vuelta==0 and unidas(c.de,c.a):continue
   var centro:Vector2=c.q+c.n*c.x*.5
   if cerca_de_tabla(centro,8. if vuelta==0 else 19.) or cerca_de_tabla(c.q,3.) or cerca_de_tabla(c.q+c.n*c.x,3.):continue
   var vuelta_atras=cabo(c.a,c.q+c.n*c.x,-c.n);vuelta_atras.reverse()
   apuntar(cabo(c.de,c.q,c.n)+vuelta_atras,c.de,c.a)
func hueco(q:Vector2,i:int,r:float)->bool:
 return en(q)==i and not nivel.blocked(v(q,suelo(i,q)+.02),r)
func frontal(q:Vector2,n:Vector2)->bool:
 for b in bordes:
  if b.calle and Geometry2D.get_closest_point_to_segment(q,b.a,b.b).distance_to(q)<.35 and absf((b.b-b.a).normalized().dot(n))<.35:return true
 return false
# ¿Se llega ya de un tejado a otro sin bajar?
func unidas(a:int,b:int)->bool:
 var visto={a:true};var cola=[a]
 while not cola.is_empty():
  var i:int=cola.pop_back()
  if i==b:return true
  for t in tablas:
   for par in [[t.de,t.a],[t.a,t.de]]:
    if par[0]==i and not visto.has(par[1]):visto[par[1]]=true;cola.append(par[1])
  for k in linderos:
   if linderos[k].y<1.2 or (k.x!=i and k.y!=i):continue
   var j:int=k.y if k.x==i else k.x
   if not visto.has(j):visto[j]=true;cola.append(j)
 return false

# La horda usa la misma red de caminos que en la calle, tejida por arriba.
func tejer(l):
 var malla={};var id:int=0
 for i in l.nodes.get_point_ids():id=maxi(id,i+1)
 for i in lista.size():
  var c:Rect2=lista[i].caja
  for x in range(ceili(c.position.x/RED),floori(c.end.x/RED)+1):
   for z in range(ceili(c.position.y/RED),floori(c.end.y/RED)+1):
    var q=Vector2(x,z)*RED
    if malla.has(Vector2i(x,z)) or not hueco(q,i,.6):continue
    l.nodes.add_point(id,v(q,suelo(i,q)));malla[Vector2i(x,z)]=id;nodos[id]=-1;id+=1
 for k in malla:
  for o in [Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,-1)]:
   if malla.has(k+o):unir(l,malla[k],malla[k+o])
 for t in tablas:
  var previo=-1
  for i in t.p.size():
   l.nodes.add_point(id,t.p[i]);nodos[id]=-1
   if previo>=0:l.nodes.connect_points(previo,id)
   if i==0 or i==t.p.size()-1:
    for otro in nodos:
     if otro!=id and l.nodes.get_point_position(otro).distance_to(t.p[i])<RED*1.6:unir(l,id,otro)
   previo=id;id+=1
 var comp=0
 for inicio in nodos:
  if nodos[inicio]>=0:continue
  var cola=[inicio];nodos[inicio]=comp
  while not cola.is_empty():
   for j in l.nodes.get_point_connections(cola.pop_back()):
    if nodos.get(j,0)==-1:nodos[j]=comp;cola.append(j)
  comp+=1
 for i in nodos:arriba.append(l.nodes.get_point_position(i))
# Dos puntos se unen si entre ellos se puede ir pisando cubierta, sin escalones.
func unir(l,i:int,j:int):
 var a:Vector3=l.nodes.get_point_position(i);var b:Vector3=l.nodes.get_point_position(j)
 var de=en(xy(a));var hasta=en(xy(b));var n:int=4 if de==hasta else 8;var y=a.y
 for k in range(1,n):
  var q=xy(a.lerp(b,float(k)/n));var e=en(q)
  if e<0:return
  var alto=suelo(e,q)
  if de!=hasta and absf(alto-y)>PASO+a.distance_to(b)/n*PENDIENTE:return
  y=alto
  if l.blocked(v(q,y+.02),.5):return
 l.nodes.connect_points(i,j)

# Propulsores de acera. El vuelo se simula entero antes de aceptar un sitio, así
# que siempre acaba dentro del tejado y nunca en el borde.
func colocar_subidas(natal:Vector3,puntos:Array,evitar:Array):
 var l=nivel;subidas.clear()
 var libres:Array=[]
 for b in bordes:
  if not b.calle or absf(b.y1-b.y0)>.02:continue
  var u:Vector2=(b.b-b.a).normalized();var n=afuera(lista[b.i].pol,b.a,b.b);var largo:float=b.a.distance_to(b.b)
  var s=2.
  while s<largo-2.:
   libres.append({"q":b.a+u*s,"n":n,"h":b.y0});s+=3.
 var tam={}
 for i in nodos:tam[nodos[i]]=tam.get(nodos[i],0)+1
 # La primera, a la vista de donde empiezas; luego una por cada zona de arriba.
 libres.sort_custom(func(a,b):return a.q.distance_squared_to(xy(natal))<b.q.distance_squared_to(xy(natal)))
 var servidas={}
 for vuelta in 3:
  for c in libres:
   if subidas.size()>=MAX_SUBIDAS:return
   if vuelta==0 and not subidas.is_empty():break
   var lejos=30. if vuelta==2 else 14.
   if subidas.any(func(o):return xy(o.p).distance_to(c.q)<lejos):continue
   var zona=zona_de(v(c.q-c.n*3.6,c.h+.8))
   if zona<0 or tam[zona]<8 or (vuelta==1 and servidas.has(zona)):continue
   var fila=probar_subida(c,natal,puntos,evitar)
   if fila.is_empty():continue
   subidas.append(fila);servidas[zona]=true
func zona_de(p:Vector3)->int:
 var mejor=-1;var dist=16.
 for i in nodos:
  var d:float=nivel.nodes.get_point_position(i).distance_squared_to(p)
  if d<dist:dist=d;mejor=nodos[i]
 return mejor
func probar_subida(c,natal:Vector3,puntos:Array,evitar:Array)->Dictionary:
 for fuera in [4.6,5.6,3.8]:
  var p=v(c.q+c.n*fuera,0.);p.y=nivel.surface(p.x,p.z,0.)
  if p.distance_to(natal)<6. or nivel.blocked(p,1.25) or evitar.any(func(o):return o.distance_to(p)<2.6):continue
  if not puntos.any(func(o):return o.distance_squared_to(p)<4.):continue
  for dentro in [3.2,4.2,2.4]:
   var q:Vector2=c.q-c.n*dentro;var i=en(q)
   if i<0 or not hueco(q,i,.8):continue
   var meta=v(q,suelo(i,q))
   for extra in [2.,2.8,3.8]:
    var alto:float=meta.y-p.y;var vy=sqrt(2.*GRAVEDAD*(alto+extra))
    var t=(vy+sqrt(vy*vy-2.*GRAVEDAD*alto))/GRAVEDAD
    var vel=(meta-p)*Vector3(1,0,1)/t
    if vuela(p,vel,vy) and vuela(p+vel.normalized()*.7,vel,vy) and vuela(p-vel.normalized()*.7,vel,vy) and vuela(p+vel.normalized().cross(UP)*.7,vel,vy) and vuela(p-vel.normalized().cross(UP)*.7,vel,vy):
     return {"p":p,"v":vel,"vy":vy,"meta":meta}
 return {}
func vuela(p:Vector3,vel:Vector3,vy:float)->bool:
 for i in 200:
  p+=vel/60.;vy-=GRAVEDAD/60.
  if nivel.blocked(p,.37):return false
  var piso:float=nivel.surface(p.x,p.z,p.y)
  p.y+=vy/60.
  if vy<0. and p.y<=piso:
   var e=en(xy(p));return piso>7. and e>=0 and absf(suelo(e,xy(p))-piso)<.05
 return false

# Quien cae pegado a una farola o a un pilar no se queda clavado.
func desatascar(p):
 if p.p.y>7. or not nivel.blocked(p.p,.3):return
 for r in [.4,.7,1.,1.4,1.9]:
  for i in 12:
   var q:Vector3=p.p+Vector3.RIGHT.rotated(UP,TAU*i/12.)*r
   if not nivel.blocked(q,.36):p.p=q;return
# Nodos de arriba en los que pueden aparecer demonios alrededor del jugador.
func vecinos_de(p:Vector3)->Array:
 var zona=zona_de(p);var cerca:Array=[];var otros:Array=[]
 for i in nodos:
  var q:Vector3=nivel.nodes.get_point_position(i);var d=q.distance_to(p)
  if d>20. or cerca_de_tabla(xy(q),.9):continue
  if nodos[i]==zona:cerca.append({"p":q,"ruta":d*1.1})
  else:otros.append({"p":q,"ruta":d*1.1+5.})
 return cerca if cerca.size()>=8 else cerca+otros
# Botín que sólo se consigue subiendo: rincones, lejos de rampas y aterrizajes.
# Con "llega", sólo azoteas a las que sube algún propulsor (o una tabla desde ellas).
func rincones(cuantos:int,llega:=false)->Array:
 var sitios:Array=[]
 var zonas:Array=subidas.map(func(o):return zona_de(o.meta)) if llega else []
 for paso in [30.,22.,15.]:
  for i in nodos:
   if sitios.size()>=cuantos:return sitios
   var q:Vector3=nivel.nodes.get_point_position(i)
   if llega and nodos[i] not in zonas:continue
   if en(xy(q))<0 or not nivel.blocked(q,1.9) or cerca_de_tabla(xy(q),2.2):continue
   if sitios.any(func(o):return o.distance_to(q)<paso) or subidas.any(func(o):return o.meta.distance_to(q)<4.):continue
   sitios.append(q)
 return sitios

# --- Consultas de la partida ------------------------------------------------
# Altura del tejado o del pretil que hay justo debajo; -INF si no hay.
func altura(p:Vector3)->float:
 var q=xy(p);var alto=-INF
 var i=en(q)
 if i>=0:
  var y=suelo(i,q)
  if p.y>=y-PASO:alto=y
 for w:Array in nivel.cells.get(Vector2i((q/8.).floor()),[]):
  if w[4]!=null or w[3]<7. or w[3]>=100. or p.y<w[3] or w[3]<=alto:continue
  var cerca:Vector2=w[0] if w[2]>0. else Geometry2D.get_closest_point_to_segment(q,w[0],w[1])
  if cerca.distance_squared_to(q)<(PIE+w[2])**2:alto=w[3]+.001
 return maxf(alto,tabla_en(p))
func sobre(p:Vector3)->bool:
 var i=en(xy(p))
 return (i>=0 and p.y>=suelo(i,xy(p))-PASO) or tabla_en(p)>-INF
# Se sube a una tabla desde un lado con un paso corto; desde abajo no se atraviesa.
func tabla_en(p:Vector3)->float:
 var q=xy(p);var alto=-INF
 for t in tablas:
  if not t.caja.has_point(q):continue
  for i in t.p.size()-1:
   var a:Vector3=t.p[i];var b:Vector3=t.p[i+1];var u=xy(b)-xy(a);var largo=u.length();u/=largo
   var d=q-xy(a);var x=d.dot(u)
   if x<-.05 or x>largo+.05 or absf(d.cross(u))>TABLA+.12:continue
   var y=lerpf(a.y,b.y,clampf(x/largo,0.,1.))
   if p.y>=y-.45:alto=maxf(alto,y)
 return alto
func cerca_de_tabla(q:Vector2,r:float)->bool:
 for t in tablas:
  if not t.caja.grow(r).has_point(q):continue
  for i in t.p.size()-1:
   if Geometry2D.get_closest_point_to_segment(q,xy(t.p[i]),xy(t.p[i+1])).distance_to(q)<r:return true
 return false
# La cubierta tapa la vista: entre la calle y quien va por arriba y de un faldón a
# otro. Bajo un tejado de aguas el rayo recorre un solo tramo, que sale exacto.
func tapa(a:Vector3,b:Vector3)->bool:
 if maxf(a.y,b.y)<8.:return false
 var de=xy(a);var d=xy(b)-de;var caja=Rect2(de,Vector2.ZERO).expand(de+d).grow(.01);var bajo=minf(a.y,b.y)
 for t:Dictionary in lista:
  if bajo>=t.cima or not t.caja.intersects(caja):continue
  var s=tramo_bajo(t,a,b)
  if s.y-s.x<1e-4:continue
  var n=clampi(ceili(d.length()*(s.y-s.x)/.6),1,48)
  for k in n:
   var q=de+d*lerpf(s.x,s.y,(k+.5)/n)
   if t.caja.has_point(q) and Geometry2D.is_point_in_polygon(q,t.pol):return true
 return false
# Parte del segmento que va por debajo de la cubierta, sin mirar aún su planta.
static func tramo_bajo(t:Dictionary,a:Vector3,b:Vector3)->Vector2:
 var de=xy(a);var d=xy(b)-de;var s0=0.;var s1=1.;var ejes:Array=t.ejes
 for k in range(ejes.size()+1):
  var alto:float=t.h+(CUMBRE*PENDIENTE if not ejes.is_empty() else 0.);var sube=0.
  if k<ejes.size():alto=t.h+(de-ejes[k][0]).dot(ejes[k][1])*PENDIENTE;sube=d.dot(ejes[k][1])*PENDIENTE
  var x:float=a.y-alto+.08;var m:float=b.y-a.y-sube
  if absf(m)<1e-6:
   if x>=0.:return Vector2.ZERO
  elif m>0.:s1=minf(s1,-x/m)
  else:s0=maxf(s0,-x/m)
  if s0>=s1:return Vector2.ZERO
 return Vector2(s0,s1)

# --- Vista --------------------------------------------------------------------
const TEJA_M=Vector2(4.2,3.8) # metros que cubre la lámina de teja
const LOSA_M=3.4
const CAL_M=3.2
static func tinta(c:Color,capa:int)->Color:return Color(c,capa/8.)
func montar(parent:Node3D,heat):
 if parent.has_node("TejadosArcade"):parent.get_node("TejadosArcade").free()
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in lista.size():
  if lista[i].tipo==TEJA:tejar(st,i)
  else:solar(st,i)
 for b in bordes:rematar_borde(st,b)
 for c in chimeneas:chimenea(st,c)
 for c in casetones:caseton(st,c)
 for t in tablas:
  for i in t.p.size()-1:listones(st,t.p[i],t.p[i+1],i)
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/tejados.gdshader")
 mat.set_shader_parameter("lamina",preload("res://andujar/materiales/tejas.png"))
 mat.set_shader_parameter("tablones",preload("res://andujar/materiales/tablones.png"))
 mat.set_shader_parameter("heat",heat);mat.set_shader_parameter("paleta_arcade",1.);mat.set_shader_parameter("noche_cine",1.)
 var m=MeshInstance3D.new();m.name="TejadosArcade";m.mesh=st.commit();m.material_override=mat
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;parent.add_child(m)
 montar_subidas(parent)
func solar(st,i:int):
 var t=lista[i];var u=Vector2.RIGHT if t.frente.is_empty() else (t.frente[1]-t.frente[0]).normalized()
 st.set_color(tinta(t.tinta,RASILLA))
 for k in t.tri:
  var q:Vector2=t.pol[k];st.set_uv(Vector2(q.dot(u),q.cross(u))/LOSA_M);st.add_vertex(v(q,t.h-(.04 if t.tipo==PALACIO else 0.)))
# La boca de la última teja cae justo en el filo del alero.
func uv_teja(t,k:int,q:Vector2)->Vector2:
 var r:Array=t.ejes[k];var n:Vector2=r[1]
 return Vector2(q.dot(Vector2(-n.y,n.x))/TEJA_M.x,-((q-r[0]).dot(n)+t.alero)*sqrt(1.+PENDIENTE*PENDIENTE)/TEJA_M.y)
func tejar(st,i:int):
 var t=lista[i]
 for f in facetas(i):
  var tri=Geometry2D.triangulate_polygon(f.pol);var k:int=f.k
  st.set_color(tinta(t.tinta,t.capa if k>=0 else RASILLA))
  for j in tri:
   var q:Vector2=f.pol[j];st.set_uv(uv_teja(t,k,q) if k>=0 else q/LOSA_M);st.add_vertex(v(q,suelo(i,q)))
  if k<0:continue
  # Cumbreras y limatesas: en cada arista entre dos faldones, una sola vez.
  for j in f.pol.size():
   var a:Vector2=f.pol[j];var b:Vector2=f.pol[(j+1)%f.pol.size()];var m=(a+b)*.5
   if a.distance_to(b)<.3:continue
   var d:float=(m-t.ejes[k][0]).dot(t.ejes[k][1])
   for o in range(k+1,t.ejes.size()):
    if absf((m-t.ejes[o][0]).dot(t.ejes[o][1])-d)<.02 and d<CUMBRE-.02:caballete(st,i,a,b);break
# Hilera de tejas sobre la arista, con la misma lámina girada.
func caballete(st,i:int,a:Vector2,b:Vector2):
 var t=lista[i];var n=Vector2((b-a).y,-(b-a).x).normalized()*.19;var largo=a.distance_to(b)/TEJA_M.y
 var ya=suelo(i,a)+.11;var yb=suelo(i,b)+.11;st.set_color(tinta(t.tinta.darkened(.08),t.capa))
 for s in [-1.,1.]:
  var p=[v(a,ya),v(b,yb),v(b+n*s,suelo(i,b+n*s)+.015),v(a+n*s,suelo(i,a+n*s)+.015)]
  var uv=[Vector2(.05,0),Vector2(.05,largo),Vector2(.05+.047*s,largo),Vector2(.05+.047*s,0)]
  for k in [0,1,2,0,2,3]:st.set_uv(uv[k]);st.add_vertex(p[k])
func rematar_borde(st,b:Dictionary):
 var t=lista[b.i];var n=afuera(t.pol,b.a,b.b);var cal=Color("e8dccb")
 if t.tipo==TEJA:
  if b.o>=0:pared(st,b.a,b.b,b.z0,b.z1,b.y0,b.y1,tinta(cal,CAL))
  else:
   # Hastial sobre la fachada o, donde no hay fachada, la pared entera.
   var pie:float=0. if not b.calle and not es_fachada(b.a,b.b) and not (t.pintada and sobre_recta(b.a,b.b,t.frente)) else t.h
   if pie==0. or maxf(b.y0,b.y1)>t.h+.05:pared(st,b.a,b.b,pie,pie,b.y0,b.y1,tinta(cal,CAL))
   if b.alero:alero(st,b,n)
  return
 if b.o>=0:pared(st,b.a,b.b,b.z0,b.z1,b.y0,b.y1,tinta(cal,CAL));return
 if t.tipo==PALACIO:
  if not b.calle:pared(st,b.a,b.b,0.,0.,t.h+BALAUSTRE,t.h+BALAUSTRE,tinta(Color("d8c4a0"),CAL));albardilla(st,b.a,b.b,n,t.h+BALAUSTRE)
  return
 # Pretil con grosor: cara de la calle ya la pone la fachada, si la hay.
 var y:float=t.h+PRETIL
 if not es_fachada(b.a,b.b):pared(st,b.a,b.b,0.,0.,y,y,tinta(cal,CAL))
 pared(st,b.a-n*.26,b.b-n*.26,t.h,t.h,y,y,tinta(cal,CAL));albardilla(st,b.a,b.b,n,y)
func albardilla(st,a:Vector2,b:Vector2,n:Vector2,y:float):
 cuadro(st,v(a+n*.05,y),v(b+n*.05,y),v(b-n*.3,y),v(a-n*.3,y),tinta(Color("a5876a"),LISO))
func es_fachada(a:Vector2,b:Vector2)->bool:
 var m=(a+b)*.5
 for e in nivel.edges:
  if e[3] in ["corte","torre","paso"]:continue
  if Geometry2D.get_closest_point_to_segment(m,xy(e[0]),xy(e[1])).distance_squared_to(m)<.01:return true
 var d=Monumentos.correos(nivel)
 return not d.is_empty() and [[d.a,d.b],[d.ra,d.rb]].any(func(p):return Geometry2D.get_closest_point_to_segment_uncapped(m,xy(p[0]),xy(p[1])).distance_to(m)<.1 and m.distance_to(xy(p[0]+p[1])*.5)<9.)
# Vuelo de la teja sobre la fachada, con su tabica y su sombra; las esquinas a inglete.
func alero(st,b:Dictionary,n:Vector2):
 var t=lista[b.i];var fuera:float=t.alero;var k=-1
 for j in t.ejes.size():
  if t.ejes[j][1].dot(-n)>.98 and absf((b.a-t.ejes[j][0]).dot(n))<.35:k=j
 if k<0:return
 var p:Array=[]
 for q:Vector2 in [b.a,b.b]:
  var o=n*fuera
  for c in bordes:
   if c==b or not c.alero or (c.a.distance_to(q)>.06 and c.b.distance_to(q)>.06) or absf(c.y0-b.y0)>.3:continue
   var w=afuera(lista[c.i].pol,c.a,c.b);var m=n+w
   if m.length()>.5 and absf(w.dot(n))<.999:m=m.normalized();o=m*fuera/maxf(.4,m.dot(n));break
  p.append(q+o)
 var y0:float=t.h;var y1:float=y0-fuera*PENDIENTE
 var arriba_=[v(b.a,y0),v(b.b,y0),v(p[1],y1),v(p[0],y1)];st.set_color(tinta(t.tinta,t.capa))
 for j in [0,1,2,0,2,3]:
  var q=xy(arriba_[j]);st.set_uv(uv_teja(t,k,q));st.add_vertex(arriba_[j])
 cuadro(st,v(p[0],y1),v(p[1],y1),v(p[1],y1-.09),v(p[0],y1-.09),tinta(Color("6b3423"),LISO))
 cuadro(st,v(p[0],y1-.09),v(p[1],y1-.09),v(b.b,y1-.09),v(b.a,y1-.09),tinta(Color("3a2a22"),LISO))
func prisma(st,q:Vector2,u:Vector2,w:Vector2,y0:float,y1:float,col:Color,tapado:Color):
 var p=[q+u+w,q-u+w,q-u-w,q+u-w]
 for i in 4:pared(st,p[i],p[(i+1)%4],y0,y0,y1,y1,col)
 cuadro(st,v(p[0],y1),v(p[1],y1),v(p[2],y1),v(p[3],y1),tapado)
func chimenea(st,c:Dictionary):
 var u=Vector2.from_angle(c.giro)*.34;var w=Vector2(-u.y,u.x);var tope:float=c.h+c.alto
 prisma(st,c.q,u,w,c.h-.4,tope,tinta(Color("efe2d0"),CAL),tinta(Color("16110f"),LISO))
 prisma(st,c.q,u*1.25,w*1.25,tope-.18,tope-.02,tinta(Color("8a4a33"),LISO),tinta(Color("8a4a33"),LISO))
 prisma(st,c.q,u*.62,w*.62,tope-.02,tope+.22,tinta(Color("6e3a2a"),LISO),tinta(Color("100c0b"),LISO))
func caseton(st,c:Dictionary):
 var u=Vector2.from_angle(c.giro);var w=Vector2(-u.y,u.x);var y:float=c.h+c.alto
 prisma(st,c.q,u*1.2,w*1.,c.h,y,tinta(Color("efe4d6"),CAL),tinta(Color("a5876a"),LISO))
 prisma(st,c.q,u*1.35,w*1.15,y-.02,y+.14,tinta(Color("b59b80"),LISO),tinta(Color("93735a"),LISO))
 var p=c.q+w*1.02;cuadro(st,v(p-u*.45,c.h+1.95),v(p+u*.45,c.h+1.95),v(p+u*.45,c.h),v(p-u*.45,c.h),tinta(Color("3f4a45"),LISO))
 if c.antena:
  var q:Vector2=c.q-u*.8-w*.6;var gris=tinta(Color("4a4c50"),LISO)
  prisma(st,q,u*.03,w*.03,y,y+2.6,gris,gris)
  for k in 4:cuadro(st,v(q-u*(.75-.1*k),y+2.5-.22*k),v(q+u*(.75-.1*k),y+2.5-.22*k),v(q+u*(.75-.1*k),y+2.46-.22*k),v(q-u*(.75-.1*k),y+2.46-.22*k),gris)
# Tres tablones con holgura y dos travesaños por debajo.
func listones(st,a:Vector3,b:Vector3,serie:int):
 var u=(b-a);var largo=u.length();u/=largo;var lado=u.cross(UP).normalized();var n=lado.cross(u)
 var ancho=TABLA*2./3.
 for k in 3:
  var c=lado*(k-1)*ancho;var m=lado*(ancho*.5-.02)
  var ini=a+c-u*(.05+.12*((k+serie)%2));var fin=b+c+u*(.05+.12*((k+serie+1)%2))
  tablon(st,ini,fin,m,n*.07,largo,float(k*3+serie))
 var pasos=maxi(1,int(largo/2.4))
 for i in range(pasos+1):
  var q=a+u*clampf(largo*i/pasos,.2,largo-.2)-n*.1
  tablon(st,q-lado*(TABLA+.1),q+lado*(TABLA+.1),u*.09,n*.08,1.4,float(i+11))
func tablon(st,a:Vector3,b:Vector3,m:Vector3,g:Vector3,largo:float,serie:float):
 var col=tinta(Color("8a6238").lerp(Color("5e4128"),fposmod(serie*.37,1.)),MADERA)
 var o=[a-m,a+m,b+m,b-m]
 for cara in [[o[0],o[1],o[2],o[3]],[o[0]-g,o[1]-g,o[2]-g,o[3]-g],[o[0],o[3],o[3]-g,o[0]-g],[o[1],o[2],o[2]-g,o[1]-g],[o[0],o[1],o[1]-g,o[0]-g],[o[3],o[2],o[2]-g,o[3]-g]]:
  st.set_color(col)
  var uv=[Vector2(0,serie),Vector2(0,serie+.9),Vector2(largo,serie+.9),Vector2(largo,serie)]
  for i in [0,1,2,0,2,3]:st.set_uv(uv[i]);st.add_vertex(cara[i])
func montar_subidas(parent:Node3D):
 if parent.has_node("SubidasArcade"):parent.get_node("SubidasArcade").free()
 var raiz=Node3D.new();raiz.name="SubidasArcade";parent.add_child(raiz)
 for s in subidas:preload("res://noche/arcade/impulsos.gd").plataforma(raiz,s.p,true,atan2(s.v.x,s.v.z))
# Paño de pared entre dos perfiles: el de abajo (p) y el de arriba (y).
func pared(st,a:Vector2,b:Vector2,p0:float,p1:float,y0:float,y1:float,col:Color):
 var x0:float=a.x*.83+a.y*1.31;var x1:float=x0+a.distance_to(b);st.set_color(col)
 for f in [[a,y0,x0],[b,y1,x1],[b,minf(p1,y1),x1],[a,y0,x0],[b,minf(p1,y1),x1],[a,minf(p0,y0),x0]]:st.set_uv(Vector2(f[2],-f[1])/CAL_M);st.add_vertex(v(f[0],f[1]))
func cuadro(st,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 st.set_color(col);st.set_uv(Vector2.ZERO)
 for p in [a,b,c,a,c,d]:st.add_vertex(p)
