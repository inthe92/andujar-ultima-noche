extends RefCounted
## Las otras carretas de «La Subida»: salen de la lava, se te ponen al lado y embisten de
## costado; las de delante disparan. Se tiran con el cañón, contra las peñas o al
## barranco. Cada una es un enemigo más (el cochero), que además lleva "carro".
const UP=Vector3.UP
const CUPO=[3,4,5,6] # por oleada
const TOPE=[1,2,3,3] # a la vez
const PRIMERA=3.
const CADA=5.
const PESCANTE=1.02 # alto del cochero
const ASIENTO=1.25 # y cuánto va por delante del centro
const MEDIO=1.05 # medio ancho, con ruedas
const LARGO=1.6
const SEPARA=4.7 # a cuánto se te pone
const ROCE=2.0+MEDIO # aquí os tocáis
const DELANTE=1.9
const LEJOS=12.5 # las que disparan
const PUNTA=9. # m/s
const AVISO=.8 # lo que tarda en embestir desde que avisa
const PEGADA=16
const EMPUJE=1.5 # m/s de lado para que el golpe sea tuyo
enum {LLEGA,MIDE,AMAGA,EMBISTE,SUELTA,ATURDIDA,CEDE}
var c # tu carreta
var ola:=-1
var quedan:=0
var reloj:=PRIMERA
var restos:Array=[]
var turno:=0
var visto:=false
var tiradas:=0 # las que han acabado en el barranco o contra algo
var embestidas:=0 # golpes que te han dado

func reiniciar():ola=-1;quedan=0;reloj=PRIMERA;restos.clear();turno=0;visto=false;tiradas=0;embestidas=0
func vivas(sim)->Array:return sim.enemies.filter(func(e):return e.has("carro") and e.life>0)
func suelo(s:float,d:float)->Vector3:
 var q:Vector2=c.l.sitio(s,d);var x:float=q.x+c.l.ORIGEN.x;return Vector3(x,c.l.cota(x,q.y),q.y)
func actualizar(sim,d,p,dt:float):
 if ola!=d.ronda:ola=d.ronda;quedan=CUPO[clampi(ola-1,0,3)] if ola>0 else 0;reloj=PRIMERA
 for e in sim.enemies:
  if e.has("carro") and e.life<=0 and not e.carro.fin:romper(sim,d,e)
 for r in restos.duplicate():
  r.s0=r.s;r.d0=r.d;r.y0=r.y;r.g0=r.g;r.t-=dt;r.s+=r.vs*dt;r.d+=r.vd*dt;r.vs=move_toward(r.vs,0.,dt*4.);r.vy-=dt*13.;r.y+=r.vy*dt;r.g+=r.vg*dt
  if r.y<0. and not r.cae:
   r.y=0.;r.vy=absf(r.vy)*.3;r.vd=move_toward(r.vd,0.,dt*14.);r.vg=move_toward(r.vg,0.,dt*16.)
  if r.t<=0.:restos.erase(r)
 if quedan<=0 or d.pausa>0. or d.pendientes<=1:return
 reloj-=dt
 if reloj>0. or vivas(sim).size()>=TOPE[clampi(ola-1,0,3)]:return
 if sacar(sim,d,p)!=null:quedan-=1;d.pendientes-=1;reloj=CADA
# Sale de la lava, o de más atrás, por el lado que esté libre.
func sacar(sim,d,p,tira=null):
 var otras=vivas(sim);turno+=1
 var lado:float=-otras[0].carro.lado if otras.size()==1 else (1. if turno%2 else -1.)
 var s:float=clampf(maxf(c.lava_s+1.2,c.s-19.),1.,c.s-7.) if c.s>8.5 else 1.
 if tira==null:tira=ola>1 and turno%3==0 and not otras.any(func(e):return e.carro.tira)
 var alias:String=["romero","romera","cofrade"][turno%(2 if ola<3 else 3)]
 var e=d.nacer(sim,p,suelo(s,lado*3.4),alias);e.erase("carril")
 e.carro={"s":s,"d":lado*3.4,"s0":s,"d0":lado*3.4,"vs":3.,"vd":0.,"lado":lado,"modo":LLEGA,"t":0.,"tira":tira,"cede":0.,"terca":0.,"choque":0.,"fin":false,"vida":0.,"id":turno,"aviso":0.}
 e.life=roundi((260+65*maxi(1,ola))*d.bendiciones.dureza()*(.8 if tira else 1.));e.carro.vida=float(e.life)
 e.brutal_radio=1.2;e.brutal_flota=PESCANTE;e.firmeza=1e6;e.delay=2.2 # el cochero no duda
 e.brutal_bolt=4 if tira else -1;e.brutal_rafaga=1+int(ola>2)*2;e.lanzador_arcade=tira
 colocar(e)
 if not visto:visto=true;d.anuncio="¡OTRA CARRETA!  EMBÍSTELA DE LADO O TÍRALA AL BARRANCO";d.aviso=3.6
 c.sonidos.append(["descarga",-9.,.42]);return e
func colocar(e):
 var k=e.carro;e.p=suelo(k.s+ASIENTO,k.d)+UP*PESCANTE;e.vy=0.;e.stride=0.
# ¿Hay peñas, muretes o barriles entre a y b por ese lado?
func despejado(a:float,b:float,d:float)->bool:
 var s=a
 while s<=b:
  if c.l.blocked(suelo(s,d)+UP*.05,.95):return false
  s+=1.1
 return true
func pasar(e,modo:int,t:float):e.carro.modo=modo;e.carro.t=t
func mover(sim,e,dt:float):
 var k=e.carro;var d=sim.arcade;var m=c.mando;var p=sim.players.values()[0];var l=c.l
 k.s0=k.s;k.d0=k.d;k.t-=dt;k.choque=maxf(0.,k.choque-dt);k.terca=maxf(0.,k.terca-dt)
 var rel:float=k.s-c.s;var suya:float=m.vel if m.activo else (0. if c.s==c.s_previa else c.PASO)
 var lejos:float=LEJOS if k.tira else DELANTE
 var ps:float=minf(c.s+lejos,l.largo-4.);var pd:float=clampf(m.lado+k.lado*SEPARA,-7.,7.)
 if k.modo==ATURDIDA:
  k.vd=move_toward(k.vd,0.,dt*6.5);k.vs=move_toward(k.vs,suya*.4,dt*5.)
  if k.t<=0.:pasar(e,LLEGA,0.)
 else:
  var giro:=3.6;var gira:=14.
  # Por detrás van por el centro; al llegar a tu altura se abren y pasan.
  if rel<-6.5:pd=k.lado*3.2
  elif k.tira and rel>8.5:pd=clampf(m.lado*.6+2.4*sin(sim.timer*.8+k.id),-4.,4.)
  elif k.modo!=EMBISTE and k.terca<=0. and k.modo!=CEDE and not despejado(maxf(k.s,c.s-5.),maxf(k.s,c.s)+3.6,pd):
   # No cabe: frena y se queda detrás hasta que haya sitio por un lado.
   pasar(e,CEDE,.7);k.cede=0.
  match k.modo:
   LLEGA:
    if not k.tira and absf(k.s-ps)<1.1 and absf(k.d-pd)<.8:pasar(e,MIDE,.45+.25*(k.id%3))
   MIDE:
    if k.t<=0.:pasar(e,AMAGA,AVISO);c.sonidos.append(["descarga",-7.,.62])
   AMAGA:
    pd+=k.lado*.9
    if k.t<=0.:pasar(e,EMBISTE,.62)
   EMBISTE:
    pd=m.lado;giro=9.5;gira=46.
    if k.t<=0.:pasar(e,SUELTA,1.5)
   SUELTA:
    if k.t<=0.:pasar(e,MIDE,.6+.3*(k.id%3))
   CEDE:
    ps=maxf(c.s-10.5,c.lava_s+1.);pd=k.lado*2.4;k.cede+=dt
    if k.t<=0. and rel<-6.:
     k.t=.4
     for z in [k.lado,-k.lado]:
      if despejado(c.s-5.,c.s+4.5,clampf(m.lado+z*SEPARA,-7.,7.)):k.lado=z;pasar(e,LLEGA,0.);break
     # Si no hay manera, se lleva por delante lo que pille.
     if k.modo==CEDE and k.cede>4.:k.terca=7.;pasar(e,LLEGA,0.)
  k.vs=move_toward(k.vs,clampf((ps-k.s)*1.5+suya,-2.,PUNTA),dt*12.);k.vd=move_toward(k.vd,clampf((pd-k.d)*2.6,-giro,giro),dt*gira)
 k.s=clampf(k.s+k.vs*dt,.5,l.largo-2.5);k.d+=k.vd*dt;k.aviso=move_toward(k.aviso,1. if k.modo in [AMAGA,EMBISTE] else 0.,dt*(5. if k.modo==AMAGA else 2.5))
 rozar(sim,d,p,e)
 if e.life>0:salirse(sim,d,p,e)
 colocar(e)
 if e.life<=0:return
 apuntar(sim,d,p,e,dt)
 # A los suyos también se los lleva por delante.
 for o in sim.enemies:
  if o.life<=0 or o.has("carro") or o.has("brote") or o.get("jefe_arcade",false) or o.get("brutal_flota",0.)>0. or sim.timer<float(o.get("arrollado",0.)):continue
  var q:Vector2=l.de(o.p)
  if absf(q.y-k.d)<MEDIO+.35 and q.x>k.s-LARGO and q.x<k.s+4.:o.arrollado=sim.timer+.6;d.resaca.dano(sim,d,p,o,40.,-1,false,true)
# Costado contra costado: gana quien viene empujando.
func rozar(sim,d,p,e):
 var k=e.carro;var m=c.mando;var rel:float=k.s-c.s;var sep:float=k.d-m.lado
 # De frente, los linces se la llevan.
 if rel>5. and rel<c.TIRO.x+c.LARGO and absf(sep)<3.:
  if k.choque<=0. and m.activo and m.vel>1.:
   k.choque=.8;k.vs=m.vel+5.;k.vd+=signf(sep+.01)*2.5;d.resaca.dano(sim,d,p,e,55.);c.sonidos.append(["impacto",-6.,.6])
  k.vs=maxf(k.vs,m.vel+.5);return
 if absf(rel)>c.LARGO+LARGO-.4 or absf(sep)>=ROCE:return
 var z:float=signf(sep) if absf(sep)>.4 else k.lado
 var tuya:float=m.vel_lado*z;k.d=m.lado+z*ROCE;k.lado=z
 if m.activo and tuya>EMPUJE and k.choque<=0.:
  # Si la pillas embistiendo, el golpe es doble.
  var contra:bool=k.modo in [AMAGA,EMBISTE]
  k.choque=.7;pasar(e,ATURDIDA,1.25);k.vd=z*(6.4+tuya*.9+(2. if contra else 0.));m.vel_lado=-z*1.6;c.golpe=maxf(c.golpe,.5)
  d.resaca.dano(sim,d,p,e,(170. if contra else 85.)*(1.+.12*(maxi(1,ola)-1)));c.sonidos.append(["impacto",-2.,.5])
  if contra:d.anuncio="¡A LA CUNETA!";d.aviso=1.
 elif k.modo==EMBISTE:
  embestidas+=1;k.choque=.5;pasar(e,SUELTA,1.7);k.vd=z*4.4;m.vel_lado=-z*5.4
  c.vida-=PEGADA+3*maxi(1,ola);c.golpe=1.;p.hurt=maxf(p.hurt,.2);c.sonidos.append(["impacto",-1.,.42])
 else:k.vd=z*maxf(z*k.vd,.6)
# Lo que hay a los lados también pelea: barranco, monte, peñas y muretes.
func salirse(sim,d,p,e):
 var k=e.carro;var l=c.l;var borde:float=l.ancho(k.s)-1.45
 if k.modo!=ATURDIDA:k.d=clampf(k.d,-borde,borde);return
 if k.d>borde-.65: # el murete del barranco no la aguanta
  k.cae=true;tiradas+=1;d.anuncio="¡AL BARRANCO!";d.aviso=1.5;d.resaca.dano(sim,d,p,e,e.life+1.);return
 if k.d<-borde or l.blocked(suelo(k.s+.6,k.d)+UP*.05,.7):
  k.d=clampf(k.d,-borde,borde);tiradas+=1;k.vd*=-.35;k.vs*=.3;pasar(e,ATURDIDA,.9);k.choque=.5
  d.resaca.dano(sim,d,p,e,190.*(1.+.12*(maxi(1,ola)-1)));c.sonidos.append(["descarga",-6.,.7])
func apuntar(sim,_d,p,e,dt:float):
 var k=e.carro;var v:Vector3=p.p-e.p;v.y=0.
 if v.length_squared()>.1:e.brutal_rumbo=v.normalized()
 if not k.tira:e.charge=.3 if k.modo==AMAGA else 0.;return
 if e.charge>0.:
  e.charge=maxf(0.,e.charge-dt);k.aviso=maxf(k.aviso,.7)
  if e.charge<=0.:
   e.release=.23;e.aim=p.p+UP*1.05;sim.enemy_attack(e,p,e.p.distance_to(p.p));e.delay=2.6
 elif e.delay<=0. and k.s>c.s+7. and k.modo!=ATURDIDA:e.charge=.75
func romper(sim,d,e):
 var k=e.carro;k.fin=true;var cae:bool=k.get("cae",false)
 restos.append({"s":k.s,"d":k.d,"y":0.,"g":0.,"s0":k.s,"d0":k.d,"y0":0.,"g0":0.,"vs":k.vs*.8,"vd":maxf(k.vd,7.) if cae else k.vd*.6,"vy":4.4 if cae else 3.2,"vg":k.lado*(4.2 if cae else 3.4),"t":1.9 if cae else 1.6,"cae":cae,"id":k.id})
 if restos.size()>3:restos.pop_front()
 d.bendiciones.explotar(e.p,3.2,60.);d.resaca.graficos.crear(e.p,d.resaca.graficos.EXPLOSION,2.6);c.sonidos.append(["descarga",-2.,.5])
# ¿Toca esta bola el carro, además de a su cochero?
func alcanza(e,b:Vector3)->bool:
 var k=e.carro;var q:Vector2=c.l.de(b)
 return absf(q.y-k.d)<MEDIO+.2 and absf(q.x-k.s-.3)<LARGO+.7 and b.y<e.p.y+2.2

# --- Dibujo -------------------------------------------------------------------------
# La carreta de perfil de la lámina de Sebastián, puesta en volumen y quemada.
const HOJA=Vector2(1728,1152) # santuario/carretas.webp, primer dibujo
const M=.0072 # metros por punto
const CENTRO=Vector2(223,573) # centro de la caja y suelo, en la lámina
const B_=.80 # medio ancho de la caja
const RUEDAS=[[Vector2(115,487),84.],[Vector2(355,500),71.]]
const VISTAS_=5
var vistas:Array=[]
var demonios
static func r_(x:float,y:float,w:float,h:float)->Rect2:return Rect2(Vector2(x,y)/HOJA,Vector2(w,h)/HOJA)
static func px(x:float)->float:return (x-CENTRO.x)*M
static func py(y:float)->float:return (CENTRO.y-y)*M
func montar(raiz:Node3D,calor,quien):
 vistas.clear();demonios=quien
 var B=load("res://noche/arcade/santuario_obra.gd")
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var capa=func(n:int):st.set_color(Color(1,1,1,n/16.))
 var x0=px(18.);var x1=px(430.);var alto=py(352.);var bajo=py(464.);var tabla=r_(204,400,102,44)
 for z in [-1.,1.]:
  var o=z*B_;capa.call(0)
  # Costado: las tablas limpias debajo, y encima la guirnalda chamuscada.
  for i in 4:
   var a=lerpf(x0,x1,i/4.);var b=lerpf(x0,x1,(i+1)/4.);B.lamina(st,Vector3(a,alto,o),Vector3(b,alto,o),Vector3(b,bajo,o),Vector3(a,bajo,o),tabla)
  B.lamina(st,Vector3(px(8.),py(340.),o*1.04),Vector3(px(438.),py(340.),o*1.04),Vector3(px(438.),py(402.),o*1.04),Vector3(px(8.),py(402.),o*1.04),r_(8,340,430,62))
  # Las varas.
  B.lamina(st,Vector3(px(425.),py(466.),o*.62),Vector3(px(425.)+1.7,py(466.)+.10,o*.62),Vector3(px(425.)+1.7,py(486.)+.10,o*.62),Vector3(px(425.),py(486.),o*.62),r_(428,466,140,20))
 for x in [x0,x1]:capa.call(0);B.lamina(st,Vector3(x,alto-(0. if x<0. else .25),-B_),Vector3(x,alto-(0. if x<0. else .25),B_),Vector3(x,bajo,B_),Vector3(x,bajo,-B_),r_(204,372,102,72))
 capa.call(3);B.lamina(st,Vector3(x0,bajo+.18,-B_),Vector3(x1,bajo+.18,-B_),Vector3(x1,bajo+.18,B_),Vector3(x0,bajo+.18,B_),tabla)
 # El pescante.
 capa.call(0);B.lamina(st,Vector3(x1,PESCANTE-.02,-B_),Vector3(x1+.55,PESCANTE-.02,-B_),Vector3(x1+.55,PESCANTE-.02,B_),Vector3(x1,PESCANTE-.02,B_),tabla)
 # Toldo: la tela de la lámina, tendida sobre los aros.
 var arco=func(u:float)->Vector2:
  var a=PI*u;return Vector2(-cos(a)*(B_+.12*sin(a)),alto-.02+1.38*pow(sin(a),.72))
 var n=16;var largo_=x1-.42
 for i in n:
  var u0=i/float(n);var u1=(i+1)/float(n);var a:Vector2=arco.call(u0);var b:Vector2=arco.call(u1)
  # La mitad de la lámina para cada costado; se juntan arriba.
  var v0=lerpf(345.,172.,1.-absf(u0*2.-1.));var v1=lerpf(345.,172.,1.-absf(u1*2.-1.))
  capa.call(1)
  for f in [[Vector3(px(14.),a.x,a.y),14.,v0],[Vector3(largo_,a.x,a.y),432.,v0],[Vector3(largo_,b.x,b.y),432.,v1],[Vector3(px(14.),a.x,a.y),14.,v0],[Vector3(largo_,b.x,b.y),432.,v1],[Vector3(px(14.),b.x,b.y),14.,v1]]:
   st.set_uv(Vector2(f[1],f[2])/HOJA);st.add_vertex(Vector3(f[0].x,f[0].z,f[0].y))
  for j in 5:
   var x=lerpf(px(20.),largo_-.04,j/4.);capa.call(2);B.viga(st,Vector3(x,a.y-.03,a.x*.97),Vector3(x,b.y-.03,b.x*.97),.030,Color(1,1,1,2/16.))
 for z in [-1.,1.]:B.viga(st,Vector3(x0-.1,bajo-.02,z*.5),Vector3(x1+.15,bajo-.02,z*.5),.06,Color(1,1,1,2/16.))
 for f in RUEDAS:B.viga(st,Vector3(px(f[0].x),f[1]*M,-B_-.2),Vector3(px(f[0].x),f[1]*M,B_+.2),.05,Color(1,1,1,2/16.))
 var caja=st.commit();var discos=[]
 for f in RUEDAS:
  st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_color(Color(1,1,1,0));var R:float=f[1]*M
  # Sólo el disco: dentro del cuadro se cuela la rueda del otro lado.
  for i in 24:
   for a in [-1.,TAU*i/24.,TAU*(i+1)/24.]:
    var q=Vector2.ZERO if a<0. else Vector2(cos(a),sin(a));st.set_uv((f[0]+Vector2(q.x,-q.y)*f[1])/HOJA);st.add_vertex(Vector3(q.x*R,q.y*R,0))
  for i in 24:
   var a=TAU*i/24.;var b=TAU*(i+1)/24.;var u=Vector3(cos(a),sin(a),0)*R*.98;var w=Vector3(cos(b),sin(b),0)*R*.98;var g=Vector3(0,0,.05);B.plano(st,u-g,w-g,w+g,u+g,Color(1,1,1,2/16.))
  discos.append([st.commit(),R])
 var fuego=c.espectral("carreta_llama.gdshader");var ll:Rect2=c.trozo(c.LLAMA);fuego.set_shader_parameter("lamina",load(c.DIR+"carreta.webp"));fuego.set_shader_parameter("sitio",Vector4(ll.position.x,ll.position.y,ll.size.x,ll.size.y));fuego.set_shader_parameter("brasa",1.)
 var cara=QuadMesh.new();cara.size=Vector2(.80,1.35);cara.center_offset=Vector3(0,.675,0)
 for i in VISTAS_:
  var o=Node3D.new();o.name="Rival%d"%i;raiz.add_child(o);o.hide()
  var mat=B.material(preload("res://noche/arcade/carretas_rivales.gdshader"),calor,{"lamina":load("res://noche/arcade/santuario/carretas.webp")})
  var ca=Node3D.new();ca.name="Caja";o.add_child(ca);B.poner(ca,"Carro",caja,mat)
  var rs=[]
  for j in 2:
   for z in [-1.,1.]:var r=B.poner(ca,"Rueda",discos[j][0],mat);r.position=Vector3(px(RUEDAS[j][0].x),discos[j][1],z*(B_+.17));r.set_meta("r",discos[j][1]);rs.append(r)
  var f=B.poner(ca,"Fuego",cara,fuego);f.position=Vector3(-.75,bajo+.2,0);f.custom_aabb=AABB(Vector3(-1,-.2,-1),Vector3(2,2,2))
  var s=Sprite3D.new();s.name="Corcel";s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;o.add_child(s)
  vistas.append({"o":o,"caja":ca,"mat":mat,"ruedas":rs,"corcel":s,"fuego":f,"jaca":{"brutal":"caballo","life":1,"release":0.,"charge":0.,"flash":0.,"stride":0.,"phase":float(i),"p":Vector3.ZERO,"id":90000+i,"k":3,"brutal_altura":2.45,"brutal_rumbo":Vector3.RIGHT}})
 # El corcel no sale hasta la sexta oleada: aquí hace falta ya.
 if demonios.manifest.has("caballo"):
  for nombre in demonios.manifest.caballo.files:
   if nombre.begins_with("MARCHA"):demonios.textura("caballo",nombre)
func postura(s:float,d:float,giro:float,tumba:float,y:float)->Transform3D:
 var u:Vector3=c.l.tramo(s)[1];var f=Vector3(u.x,0,u.y).normalized();var at=suelo(s,d)
 var alza:float=(c.l.cota(at.x+f.x*1.2,at.z+f.z*1.2)-c.l.cota(at.x-f.x*1.2,at.z-f.z*1.2))/2.4
 var x=(f+UP*alza).normalized().rotated(UP,-giro);var z=x.cross(UP).normalized();var b=Basis(x,z.cross(x),z)
 if tumba!=0.:
  # Vuelca sobre las ruedas de su lado.
  var eje=Vector3(0,0,signf(tumba)*(B_+.1));b=b*Basis(Vector3.RIGHT,tumba);return Transform3D(b,at+UP*y+Basis(x,z.cross(x),z)*eje-b*eje)
 return Transform3D(b,at+UP*y)
func render(g,tramo:float,luces_:Array):
 luces_.clear();if vistas.is_empty():return
 var i=0;var cam:Vector3=g.camera.global_position
 for e in g.sim.enemies:
  if not e.has("carro") or e.life<=0 or i>=vistas.size():continue
  var k=e.carro;var v=vistas[i];i+=1;v.o.show()
  var s=lerpf(k.s0,k.s,tramo);var d=lerpf(k.d0,k.d,tramo);var marcha:float=k.vs;var ladea=clampf(k.vd*.055,-.42,.42)
  if k.modo==ATURDIDA:ladea+=.12*sin(g.clock*21.)
  var t=postura(s,d,ladea,.05*sin(s*3.1)+(.10*k.lado if k.modo==AMAGA else 0.),.015*absf(sin(s*6.)));v.caja.transform=t
  for r in v.ruedas:r.rotation.z=-s/float(r.get_meta("r"))
  v.fuego.show();v.mat.set_shader_parameter("fuerza",.75+.2*sin(g.clock*5.+k.id)+1.3*k.aviso);v.mat.set_shader_parameter("quema",.62*(1.-clampf(e.life/k.vida,0.,1.)));v.mat.set_shader_parameter("golpe",clampf(e.flash/.15,0.,1.));v.mat.set_shader_parameter("fase",fmod(k.id*1.7,9.))
  var j=v.jaca;j.p=suelo(s+3.05,d+ladea*2.6);j.stride=absf(marcha)/60.;j.phase=s*demonios.FASE_POR_METRO*.8+k.id;j.brutal_rumbo=t.basis.x;j.flash=e.flash
  if not demonios.dibujar(v.corcel,j,cam,g.clock):v.corcel.hide()
  v.corcel.modulate=Color(1.5,1.02,.86) if e.flash>0. else Color(1.12,.92,.84)
  luces_.append([t.origin+t.basis.y*1.7,.9+1.5*k.aviso])
 for r in restos:
  if i>=vistas.size():break
  var v=vistas[i];i+=1;v.o.show();v.corcel.hide()
  v.caja.transform=postura(lerpf(r.s0,r.s,tramo),lerpf(r.d0,r.d,tramo),0.,lerpf(r.g0,r.g,tramo),lerpf(r.y0,r.y,tramo))
  v.fuego.visible=r.t>.5;v.mat.set_shader_parameter("fuerza",1.7);v.mat.set_shader_parameter("golpe",0.);v.mat.set_shader_parameter("quema",clampf(1.-(r.t-.05)*.35,.7,1.));v.mat.set_shader_parameter("fase",fmod(r.id*1.7,9.))
  luces_.append([v.caja.position+UP*1.2,1.8*clampf(r.t,0.,1.)])
 while i<vistas.size():vistas[i].o.hide();i+=1
