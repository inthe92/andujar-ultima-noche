extends RefCounted
## La cuadrilla de La Subida: el Tonelero, que te lanza los barriles; el Carretero, que te
## cierra el paso detrás de una rueda; y el Jabalí, que cruza la carretera desde el monte.
## Los tres avisan antes y los tres tienen su truco: al barril se le dispara en las manos,
## a la rueda hay que romperla o esperar a que la aparte, y el jabalí se estampa solo.
const UP=Vector3.UP
const GREMIO=["tonelero","carretero","jabali"]
const CUPO=[{"tonelero":1},{"jabali":2,"tonelero":1},{"carretero":1,"jabali":2,"tonelero":1},{"carretero":2,"jabali":3,"tonelero":2}] # por oleada
const TOPE={"tonelero":2,"carretero":1,"jabali":2}
const TOPE_TODOS=3
const PARTE=.20 # de los que van saliendo, mientras quede cupo
const PARTE_MAYOR=.22
const MAYOR={"alto":1.24,"vida":2.6,"golpe":1.35}
const LETREROS={"tonelero":"¡EL TONELERO!  DISPÁRALE AL BARRIL","carretero":"¡EL CARRETERO!  RÓMPELE LA RUEDA","jabali":"¡JABALÍ!  QUE SE ESTAMPE"}
# Jabalí
const ESCARBA=.85
const FIJA=.30 # de aquí en adelante ya no corrige
const GALOPE=11.5
const PASA=6.5 # metros que sigue después de ti
const ATURDE=1.7
const ALCANCE_JABALI=1.05
# Carretero
const RUEDA=.55 # aguante de la rueda, en partes de su vida
const TAPA=.12 # lo que pasa por entre los radios
const APUNTA=.65
const EMBISTE=8.5
enum {LIBRE,AVISA,CORRE,CHOCA,ROMPE,RUGE}
var salidos:Dictionary={}
var vistos:Dictionary={}
var ola:=-1
var golpes:=0
var estampados:=0
var ruedas:=0
var en_las_manos:=0
var sonidos:Array=[]
var azar:=RandomNumberGenerator.new()
func reiniciar(d):
 salidos.clear();vistos.clear();ola=-1;golpes=0;estampados=0;ruedas=0;en_las_manos=0;sonidos.clear();azar.randomize()
 # Sus dibujos se cargan al entrar en el mapa, no en plena oleada.
 for a in GREMIO:
  if d.demonios.manifest.has(a):
   for n in d.demonios.manifest[a].files:d.demonios.textura(a,n)
static func vivos(sim,alias:="")->int:return sim.enemies.filter(func(e):return e.life>0 and e.get("brutal","") in GREMIO and (alias=="" or e.brutal==alias)).size()

# A quién le toca salir y por dónde. Vacío: un demonio corriente.
func turno(sim,d,p)->Dictionary:
 if d.cuesta==null:return {}
 if ola!=d.ronda:ola=d.ronda;salidos.clear()
 var cupo:Dictionary=CUPO[clampi(ola-1,0,CUPO.size()-1)]
 if azar.randf()>PARTE or vivos(sim)>=TOPE_TODOS:return {}
 var bolsa:Array=cupo.keys().filter(func(a):return d.demonios.manifest.has(a) and int(salidos.get(a,0))<int(cupo[a]) and vivos(sim,a)<int(TOPE[a]))
 if bolsa.is_empty():return {}
 var a:String=bolsa[azar.randi_range(0,bolsa.size()-1)];var at:Vector3=monte(d,p) if a=="jabali" else d.punto(sim,p)
 if at==Vector3.INF:return {}
 salidos[a]=int(salidos.get(a,0))+1
 return {"a":a,"p":at}
# Entre las jaras del lado del monte, donde no esté pegado a ti.
func monte(d,p)->Vector3:
 var l=d.cuesta.l;var campo:Vector2=d.cuesta.tramo();var yo:Vector2=l.de(p.p)
 for i in 40:
  var s:float=clampf(yo.x+azar.randf_range(-5.,15.),campo.x,campo.y);var at:Vector3=l.en(l.sitio(s,-l.ancho(s)+azar.randf_range(1.4,5.5)))
  if at.distance_to(p.p)>7. and not l.blocked(at,.74):return at
 return Vector3.INF
func presentar(d,e):
 if e.brutal in GREMIO and not vistos.has(e.brutal):vistos[e.brutal]=true;d.anuncio=LETREROS[e.brutal];d.aviso=3.
 # Los mayores, a partir de la tercera oleada: el mismo, más grande y de fuego azul.
 if d.ronda>=3 and azar.randf()<PARTE_MAYOR:crecer(e)
func crecer(e):
 e.mayor=true;e.brutal_altura*=MAYOR.alto;e.brutal_radio*=1.12;e.life=roundi(e.life*MAYOR.vida);e.brutal_dmg=ceili(e.brutal_dmg*MAYOR.golpe)
 if e.has("gremio"):e.gremio.rueda=e.life*RUEDA if e.brutal=="carretero" else 0.
static func ficha(e):
 e.erase("mayor");e.erase("gremio")
 if e.brutal in ["carretero","jabali"]:e.gremio={"modo":LIBRE,"t":0.,"reloj":1.4,"rumbo":Vector3.BACK,"queda":0.,"dados":[],"rueda":e.life*RUEDA if e.brutal=="carretero" else 0.,"tapa":0.}

# Devuelve verdadero cuando se mueve por su cuenta.
func mover(sim,d,e,dt:float)->bool:
 var g:Dictionary=e.gremio
 if e.get("jefe_arcade",false):return false
 g.reloj-=dt;g.tapa=maxf(0.,g.tapa-dt)
 if g.modo==LIBRE:
  e.pose_ley="CUBRE" if g.tapa>0. and g.rueda>0. and e.charge<=0. and e.release<=0. else ""
  if g.reloj>0. or e.charge>0. or e.release>0. or (e.brutal=="carretero" and g.rueda<=0.):return false
  g.reloj=.25;var p=presa(sim,e)
  if p==null:return false
  var v:Vector3=(p.p-e.p)*Vector3(1,0,1);var r:float=v.length();var lejos:Array=[4.5,14.] if e.brutal=="jabali" else [4.,10.]
  if r<lejos[0] or r>lejos[1] or absf(p.p.y-e.p.y)>2.5 or not despejado(sim,e,v/r,r):return false
  # De uno en uno: nunca dos a la carrera.
  if sim.enemies.any(func(o):return o.life>0 and o.has("gremio") and o.gremio.modo in [AVISA,CORRE]):return false
  g.modo=AVISA;g.t=ESCARBA if e.brutal=="jabali" else APUNTA;g.rumbo=v/r;g.queda=r+PASA*(1. if e.brutal=="jabali" else .3)
  e.pose_ley="ESCARBA" if e.brutal=="jabali" else "CUBRE";sonidos.append(["siseo",-7.,.55 if e.brutal=="jabali" else .7])
 g.t-=dt
 match int(g.modo):
  AVISA:
   if g.t>FIJA:
    var p=presa(sim,e)
    if p!=null:
     var v:Vector3=(p.p-e.p)*Vector3(1,0,1)
     if v.length()>1.:g.rumbo=v.normalized();g.queda=v.length()+PASA*(1. if e.brutal=="jabali" else .3)
   elif e.brutal=="jabali":e.pose_ley="AGACHA"
   e.brutal_rumbo=g.rumbo;sim.move_enemy(e,Vector3.ZERO,dt)
   if g.t<=0.:g.modo=CORRE;g.dados=[];g.t=3.;e.pose_ley="" if e.brutal=="jabali" else "EMBISTE";sonidos.append(["descarga",-9.,.6])
  CORRE:correr(sim,d,e,g,dt)
  CHOCA:
   sim.move_enemy(e,Vector3.ZERO,dt)
   if g.t<=0.:soltar(e,g,azar.randf_range(1.8,3.))
  ROMPE:
   sim.move_enemy(e,Vector3.ZERO,dt)
   if g.t<=0.:g.modo=RUGE;g.t=.55;e.pose_ley="RUGE"
  RUGE:
   sim.move_enemy(e,Vector3.ZERO,dt)
   if g.t<=0.:soltar(e,g,99.)
 return true
func soltar(e,g,reloj:float):g.modo=LIBRE;g.reloj=reloj;e.pose_ley="";e.delay=maxf(e.delay,.35)
func presa(sim,e):
 var p=null
 for q in sim.players.values():
  if q.hp>0 and (p==null or q.p.distance_squared_to(e.p)<p.p.distance_squared_to(e.p)):p=q
 return p if p!=null and sim.level.visible(e.p+UP*1.1,p.p+UP) else null
static func despejado(sim,e,rumbo:Vector3,r:float)->bool:
 var x:=1.
 while x<r:
  var q:Vector3=e.p+rumbo*x;q.y=sim.level.surface(q.x,q.z,e.p.y+.6)
  if sim.level.blocked(q,.55):return false
  x+=1.
 return true
func correr(sim,d,e,g,dt:float):
 var cerdo:bool=e.brutal=="jabali";var antes:Vector3=e.p;var v:float=(GALOPE if cerdo else EMBISTE)
 sim.move_enemy(e,g.rumbo,dt,v);var hecho:float=((e.p-antes)*Vector3(1,0,1)).dot(g.rumbo);g.queda-=v*dt;e.brutal_rumbo=g.rumbo
 for p in sim.players.values():
  var u:Vector3=p.p-e.p
  if p.hp<=0 or g.dados.has(p) or Vector2(u.x,u.z).length()>ALCANCE_JABALI+float(e.brutal_radio)*.3 or u.y>1.05 or u.y<-1.:continue
  g.dados.append(p);var vida:int=p.hp+p.armour;sim.wound(p,e.brutal_dmg if cerdo else ceili(e.brutal_dmg*.7),e.p-p.p)
  if p.hp+p.armour<vida:golpes+=1;p.v=g.rumbo*7.+g.rumbo.cross(UP)*(3. if g.rumbo.cross(UP).dot(u)>0. else -3.);sonidos.append(["descarga",-5.,.5])
  if not cerdo:soltar(e,g,azar.randf_range(5.,7.));return
 # A su paso se lleva por delante a los suyos.
 if cerdo and sim.players.has(1):
  for o in sim.enemies.duplicate():
   if o.life<=0 or o.id==e.id or o.has("carro") or o.has("brote") or g.dados.has(o.id) or o.p.distance_squared_to(e.p)>1.3:continue
   g.dados.append(o.id);d.resaca.dano(sim,d,sim.players[1],o,45.,-1,false,true)
 if hecho<v*dt*.62:
  if cerdo:
   g.modo=CHOCA;g.t=ATURDE;e.pose_ley="DUELE";estampados+=1;d.resaca.graficos.crear(e.p+g.rumbo*.6+UP*.8,d.resaca.graficos.HUMO,2.2);sonidos.append(["descarga",-3.,.45])
  else:soltar(e,g,azar.randf_range(4.,6.))
 elif g.queda<=0.:soltar(e,g,azar.randf_range(2.2,3.8) if cerdo else azar.randf_range(5.,7.))

# El barril sale de sus manos: por el aire si te lo lanza, o rodando si lo empuja.
func tirar(sim,d,e,target):
 if target==null or target.has("life"):return
 var R=d.cuesta.rodantes
 for i in (2 if e.get("mayor",false) else 1):R.lanzar(e.p,target.p,float(e.brutal_altura),e.get("especial_alt",false),(float(i)-.5)*1.9 if e.get("mayor",false) else 0.)
 sonidos.append(["descarga",-9.,.62])
# Lo que de verdad le llega de un golpe.
func dano(sim,d,p,e,cantidad:float,gun:int,rival:bool)->float:
 if e.brutal=="tonelero":
  if rival or gun<0 or e.charge<=0. or e.charge>float(e.brutal_windup)-.12:return cantidad
  # ¡En las manos!
  e.charge=0.;e.release=0.;e.delay=2.4;en_las_manos+=1;d.anuncio="¡EN SUS MANOS!";d.aviso=1.2
  d.acciones.explotar(sim,d,p,e.p+UP*float(e.brutal_altura)*.55+e.brutal_rumbo*.4,3.4,120.*d.bendiciones.factor_barril());return cantidad
 if not e.has("gremio"):return cantidad
 var g:Dictionary=e.gremio
 if e.brutal=="jabali":return cantidad*(1.7 if g.modo==CHOCA else 1.)
 if g.rueda<=0. or rival or e.get("jefe_arcade",false):return cantidad
 # Con la vara en alto aparta la rueda: pecho al descubierto. Y por la espalda, claro.
 var hacia:Vector3=(p.p-e.p)*Vector3(1,0,1)
 if g.modo==LIBRE and (e.charge>0. or e.release>0.) or gun>=0 and hacia.length()>.4 and hacia.normalized().dot(e.brutal_rumbo)<.2:return cantidad
 g.rueda-=cantidad*(1.8 if gun<0 else 1.);g.tapa=.4
 if g.rueda<=0.:
  g.rueda=0.;ruedas+=1;g.modo=ROMPE;g.t=.7;e.pose_ley="ROMPE";e.charge=0.;e.release=0.;e.brutal_velocidad*=1.55;e.brutal_cd*=.7
  d.resaca.graficos.crear(e.p+UP*1.2+e.brutal_rumbo*.5,d.resaca.graficos.EXPLOSION,2.);sonidos.append(["descarga",-3.,.75]);d.anuncio="¡SIN RUEDA!";d.aviso=1.2
 return cantidad*TAPA
# Por dónde va a cruzar, mientras escarba: huellas de pezuña en brasa que se encienden una
# tras otra hacia ti. El Carretero deja la rodada de su rueda.
const PISADA=.62
func pintar(pon:Callable,sim,l,reloj:float):
 for e in sim.enemies:
  if e.life<=0 or not e.has("gremio") or e.gremio.modo!=AVISA:continue
  var g=e.gremio;var cerdo:bool=e.brutal=="jabali";var f:Vector3=g.rumbo;var x:Vector3=f.cross(UP);var total:float=ESCARBA if cerdo else APUNTA
  var n:int=clampi(int(float(g.queda)/PISADA),4,30);var frente:float=clampf((total-g.t)/(total-FIJA*.6),0.,1.)*n;var fijo:bool=g.t<=FIJA
  for i in n:
   if i>frente:break
   # Prende fuerte y se queda en ascua; por todas corre un pulso. Al fijar el rumbo, arden.
   var k:float=.80+.10*sin(reloj*14.-i*.9)+maxf(0.,1.-(frente-i)*.35)*.9
   if fijo:k=1.3+.3*sin(reloj*30.-i*.8)
   k*=1.-.2*i/n;var c:Vector3=e.p+f*(PISADA*(i+1.))
   if cerdo:
    # Dos uñas en punta y, detrás, los dos espolones.
    c+=x*(.17 if i%2==0 else -.17)
    for s in [-1.,1.]:
     marca(pon,l,c,f,x,[[s*.018,-.13],[s*.115,-.10],[s*.03,.17],[s*.095,.06]],k)
     marca(pon,l,c,f,x,[[s*.055,-.22],[s*.10,-.23],[s*.06,-.17],[s*.10,-.18]],k*.8)
   else:
    # La llanta, dos hilos, y un clavo de la rueda cada poco.
    for s in [-1.,1.]:marca(pon,l,c,f,x,[[s*.075,-.31],[s*.105,-.31],[s*.075,.31],[s*.105,.31]],k*.8)
    marca(pon,l,c,f,x,[[0.,-.07],[.03,0.],[-.03,0.],[0.,.07]],k)
static func marca(pon:Callable,l,c:Vector3,f:Vector3,x:Vector3,puntos:Array,k:float):
 var q=[]
 for u in puntos:
  var at:Vector3=c+x*float(u[0])+f*float(u[1]);at.y=l.cota(at.x,at.z)+.07;q.append(at)
 pon.call(q,[k,k,k,k,k,k])
