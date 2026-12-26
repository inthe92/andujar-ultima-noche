extends RefCounted
## La carreta de «La Subida»: sube sola, se para si la atascan o la rompen, y la lava
## viene detrás. También lleva las bolas que rebotan. Sólo existe en mapas con "via".
const UP=Vector3.UP
const Suave=preload("res://noche/arcade/suavizado.gd")
const Arms=preload("res://noche/armas.gd")
const ALTO=.92 # tarima: se sube andando
const LARGO=2.75 # medio largo
const ANCHO=1.5 # medio ancho
const PASO=1.05 # m/s
const SALIDA=9.
const VIDA=260.
const LAVA_PASO=.5
const LAVA_LEJOS=30. # nunca más atrás de la carreta
const LAVA_CERCA=9. # espera aquí mientras haya que esperar
const ARREGLO=3.
# --- Bolas ---
const MAX_BOLAS=24
const VEL=22.
const DURA=3.4
const REBOTES=6
const DANO=34.
const TIPOS=[["BOLA DE PLOMO",Color("#e0a860")],["BOLA QUE SE PARTE",Color("#8fe3ff")],["BOLA CAMPANA",Color("#ffb347")],["FUSIÓN: CAMPANA QUE SE PARTE",Color("#ff5a2e")]]
var l
var s:=SALIDA
var s_previa:=SALIDA
var vida:=VIDA
var rota:=false
var arreglo:=0.
var atasco:=0
var encima:=false
var lava_s:=-24.
var perdida:=false
var bolas:Array=[]
var tipo:=0
var sonidos:Array=[]
var centro:Vector3
var dir:Vector3
var tregua:=0.
var recarga:=0.
var premio_visto:=0
var golpeadas:=0 # bajas y golpes de bola, para la prueba
var mando=preload("res://noche/arcade/carreta_mando.gd").new()
var guia=null # quién la lleva
var golpe:=0.
var raiz:Node3D
var ruedas:Array=[]
var materiales:Array=[]
var luz_viva:=1.
var lote:MultiMeshInstance3D
var estelas:MultiMeshInstance3D

func preparar(d,nivel):
 l=nivel;l.carreta=self;l.mar=l.LAVA;s=SALIDA;s_previa=s;vida=VIDA;rota=false;arreglo=0.;lava_s=-24.;perdida=false;tipo=0;premio_visto=0;recarga=0.;tregua=0.;bolas.clear();sonidos.clear();golpe=0.;guia=null;mando.c=self;mando.reiniciar();colocar()
func colocar():
 var t=l.tramo(s);var u=Vector2(t[1].x,t[1].y).normalized();dir=Vector3(u.x,0,u.y)
 var q:Vector2=l.sitio(s,mando.lado);centro=Vector3(q.x+l.ORIGEN.x,0,q.y);centro.y=l.cota(centro.x,centro.z)
func local(x:float,z:float)->Vector2:
 var dx=x-centro.x;var dz=z-centro.z;return Vector2(dx*dir.x+dz*dir.z,dz*dir.x-dx*dir.z)
func cubierta(x:float,z:float)->float:
 var dx=x-centro.x;var dz=z-centro.z
 if dx*dx+dz*dz>10.:return -INF
 var q=local(x,z);return l.cota(x,z)+ALTO if absf(q.x)<=LARGO and absf(q.y)<=ANCHO else -INF
func montado(p:Vector3)->bool:
 var h=cubierta(p.x,p.z);return h>-INF and p.y>h-.25 and p.y<h+1.6
func meta()->float:return l.largo-13.
# Hasta dónde se llega en cada oleada; ahí espera a que se limpie.
func tope(ronda:int)->float:return lerpf(SALIDA,meta(),clampf(float(ronda)/l.OLAS,0.,1.))
func parada(d)->bool:return s>=tope(d.ronda)-.05
func avance()->float:return (s-SALIDA)/(meta()-SALIDA)

func actualizar(sim,d,p,dt:float):
 s_previa=s;guia=p;golpe=maxf(0.,golpe-dt*4.)
 mando.actualizar(sim,d,p,dt)
 var vivos=sim.enemies.filter(func(e):return e.life>0 and not e.get("enterrado",false) and not e.has("brote"))
 atasco=0;var pegan=0
 for e in vivos:
  var q=local(e.p.x,e.p.z)
  if absf(e.p.y-centro.y)>3.:continue
  if q.x>0. and q.x<LARGO+2.1 and absf(q.y)<ANCHO+.7:atasco+=1
  if absf(q.x)<LARGO+1. and absf(q.y)<ANCHO+1. and e.get("brutal_flota",0.)<=0.:pegan+=1
 if not rota and pegan>0:
  vida-=pegan*1.8*dt
 if not rota and vida<=0.:
  vida=0.;rota=true;arreglo=0.;d.anuncio="¡CARRETA ROTA!  ACÉRCATE PARA ARREGLARLA";d.aviso=3.;sonidos.append(["descarga",-4.,.5])
 var cerca=sim.players.values().any(func(q):return q.hp>0 and Vector2(q.p.x-centro.x,q.p.z-centro.z).length()<4.6)
 if rota and cerca:
  arreglo+=dt
  if arreglo>=ARREGLO:rota=false;vida=VIDA*.6;d.anuncio="¡CARRETA EN MARCHA!";d.aviso=1.6;sonidos.append(["recoge",-6.,.8])
 # Avanza: más contigo al lado, a tirones si la atascan.
 var v=0.
 if d.ronda>0 and not rota and not parada(d):v=PASO*(1.25 if cerca else .8)*(1. if atasco==0 else (.4 if atasco==1 else 0.))
 if mando.activo:v=mando.vel if d.ronda>0 else 0.
 if v!=0. or mando.activo:mover(sim,d,p,clampf(s+v*dt,SALIDA-4.,maxf(s,mando.tope(sim,d)))-s if mando.activo else v*dt)
 mando.sujetar(p)
 lava(sim,d,dt)
 encima=montado(p.p)
 if encima:
  recarga+=dt
  if recarga>=4.:recarga=0.;d.bendiciones.municion(p,.12)
 # Una bola nueva por oleada limpia.
 if d.superadas>premio_visto:
  premio_visto=d.superadas;vida=VIDA;rota=false
  if premio_visto<TIPOS.size() and premio_visto<l.OLAS:tipo=premio_visto;d.anuncio="¡BOLA NUEVA!  "+TIPOS[tipo][0];d.aviso=3.4
 rodar(sim,d,p,dt)
func mover(sim,d,p,paso:float):
 var antes=centro;var giro=dir;var van=[]
 for q in sim.players.values()+sim.enemies:
  if q.has("brote"):continue
  if montado(q.p):van.append([q,local(q.p.x,q.p.z)])
 s+=paso;colocar()
 for f in van:
  var q=f[0];var w:Vector2=f[1];var alza:float=q.p.y-(l.cota(q.p.x,q.p.z)+ALTO)
  q.p.x=centro.x+dir.x*w.x-dir.z*w.y;q.p.z=centro.z+dir.z*w.x+dir.x*w.y;q.p.y=l.cota(q.p.x,q.p.z)+ALTO+maxf(0.,alza)
 # A quien pilla por delante lo arrolla.
 for e in sim.enemies:
  if e.life<=0 or e.has("brote"):continue
  var w=local(e.p.x,e.p.z)
  if w.x>0. and w.x<LARGO+.35 and absf(w.y)<ANCHO and e.p.y<l.cota(e.p.x,e.p.z)+.4 and sim.timer>float(e.get("arrollado",0.)):
   if e.get("jefe_arcade",false):continue
   e.arrollado=sim.timer+.6;d.resaca.dano(sim,d,p,e,55. if mando.activo else 30.)
func lava(sim,d,dt:float):
 if d.ronda>0:
  var espera=parada(d) and not rota
  lava_s+=LAVA_PASO*dt
  if espera or d.pausa>0.:lava_s=minf(lava_s,maxf(lava_s-LAVA_PASO*dt,s-LAVA_CERCA))
  lava_s=maxf(lava_s,s-LAVA_LEJOS)
 l.mar=maxf(l.LAVA,l.rasante(maxf(0.,lava_s))-(.55 if lava_s>0. else 2.)) if lava_s>0. else l.LAVA
 if perdida or lava_s<s-LARGO:return
 perdida=true;d.anuncio="LA LAVA SE HA TRAGADO LA CARRETA";d.aviso=5.
 for q in sim.players.values():q.hp=0

# --- Bolas que rebotan ---------------------------------------------------------------
func boca(f:Vector3)->Vector3:
 var q=centro+dir*CANON+f*.75;q.y=l.pisa(q.x,q.z,centro.y+ALTO)+EJE_ALTO;return q
func canonazo(sim,p):
 if sim.timer<tregua:return
 tregua=sim.timer+mando.CADENCIA
 var f=Vector3(sin(p.dir.x),0,-cos(p.dir.x));lanzar(boca(f),f,tipo);sonidos.append(["descarga",-13.,1.25])
func lanzar(at:Vector3,f:Vector3,clase:int,t:=DURA):
 if bolas.size()>=MAX_BOLAS:bolas.pop_front()
 bolas.append({"p":at,"v":f*VEL,"t":t,"n":0,"c":clase,"no":{},"hija":t<DURA})
func rodar(sim,d,p,dt:float):
 for b in bolas.duplicate():
  b.t-=dt
  if b.t<=0. or b.n>REBOTES:bolas.erase(b);continue
  var pasos=2
  for k in pasos:
   var q:Vector3=b.p+b.v*dt/pasos
   var suelo:float=l.pisa(q.x,q.z,b.p.y-.6)
   q.y=lerpf(b.p.y,suelo+.72,clampf(dt/pasos*9.,0.,1.));q.y=maxf(q.y,suelo+.24)
   var n:Vector3=l.choque(q,.2)
   if n!=Vector3.ZERO:
    if b.v.dot(n)<0.:b.v=b.v.bounce(n);b.n+=1;d.resaca.chispa(b.p);sonar(b.p,p.p,"impacto")
    b.v=b.v.normalized()*VEL;b.p+=n*.06;continue
   b.p=q
   if golpear(sim,d,p,b):break
  # De vuelta a la mano: se recarga en el acto.
  if b.n>0 and sim.timer>float(b.get("coge",0.)) and b.t<DURA-.35 and b.p.distance_to(p.p+UP*.8)<1.15:
   bolas.erase(b);tregua=0.;p.note=maxf(p.note,.4);sonidos.append(["recoge",-14.,1.5])
func golpear(sim,d,p,b)->bool:
 for e in sim.enemies.duplicate():
  if e.life<=0 or e.get("arcade_held",false) or float(b.no.get(e.id,0.))>sim.timer:continue
  var dx:float=b.p.x-e.p.x;var dz:float=b.p.z-e.p.z;var r:float=float(e.get("brutal_radio",.5))+.26
  if dx*dx+dz*dz>r*r or b.p.y<e.p.y-.8-float(e.get("brutal_flota",0.)) or b.p.y>e.p.y+float(e.get("brutal_altura",1.8))+.3:continue
  b.no[e.id]=sim.timer+.3;b.n+=1;golpeadas+=1
  var n=Vector3(dx,0,dz).normalized() if dx*dx+dz*dz>.001 else -b.v.normalized()
  b.v=(b.v.bounce(n) if b.v.dot(n)<0. else b.v).normalized()*VEL
  var fuerza=DANO*(1.+.18*(d.ronda-1))*(.6 if b.hija else 1.)
  d.resaca.chispa(b.p);d.resaca.dano(sim,d,p,e,fuerza)
  if b.c>=2:d.bendiciones.explotar(e.p,2.1,30.)
  if (b.c==1 or b.c==3) and not b.hija:
   for g in [-.7,.7]:lanzar(b.p+n*.3,b.v.normalized().rotated(UP,g),b.c,DURA*.5)
  sonar(b.p,p.p,"impacto");return true
 return false
var ultimo_golpe:=0.
func sonar(at:Vector3,oye:Vector3,que:String):
 var t=Time.get_ticks_msec()*.001;var r=at.distance_to(oye)
 if t-ultimo_golpe<.07 or r>24.:return
 ultimo_golpe=t;sonidos.append([que,-13.-r*.5,1.15+.25*fmod(t*7.,1.)])

# --- Dibujo ----------------------------------------------------------------------------
# Nadie la ha construido: losas negras que flotan sin tocarse, atadas por una luz fría.
const DIR="res://noche/arcade/subida/"
const HOJA=Vector2(914,666) # subida/carreta.webp: ver tools/importar_subida.py
const RUEDA=Rect2(4,4,326,326)
const SUDARIO=Rect2(4,338,283,321)
const ESTELA=Rect2(294,338,189,323)
const LLAMA=Rect2(490,338,184,330)
const BOCA=Rect2(700,4,210,210)
const LUZ=1.52 # medio ancho de las costillas
const CANON=2.02 # el eje del cañón
const EJE_ALTO=.66
const FRIO=Color(.56,1.,.90)
static func trozo(r:Rect2)->Rect2:return Rect2(r.position/HOJA,r.size/HOJA)
static func espectral(ruta:String)->ShaderMaterial:
 var m=ShaderMaterial.new();m.shader=load("res://noche/arcade/"+ruta);return m
func montar(parent:Node3D,calor):
 if parent.has_node("Carreta"):parent.get_node("Carreta").free()
 var B=load("res://noche/arcade/santuario_obra.gd")
 raiz=Node3D.new();raiz.name="Carreta";parent.add_child(raiz);ruedas.clear()
 var piedra=B.material(preload("res://noche/arcade/carreta_piedra.gdshader"),calor,{"obsidiana":load(DIR+"obsidiana.webp"),"basalto":load(DIR+"basalto.webp"),"hueso":load(DIR+"hueso.webp")})
 var espectro=B.material(preload("res://noche/arcade/carreta_espectro.gdshader"),calor,{"lamina":load(DIR+"carreta.webp"),"lino":load(DIR+"lino.webp")})
 var circulo=espectral("carreta_circulo.gdshader");var letras=espectral("carreta_letras.gdshader");var fuego=espectral("carreta_llama.gdshader");materiales=[piedra,espectro,circulo,letras,fuego]
 var pa=trozo(SUDARIO);espectro.set_shader_parameter("pano",Vector4(pa.position.x,pa.position.y,pa.size.x,pa.size.y))
 var ll=trozo(LLAMA);fuego.set_shader_parameter("lamina",load(DIR+"carreta.webp"));fuego.set_shader_parameter("sitio",Vector4(ll.position.x,ll.position.y,ll.size.x,ll.size.y))
 for m in materiales:m.set_shader_parameter("escritura",load(DIR+"escritura.png"))
 var caja=Node3D.new();caja.name="Caja";raiz.add_child(caja)
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var dib=SurfaceTool.new();dib.begin(Mesh.PRIMITIVE_TRIANGLES)
 var A=ANCHO;var L=LARGO;var y:=ALTO
 var lisa=B.tinta(Color.WHITE,0);var escrita=B.tinta(Color.WHITE,1);var luz_=B.tinta(Color.WHITE,2);var perdida_=B.tinta(Color.WHITE,3);var basalto=B.tinta(Color.WHITE,4);var hueso=B.tinta(Color.WHITE,5);var solo=B.tinta(Color.WHITE,6)
 # Pieza suelta: bloque girado, algo irregular, con su propia fase.
 var semilla=[7]
 var azar=func()->float:semilla[0]=(semilla[0]*16807)%2147483647;return semilla[0]/2147483647.
 var pieza=func(c:Vector3,m:Vector3,giro:Basis,col:Color,mueve:float,pico:float):
  st.set_uv2(Vector2(azar.call(),mueve));var v=[]
  for s in [Vector3(-1,-1,-1),Vector3(1,-1,-1),Vector3(1,-1,1),Vector3(-1,-1,1),Vector3(-1,1,-1),Vector3(1,1,-1),Vector3(1,1,1),Vector3(-1,1,1)]:
   var k=(pico if s.y>0. else 1.);v.append(c+giro*Vector3(s.x*m.x*k,s.y*m.y*(1.-.10*azar.call()*float(mueve>.5)),s.z*m.z*k))
  for f in [[4,5,1,0],[6,7,3,2],[5,6,2,1],[7,4,0,3],[7,6,5,4],[0,1,2,3]]:B.plano(st,v[f[0]],v[f[1]],v[f[2]],v[f[3]],col)
 # Tarima: quince losas con rendija, y la luz debajo.
 var xs=[-2.75,-1.72,-.55,.62,1.66,2.75];var zs=[-1.5,-.56,.50,1.5]
 for a in 5:
  for b in 3:
   var m=Vector3((xs[a+1]-xs[a])*.5-.045,.10+.05*azar.call(),(zs[b+1]-zs[b])*.5-.045)
   pieza.call(Vector3((xs[a]+xs[a+1])*.5,y-m.y,(zs[b]+zs[b+1])*.5),m,Basis.IDENTITY,basalto,.12,1.)
 st.set_uv2(Vector2.ZERO);B.plano(st,Vector3(-L+.15,y-.17,-A+.15),Vector3(L-.15,y-.17,-A+.15),Vector3(L-.15,y-.17,A-.15),Vector3(-L+.15,y-.17,A-.15),luz_)
 # Corazón: una aguja de luz colgada bajo las losas, con esquirlas alrededor.
 B.torno(st,Vector3(-.1,.10,0),[[0.,0],[.16,.24],[.30,.42],[.12,.60],[0.,.64]],5,luz_,1.)
 for k in 9:
  var a=TAU*k/9.;pieza.call(Vector3(-.1+cos(a)*(1.1+.5*azar.call()),.46+.12*sin(k*2.),sin(a)*.95),Vector3(.12+.1*azar.call(),.16+.08*azar.call(),.09),Basis.from_euler(Vector3(azar.call()*.8,a,azar.call()*.9)),lisa,1.,.55)
 # Pretiles: tus estelas, altas detrás y bajas delante para ver. Detrás, la losa y el verso.
 for z in [-1.,1.]:
  var x=-2.72;var k=0
  while x<2.45:
   var h:float=(1.50 if k%2==0 else 1.28) if x<-.7 else (.98 if k%2==0 else .86);var w=h*189./323.;var y0=y-.62;var f=z*(A+.16);var v=azar.call()*.03
   for g in [f+z*.055,f-z*.055]:B.lamina(dib,Vector3(x,y0+h+v,g),Vector3(x+w,y0+h+v,g),Vector3(x+w,y0+v,g),Vector3(x,y0+v,g),trozo(ESTELA))
   st.set_uv2(Vector2(azar.call(),0.));B.plano(st,Vector3(x+w*.05,y0+h*.76+v,f),Vector3(x+w*.95,y0+h*.76+v,f),Vector3(x+w*.95,y0+.03+v,f),Vector3(x+w*.05,y0+.03+v,f),lisa)
   for g in [f+z*.062,f-z*.062]:B.plano(st,Vector3(x+w*.24,y0+h*.58+v,g),Vector3(x+w*.76,y0+h*.58+v,g),Vector3(x+w*.76,y0+h*.12+v,g),Vector3(x+w*.24,y0+h*.12+v,g),solo)
   for e in [x+.02,x+w-.02]:B.plano(st,Vector3(e,y0+h*.72+v,f-.055),Vector3(e,y0+h*.72+v,f+.055),Vector3(e,y0+v,f+.055),Vector3(e,y0+v,f-.055),lisa)
   x+=w+.05;k+=1
 # Proa: cuña de lajas que se adelgaza hacia la nada.
 for z in [-1.,1.]:
  for k in 5:
   var u=k/4.;pieza.call(Vector3(L+.22+u*1.15,.62-u*.10,z*(1.36-u*1.12)),Vector3(.27-.06*u,.34-.15*u,.055),Basis.from_euler(Vector3(0,z*.80,-.16*u)),escrita if k%2==0 else lisa,.8,.72)
 pieza.call(Vector3(L+1.72,.60,0),Vector3(.10,.46,.10),Basis.from_euler(Vector3(0,PI/4,-.62)),lisa,1.,.05)
 # Agujas en las esquinas: partidas en tres, con luz en los cortes.
 for x in [-L-.10,L-.02]:
  for z in [-A-.22,A+.22]:
   var alto=1.75 if x<0. else .62;var g=Basis.from_euler(Vector3(signf(z)*.06,PI/4,-signf(x)*.05))
   for k in 3:pieza.call(Vector3(x,y-.30+(k+.5)*(alto+.35)/3.,z),Vector3(.15-.035*k,(alto+.35)/6.-.03,.15-.035*k),g,escrita if k==1 else lisa,.9,.80 if k<2 else .04)
   st.set_uv2(Vector2.ZERO);B.viga(st,Vector3(x,y-.30,z),Vector3(x,y-.30+(alto+.35)*.70,z),.018,luz_)
 # Costillas: arcos apuntados de dovelas sueltas; la última, rota.
 var ojiva=func(k:float,ab:float)->Vector2: # de 0, al pie, a 1, en la clave
  if k<.34:return Vector2(LUZ*ab,y+k/.34*1.35)
  var q=(k-.34)/.66;var a=q*PI/3.;return Vector2(LUZ*ab*(2.*cos(a)-1.),y+1.35+sin(a)*LUZ*ab*1.42)
 var cx=[-2.62,-1.98,-1.34,-.70]
 for c in cx.size():
  for z in [-1.,1.]:
   for k in 7:
    if (c==3 and z>0. and k>4) or (c==0 and z<0. and k==6):continue
    var p:Vector2=ojiva.call(k/7.+.012,1.06);var q:Vector2=ojiva.call((k+1)/7.-.012,1.06);var e=q-p
    pieza.call(Vector3(cx[c],(p.y+q.y)*.5,z*(p.x+q.x)*.5),Vector3(.075,e.length()*.5,.10),Basis.from_euler(Vector3(z*atan2(e.x,e.y),0,0)),hueso,.55,.80)
   if c%2==1:pieza.call(Vector3(cx[c],y+3.05+.25*azar.call(),z*.30),Vector3(.05,.26,.05),Basis.from_euler(Vector3(z*.45,0,0)),hueso,1.,.05)
 # Sudario: el lienzo, colgado de las costillas y deshecho hacia abajo y hacia atrás.
 for z in [-1.,1.]:
  var w:Rect2=SUDARIO;var filas=9;var cols=8
  for f in filas:
   for c in cols:
    var p=[]
    for s in [[c,f],[c+1,f],[c+1,f+1],[c,f+1]]:
     var ku=s[0]/float(cols);var kv=s[1]/float(filas);var o:Vector2=ojiva.call(1.-kv*.93,.95)
     p.append([Vector3(-3.0+ku*2.55,o.y+.12*(1.-kv),z*o.x),(w.position+w.size*Vector2(ku,kv))/HOJA,Vector2(0.,.02+kv*.75)])
    for s in [0,1,2,0,2,3]:dib.set_uv(p[s][1]);dib.set_uv2(p[s][2]);dib.add_vertex(p[s][0])
 # Cadenas tensas: tiran hacia delante y no hay nadie.
 for z in [-1.,1.]:
  var de_=Vector3(L+.05,.86,z*1.1);var a_=Vector3(L+3.6,1.18,z*.62)
  for k in 22:
   var p=de_.lerp(a_,k/22.);var q=de_.lerp(a_,(k+1.25)/22.);st.set_uv2(Vector2(k*.07,.35));B.viga(st,p,q,.034 if k%2==0 else .018,perdida_)
 B.poner(caja,"Piedra",st.commit(),piedra);B.poner(caja,"Sudario",dib.commit(),espectro)
 canon(B,caja,espectro,lisa,escrita,luz_)
 # Ruedas: el dibujo, vuelto espectro, girando separado del cuerpo y sin eje.
 for f in [[-1.75,.86],[1.6,.70]]:
  dib=SurfaceTool.new();dib.begin(Mesh.PRIMITIVE_TRIANGLES);var R:float=f[1]
  for z in [-.05,.05]:B.lamina(dib,Vector3(-R,R,z),Vector3(R,R,z),Vector3(R,-R,z),Vector3(-R,-R,z),trozo(RUEDA))
  var m=dib.commit();var datos=m.surface_get_arrays(0);var u2:PackedVector2Array=datos[Mesh.ARRAY_TEX_UV2];u2.fill(Vector2.ZERO);datos[Mesh.ARRAY_TEX_UV2]=u2;m=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,datos)
  for z in [-A-.52,A+.52]:
   var eje=Node3D.new();eje.position=Vector3(f[0],f[1]+.06,z);eje.rotation.x=-signf(z)*.09;eje.set_meta("r",f[1]);caja.add_child(eje);B.poner(eje,"Radios",m,espectro);ruedas.append(eje)
 var plano_=PlaneMesh.new();plano_.size=Vector2(8.6,8.6);var suelo=B.poner(caja,"Circulo",plano_,circulo);suelo.position.y=.09
 # Las llamas con rostro: dos altas detrás y dos bajas delante.
 for f in [[-L-.10,A+.22,1.40,1.05],[L-.02,A+.22,.40,.62]]:
  var q=QuadMesh.new();q.size=Vector2(f[3]*184./330.,f[3]);q.center_offset=Vector3(0,f[3]*.5,0)
  for z in [-1.,1.]:var m=B.poner(caja,"Llama",q,fuego);m.position=Vector3(f[0],y+f[2],z*f[1]);m.custom_aabb=AABB(Vector3(-1,-.2,-1),Vector3(2,2,2))
 # Aro de escritura sobre las costillas: el salmo entero da la vuelta.
 dib=SurfaceTool.new();dib.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 40:
  var a=TAU*i/40.;var c=TAU*(i+1)/40.;var p=Vector3(cos(a)*2.05,0,-sin(a)*2.05);var q=Vector3(cos(c)*2.05,0,-sin(c)*2.05);B.lamina(dib,p+UP*.27,q+UP*.27,q-UP*.27,p-UP*.27,Rect2(i/40.,0,1/40.,1))
 var aro=B.poner(caja,"Letras",dib.commit(),letras);aro.position=Vector3(-1.65,y+3.0,0);aro.rotation.z=.10
 # Bolas y estelas.
 var esfera=SphereMesh.new();esfera.radius=.19;esfera.height=.38;esfera.radial_segments=10;esfera.rings=6
 mando.montar(raiz)
 lote=multitud(esfera,false,MAX_BOLAS);var cinta=BoxMesh.new();cinta.size=Vector3.ONE;estelas=multitud(cinta,true,MAX_BOLAS)
# Tu cañón campana: el perfil dibujado, proyectado sobre un cuerpo torneado, y su cuna de
# huesos a los dos lados. Gira hacia donde apuntas.
const PERFIL=[[372,120,4],[380,120,34],[394,120,54],[416,120,66],[470,120,71],[534,120,71],[594,120,78],[626,119,92],[644,119,107]]
const ESCALA_CANON=.0037 # metros por punto de la hoja
func canon(B,caja:Node3D,pintura,lisa:Color,_escrita:Color,_luz:Color):
 var eje=Node3D.new();eje.name="Canon";eje.position=Vector3(CANON,ALTO,0);caja.add_child(eje)
 var k:=ESCALA_CANON;var medio:=505.
 var tubo=Node3D.new();tubo.name="Tubo";tubo.position=Vector3(0,EJE_ALTO,0);eje.add_child(tubo);var bt=SurfaceTool.new();bt.begin(Mesh.PRIMITIVE_TRIANGLES);bt.set_uv2(Vector2.ZERO)
 for j in PERFIL.size()-1:
  for i in 20:
   var v=[]
   for s in [[j,i],[j+1,i],[j+1,i+1],[j,i],[j+1,i+1],[j,i+1]]:
    var p:Array=PERFIL[s[0]];var a=TAU*s[1]/20.;bt.set_uv(Vector2(p[0],p[1]-sin(a)*p[2]*.96)/HOJA);bt.add_vertex(Vector3((p[0]-medio)*k,sin(a)*p[2]*k,cos(a)*p[2]*k))
 var u:float=(644-medio)*k;var r=107*k;var c=trozo(BOCA)
 for i in 20:
  for a in [-1.,TAU*i/20.,TAU*(i+1)/20.]:
   var q=Vector2.ZERO if a<0. else Vector2(cos(a),sin(a));bt.set_uv(c.position+c.size*(Vector2(.5,.5)+Vector2(q.x,-q.y)*.485));bt.add_vertex(Vector3(u-(.10 if a<0. else 0.),q.y*r,-q.x*r))
 # Asas de arriba y de atrás, tal cual en la lámina.
 for f in [Rect2(338,92,40,68),Rect2(420,24,46,34)]:
  var a=Vector2((f.position.x-medio)*k,(120-f.position.y)*k);var e=Vector2((f.end.x-medio)*k,(120-f.end.y)*k);B.lamina(bt,Vector3(a.x,a.y,0),Vector3(e.x,a.y,0),Vector3(e.x,e.y,0),Vector3(a.x,e.y,0),trozo(f))
 var ct=SurfaceTool.new();ct.begin(Mesh.PRIMITIVE_TRIANGLES)
 for z in [-.285,.285]:
  # La cuna: sólo los huesos, dos triángulos y la viga de abajo.
  for f in [Rect2(338,196,240,60),Rect2(404,128,40,72),Rect2(480,128,54,72)]:
   var a=Vector2((f.position.x-medio)*k,EJE_ALTO+(120-f.position.y)*k);var e=Vector2((f.end.x-medio)*k,EJE_ALTO+(120-f.end.y)*k);B.lamina(ct,Vector3(a.x,a.y,z),Vector3(e.x,a.y,z),Vector3(e.x,e.y,z),Vector3(a.x,e.y,z),trozo(f))
 B.poner(tubo,"Campana",bt.commit(),pintura);B.poner(eje,"Cuna",ct.commit(),pintura)

func multitud(malla:Mesh,suma:bool,n:int)->MultiMeshInstance3D:
 var mat:Material=StandardMaterial3D.new() if suma else ShaderMaterial.new()
 if not suma:mat.shader=preload("res://noche/arcade/bola.gdshader")
 else:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.vertex_color_use_as_albedo=true;mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=malla;mm.instance_count=n;mm.visible_instance_count=0
 var m=MultiMeshInstance3D.new();m.multimesh=mm;m.material_override=mat;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.extra_cull_margin=200.;raiz.add_child(m);return m
var nivel_visto:=-99.
# Dónde se dibuja entre dos pasos: vira con el volante y se tumba con la cuesta.
func caja_en(t:float)->Transform3D:
 var a=lerpf(s_previa,s,t);var q=l.sitio(a,lerpf(mando.lado_previo,mando.lado,t));var u:Vector3=l.tramo(a)[1];var plano_=Vector3(u.x,0,u.y).normalized()
 var at=Vector3(q.x+l.ORIGEN.x,0,q.y);at.y=l.cota(at.x,at.z)
 var alza:float=(l.cota(at.x+plano_.x*1.4,at.z+plano_.z*1.4)-l.cota(at.x-plano_.x*1.4,at.z-plano_.z*1.4))/2.8
 var x=(plano_+UP*alza).normalized().rotated(UP,-mando.vel_lado*.05);var z=x.cross(UP).normalized()
 return Transform3D(Basis(x,z.cross(x),z),at+(UP*.012*sin(a*9.) if s!=s_previa else Vector3.ZERO))
func render(g):
 if not is_instance_valid(raiz):return
 var a=lerpf(s_previa,s,Suave.tramo);var u:Vector3=l.tramo(a)[1];var plano_=Vector3(u.x,0,u.y).normalized()
 var caja=raiz.get_node("Caja");caja.transform=caja_en(Suave.tramo);caja.get_node("Letras").visible=mando.vista<.5;mando.render(g)
 # La luz dice cómo está: respira al andar, baja al parar, tiembla atascada y casi se
 # apaga rota, con las piezas soltándose.
 var pide=.12+.10*float(fmod(g.sim.timer*7.,1.)>.6) if rota else (.55+.35*sin(g.sim.timer*23.) if atasco>=2 else (1. if s!=s_previa else .74))
 luz_viva=lerpf(luz_viva,pide,.15)
 for m in materiales:m.set_shader_parameter("fuerza",luz_viva)
 materiales[1].set_shader_parameter("abre",smoothstep(.2,1.,mando.vista)*.93)
 materiales[0].set_shader_parameter("suelta",.035+.16*(1.-vida/VIDA)+(.12 if rota else 0.))
 for r in ruedas:r.rotation.z=-a/float(r.get_meta("r"))
 # El cañón mira a donde tú, si vas montado, y da un culatazo.
 var eje:Node3D=caja.get_node("Canon");var quiere=0.
 if encima:quiere=clampf(-angle_difference(atan2(plano_.x,-plano_.z),g.yaw),-1.9,1.9)
 eje.rotation.y=lerp_angle(eje.rotation.y,quiere,.35);var culata=clampf((tregua-g.sim.timer)/mando.CADENCIA,0.,1.) if encima else 0.
 eje.get_node("Tubo").position.x=-.16*culata*culata;eje.get_node("Tubo").rotation.z=clampf(g.pitch if encima else 0.,-.25,.5)
 var i=0
 for b in bolas:
  var p=Suave.punto(b);var col:Color=TIPOS[b.c][1];var k=.7 if b.hija else 1.
  lote.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*k),p));lote.multimesh.set_instance_color(i,col)
  var f:Vector3=b.v.normalized();estelas.multimesh.set_instance_transform(i,Transform3D(Basis.looking_at(f).scaled_local(Vector3(.12*k,.12*k,1.5)),p-f*.8));estelas.multimesh.set_instance_color(i,Color(col,.3));i+=1
 lote.multimesh.visible_instance_count=i;estelas.multimesh.visible_instance_count=i
 if absf(nivel_visto-l.mar)<.004:return
 nivel_visto=l.mar;var ciudad=raiz.get_parent();var mar=ciudad.get_node_or_null("MarLava")
 if mar:
  mar.get_child(0).position.y=l.mar;mar.get_child(0).material_override.set_shader_parameter("nivel",l.mar)
  if mar.has_node("Hervor"):mar.get_node("Hervor").visible=false
 var obra=ciudad.get_node_or_null("Subida")
 if obra:
  for n in ["Relieve","Obra"]:obra.get_node(n).material_override.set_shader_parameter("lava",l.mar)
# Camino de la carreta: dónde va, dónde está la lava y cómo aguanta.
func marcador(g,decor,w:float,y:float,ancho:float):
 var r=Rect2((w-ancho)*.5,y,ancho,12.);var h=g.hud
 var en=func(m:float)->float:return r.position.x+ancho*clampf(m/meta(),0.,1.)
 h.draw_rect(r.grow(2.),Color("#0b0706d0"));h.draw_rect(Rect2(r.position,Vector2(maxf(0.,en.call(maxf(0.,lava_s))-r.position.x),r.size.y)),Color("#e0441c"))
 for k in range(1,l.OLAS):h.draw_rect(Rect2(en.call(tope(k))-1.,r.position.y,2.,r.size.y),Color("#8d8378"))
 var x:float=en.call(s);var col=Color("#ff5a2e") if rota and fmod(g.clock,.4)<.2 else Color("#ffd98a")
 h.draw_rect(Rect2(x-7.,y-3.,14.,18.),Color("#0b0706"));h.draw_rect(Rect2(x-5.,y+13.-16.*vida/VIDA,10.,16.*vida/VIDA),col)
 if mando.remate:return decor.texto_fino(g,"ATURDIDO  ·  ¡EMBÍSTELO!",w*.5,y+36.,ancho*1.4,22,Color("#ff5a2e"))
 var txt="CARRETA ROTA · ARREGLA %d %%"%roundi(arreglo/ARREGLO*100.) if rota else ("CARRETA ATASCADA" if atasco>1 and not mando.activo else ("" if mando.activo and s-LARGO-lava_s>18. else "LAVA A %d m"%maxi(0,roundi(s-LARGO-lava_s))))
 decor.texto_fino(g,txt,w*.5,y+32.,ancho*1.4,15,col)
func limpiar():bolas.clear();sonidos.clear()
