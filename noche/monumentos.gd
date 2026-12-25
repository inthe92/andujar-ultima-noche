extends RefCounted
# Ayuntamiento, San Miguel, Correos y capilla: la lámina dibuja el alzado y aquí se
# le da el cuerpo que asoma por encima de la cornisa (chapitel, pináculos, frontón,
# balaustrada, torre). Las medidas salen de los píxeles de cada atlas y las comparten
# las cubiertas del Arcade, para que lo que se pisa coincida con lo que se ve.
const UP=Vector3.UP
const CAPILLA=Vector2(768,960)
const CAPILLA_X=Vector2(22,747) # caras exteriores de los contrafuertes
const CAPILLA_CORNISA=295.
const PINACULOS=[36.,210.,562.,733.]
const AGUJA_X=Vector2(309,459)
const PALACIO=Vector2(1288,552)
const PALACIO_X=Vector2(14,1275)
const PALACIO_CORNISA=118.
const FRONTON=Vector2(511,777)
const FONDO_FRONTON=3.2
const TORRE=.305 # parte del frente que ocupa la torre de San Miguel
const NAVE=14.
const CORTE=12. # casa que cierra cada calle cortada
const SAN_MIGUEL=Vector2(896,1120)
const NAVE_PX=Rect2(264,656,596,464)
const CORREOS=Vector2(1288,444)
const VANO=Vector2(537,752)
const CUERPO=Vector2(425,863)
const CORNISA_ALA=134.
const CORNISA_CUERPO=85.
const ARRANQUE=345. # donde el arco deja de ser jamba
const CLAVE=250.
var c
var l
func preparar(town,level):c=town;l=level

# --- Medidas -----------------------------------------------------------------
# Altura del suelo de cubierta que pide cada fachada.
static func cota(nivel,e)->float:
 match e[3]:
  "san_miguel":return NAVE
  "capilla":return e[2]*(1.-CAPILLA_CORNISA/CAPILLA.y)
  "palacio":return nivel.Roof.HEIGHT
 return e[2]
static func fuera(a:Vector3,b:Vector3)->Vector3:return a.direction_to(b).cross(UP)
# Cuerpo central de Correos: más ancho que el paso, con la misma escala del arco.
static func correos(nivel)->Dictionary:
 var pasos=nivel.edges.filter(func(e):return e[3]=="paso")
 if pasos.size()!=2:return {}
 var a:Vector3=pasos[0][1];var b:Vector3=pasos[1][0];var u=a.direction_to(b);var ancho=a.distance_to(b)
 var m=ancho/(VANO.y-VANO.x);var alto:float=pasos[0][2];var y=alto/(CORREOS.y-CORNISA_ALA)
 return {"a":a,"b":b,"ra":pasos[0][0],"rb":pasos[1][1],"u":u,"ancho":ancho,"m":m,"y":y,"alto":alto,
  "izquierda":(VANO.x-CUERPO.x)*m,"derecha":(CUERPO.y-VANO.y)*m,"cuerpo":(CORREOS.y-CORNISA_CUERPO)*y}
# Lo que sobresale de las cubiertas y no se atraviesa: centro, radio y altura.
static func estorbos(nivel)->Array:
 var lista:Array=[]
 for e in nivel.edges:
  var a:Vector3=e[0];var b:Vector3=e[1];var u=a.direction_to(b);var n=fuera(a,b);var w=a.distance_to(b)
  if e[3]=="capilla":
   var m=w/(CAPILLA_X.y-CAPILLA_X.x);var lado=(AGUJA_X.y-AGUJA_X.x)*m
   var q=a+u*((AGUJA_X.x+AGUJA_X.y)*.5-CAPILLA_X.x)*m-n*lado*.5
   lista.append([q,lado*.56,e[2]*.95])
   for x in PINACULOS:lista.append([a+u*(x-CAPILLA_X.x)*m-n*.28,.24,e[2]*.83])
  elif e[3]=="palacio":
   for x in [-2.5,0.,2.5]:lista.append([(a+b)*.5+u*x-n*FONDO_FRONTON*.5,1.6,nivel.Roof.HEIGHT+2.6-absf(x)*.5])
 return lista

# --- Piezas --------------------------------------------------------------------
func cara(tex:String,p:Array,uv:Array,col:=Color.WHITE):
 var st=c.lote(tex,(p[0]+p[2])*.5)
 for i in ([0,1,2,0,2,3] if p.size()==4 else [0,1,2]):
  st.set_color(col);st.set_uv(uv[i]);st.add_vertex(p[i])
static func esquinas(r:Rect2)->Array:return [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
static func trozo(px:Rect2,tam:Vector2)->Rect2:return Rect2(px.position/tam,px.size/tam)
static func planta(q:Vector3,u:Vector3,n:Vector3,lado:float)->Array:
 return [q+(-u+n)*lado*.5,q+(u+n)*lado*.5,q+(u-n)*lado*.5,q+(-u-n)*lado*.5]
func caja(tex:String,base:Array,y0:float,y1:float,uv:Rect2,col:=Color.WHITE):
 for i in 4:
  var p:Vector3=base[i];var q:Vector3=base[(i+1)%4]
  cara(tex,[p+UP*y1,q+UP*y1,q+UP*y0,p+UP*y0],esquinas(uv),col)
func tapa(tex:String,base:Array,y:float,col:=Color.WHITE):
 cara(tex,base.map(func(p):return p+UP*y),esquinas(Rect2(0,0,1,1)),col)
func aguja(tex:String,base:Array,y0:float,y1:float,punta:Vector2,izq:Vector2,der:Vector2,col:=Color.WHITE):
 var centro=(base[0]+base[2])*.5+UP*y1
 for i in 4:cara(tex,[centro,base[(i+1)%4]+UP*y0,base[i]+UP*y0],[punta,der,izq],col)
# Una silueta calada vista por los dos lados: cruces y remates.
func cruzada(tex:String,q:Vector3,u:Vector3,n:Vector3,ancho:float,y0:float,y1:float,uv:Rect2):
 for d in [u,n]:cara(tex,[q-d*ancho*.5+UP*y1,q+d*ancho*.5+UP*y1,q+d*ancho*.5+UP*y0,q-d*ancho*.5+UP*y0],esquinas(uv))

# --- Capilla de la Virgen de la Cabeza --------------------------------------------
func capilla(a:Vector3,b:Vector3,h:float):
 var u=a.direction_to(b);var n=fuera(a,b);var w=a.distance_to(b)
 var m=w/(CAPILLA_X.y-CAPILLA_X.x);var y=h/CAPILLA.y;var nave=h-CAPILLA_CORNISA*y
 c.wall("capilla",(a+b)*.5,u,w,nave,trozo(Rect2(CAPILLA_X.x,CAPILLA_CORNISA,CAPILLA_X.y-CAPILLA_X.x,CAPILLA.y-CAPILLA_CORNISA),CAPILLA))
 for x in PINACULOS:
  var q=a+u*(x-CAPILLA_X.x)*m-n*.28;var base=planta(q,u,n,24.*m)
  caja("capilla",base,nave-.05,h-222.*y,trozo(Rect2(x-12.,222.,24.,73.),CAPILLA))
  aguja("capilla",planta(q,u,n,30.*m),h-222.*y,h-160.*y,Vector2(x,160.)/CAPILLA,Vector2(x-14.,222.)/CAPILLA,Vector2(x+14.,222.)/CAPILLA)
 # Campanario: cuatro caras con sus campanas, cornisa y chapitel de piedra.
 var lado=(AGUJA_X.y-AGUJA_X.x)*m;var medio=(AGUJA_X.x+AGUJA_X.y)*.5
 var eje=a+u*(medio-CAPILLA_X.x)*m-n*lado*.5;var cuerpo=planta(eje,u,n,lado);var vuelo=planta(eje,u,n,lado*1.1)
 caja("capilla",cuerpo,nave-.05,h-177.*y,trozo(Rect2(AGUJA_X.x,177.,AGUJA_X.y-AGUJA_X.x,118.),CAPILLA))
 caja("capilla",vuelo,h-177.*y,h-166.*y,trozo(Rect2(301.,166.,166.,11.),CAPILLA))
 tapa("caliza",vuelo,h-177.*y,Color("8d7a60"));tapa("caliza",vuelo,h-166.*y,Color("c9b091"))
 aguja("capilla",planta(eje,u,n,lado*.98),h-166.*y,h-48.*y,Vector2(medio,48.)/CAPILLA,Vector2(312.,165.)/CAPILLA,Vector2(456.,165.)/CAPILLA)
 cruzada("capilla",eje,u,n,34.*m,h-49.*y,h,trozo(Rect2(medio-17.,0.,34.,49.),CAPILLA))

# --- Ayuntamiento --------------------------------------------------------------------
func palacio(a:Vector3,b:Vector3,h:float):
 var u=a.direction_to(b);var n=fuera(a,b);var w=a.distance_to(b);var mid=(a+b)*.5
 var x0=PALACIO_X.x/PALACIO.x;var ux=(PALACIO_X.y-PALACIO_X.x)/PALACIO.x
 if l.has_roof:
  # Keep the original atlas aligned, leaving a gap only at the scaffold.
  var cut=1.-l.Roof.HEIGHT/h
  c.wall("palacio",mid,u,w,l.Roof.HEIGHT,Rect2(x0,cut,ux,1.-cut))
  for span in [[-w*.5,l.Roof.LEFT],[l.Roof.LADDER,w*.5]]:
   var width=span[1]-span[0]
   var base=mid-u*(span[0]+span[1])*.5+UP*l.Roof.HEIGHT
   c.wall("palacio",base,u,width,h-l.Roof.HEIGHT,Rect2(x0+ux*(.5-span[1]/w),0,ux*width/w,cut),Color.WHITE,true)
  return
 c.wall("palacio",mid,u,w,h,Rect2(x0,0,ux,1))
 var m=w/(PALACIO_X.y-PALACIO_X.x);var y=h/PALACIO.y;var cornisa=h-PALACIO_CORNISA*y;var riel=h-79.*y
 # La balaustrada tiene grueso: otra hilada de balaustres por dentro y su pasamanos.
 for tramo in [Vector2(PALACIO_X.x,FRONTON.x),Vector2(FRONTON.y,PALACIO_X.y)]:
  var p=a+u*(tramo.x-PALACIO_X.x)*m;var q=a+u*(tramo.y-PALACIO_X.x)*m;var d=-n*.34
  cara("palacio",[p+d+UP*riel,q+d+UP*riel,q+d+UP*cornisa,p+d+UP*cornisa],esquinas(trozo(Rect2(tramo.x,79.,tramo.y-tramo.x,39.),PALACIO)))
  cara("caliza",[p+d*1.15+UP*(riel+.01),q+d*1.15+UP*(riel+.01),q+UP*(riel+.01),p+UP*(riel+.01)],esquinas(Rect2(0,0,1,1)),Color("cdb287"))
 # Frontón: dos faldones de piedra y su espalda.
 var izq=a+u*(FRONTON.x-PALACIO_X.x)*m;var der=a+u*(FRONTON.y-PALACIO_X.x)*m;var cima=(izq+der)*.5+UP*(h-33.*y);var hondo=-n*FONDO_FRONTON
 izq+=UP*(cornisa-.02);der+=UP*(cornisa-.02)
 for lado in [izq,der]:cara("caliza",[cima,lado,lado+hondo,cima+hondo],esquinas(Rect2(0,0,1,1)),Color("c2a67c"))
 cara("sillar",[cima+hondo,der+hondo,izq+hondo],[Vector2(.5,0),Vector2(1,1),Vector2(0,1)],Color("b99a72"))

# --- San Miguel --------------------------------------------------------------------
func san_miguel(a:Vector3,b:Vector3,h:float):
 var u=a.direction_to(b);var w=a.distance_to(b);var foot=a+u*(w*TORRE)
 c.wall("san_miguel",(foot+b)*.5,u,w*(1.-TORRE),NAVE,trozo(NAVE_PX,SAN_MIGUEL))
 var back=a-fuera(a,b)*9.3
 for edge in l.edges:
  if edge[3]=="torre" and edge[1].is_equal_approx(a):back=edge[0]
 torre([a,foot,foot+back-a,back],h)
# Closed stepped courses share vertices even when the perimeter is edited.
# Cada fila: cota en la lámina, planta respecto a la base y franja de la lámina.
func torre(base:Array,h:float):
 var center=(base[0]+base[2])*.5
 var prev=base
 var low=0.
 for row in [[523.,1.,18.,264.],[502.,1.07,9.,273.],[332.,.89,33.,251.],[311.,.985,21.,263.],[189.,.79,46.,239.],[170.,.87,35.,251.]]:
  var alto=1.-row[0]/SAN_MIGUEL.y
  var top=[]
  for p in base:top.append(center+(p-center)*row[1]+UP*h*alto)
  var uv=trozo(Rect2(row[2],row[0],row[3]-row[2],(alto-low)*SAN_MIGUEL.y),SAN_MIGUEL)
  for i in 4:
   var j=(i+1)%4
   var rise=UP*(alto-low)*h
   if low>0.:c.quad("sillar",prev[i],prev[j],top[j]-rise,top[i]-rise,Rect2(0,0,1,1),Color("be8666"))
   c.quad("san_miguel",top[i],top[j],top[j]-rise,top[i]-rise,uv)
  prev=top
  low=alto
 aguja("san_miguel",prev.map(func(p):return p*Vector3(1,0,1)),h*low,h*(1.-54./SAN_MIGUEL.y),Vector2(142,58)/SAN_MIGUEL,Vector2(38,166)/SAN_MIGUEL,Vector2(247,166)/SAN_MIGUEL)
 var apex=center+UP*h*(1.-56./SAN_MIGUEL.y)
 for dir in [Vector3.RIGHT,Vector3.BACK]:
  c.wall("",apex,dir,.13,1.38,Rect2(0,0,1,1),Color("5b4034"))
  c.wall("",apex+UP*.84,dir,.94,.13,Rect2(0,0,1,1),Color("5b4034"))

# --- Arco de Correos ----------------------------------------------------------------
func arco():
 var d=correos(l)
 if d.is_empty():return
 var u:Vector3=d.u;var m:float=d.m;var y:float=d.y
 for cabo in [[d.a,d.b],[d.ra,d.rb]]:
  # Las dos caras se dibujan mirando a su calle; por dentro sólo se ve el intradós.
  var p:Vector3=cabo[0];var q:Vector3=cabo[1]
  c.wall("correos",(p+q)*.5+u*(d.derecha-d.izquierda)*.5,u,(CUERPO.y-CUERPO.x)*m,d.cuerpo,trozo(Rect2(CUERPO.x,CORNISA_CUERPO,CUERPO.y-CUERPO.x,CORREOS.y-CORNISA_CUERPO),CORREOS))
  # Las alas acaban donde acaba su manzana: la lámina se ajusta entre pilastras.
  for ala in [[p,-u,d.izquierda,Vector2(16,424)],[q,u,d.derecha,Vector2(864,1272)]]:
   var fin:Vector3=ala[0]
   for e in l.edges:
    if e[3]!="correos":continue
    for par in [[e[0],e[1]],[e[1],e[0]]]:
     if par[0].distance_to(ala[0])<.3 and par[0].direction_to(par[1]).dot(ala[1])>.9:fin=par[1]
   var ini:Vector3=ala[0]+ala[1]*ala[2]
   var largo=(fin-ini).dot(ala[1])
   if largo<.5:continue
   var eje=ini.direction_to(fin)*(1. if ala[1].dot(u)>0. else -1.)
   c.wall("correos",(ini+fin)*.5,eje,ini.distance_to(fin),d.alto,trozo(Rect2(ala[3].x,CORNISA_ALA,ala[3].y-ala[3].x,CORREOS.y-CORNISA_ALA),CORREOS))
 var centre=(d.a+d.b)*.5;var rear=(d.ra+d.rb)*.5;var salmer=(CORREOS.y-ARRANQUE)*y;var flecha=(ARRANQUE-CLAVE)*y
 for par in [[d.a,d.ra],[d.b,d.rb]]:
  c.wall("sillar",(par[0]+par[1])*.5,par[0].direction_to(par[1]),par[0].distance_to(par[1]),salmer,Rect2(0,0,1,1),Color("c49579"))
 for j in 20:
  var x=u*cos(j*PI/20.)*d.ancho*.5+UP*(salmer+sin(j*PI/20.)*flecha)
  var z=u*cos((j+1)*PI/20.)*d.ancho*.5+UP*(salmer+sin((j+1)*PI/20.)*flecha)
  c.quad("sillar",centre+x,centre+z,rear+z,rear+x,Rect2(0,0,1,1),Color("ceb392"))
