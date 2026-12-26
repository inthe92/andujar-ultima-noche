extends RefCounted
## Las carretas del infierno de «La Subida»: saltan la barricada y cargan siempre cuesta
## abajo, de cara a quien sube. La que pasa de largo se hunde en la lava y vuelve por arriba. Avisan con una franja en el suelo. Se rompen a tiros, se estrellan
## contra peñas y muretes o, si las llamas al borde, se van al barranco. Cada una es un
## enemigo más (el cochero), que además lleva "carro".
const UP=Vector3.UP
const CUPO=[1,2,2,3] # por oleada
const TOPE=[1,1,1,2] # a la vez
const PRIMERA=9.
const CADA=11.
const PESCANTE=1.02 # alto del cochero
const ASIENTO=1.25 # y cuánto va por delante del centro
const MEDIO=1.05 # medio ancho, con ruedas
const LARGO=1.6
const MORRO=4.1 # hasta el pecho del corcel
const PUNTA=11.5 # m/s
const AVISO=1.25 # lo que tarda en arrancar desde que avisa
const FIJA=.45 # con esto por delante ya no corrige: es cuando hay que apartarse
const PEGADA=20
const BORDE=3.4 # si te busca a menos de esto del barranco, se va detrás
const VUELO=1.05
const HONDO=5. # lo que baja en la lava
const VUELTA=2.6 # lo que tarda en volver
enum {SALTA,FRENA,MIDE,AMAGA,CARGA,ATURDIDA,HUNDE}
var c # la cuesta
var ola:=-1
var quedan:=0
var reloj:=PRIMERA
var restos:Array=[]
var turno:=0
var visto:=false
var tiradas:=0 # las que han acabado en el barranco
var choques:=0
var embestidas:=0 # golpes que te han dado

func reiniciar():ola=-1;quedan=0;reloj=PRIMERA;restos.clear();turno=0;visto=false;tiradas=0;choques=0;embestidas=0
func vivas(sim)->Array:return sim.enemies.filter(func(e):return e.has("carro") and e.life>0)
func suelo(s:float,d:float)->Vector3:
 var q:Vector2=c.l.sitio(s,d);var x:float=q.x+c.l.ORIGEN.x;return Vector3(x,c.l.cota(x,q.y),q.y)
func filo(s:float)->float:return c.l.ancho(s)-2.35 # hasta dónde cabe sin tocar el pretil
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
func por_arriba(p)->Dictionary:
 var alto:float=c.techo();var a:float=alto-6.5;var d0:float=clampf(c.l.de(p.p).y,-4.,4.)
 # Que no caiga encima de una peña.
 for z in [0.,2.,-2.,4.,-4.]:
  if absf(d0+z)<=5. and despejado(a-3.,a+1.5,d0+z):d0+=z;break
 return {"s":alto+3.4 if c.barrera<INF else alto-1.5,"a":a,"d":d0}
func entrar(e,q:Dictionary):
 var k=e.carro;k.s=q.s;k.s0=q.s;k.de=q.s;k.a=q.a;k.d=q.d;k.d0=q.d;k.meta=q.d;k.y=0.;k.y0=0.;k.g=PI;k.g0=PI;k.vd=0.;pasar(e,SALTA,VUELO)
# Viene de arriba, de un salto por encima de la barricada.
func sacar(sim,d,p):
 turno+=1
 var alias:String=["romero","romera","cofrade"][turno%(2 if ola<3 else 3)]
 var q=por_arriba(p);var e=d.nacer(sim,p,suelo(q.a,q.d),alias);e.erase("carril")
 e.carro={"vs":0.,"vd":0.,"sent":-1.,"choque":0.,"fin":false,"vida":0.,"id":turno,"aviso":0.,"dado":false};entrar(e,q)
 e.life=roundi((230+60*maxi(1,ola))*d.dureza());e.carro.vida=float(e.life)
 e.brutal_radio=1.2;e.brutal_flota=PESCANTE;e.firmeza=1e6;e.delay=2.2 # el cochero no duda
 # Desde la tercera oleada, el cochero además dispara entre carga y carga.
 e.brutal_bolt=4 if ola>=3 else -1;e.brutal_rafaga=1;e.lanzador_arcade=ola>=3
 colocar(e)
 if not visto:visto=true;d.anuncio="¡CARRETA!  APÁRTATE DE LA FRANJA";d.aviso=3.4
 c.sonidos.append(["descarga",-6.,.42]);return e
func colocar(e):
 var k=e.carro;e.p=suelo(k.s+cos(k.g)*ASIENTO,k.d+sin(k.g)*ASIENTO)+UP*(PESCANTE+k.y);e.vy=0.;e.stride=0.
# ¿Hay peñas o muretes entre a y b por esa línea?
func despejado(a:float,b:float,d:float)->bool:
 var s=minf(a,b)
 while s<=maxf(a,b):
  if c.l.blocked(suelo(s,d)+UP*.05,.95):return false
  s+=1.1
 return true
func pasar(e,modo:int,t:float):e.carro.modo=modo;e.carro.t=t
func mover(sim,e,dt:float):
 var k=e.carro;var d=sim.arcade;var p=sim.players.values()[0];var l=c.l;var yo:Vector2=l.de(p.p);var campo:Vector2=c.tramo()
 k.s0=k.s;k.d0=k.d;k.y0=k.y;k.g0=k.g;k.t-=dt;k.choque=maxf(0.,k.choque-dt)
 match k.modo:
  SALTA:
   var u=clampf(1.-k.t/VUELO,0.,1.);var antes:float=k.s;k.s=lerpf(k.de,k.a,u)
   k.y=maxf(0.,l.rasante(k.de)-l.rasante(k.s))*(1.-u)+4.*3.3*u*(1.-u) if c.barrera<INF else 0.
   k.vs=(k.s-antes)/dt
   if k.t<=0.:
    k.y=0.;pasar(e,FRENA,.5);c.sonidos.append(["impacto",-4.,.45])
  FRENA:
   k.vs=move_toward(k.vs,0.,dt*16.);k.vd=move_toward(k.vd,0.,dt*12.)
   if k.t<=0. and absf(k.vs)<.5:pasar(e,MIDE,.9+.4*(k.id%3))
  MIDE:
   # Se pone en tu calle sin prisa, si por ahí cabe.
   k.vs=move_toward(k.vs,0.,dt*16.);var quiere:float=clampf(yo.y,-filo(k.s),filo(k.s))
   if despejado(k.s,k.s+k.sent*5.,quiere):k.meta=quiere
   k.vd=move_toward(k.vd,clampf((k.meta-k.d)*2.,-2.6,2.6),dt*9.)
   # Si ya la has dejado atrás, no da la vuelta: sigue cuesta abajo.
   if yo.x>k.s+1.:k.meta=k.d;k.dado=true;pasar(e,CARGA,9.)
   elif k.t<=0. and e.charge<=0.:pasar(e,AMAGA,AVISO);k.dado=false;c.sonidos.append(["descarga",-6.,.62])
  AMAGA:
   k.vs=move_toward(k.vs,0.,dt*16.)
   if k.t>FIJA:k.meta=yo.y
   var a:float=clampf(k.meta,-filo(k.s),filo(k.s));k.vd=move_toward(k.vd,clampf((a-k.d)*2.4,-2.2,2.2) if k.t>FIJA else 0.,dt*12.)
   if k.t<=0.:pasar(e,CARGA,9.)
  CARGA:
   k.vs=move_toward(k.vs,k.sent*PUNTA,dt*26.);var rel:float=(yo.x-k.s)*k.sent
   var a:float=clampf(k.meta,-filo(k.s),filo(k.s))
   # Te buscaba al borde y ya no estás: no le da tiempo a girar.
   if k.meta>l.ancho(k.s)-BORDE and rel<1. and rel>-6.:k.vd=move_toward(k.vd,9.,dt*60.)
   else:k.vd=move_toward(k.vd,clampf((a-k.d)*3.,-3.5,3.5),dt*22.)
   if k.s<maxf(c.lava_s,.5)+1.:pasar(e,HUNDE,VUELTA);c.sonidos.append(["siseo",-4.,.5])
  ATURDIDA:
   k.vs=move_toward(k.vs,0.,dt*9.);k.vd=move_toward(k.vd,0.,dt*7.)
   if k.t<=0.:pasar(e,FRENA,.2)
  HUNDE:
   k.y=maxf(-HONDO,k.y-dt*HONDO*1.3);k.vs=move_toward(k.vs,-3.,dt*14.);k.vd=0.
   if k.t<=0.:entrar(e,por_arriba(p))
 if k.modo!=SALTA:k.s=clampf(k.s+k.vs*dt,.2,campo.y+.6)
 k.d+=k.vd*dt;k.aviso=move_toward(k.aviso,1. if k.modo in [AMAGA,CARGA] else 0.,dt*(5. if k.modo==AMAGA else 2.5))
 if not k.modo in [SALTA,HUNDE]:
  tocar(sim,d,p,e,yo)
  if e.life>0:salirse(sim,d,p,e)
 colocar(e)
 if e.life<=0:return
 apuntar(sim,p,e,dt)
 if k.modo!=CARGA:return
 # A los suyos también se los lleva por delante.
 for o in sim.enemies:
  if o.life<=0 or o.has("carro") or o.has("brote") or o.get("jefe_arcade",false) or o.get("brutal_flota",0.)>0. or sim.timer<float(o.get("arrollado",0.)):continue
  var q:Vector2=l.de(o.p)
  if absf(q.y-k.d)<MEDIO+.35 and (q.x-k.s)*k.sent>-LARGO and (q.x-k.s)*k.sent<MORRO:o.arrollado=sim.timer+.6;d.resaca.dano(sim,d,p,o,60.,-1,false,true)
# Contigo: cargando, te arrolla; parada, no se atraviesa.
func tocar(sim,_d,p,e,yo:Vector2):
 var k=e.carro;var rel:float=(yo.x-k.s)*k.sent;var lado:float=yo.y-k.d
 if p.hp<=0 or absf(lado)>MEDIO+.4 or rel<-LARGO-.3 or rel>MORRO or p.p.y>suelo(k.s,k.d).y+2.3:return
 var z:float=signf(lado) if lado!=0. else 1.;var l=c.l
 var fuera:Vector3=(suelo(k.s,k.d+z)-suelo(k.s,k.d))*Vector3(1,0,1)
 if k.modo==CARGA and not k.dado and absf(k.vs)>4.:
  k.dado=true;embestidas+=1
  var de:Vector3=(suelo(k.s-k.sent,k.d)-suelo(k.s,k.d))*Vector3(1,0,1)
  sim.wound(p,PEGADA+3*maxi(1,ola),de.normalized());c.sonidos.append(["impacto",-1.,.42])
  p.v=fuera.normalized()*7.-de.normalized()*3.
 p.p=l.slide(p.p,fuera.normalized()*minf(.16,MEDIO+.42-absf(lado)))
# Lo que hay a los lados también pelea: barranco, monte, peñas y muretes.
func salirse(sim,d,p,e):
 var k=e.carro;var l=c.l
 if k.modo==CARGA and k.d>filo(k.s)+.35: # el murete del barranco no la aguanta
  k.cae=true;tiradas+=1;d.anuncio="¡AL BARRANCO!";d.aviso=1.5;d.resaca.dano(sim,d,p,e,e.life+1.);return
 var tope:float=filo(k.s)
 if k.modo!=CARGA:k.d=clampf(k.d,-tope,tope);return
 k.d=maxf(k.d,-tope)
 if absf(k.vs)<5. or not l.tapado(suelo(k.s+k.sent*2.2,k.d)+UP*.05,.62):return
 choques+=1;k.vs*=-.28;k.vd*=.2;pasar(e,ATURDIDA,2.6);d.anuncio="¡SE HA ESTRELLADO!";d.aviso=1.2
 d.resaca.dano(sim,d,p,e,150.*(1.+.12*(maxi(1,ola)-1)));c.sonidos.append(["descarga",-6.,.7])
func apuntar(sim,p,e,dt:float):
 var k=e.carro;var v:Vector3=p.p-e.p;v.y=0.
 if v.length_squared()>.1:e.brutal_rumbo=v.normalized()
 if not e.lanzador_arcade:e.charge=.3 if k.modo==AMAGA else 0.;return
 if e.charge>0.:
  e.charge=maxf(0.,e.charge-dt)
  if e.charge<=0.:
   e.release=.23;e.aim=p.p+UP*1.05;sim.enemy_attack(e,p,e.p.distance_to(p.p));e.delay=4.
 elif e.delay<=0. and k.modo==MIDE and v.length()>7.:e.charge=.75
func romper(_sim,d,e):
 var k=e.carro;k.fin=true;var cae:bool=k.get("cae",false);var z:float=1. if cae or k.vd>=0. else -1.
 restos.append({"s":k.s,"d":k.d,"y":k.y,"g":0.,"s0":k.s,"d0":k.d,"y0":k.y,"g0":0.,"giro":k.g,"vs":k.vs*(.6 if cae else .5),"vd":maxf(k.vd,8.) if cae else k.vd*.6,"vy":4.4 if cae else 3.2,"vg":(4.2 if cae else 3.4)*z*(1. if k.sent>0. else -1.),"t":1.9 if cae else 1.6,"cae":cae,"id":k.id})
 if restos.size()>3:restos.pop_front()
 d.bendiciones.explotar(e.p,3.2,60.);d.resaca.graficos.crear(e.p,d.resaca.graficos.EXPLOSION,2.6);c.sonidos.append(["descarga",-2.,.5])

# --- Dibujo -------------------------------------------------------------------------
# La carreta de perfil de la lámina de Sebastián, puesta en volumen y quemada.
const HOJA=Vector2(1728,1152) # santuario/carretas.webp, primer dibujo
const M=.0072 # metros por punto
const CENTRO=Vector2(223,573) # centro de la caja y suelo, en la lámina
const B_=.80 # medio ancho de la caja
const RUEDAS=[[Vector2(115,487),84.],[Vector2(355,500),71.]]
const VISTAS_=5
var vistas:Array=[]
# Piezas que también usa la barricada.
var caja:Mesh
var discos:Array=[]
var madera:ShaderMaterial
var fuego:ShaderMaterial
var franjas:MeshInstance3D
var trazos:ImmediateMesh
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
 caja=st.commit();discos=[]
 for f in RUEDAS:
  st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_color(Color(1,1,1,0));var R:float=f[1]*M
  # Sólo el disco: dentro del cuadro se cuela la rueda del otro lado.
  for i in 24:
   for a in [-1.,TAU*i/24.,TAU*(i+1)/24.]:
    var q=Vector2.ZERO if a<0. else Vector2(cos(a),sin(a));st.set_uv((f[0]+Vector2(q.x,-q.y)*f[1])/HOJA);st.add_vertex(Vector3(q.x*R,q.y*R,0))
  for i in 24:
   var a=TAU*i/24.;var b=TAU*(i+1)/24.;var u=Vector3(cos(a),sin(a),0)*R*.98;var w=Vector3(cos(b),sin(b),0)*R*.98;var g=Vector3(0,0,.05);B.plano(st,u-g,w-g,w+g,u+g,Color(1,1,1,2/16.))
  discos.append([st.commit(),R])
 fuego=ShaderMaterial.new();fuego.shader=preload("res://noche/arcade/carreta_llama.gdshader");fuego.set_shader_parameter("lamina",preload("res://noche/arcade/subida/llama.webp"))
 madera=B.material(preload("res://noche/arcade/carretas_rivales.gdshader"),calor,{"lamina":load("res://noche/arcade/santuario/carretas.webp")})
 var cara=QuadMesh.new();cara.size=Vector2(.80,1.35);cara.center_offset=Vector3(0,.675,0)
 trazos=ImmediateMesh.new();franjas=MeshInstance3D.new();franjas.name="Franjas";franjas.mesh=trazos;franjas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;franjas.extra_cull_margin=60.;raiz.add_child(franjas)
 var rojo=StandardMaterial3D.new();rojo.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;rojo.vertex_color_use_as_albedo=true;rojo.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;rojo.blend_mode=BaseMaterial3D.BLEND_MODE_ADD;rojo.cull_mode=BaseMaterial3D.CULL_DISABLED;franjas.material_override=rojo
 for i in VISTAS_:
  var o=Node3D.new();o.name="Rival%d"%i;raiz.add_child(o);o.hide()
  var mat=madera.duplicate()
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
 var u:Vector3=c.l.tramo(s)[1];var f=Vector3(u.x,0,u.y).normalized().rotated(UP,-giro);var at=suelo(s,d)
 var alza:float=(c.l.cota(at.x+f.x*1.2,at.z+f.z*1.2)-c.l.cota(at.x-f.x*1.2,at.z-f.z*1.2))/2.4
 var x=(f+UP*alza).normalized();var z=x.cross(UP).normalized();var b=Basis(x,z.cross(x),z)
 if tumba!=0.:
  # Vuelca sobre las ruedas de su lado.
  var eje=Vector3(0,0,signf(tumba)*(B_+.1));b=b*Basis(Vector3.RIGHT,tumba);return Transform3D(b,at+UP*y+Basis(x,z.cross(x),z)*eje-b*eje)
 return Transform3D(b,at+UP*y)
func render(g,tramo:float,luces_:Array):
 if vistas.is_empty():return
 var i=0;var cam:Vector3=g.camera.global_position
 for e in g.sim.enemies:
  if not e.has("carro") or e.life<=0 or i>=vistas.size():continue
  var k=e.carro;var v=vistas[i];i+=1;v.o.show()
  var s=lerpf(k.s0,k.s,tramo);var d=lerpf(k.d0,k.d,tramo);var giro:float=lerp_angle(k.g0,k.g,tramo);var ladea=giro+clampf(k.vd*.05,-.42,.42)*(1. if cos(giro)>0. else -1.);var y=lerpf(k.y0,k.y,tramo)
  if k.modo==ATURDIDA:ladea+=.12*sin(g.clock*21.)
  var t=postura(s,d,ladea,.05*sin(s*3.1)+(.05*sin(g.clock*31.) if k.modo==AMAGA else 0.),y+.015*absf(sin(s*6.)));v.caja.transform=t
  for r in v.ruedas:r.rotation.z=-s*signf(cos(giro)+.001)/float(r.get_meta("r"))
  v.fuego.show();v.mat.set_shader_parameter("fuerza",.75+.2*sin(g.clock*5.+k.id)+1.3*k.aviso);v.mat.set_shader_parameter("quema",.62*(1.-clampf(e.life/k.vida,0.,1.)));v.mat.set_shader_parameter("golpe",clampf(e.flash/.15,0.,1.));v.mat.set_shader_parameter("fase",fmod(k.id*1.7,9.))
  var j=v.jaca;j.p=suelo(s+cos(ladea)*3.05,d+sin(ladea)*3.05)+UP*y;j.stride=(absf(k.vs)+absf(k.vd))/60.;j.phase=s*demonios.FASE_POR_METRO*.8+k.id;j.brutal_rumbo=t.basis.x;j.flash=e.flash
  if not demonios.dibujar(v.corcel,j,cam,g.clock):v.corcel.hide()
  v.corcel.modulate=Color(1.5,1.02,.86) if e.flash>0. else Color(1.12,.92,.84)
  luces_.append([t.origin+t.basis.y*1.7,.9+1.5*k.aviso])
 for r in restos:
  if i>=vistas.size():break
  var v=vistas[i];i+=1;v.o.show();v.corcel.hide()
  v.caja.transform=postura(lerpf(r.s0,r.s,tramo),lerpf(r.d0,r.d,tramo),r.giro,lerpf(r.g0,r.g,tramo),lerpf(r.y0,r.y,tramo))
  v.fuego.visible=r.t>.5;v.mat.set_shader_parameter("fuerza",1.7);v.mat.set_shader_parameter("golpe",0.);v.mat.set_shader_parameter("quema",clampf(1.-(r.t-.05)*.35,.7,1.));v.mat.set_shader_parameter("fase",fmod(r.id*1.7,9.))
  luces_.append([v.caja.position+UP*1.2,1.8*clampf(r.t,0.,1.)])
 while i<vistas.size():vistas[i].o.hide();i+=1
 avisar(g)
# La franja por donde va a pasar: se llena según se acaba el tiempo y parpadea al fijarse.
func avisar(g):
 trazos.clear_surfaces();var abierto=false;var yo:float=c.s
 for e in g.sim.enemies:
  if not e.has("carro") or e.life<=0 or not e.carro.modo in [AMAGA,CARGA]:continue
  var k=e.carro;var de:float=k.s+k.sent*2.;var campo:Vector2=c.tramo();var hasta:float=clampf(k.s+k.sent*maxf(16.,(yo-k.s)*k.sent+7.),campo.x,campo.y);var lleno:float=1.-clampf(k.t/AVISO,0.,1.) if k.modo==AMAGA else 1.
  if (hasta-de)*k.sent<1.:continue
  var a:float=clampf(k.meta,-filo(k.s),filo(k.s));var n=ceili(absf(hasta-de)/.8)
  if not abierto:trazos.surface_begin(Mesh.PRIMITIVE_TRIANGLES);abierto=true
  for i in n:
   var u=float(i)/n;var w=float(i+1)/n;var fijo:bool=k.modo==CARGA or k.t<FIJA
   var brillo:float=(.62 if fmod(g.clock,.16)<.08 or k.modo==CARGA else .30) if fijo else (.40 if u<lleno else .13)
   # Flechas: cada cuarto trozo, más claro.
   brillo*=(1.35 if (i-int(g.clock*14.))%4==0 else 1.)*(1.-.45*u)
   var q=[]
   for m in [u,w]:
    var s=lerpf(de,hasta,m);var x:float=lerpf(k.d,a,minf(1.,m*2.5))
    for z in [-1.25,0.,1.25]:q.append(suelo(s,x+z)+UP*.07)
   for f in [0,1,3,1,4,3,1,2,4,2,5,4]:
    trazos.surface_set_color(Color(1.,.16,.03,brillo*(1. if f%3!=1 else .45)));trazos.surface_add_vertex(q[f])
 if abierto:trazos.surface_end()
