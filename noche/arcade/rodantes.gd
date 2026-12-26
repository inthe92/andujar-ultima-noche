extends RefCounted
## Los barriles que los demonios echan a rodar en «La Subida»: a por ti, en fila con un
## hueco, en escalera o cruzados desde el monte. Se saltan, se esquivan o se revientan a
## tiros, y entonces la explosión se la llevan ellos. Duelen poco: están para no dejarte quieto.
const UP=Vector3.UP
const MAX=18
const R=.36 # radio, con la escala puesta
const ESCALA=1.16
const VEL=7.5
const PRIMERA=13.
const CADA=[9.,8.,7.,6.5] # por oleada
const PEGADA=9
const AVISO=.95 # los del monte salen de cerca: antes se pinta por dónde
const HUECO=3.9 # metros libres en la fila
enum {BULTO,FILA,ESCALERA,MONTE}
var c # la cuesta
var vivos:Array=[] # {p,p0,s,d,y,vy,giro,giro0,cruza,vivo,espera}
var cola:Array=[] # los que faltan por soltar: {t,d,s,cruza}
var reloj:=PRIMERA
var ola:=-1
var ultimo:=-1
var golpes:=0
var reventados:=0
var visto:=false
var azar=RandomNumberGenerator.new()
var lote:MultiMeshInstance3D
func reiniciar():vivos.clear();cola.clear();reloj=PRIMERA;ola=-1;ultimo=-1;golpes=0;reventados=0;visto=false;azar.randomize()
func suelo(s:float,d:float)->Vector3:return c.rivales.suelo(s,d)
func actualizar(sim,d,p,dt:float):
 if ola!=d.ronda:ola=d.ronda;reloj=PRIMERA;cola.clear()
 for q in cola.duplicate():
  q.t-=dt
  if q.t<=0.:cola.erase(q);soltar(q)
 for b in vivos:mover(sim,d,p,b,dt)
 vivos=vivos.filter(func(b):return b.vivo)
 # En la tregua, nada. Y nunca encima de una carreta que ya se ha decidido.
 if d.pausa>0. or d.ronda<=c.etapa or d.pendientes+sim.enemies.size()<=0:return
 reloj-=dt
 if reloj>0. or c.techo()-c.s<14. or c.rivales.vivas(sim).any(func(e):return e.carro.fija):return
 reloj=CADA[clampi(ola-1,0,3)]*azar.randf_range(.8,1.25);echar(d,p,elegir())
func elegir()->int:
 # La primera oleada enseña dos; nunca la misma dos veces seguidas.
 var n:int=[2,4,4,4][clampi(ola-1,0,3)];var k:int=azar.randi_range(0,n-1)
 if k==ultimo:k=(k+1)%n
 ultimo=k;return k
func echar(d,p,que:int):
 var yo:Vector2=c.l.de(p.p);var a:float=c.l.ancho(c.techo()-4.)-1.4
 match que:
  BULTO:
   for i in 2+mini(2,ola):cola.append({"t":.55*i,"d":NAN,"s":NAN,"cruza":0.})
  FILA:
   # El hueco no cae nunca donde ya estás: hay que moverse, o saltar.
   var hueco:float=clampf(yo.y+azar.randf_range(3.,5.5)*(1. if yo.y<0. else -1.),-a+2.,a-2.);var x:float=-a
   while x<=a:
    if absf(x-hueco)>HUECO*.5:cola.append({"t":.05,"d":x,"s":NAN,"cruza":0.})
    x+=1.75
  ESCALERA:
   var z:float=1. if azar.randf()<.5 else -1.
   for i in 6:cola.append({"t":.32*i,"d":z*lerpf(-a,a,i/5.),"s":NAN,"cruza":0.})
  MONTE:
   for i in 3:cola.append({"t":.5*i,"d":NAN,"s":[0.,3.2,-2.6][i],"cruza":1.})
 if not visto:visto=true;d.anuncio="¡BARRILES!  SÁLTALOS O REVIÉNTALOS";d.aviso=2.8
 c.sonidos.append(["descarga",-10.,.55])
func soltar(q:Dictionary):
 if vivos.size()>=MAX:return
 var b={"y":0.,"vy":0.,"giro":azar.randf()*TAU,"giro0":0.,"cruza":q.cruza,"vivo":true,"espera":0.,"rueda":true}
 if q.cruza!=0.:
  # Por donde el monte deje pasar, lo más cerca posible de ti. Si no hay hueco, no sale.
  b.espera=AVISO;b.d=NAN;var yo:float=c.l.de(ultimo_p).y
  for mas in [0.,.8,-.8,1.6,-1.6,2.4,-2.4]:
   b.s=clampf(c.s+q.s+mas,c.tramo().x,c.tramo().y-2.);var z:float=paso_libre(b.s,yo)
   if z<yo-3.5:b.d=z;break
  if is_nan(b.d):return
 else:
  # Por encima de la barricada, de un empujón.
  b.s=c.techo()+(1. if c.barrera<INF else -1.);b.d=c.l.de(ultimo_p).y if is_nan(q.d) else q.d;b.y=2.7;b.vy=2.4
 b.giro0=b.giro;b.p=suelo(b.s,b.d)+UP*(R+b.y);b.p0=b.p;vivos.append(b)
# El que sale de las manos del Tonelero: por el aire hasta donde estás, o rodando recto.
func lanzar(de:Vector3,a:Vector3,alto:float,rueda:bool,lado:=0.):
 if vivos.size()>=MAX:return
 var o:Vector2=c.l.de(de);var q:Vector2=c.l.de(a)+Vector2(0.,lado);var v:Vector2=q-o;var r:float=maxf(v.length(),1.);v/=r
 var b={"y":0. if rueda else alto*.95,"vy":0.,"giro":azar.randf()*TAU,"giro0":0.,"cruza":0.,"vivo":true,"espera":0.,"rueda":true,"vs":v.x*(10.5 if rueda else 9.5),"vd":v.y*(10.5 if rueda else 9.5),"queda":r+9.,"s":o.x+v.x*.9,"d":o.y+v.y*.9}
 if not rueda:var t:float=r/9.5;b.vy=8.*t-b.y/t
 b.giro0=b.giro;b.p=suelo(b.s,b.d)+UP*(R+b.y);b.p0=b.p;vivos.append(b)
# Desde dónde se llega rodando hasta ti sin darse con nada.
func paso_libre(s:float,yo:float)->float:
 var z:float=yo
 while z>-c.l.ancho(s)+1. and not c.l.tapado(suelo(s,z)+UP*.05,.42):z-=.5
 return z+.5
var ultimo_p:=Vector3.ZERO
func mover(sim,d,p,b,dt:float):
 ultimo_p=p.p;b.p0=b.p;b.giro0=b.giro
 if not b.vivo:return
 if b.espera>0.:b.espera-=dt;return
 var antes:float=b.s
 if b.has("vs"):b.s+=b.vs*dt;b.d+=b.vd*dt;b.queda-=9.5*dt
 elif b.cruza!=0.:b.d+=VEL*.92*dt
 else:b.s-=VEL*dt
 b.giro+=VEL*dt/R;b.vy-=16.*dt;b.y+=b.vy*dt
 if b.y<=0.:b.y=0.;b.vy=absf(b.vy)*.42 if absf(b.vy)>1.4 else azar.randf_range(0.,1.5)
 var base=suelo(b.s,b.d);b.p=base+UP*(R+b.y)
 # Contigo: por encima pasa quien salta.
 if p.hp>0 and Vector2(p.p.x-b.p.x,p.p.z-b.p.z).length()<R+.42 and p.p.y<b.p.y+R*.6 and p.p.y>b.p.y-2.:
  var de:Vector3=(b.p-b.p0)*Vector3(1,0,1);var vida:int=p.hp+p.armour
  sim.wound(p,PEGADA+2*maxi(1,ola),-de.normalized())
  if p.hp+p.armour<vida:golpes+=1;p.v=de.normalized()*5.
  romper(d,b);return
 if (b.cruza!=0. or b.has("vs")) and b.d>c.l.ancho(b.s)-.9 or b.s<maxf(c.lava_s,.5):
  # Al barranco o a la lava.
  b.vivo=false;c.sonidos.append(["siseo",-14.,.8]);return
 if b.has("vs") and (b.queda<=0. or b.s>c.techo()-.6):romper(d,b);return
 if b.y<.9 and (b.cruza!=0. or b.has("vs") or antes<c.techo()-1.5) and c.l.tapado(base+UP*.05,.3):romper(d,b)
# Se deshace sin hacer daño a nadie: contra ti o contra una peña.
func romper(d,b):b.vivo=false;d.resaca.graficos.crear(b.p,d.resaca.graficos.EXPLOSION,1.7);c.sonidos.append(["descarga",-9.,.8])
# De un tiro: explota de verdad.
func reventar(sim,d,p,b):
 b.vivo=false;reventados+=1;c.sonidos.append(["descarga",-4.,.7]);d.acciones.explotar(sim,d,p,b.p,3.4,85.*d.bendiciones.factor_barril())
func montar(raiz:Node3D,rivales):
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=rivales.barril;mm.instance_count=MAX;mm.visible_instance_count=0
 lote=MultiMeshInstance3D.new();lote.name="Rodantes";lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;lote.extra_cull_margin=60.
 var mat:ShaderMaterial=rivales.polvora.duplicate();mat.set_shader_parameter("fuerza",.45);mat.set_shader_parameter("mecha",.15);lote.material_override=mat;raiz.add_child(lote)
func render(tramo:float,luces:Array):
 if not is_instance_valid(lote):return
 var n:=0
 for b in vivos:
  if b.espera>0. or n>=MAX:continue
  var u:Vector3=c.l.tramo(b.s)[1];var f=Vector3(u.x,0,u.y).normalized()*-1.
  if b.cruza!=0.:f=((suelo(b.s,b.d+1.)-suelo(b.s,b.d))*Vector3(1,0,1)).normalized()
  if b.has("vs"):f=((suelo(b.s+b.vs*.1,b.d+b.vd*.1)-suelo(b.s,b.d))*Vector3(1,0,1)).normalized()
  # Tumbado: su eje va de lado a lado y rueda hacia f.
  var eje=UP.cross(f).normalized();var x=f.rotated(eje,lerpf(b.giro0,b.giro,tramo));var at:Vector3=b.p0.lerp(b.p,tramo)
  lote.multimesh.set_instance_transform(n,Transform3D(Basis(x,eje,x.cross(eje)).scaled_local(Vector3.ONE*ESCALA),at));n+=1
  if n%3==1:luces.append([at+UP*.5,.7])
 lote.multimesh.visible_instance_count=n
# Por dónde va a cruzar el del monte.
func pintar(pon:Callable,reloj_:float):
 for b in vivos:
  if b.espera<=0. or not b.vivo:continue
  var brillo:float=.55 if fmod(reloj_,.16)<.08 else .28;var a:float=c.l.ancho(b.s)-.9
  for i in 10:
   var u=lerpf(b.d,a,i/10.);var w=lerpf(b.d,a,(i+1)/10.);var k:float=brillo*(1.-.05*i)
   pon.call([suelo(b.s-.45,u)+UP*.07,suelo(b.s+.45,u)+UP*.07,suelo(b.s-.45,w)+UP*.07,suelo(b.s+.45,w)+UP*.07],[k,k,k,k,k,k])
