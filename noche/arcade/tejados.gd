extends RefCounted
# Tejados del Arcade: salen de los contornos y alturas de las fachadas, no de una
# maqueta aparte. Sirven para dos cosas: que Andújar tenga cubierta vista desde
# arriba y que se pueda recorrer: tablas sobre las calles, rampas entre alturas y
# propulsores que suben desde la acera. La Historia no crea este módulo.
const UP=Vector3.UP
const FONDO=13. # fondo de un edificio cuyo contorno sólo da la fachada
const PRETIL=.8 # la fachada sube esto por encima del suelo del tejado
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
const NAVE=14. # nave de San Miguel, bajo la espadaña
const TINTAS=[Color("a8583a"),Color("96492f"),Color("b56a45"),Color("8d5a45"),Color("a39a8b"),Color("8c5038")]
var lista:Array=[] # {"pol","caja","h","tri","tinta"}
var celdas:={}
var bordes:Array=[] # {"a","b","h","de","calle"}
var chimeneas:Array=[]
var tablas:Array=[] # {"p":[Vector3…],"caja","de","a"}
var subidas:Array=[] # {"p","v","vy","meta"}
var nodos:Dictionary={} # id de la red -> componente
var arriba:Array[Vector3]=[]
var nivel
static func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
static func v(p:Vector2,h:float)->Vector3:return Vector3(p.x,h,p.y)

func preparar(l):
 nivel=l;lista.clear();celdas.clear();bordes.clear();chimeneas.clear();tablas.clear();subidas.clear();nodos.clear();arriba.clear()
 var calles:Array=[l.rings[0]]
 for e in l.edges:
  if e[3]!="corte":continue
  # Las calles cortadas siguen más allá de la barrera: ahí no hay tejado.
  var a=xy(e[0]);var b=xy(e[1]);var u=(b-a).normalized();var fuera=Vector2(u.y,-u.x)
  calles.append(PackedVector2Array([a,b,b+fuera*VUELO,a+fuera*VUELO]))
 var torre=huella_torre(l)
 if not torre.is_empty():calles.append(torre)
 # Las manzanas interiores son su propio contorno.
 for j in range(1,l.rings.size()):
  var alto=INF
  for e in l.edges:
   if l.rings[j].has(xy(e[0])) and l.rings[j].has(xy(e[1])):alto=minf(alto,e[2])
  sumar(l.rings[j],alto-PRETIL,[],lista.size())
 arco(l)
 var n:int=l.rings[0].size()
 for i in n:
  var e=l.edges[i]
  if e[3] in ["corte","torre","paso"]:continue
  var a=xy(e[0]);var b=xy(e[1])
  var pa=esquina(l,i,(i+n-1)%n,a);var pb=esquina(l,i,(i+1)%n,b)
  var alto:float=NAVE if e[3]=="san_miguel" else e[2]
  sumar(PackedVector2Array([a,b,pb,pa]),alto-PRETIL,calles,i)
 for i in lista.size():
  var r:Rect2=lista[i].caja
  for x in range(floori(r.position.x/CELDA),floori(r.end.x/CELDA)+1):
   for z in range(floori(r.position.y/CELDA),floori(r.end.y/CELDA)+1):
    var k=Vector2i(x,z)
    if not celdas.has(k):celdas[k]=[]
    celdas[k].append(i)
 rematar(l)
 l.tejados=self
 tender(l)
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
  var a=xy(e[0]);var pie=a.lerp(xy(e[1]),.305);var atras=Vector2.ZERO
  for t in l.edges:
   if t[3]=="torre" and t[1].is_equal_approx(e[0]):atras=xy(t[0])-a
  if atras!=Vector2.ZERO:return PackedVector2Array([a,pie,pie+atras,a+atras])
 return PackedVector2Array()
# Sobre el Arco de Correos se cruza de un lado a otro.
func arco(l):
 var pasos=l.edges.filter(func(e):return e[3]=="paso")
 if pasos.size()!=2:return
 var p=PackedVector2Array([xy(pasos[0][0]),xy(pasos[0][1]),xy(pasos[1][0]),xy(pasos[1][1])])
 sumar(p,pasos[0][2]-PRETIL,[],-1)

func sumar(pol:PackedVector2Array,h:float,quitar:Array,semilla:int):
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
  lista.append({"pol":t,"caja":caja,"h":h,"tri":tri,"tinta":TINTAS[posmod(semilla*5+2,TINTAS.size())]})

func en(q:Vector2)->int:
 for i in celdas.get(Vector2i((q/CELDA).floor()),[]):
  if lista[i].caja.has_point(q) and Geometry2D.is_point_in_polygon(q,lista[i].pol):return i
 return -1

# Cada canto se parte según lo que tenga al otro lado: calle, vacío u otro tejado.
func rematar(l):
 for i in lista.size():
  var t=lista[i]
  for k in t.pol.size():
   var a:Vector2=t.pol[k];var b:Vector2=t.pol[(k+1)%t.pol.size()]
   var largo=a.distance_to(b)
   if largo<.02:continue
   var lado=Vector2((b-a).y,-(b-a).x).normalized()*.12
   if Geometry2D.is_point_in_polygon((a+b)*.5+lado,t.pol):lado=-lado
   var pasos=maxi(1,ceili(largo/.75));var previo=NAN;var calle_previa=false;var desde=a
   for s in range(pasos+1):
    var de=NAN;var calle=false
    if s<pasos:
     var q=a.lerp(b,(s+.5)/pasos)+lado;var o=en(q)
     calle=o<0 and l.inside(q);de=lista[o].h if o>=0 else 0.
    if s>0 and (s==pasos or de!=previo or calle!=calle_previa):
     var hasta=a.lerp(b,float(s)/pasos)
     canto(desde,hasta,t,previo,calle_previa);desde=hasta
    previo=de;calle_previa=calle
 # Las fachadas dejan de ser muros infinitos: su tope es el del pretil.
 for e in l.edges:
  if e[3] in ["corte","torre","paso"]:continue
  for x in range(floori(minf(e[0].x,e[1].x)/8.),floori(maxf(e[0].x,e[1].x)/8.)+1):
   for z in range(floori(minf(e[0].z,e[1].z)/8.),floori(maxf(e[0].z,e[1].z)/8.)+1):
    for w in l.cells.get(Vector2i(x,z),[]):
     if w[4]==null and w[2]==0. and w[0]==xy(e[0]) and w[1]==xy(e[1]):w[3]=NAVE if e[3]=="san_miguel" else e[2]
func canto(a:Vector2,b:Vector2,t,de:float,calle:bool):
 if a.distance_to(b)<.05 or (de>=t.h and not calle):return
 var alto:float=t.h+(PRETIL if calle or de==0. else 0.)
 bordes.append({"a":a,"b":b,"h":alto,"suelo":t.h,"de":0. if calle else de,"calle":calle,"tinta":t.tinta})
 # Por fuera del mapa no se cae nadie: ese pretil no se salta.
 nivel.index_wall(a,b,0.,100. if de==0. and not calle else alto)

func colocar_chimeneas(l):
 var rng=RandomNumberGenerator.new();rng.seed=1808
 for t in lista:
  var cuantas=clampi(int(t.caja.get_area()/110.),1,4)
  for i in cuantas*5:
   if cuantas<=0:break
   var q=t.caja.position+Vector2(rng.randf(),rng.randf())*t.caja.size
   if en(q)<0 or lista[en(q)]!=t or chimeneas.any(func(c):return c.q.distance_to(q)<5.):continue
   if l.blocked(v(q,t.h),1.7) or cerca_de_tabla(q,2.6):continue
   chimeneas.append({"q":q,"h":t.h,"alto":rng.randf_range(1.1,1.7),"giro":rng.randf()*TAU,"tinta":t.tinta});cuantas-=1
 for c in chimeneas:l.index_wall(c.q,c.q,.42,c.h+c.alto)

# --- Tablas, rampas y propulsores ---------------------------------------------
func apuntar(puntos:Array,de:int,a:int):
 var caja=Rect2(xy(puntos[0]),Vector2.ZERO)
 for p in puntos:caja=caja.expand(xy(p))
 tablas.append({"p":puntos,"caja":caja.grow(1.),"de":de,"a":a})
func tender(l):
 var hechas:={}
 # Rampas: del tejado bajo al alto contiguo, una por pareja.
 for b in bordes:
  if b.calle or b.de<=0.:continue
  var alto:float=b.suelo-b.de;var largo:float=b.a.distance_to(b.b)
  if alto<=.3 or alto>4.6 or largo<2.2:continue
  for f in [.5,.3,.7,.15,.85]:
   var q:Vector2=b.a.lerp(b.b,f);var n=Vector2((b.b-b.a).y,-(b.b-b.a).x).normalized()
   var bajo=en(q+n*.3)
   if bajo<0 or absf(lista[bajo].h-b.de)>.01:n=-n;bajo=en(q+n*.3)
   var arr=en(q-n*.3)
   if bajo<0 or arr<0 or bajo==arr:continue
   var clave=Vector2i(mini(bajo,arr),maxi(bajo,arr))
   if hechas.has(clave):break
   var fondo:float=.55+alto/.62
   if not hueco(q+n*(fondo+.9),bajo,1.) or not hueco(q-n*1.3,arr,.9) or en(q+n*fondo*.5)!=bajo or cerca_de_tabla(q,3.):continue
   var cima:float=b.suelo+.07
   apuntar([v(q+n*fondo,b.de),v(q+n*.5,cima),v(q-n*.6,cima)],bajo,arr);hechas[clave]=true;break
 # Tablas de lado a lado de la calle. Primero las que unen manzanas sueltas.
 var candidatas:Array=[]
 for b in bordes:
  if not b.calle:continue
  var u:Vector2=(b.b-b.a).normalized();var n=Vector2(u.y,-u.x);var largo:float=b.a.distance_to(b.b)
  if en((b.a+b.b)*.5+n*.3)>=0:n=-n
  var s=1.6
  while s<largo-1.6:
   var q:Vector2=b.a+u*s;s+=2.
   var de=en(q-n*.4)
   if de<0:continue
   var x=1.;var otro=-1
   while x<LUZ and otro<0:x+=.25;otro=en(q+n*x)
   if otro<0 or otro==de or x<3.:continue
   # La acera de enfrente, ajustada: el pretil contrario queda a esa distancia.
   while en(q+n*(x-.05))==otro:x-=.05
   var ha:float=lista[de].h;var hb:float=lista[otro].h
   if absf(ha-hb)/x>.42 or not hueco(q-n*2.9,de,.9) or not hueco(q+n*(x+2.9),otro,.9):continue
   if not l.inside(q+n*x*.5) or not frontal(q+n*x,n):continue
   candidatas.append({"q":q,"n":n,"x":x,"de":de,"a":otro,"nota":x+absf(ha-hb)*2.})
 candidatas.sort_custom(func(a,b):return a.nota<b.nota)
 for vuelta in 2:
  for c in candidatas:
   if tablas.size()>=MAX_TABLAS+hechas.size():break
   if vuelta==0 and unidas(c.de,c.a):continue
   var centro:Vector2=c.q+c.n*c.x*.5
   if cerca_de_tabla(centro,8. if vuelta==0 else 19.) or cerca_de_tabla(c.q,3.) or cerca_de_tabla(c.q+c.n*c.x,3.):continue
   var ya:float=lista[c.de].h;var yb:float=lista[c.a].h;var p=PRETIL+.07
   # Recta sobre los dos pretiles; la pendiente, si la hay, va sobre la calle.
   apuntar([v(c.q-c.n*2.4,ya),v(c.q-c.n*.55,ya+p),v(c.q+c.n*.45,ya+p),v(c.q+c.n*(c.x-.45),yb+p),v(c.q+c.n*(c.x+.55),yb+p),v(c.q+c.n*(c.x+2.4),yb)],c.de,c.a)
func hueco(q:Vector2,i:int,r:float)->bool:
 return en(q)==i and not nivel.blocked(v(q,lista[i].h),r)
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
  for j in lista.size():
   if not visto.has(j) and absf(lista[j].h-lista[i].h)<=SALTO and lindan(i,j):visto[j]=true;cola.append(j)
 return false
var linderos:={}
func lindan(i:int,j:int)->bool:
 var k=Vector2i(mini(i,j),maxi(i,j))
 if linderos.has(k):return linderos[k]
 var si=false
 if lista[i].caja.grow(.2).intersects(lista[j].caja):
  for g in Geometry2D.offset_polygon(lista[i].pol,.15):
   for r in Geometry2D.intersect_polygons(g,lista[j].pol):
    var area=0.
    for q in r.size():area+=r[q].cross(r[(q+1)%r.size()])*.5
    si=si or absf(area)>.2
 linderos[k]=si;return si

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
    l.nodes.add_point(id,v(q,lista[i].h));malla[Vector2i(x,z)]=id;nodos[id]=-1;id+=1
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
func unir(l,i:int,j:int):
 var a:Vector3=l.nodes.get_point_position(i);var b:Vector3=l.nodes.get_point_position(j)
 if absf(a.y-b.y)>.05 or l.blocked(a.lerp(b,.5),.5) or l.blocked(a.lerp(b,.25),.5) or l.blocked(a.lerp(b,.75),.5) or not l.visible(a+UP*.4,b+UP*.4):return
 l.nodes.connect_points(i,j)

# Propulsores de acera. El vuelo se simula entero antes de aceptar un sitio, así
# que siempre acaba dentro del tejado y nunca en el pretil.
func colocar_subidas(natal:Vector3,puntos:Array,evitar:Array):
 var l=nivel;subidas.clear()
 var libres:Array=[]
 for b in bordes:
  if not b.calle:continue
  var u:Vector2=(b.b-b.a).normalized();var n=Vector2(u.y,-u.x);var largo:float=b.a.distance_to(b.b)
  if en((b.a+b.b)*.5+n*.3)>=0:n=-n
  var s=2.
  while s<largo-2.:
   libres.append({"q":b.a+u*s,"n":n,"h":b.suelo});s+=3.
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
   var zona=zona_de(v(c.q-c.n*3.6,c.h))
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
   var meta=v(c.q-c.n*dentro,c.h)
   if nivel.blocked(meta,.8):continue
   for extra in [2.,2.8,3.8]:
    var alto:float=c.h-p.y;var vy=sqrt(2.*GRAVEDAD*(alto+extra))
    var t=(vy+sqrt(vy*vy-2.*GRAVEDAD*alto))/GRAVEDAD
    var vel=(meta-p)*Vector3(1,0,1)/t
    if vuela(p,vel,vy) and vuela(p+vel.normalized()*.7,vel,vy) and vuela(p-vel.normalized()*.7,vel,vy) and vuela(p+vel.normalized().cross(UP)*.7,vel,vy) and vuela(p-vel.normalized().cross(UP)*.7,vel,vy):
     return {"p":p,"v":vel,"vy":vy,"meta":meta}
 return {}
func vuela(p:Vector3,vel:Vector3,vy:float)->bool:
 for i in 200:
  p+=vel/60.;vy-=GRAVEDAD/60.
  if nivel.blocked(p,.37):return false
  var suelo:float=nivel.surface(p.x,p.z,p.y)
  p.y+=vy/60.
  if vy<0. and p.y<=suelo:return suelo>7. and en(xy(p))>=0 and absf(lista[en(xy(p))].h-suelo)<.05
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
 if i>=0 and p.y>=lista[i].h-.03:alto=lista[i].h
 for w:Array in nivel.cells.get(Vector2i((q/8.).floor()),[]):
  if w[4]!=null or w[3]<7. or w[3]>=100. or p.y<w[3] or w[3]<=alto:continue
  var cerca:Vector2=w[0] if w[2]>0. else Geometry2D.get_closest_point_to_segment(q,w[0],w[1])
  if cerca.distance_squared_to(q)<(PIE+w[2])**2:alto=w[3]+.001
 return maxf(alto,tabla_en(p))
func sobre(p:Vector3)->bool:
 var i=en(xy(p))
 return (i>=0 and p.y>=lista[i].h-.03) or tabla_en(p)>-INF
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
# El forjado tapa la vista entre la calle o el portal y quien va por arriba.
func tapa(a:Vector3,b:Vector3)->bool:
 if maxf(a.y,b.y)<8. or absf(a.y-b.y)<.01:return false
 var de=xy(a);var hasta=xy(b);var caja=Rect2(de,Vector2.ZERO).expand(hasta).grow(.01)
 for t in lista:
  if (a.y<t.h)==(b.y<t.h) or not t.caja.intersects(caja):continue
  if Geometry2D.is_point_in_polygon(de.lerp(hasta,(t.h-a.y)/(b.y-a.y)),t.pol):return true
 return false

# --- Vista --------------------------------------------------------------------
func montar(parent:Node3D,heat):
 if parent.has_node("TejadosArcade"):parent.get_node("TejadosArcade").free()
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_uv(Vector2.ZERO)
 for t in lista:
  st.set_color(Color(t.tinta,0.))
  for k in t.tri:st.add_vertex(v(t.pol[k],t.h))
 for b in bordes:
  var u=(b.b-b.a).normalized();var n=Vector2(u.y,-u.x)*.13
  var cal=Color(b.tinta.lerp(Color("b9a78d"),.6),1.)
  if b.calle or b.de==0.:
   # Pretil con grosor: cara interior y albardilla.
   for s in [-1.,1.]:
    var d=n*s*(0. if b.calle and en((b.a+b.b)*.5+n*s)<0 else 1.)
    pared(st,b.a+d,b.b+d,b.suelo if d!=Vector2.ZERO or b.calle else b.de,b.h,cal)
   cuadro(st,v(b.a-n,b.h),v(b.b-n,b.h),v(b.b+n,b.h),v(b.a+n,b.h),cal.lightened(.14))
  if not b.calle:pared(st,b.a,b.b,b.de,b.h,Color(b.tinta.lerp(Color("9a8a78"),.55),1.))
 for c in chimeneas:
  var u=Vector2.from_angle(c.giro)*.34;var w=Vector2(-u.y,u.x);var tinta=Color(Color("b7a58c"),1.)
  var p=[c.q+u+w,c.q-u+w,c.q-u-w,c.q+u-w];var tope:float=c.h+c.alto
  for i in 4:pared(st,p[i],p[(i+1)%4],c.h,tope,tinta)
  for i in 4:pared(st,c.q+(p[i]-c.q)*1.25,c.q+(p[(i+1)%4]-c.q)*1.25,tope-.16,tope,tinta.darkened(.3))
  cuadro(st,v(c.q+(p[0]-c.q)*1.25,tope),v(c.q+(p[1]-c.q)*1.25,tope),v(c.q+(p[2]-c.q)*1.25,tope),v(c.q+(p[3]-c.q)*1.25,tope),Color(.05,.04,.04,1.))
 for t in tablas:
  for i in t.p.size()-1:listones(st,t.p[i],t.p[i+1],i)
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/tejados.gdshader")
 mat.set_shader_parameter("heat",heat);mat.set_shader_parameter("paleta_arcade",1.);mat.set_shader_parameter("noche_cine",1.)
 var m=MeshInstance3D.new();m.name="TejadosArcade";m.mesh=st.commit();m.material_override=mat
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;parent.add_child(m)
 montar_subidas(parent)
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
 var col=Color(Color("8a6238").lerp(Color("5e4128"),fposmod(serie*.37,1.)),.5)
 var o=[a-m,a+m,b+m,b-m]
 for cara in [[o[0],o[1],o[2],o[3]],[o[0]-g,o[1]-g,o[2]-g,o[3]-g],[o[0],o[3],o[3]-g,o[0]-g],[o[1],o[2],o[2]-g,o[1]-g],[o[0],o[1],o[1]-g,o[0]-g],[o[3],o[2],o[2]-g,o[3]-g]]:
  st.set_color(col)
  var uv=[Vector2(0,serie),Vector2(0,serie+.9),Vector2(largo,serie+.9),Vector2(largo,serie)]
  for i in [0,1,2,0,2,3]:st.set_uv(uv[i]);st.add_vertex(cara[i])
 st.set_uv(Vector2.ZERO)
func montar_subidas(parent:Node3D):
 if parent.has_node("SubidasArcade"):parent.get_node("SubidasArcade").free()
 var raiz=Node3D.new();raiz.name="SubidasArcade";parent.add_child(raiz)
 for s in subidas:preload("res://noche/arcade/impulsos.gd").plataforma(raiz,s.p,true,atan2(s.v.x,s.v.z))
func pared(st,a:Vector2,b:Vector2,y0:float,y1:float,col:Color):
 var x0:float=a.x*.83+a.y*1.31;var x1:float=x0+a.distance_to(b);st.set_color(col)
 for f in [[a,y1,x0],[b,y1,x1],[b,y0,x1],[a,y1,x0],[b,y0,x1],[a,y0,x0]]:st.set_uv(Vector2(f[2],f[1]));st.add_vertex(v(f[0],f[1]))
 st.set_uv(Vector2.ZERO)
func cuadro(st,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 st.set_color(col)
 for p in [a,b,c,a,c,d]:st.add_vertex(p)
