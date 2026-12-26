extends RefCounted
## Lo que se ve del Santuario. Lee las tablas de santuario.gd, así que nada se
## dibuja donde no choca. Seis mallas y cinco materiales para todo el cerro.
const Nivel=preload("res://noche/arcade/santuario.gd")
const DIR="res://noche/arcade/santuario/"
const UP=Vector3.UP
const ORILLA="res://noche/arcade/recursos_propios/lava/orilla.webp"
enum {ROJA,VIEJA,RASILLA,CAL,MADERA,LISO,SILLAR,GRANITO,BRASA}
const O=Nivel.ORIGEN
# Silueta de la fachada en la lámina original (2443 px con las alas completas; el pie, en 1861).
const PX=Nivel.PX
const PIE=1861.
const ANCHO=2443.
const SILUETA=[[0,958],[53,884],[348,778],[376,772],[404,778],[699,884],[752,958],[816,958],[816,862],[804,832],[822,812],[882,808],[920,780],[951,742],[951,512],[1108,508],[1176,448],[1176,306],[1158,276],[1320,196],[1482,276],[1460,306],[1460,448],[1530,508],[1689,512],[1689,742],[1720,780],[1758,808],[1816,812],[1834,832],[1820,862],[1820,942],[2129,1022],[2286,944],[2443,1022]]
const CAMPANAS=[[1147,1249,640,830],[1392,1494,640,830],[1280,1359,375,532]]
const PUERTA=[1218,1422,1690]
# Cuánto llena cada dibujo de su celda: arbolado y carretas.
const MEDIDAS=[[.877,.668,.902,.896,.98,.863,.807,.758],[.715,.743,.736,.898,.677,.67]]
const TIRAS=[[Vector2(-51,-1.5),7.2,Vector2(-26.9,-10.),6.6],[Vector2(-51,10),7.,Vector2(-26.7,14.5),6.6],[Vector2(-46,-19.8),6.8,Vector2(-26.9,-14),6.8],[Vector2(-23.4,-4),6.2,Vector2(-15,-4.6),3.],[Vector2(-23.4,8),6.2,Vector2(-9.5,5.6),3.],[Vector2(-23,-42.4),6.4,Vector2(-9,-34),4.],[Vector2(-9,-34),4.,Vector2(-9.5,-42.8),6.4],[Vector2(14,-9),4.,Vector2(28,-10),4.],[Vector2(14,6.5),4.,Vector2(28,8.4),4.]]
static func tinta(c:Color,capa:int)->Color:return Color(c,capa/16.)
static func v(q:Vector2,y:float)->Vector3:return Vector3(q.x+O.x,y,q.y)
static func uniformes(m:ShaderMaterial,calor):
 m.set_shader_parameter("heat",calor);m.set_shader_parameter("noche_cine",1.);m.set_shader_parameter("paleta_arcade",1.)
static func material(shader:Shader,calor,tex:Dictionary)->ShaderMaterial:
 var m=ShaderMaterial.new();m.shader=shader;uniformes(m,calor)
 for k in tex:m.set_shader_parameter(k,tex[k])
 return m
static func poner(raiz:Node3D,nombre:String,malla:Mesh,mat:Material):
 var m=MeshInstance3D.new();m.name=nombre;m.mesh=malla;m.material_override=mat
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(m);return m

static func montar(l)->Node3D:
 var raiz=Node3D.new();raiz.name="Santuario"
 var calor=mapa_calor(l);raiz.set_meta("calor",calor)
 poner(raiz,"Relieve",relieve(l),material(preload("res://noche/arcade/santuario_suelo.gdshader"),calor,{"losas":load(DIR+"losas.png"),"hierba":load(DIR+"hierba.png"),"tierra":load(DIR+"tierra.png"),"granito":load(DIR+"granito.png"),"orilla":load(ORILLA)}))
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 iglesia(st);arco(st,l);casas(st,l);pretiles(st);menudo(st,l);virgen(st,l);penas(st,l);banderines(st,l,TIRAS)
 poner(raiz,"Obra",st.commit(),material(preload("res://noche/arcade/santuario_obra.gdshader"),calor,{"lamina":preload("res://andujar/materiales/tejas.png"),"tablones":preload("res://andujar/materiales/tablones.png"),"sillares":load(DIR+"sillares.webp"),"granito":load(DIR+"granito.png")}))
 var pintada=preload("res://noche/arcade/santuario_fachada.gdshader")
 var z0:float=Nivel.IGLESIA.position.y;var z1:float=Nivel.IGLESIA.end.y;var alto=(PIE-50.)*PX;var y:float=Nivel.ALTO
 var tex={"lamina":load(DIR+"fachada.webp"),"sillares":load(DIR+"sillares.webp")}
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 lamina(st,v(Vector2(33.85,z0),y+alto),v(Vector2(33.85,z1),y+alto),v(Vector2(33.85,z1),y),v(Vector2(33.85,z0),y),Rect2(0,0,1,1))
 poner(raiz,"Fachada",st.commit(),material(pintada,calor,tex))
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 lamina(st,v(Vector2(34.95,z0),y+alto),v(Vector2(34.95,z1),y+alto),v(Vector2(34.95,z1),y),v(Vector2(34.95,z0),y),Rect2(0,0,1,1))
 tex=tex.duplicate();tex.trasera=true;poner(raiz,"FachadaDetras",st.commit(),material(pintada,calor,tex))
 fachadas(raiz,l,calor,DIR+"casas.webp")
 pinturas(raiz,l,calor,pintada);raiz.add_child(monte(l,calor,{"monte":load(DIR+"arboles.webp"),"carretas":load(DIR+"carretas.webp"),"objetos":load(DIR+"objetos.webp")},MEDIDAS));return raiz
static func fachadas(raiz:Node3D,l,calor,hoja:String):
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for c in l.CASAS:
  var q=Vector2(c[0],c[1]);var h=l.en(q).y;var n=Vector2(sin(c[4]),cos(c[4]));var u=Vector2(n.y,-n.x)*c[2]*.5
  var f=q+n*(c[3]*.5+.02);var k:int=c[5]
  lamina(st,v(f-u,h+l.CASA_ALTO),v(f+u,h+l.CASA_ALTO),v(f+u,h),v(f-u,h),Rect2((k%2)*.5+.001,(k/2)*.5+.001,.498,.498))
 poner(raiz,"Casas",st.commit(),material(preload("res://noche/arcade/santuario_fachada.gdshader"),calor,{"lamina":load(hoja),"sillares":load(DIR+"sillares.webp")}))
# Láminas del interior: retablos, altar mayor con su reja, murales, faroles y paños.
static func trozo(st,o:Vector3,u:Vector3,alto:float,r:Rect2,tam:Vector2):
 lamina(st,o-u*.5+UP*alto,o+u*.5+UP*alto,o+u*.5,o-u*.5,Rect2(r.position/tam,r.size/tam))
static func pinturas(raiz:Node3D,l,calor,pintada:Shader):
 var y:float=Nivel.ALTO;var N:Rect2=Nivel.NAVE;var c:float=N.get_center().y;var hoja={};var T:float=Nivel.TRAMO
 for n in ["retablos","altar","murales","objetos"]:
  hoja[n]=SurfaceTool.new();hoja[n].begin(Mesh.PRIMITIVE_TRIANGLES)
 var H=Vector2(2048,1024)
 for k in 4:
  for lado in 2:
   var celda:int=Nivel.CAPILLAS[k][lado]
   if celda<0:continue
   var s=-1. if lado==0 else 1.;var f=v(Vector2(N.position.x+(k+.5)*T,(N.position.y if lado==0 else N.end.y)+s*Nivel.CAPILLA),y)
   # El cuerpo, al fondo; la mesa de altar, medio metro por delante.
   var x:float=celda*512.+16.;trozo(hoja.retablos,f-Vector3(0,0,s*.12),Vector3(-s*2.34,0,0),4.2,Rect2(x,8,480,1008),H)
   trozo(hoja.retablos,f-Vector3(0,0,s*.72),Vector3(-s*2.34,0,0),.80,Rect2(x,824,480,192),H)
 var z1:float=N.end.x+.3
 trozo(hoja.altar,v(Vector2(Nivel.FONDO-.12,c),y),Vector3(0,0,7.9),8.3,Rect2(8,8,848,1008),H)
 trozo(hoja.altar,v(Vector2(Nivel.FONDO-2.13,c),y),Vector3(0,0,3.8),1.08,Rect2(236,866,392,136),H)
 trozo(hoja.altar,v(Vector2(z1,c),y),Vector3(0,0,7.5),7.1,Rect2(880,8,920,1008),H)
 for s in [-1.,1.]:trozo(hoja.altar,v(Vector2(z1+.72,c+s*1.62),y),Vector3(1.4,0,0),4.35,Rect2(1824,8,200,1008),H)
 for m in Nivel.MURALES:
  var r=Rect2((m[0]%2)*1024.+8.,(m[0]/2)*512.+8.,1008,496)
  if m[1]<0:trozo(hoja.murales,v(Vector2(N.position.x+.12,c),y+5.3),Vector3(0,0,-9.6),4.72,r,H);continue
  var s=-1. if m[2]==0 else 1.
  trozo(hoja.murales,v(Vector2(N.position.x+(m[1]+.5)*T,(N.position.y if m[2]==0 else N.end.y)-s*.32),y+Nivel.IMPOSTA+.3),Vector3(-s*2.9,0,0),1.5,r,H)
 var O_=Vector2(1536,1152)
 for lado in 2:
  var s=1. if lado==0 else -1.;var z:float=N.position.y if lado==0 else N.end.y
  # Faroles de pared: de perfil el brazo entero; de frente, sólo el farol.
  for k in 3:
   var x:float=N.position.x+(k+1)*T
   trozo(hoja.objetos,v(Vector2(x,z+s*.62),y+3.1),Vector3(0,0,s*1.24),2.15,Rect2(603,8,330,566),O_)
   trozo(hoja.objetos,v(Vector2(x,z+s*.86),y+3.1),Vector3(.76,0,0),1.66,Rect2(730,138,203,436),O_)
  trozo(hoja.objetos,v(Vector2(N.end.x-.06,c+s*-5.6),y+2.1),Vector3(0,0,2.),2.7,Rect2(1069,584,422,566),O_)
 for n in hoja:
  var tex={"lamina":load(DIR+n+".webp"),"sillares":load(DIR+"sillares.webp")}
  if n=="altar":tex.corte=.3
  poner(raiz,n.capitalize(),hoja[n].commit(),material(pintada,calor,tex))
static func lamina(st,a:Vector3,b:Vector3,c:Vector3,d:Vector3,r:Rect2):
 var p=[a,b,c,d];var uv=[r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)];var ancho=a.distance_to(b)
 for i in [0,1,2,0,2,3]:
  st.set_uv(uv[i]);st.set_uv2(Vector2(ancho if i in [1,2] else 0.,-p[i].y));st.add_vertex(p[i])

# --- Calor ---------------------------------------------------------------------
# Misma imagen y misma fórmula que la ciudad: rojo, cuánto calienta; verde, su fase.
static func mapa_calor(l)->ImageTexture:
 var im=Image.create(768,768,false,Image.FORMAT_RG8);im.fill(Color(0,1,0))
 for k in l.luces.size():
  var f=l.luces[k];var p:Vector3=f.p;var r:float=f.get("r",10.5 if f.fuego else 7.5);var fuerza:float=f.get("k",1. if f.fuego else .62)
  var fase:float=fmod(k*.381966,.9) if f.fuego else 1.
  for z in range(roundi(p.z-r),roundi(p.z+r)+1):
   for x in range(roundi(p.x-r),roundi(p.x+r)+1):
    var d=Vector2(x-p.x,z-p.z).length()
    if d>=r:continue
    var q=Vector3(x,l.alto(x,z)+1.,z);var w=fuerza*pow(1.-d/r,1.6)
    if d>1.5 and not l.visible(Vector3(p.x,maxf(p.y,q.y),p.z)+(q-p).normalized()*1.4,q):w*=.22
    var a=im.get_pixel(x+60,z+256)
    if w>a.r:im.set_pixel(x+60,z+256,Color(minf(1.,w+a.r*.35),fase,0))
    else:im.set_pixel(x+60,z+256,Color(minf(1.,a.r+w*.35),a.g,0))
 return ImageTexture.create_from_image(im)

# --- Suelo ---------------------------------------------------------------------
static func relieve(l)->ArrayMesh:
 var nx:int=l.nx;var nz:int=l.nz;var ps=PackedVector3Array();var ns=PackedVector3Array();var cs=PackedColorArray();var ix=PackedInt32Array()
 var suelo=[Color(0,0,0),Color(1,0,0),Color(0,1,0),Color(0,0,1)]
 for j in nz:
  for i in nx:
   var k=j*nx+i;var h=l.cotas
   ps.append(Vector3(O.x+l.esquina.x+i*Nivel.PASO,h[k],l.esquina.y+j*Nivel.PASO));cs.append(suelo[l.suelos[k]])
   ns.append(Vector3(h[k-1 if i else k]-h[k+1 if i<nx-1 else k],Nivel.PASO*2.,h[k-nx if j else k]-h[k+nx if j<nz-1 else k]).normalized())
   if i<nx-1 and j<nz-1:ix.append_array([k,k+1,k+nx,k+1,k+nx+1,k+nx])
 var a=[];a.resize(Mesh.ARRAY_MAX);a[Mesh.ARRAY_VERTEX]=ps;a[Mesh.ARRAY_NORMAL]=ns;a[Mesh.ARRAY_COLOR]=cs;a[Mesh.ARRAY_INDEX]=ix
 var m=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a);return m

# --- Piezas --------------------------------------------------------------------
static func plano(st,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
 # UV en metros: a lo largo del primer lado y hacia abajo.
 var w=a.distance_to(b);var h=a.distance_to(d);st.set_color(col);var s=a.x*.37+a.z*.61
 for r in [[a,0,0],[b,w,0],[c,w,h],[a,0,0],[c,w,h],[d,0,h]]:st.set_uv(Vector2(r[1]+s,r[2]-a.y));st.add_vertex(r[0])
static func bloque(st,c:Vector2,medio:Vector2,giro:float,y0:float,y1:float,col:Color,tapa=null):
 var u=Vector2.from_angle(giro)*medio.x;var w=Vector2(-sin(giro),cos(giro))*medio.y
 var p=[c+u+w,c-u+w,c-u-w,c+u-w]
 for i in 4:var a=p[i];var b=p[(i+1)%4];plano(st,v(a,y1),v(b,y1),v(b,y0),v(a,y0),col)
 plano(st,v(p[0],y1),v(p[1],y1),v(p[2],y1),v(p[3],y1),col if tapa==null else tapa)
static func viga(st,a:Vector3,b:Vector3,g:float,col:Color):
 var u=(b-a).normalized();var s=u.cross(UP if absf(u.y)<.9 else Vector3.RIGHT).normalized()*g;var n=s.cross(u).normalized()*g
 var o=[s+n,-s+n,-s-n,s-n]
 for i in 4:plano(st,a+o[i],b+o[i],b+o[(i+1)%4],a+o[(i+1)%4],col)
 plano(st,a+o[0],a+o[1],a+o[2],a+o[3],col);plano(st,b+o[0],b+o[1],b+o[2],b+o[3],col)
# Muro de perfil libre: dos caras trianguladas y todo su canto. "perfil" va en
# metros (a lo largo, alto) y puede llevar entrantes, así que los arcos salen de él.
static func lienzo(st,a:Vector2,b:Vector2,grueso:float,y0:float,perfil:PackedVector2Array,col:Color,canto=null):
 var u=(b-a).normalized();var n=Vector2(-u.y,u.x)*grueso*.5
 var tri=Geometry2D.triangulate_polygon(perfil);st.set_color(col)
 for lado in [-1.,1.]:
  for i in tri:st.set_uv(Vector2(perfil[i].x+a.x*.4,-perfil[i].y));st.add_vertex(v(a+u*perfil[i].x+n*lado,y0+perfil[i].y))
 for i in perfil.size():
  var p=perfil[i];var q=perfil[(i+1)%perfil.size()]
  if p.y<=-.9 and q.y<=-.9:continue
  plano(st,v(a+u*p.x-n,y0+p.y),v(a+u*q.x-n,y0+q.y),v(a+u*q.x+n,y0+q.y),v(a+u*p.x+n,y0+p.y),col if canto==null else canto)
static func arqueria(largo:float,alto:float,huecos:Array,roto:float,semilla:int)->PackedVector2Array:
 var p=PackedVector2Array([Vector2(0,-1.)])
 for h in huecos:
  var r:float=h[1]*.5;var pie:float=h[2]-r;p.append(Vector2(h[0],-1.))
  for i in 11:p.append(Vector2(h[0]+r-cos(PI*i/10.)*r,pie+sin(PI*i/10.)*r))
  p.append(Vector2(h[0]+h[1],-1.))
 p.append(Vector2(largo,-1.))
 # La coronación se vino abajo a escalones, por hiladas.
 var rng=RandomNumberGenerator.new();rng.seed=semilla;var x=largo;var y=alto
 while x>.01:
  y=alto-roundf(rng.randf()*roto/.45)*.45
  p.append(Vector2(x,y));x=maxf(0.,x-rng.randf_range(.8,1.9));p.append(Vector2(x,y))
 return p
static func iglesia(st):
 var y:float=Nivel.ALTO;var z0:float=Nivel.IGLESIA.position.y;var piedra=tinta(Color.WHITE,SILLAR);var canto=tinta(Color(.86,.82,.78),SILLAR)
 # Canto de la fachada: su grosor, el de los huecos de campana y el de la puerta.
 var orilla=func(p:Array,cierra:=false):
  for i in p.size()-(0 if cierra else 1):
   var a=p[i];var b=p[(i+1)%p.size()];var ya=y+(PIE-a[1])*PX;var yb=y+(PIE-b[1])*PX;var za=z0+a[0]*PX;var zb=z0+b[0]*PX
   plano(st,v(Vector2(33.86,za),ya),v(Vector2(33.86,zb),yb),v(Vector2(34.94,zb),yb),v(Vector2(34.94,za),ya),canto)
 orilla.call([[1,PIE]]+SILUETA+[[ANCHO-1.,PIE]])
 for c in CAMPANAS:
  var r=(c[1]-c[0])*.5;var p=[[c[0],c[3]]]
  for i in 9:p.append([c[0]+r-cos(PI*i/8.)*r,c[2]-sin(PI*i/8.)*r])
  p.append([c[1],c[3]]);orilla.call(p,true)
 var r=(PUERTA[1]-PUERTA[0])*.5;var p=[[PUERTA[0],PIE]]
 for i in 13:p.append([PUERTA[0]+r-cos(PI*i/12.)*r,PUERTA[2]-sin(PI*i/12.)*r])
 p.append([PUERTA[1],PIE]);orilla.call(p)
 # Las dos hojas, abiertas de par en par hacia dentro.
 for lado in [-1.,1.]:
  var b=Vector2(34.95,Nivel.PUERTA_Z+lado*Nivel.PUERTA_ANCHO*.5)
  bloque(st,b+Vector2(.55,lado*.62),Vector2(.82,.06),lado*.85,y,y+2.7,tinta(Color("4a3a30"),MADERA))
 alas(st,z0,y,piedra);nave(st,y,piedra,canto)
# Alas: el propio perfil del dibujo llevado hacia atrás, con teja encima.
static func alas(st,z0:float,y:float,piedra:Color):
 for a in Nivel.ALAS:
  var norte:bool=a[0]<0.;var perfil=[Vector2(a[0],0)];var fondo:float=a[2]
  for q in SILUETA:
   var z=z0+q[0]*PX
   if z>=a[0]-.05 and z<=a[1]+.05 and q[1]>770:perfil.append(Vector2(z,(PIE-q[1])*PX-.12))
  perfil.append(Vector2(a[1],perfil.back().y));perfil.append(Vector2(a[1],0))
  for i in range(1,perfil.size()-2):
   var p0:Vector2=perfil[i];var p1:Vector2=perfil[i+1]
   if p0.distance_to(p1)<.05:continue
   var e=[v(Vector2(34.9,p0.x),y+p0.y),v(Vector2(34.9,p1.x),y+p1.y),v(Vector2(fondo+.4,p1.x),y+p1.y),v(Vector2(fondo+.4,p0.x),y+p0.y)]
   var baja=p1.y<p0.y;var largo=p0.distance_to(p1)/3.8;st.set_color(tinta(Color("e6d2c6"),VIEJA))
   var uv=[Vector2(0,-largo if baja else 0.),Vector2(0,0. if baja else -largo),Vector2((fondo-34.5)/4.2,0. if baja else -largo),Vector2((fondo-34.5)/4.2,-largo if baja else 0.)]
   for t in [0,1,2,0,2,3]:st.set_uv(uv[t]);st.add_vertex(e[t])
  # Costado de la calle, con el boquete por el que se sale de la nave.
  var x_hueco:float=Nivel.NAVE.position.x+(2.5 if norte else 1.5)*Nivel.TRAMO;var m:float=Nivel.CAPILLA_ANCHO*.5
  var fuera:float=a[0] if norte else a[1];var alto:float=perfil[1].y if norte else perfil[perfil.size()-2].y
  var dentro:float=Nivel.NAVE.position.y-Nivel.CAPILLA if norte else Nivel.NAVE.end.y+Nivel.CAPILLA
  var paso:bool=x_hueco<fondo;var tope:float=y+Nivel.CAPILLA_ALTO
  var tramos=[[34.4,fondo,y-1.]] if not paso else [[34.4,x_hueco-m,y-1.],[x_hueco-m,minf(fondo,x_hueco+m),tope],[minf(fondo,x_hueco+m),fondo,y-1.]]
  for t in tramos:
   if t[1]-t[0]>.05:plano(st,v(Vector2(t[0],fuera),y+alto),v(Vector2(t[1],fuera),y+alto),v(Vector2(t[1],fuera),t[2]),v(Vector2(t[0],fuera),t[2]),piedra)
  if paso:
   for x in [x_hueco-m,minf(fondo,x_hueco+m)]:plano(st,v(Vector2(x,dentro),tope),v(Vector2(x,fuera),tope),v(Vector2(x,fuera),y),v(Vector2(x,dentro),y),piedra)
   plano(st,v(Vector2(x_hueco-m,dentro),tope),v(Vector2(x_hueco-m,fuera),tope),v(Vector2(minf(fondo,x_hueco+m),fuera),tope),v(Vector2(minf(fondo,x_hueco+m),dentro),tope),tinta(Color(.6,.56,.54),SILLAR))
  for x in [36.2,38.]:bloque(st,Vector2(x,fuera),Vector2(.42,.06),0.,y+3.2,y+4.6,tinta(Color("15100f"),LISO))
  var pol=PackedVector2Array(perfil);st.set_color(piedra)
  for t in Geometry2D.triangulate_polygon(pol):st.set_uv(Vector2(pol[t].x,-pol[t].y));st.add_vertex(v(Vector2(fondo,pol[t].x),y+pol[t].y))
# Trozo de bóveda entre dos ángulos y dos x: cara de yeso y, encima, el trasdós.
static func casco(st,x0:float,x1:float,a0:float,a1:float,r:float,y:float,c:float,yeso:Color,lomo:Color):
 var e=[]
 for g in [r,r+.34]:
  for k in [[x0,a0],[x1,a0],[x1,a1],[x0,a1]]:e.append(v(Vector2(k[0],c-cos(k[1])*g),y+sin(k[1])*g))
 plano(st,e[0],e[1],e[2],e[3],yeso);plano(st,e[4],e[5],e[6],e[7],lomo)
 for k in 4:plano(st,e[k],e[(k+1)%4],e[4+(k+1)%4],e[4+k],tinta(Color("6e625a"),GRANITO))
# La nave de verdad, reventada: cañón de yeso con nervios de granito, capillas con
# retablo, lunetos, lámpara de rueda y la reja delante del altar mayor.
static func nave(st,y:float,piedra:Color,canto:Color):
 var N:Rect2=Nivel.NAVE;var c:float=N.get_center().y;var R:float=N.size.y*.5;var T:float=Nivel.TRAMO;var im:float=y+Nivel.IMPOSTA
 var ancho:float=Nivel.CAPILLA_ANCHO;var alto:float=Nivel.CAPILLA_ALTO;var x0:float=N.position.x;var x1:float=N.end.x
 var rng=RandomNumberGenerator.new();rng.seed=20
 for lado in 2:
  var z:float=N.position.y if lado==0 else N.end.y;var s=-1. if lado==0 else 1.
  # Arquería: un solo paño con sus cuatro huecos.
  var huecos=[]
  for k in 4:huecos.append([k*T+(T-ancho)*.5,ancho,alto])
  var p=arqueria(N.size.x,Nivel.IMPOSTA+.1,huecos,0.,1);lienzo(st,Vector2(x0,z+s*.22),Vector2(x1,z+s*.22),.44,y,p,piedra,canto)
  for k in 4:
   var m:float=x0+(k+.5)*T;var w=ancho*.5;var f:float=z+s*Nivel.CAPILLA;var celda:int=Nivel.CAPILLAS[k][lado]
   for x in [m-w-.02,m+w+.02]:plano(st,v(Vector2(x,z),y+alto+.3),v(Vector2(x,f),y+alto+.3),v(Vector2(x,f),y),v(Vector2(x,z),y),canto)
   var antes=null
   for i in 9:
    var q=[Vector2(m-cos(PI*i/8.)*w,0),y+alto-w+sin(PI*i/8.)*w]
    if antes!=null:plano(st,v(Vector2(antes[0].x,z),antes[1]),v(Vector2(q[0].x,z),q[1]),v(Vector2(q[0].x,f),q[1]),v(Vector2(antes[0].x,f),antes[1]),canto)
    antes=q
   if celda>=0:
    plano(st,v(Vector2(m-w,f),y+alto),v(Vector2(m+w,f),y+alto),v(Vector2(m+w,f),y),v(Vector2(m-w,f),y),tinta(Color("d8d0c4"),CAL))
    plano(st,v(Vector2(m-T*.5,f+s*.6),y+6.6),v(Vector2(m+T*.5,f+s*.6),y+6.6),v(Vector2(m+T*.5,f+s*.6),y-1.),v(Vector2(m-T*.5,f+s*.6),y-1.),piedra)
    plano(st,v(Vector2(m-T*.5,f+s*.6),y+6.6),v(Vector2(m+T*.5,f+s*.6),y+6.6),v(Vector2(m+T*.5,z+s*.4),y+7.4),v(Vector2(m-T*.5,z+s*.4),y+7.4),tinta(Color("c8b4a8"),VIEJA))
    bloque(st,Vector2(m,f-s*.36),Vector2(1.14,.35),0.,y,y+.80,tinta(Color("8a6a38"),LISO))
   else:
    # Boquete: dovelas sueltas en el suelo, a los lados.
    for i in 5:bloque(st,Vector2(m+(-1. if i%2 else 1.)*(w-.12),f-s*(.2+i*.4)),Vector2(.2,.16),i*1.3,y-.1,y+.16+.09*(i%3),tinta(Color(1.,.97,.94),GRANITO))
  # Imposta corrida.
  bloque(st,Vector2((x0+x1)*.5,z+s*.12),Vector2(N.size.x*.5,.34),0.,im-.05,im+.24,tinta(Color(1.,.96,.92),GRANITO))
 var yy=im+.2;var yeso=tinta(Color(1.18,1.04,.88),CAL);var lomo=tinta(Color("b8a498"),VIEJA)
 # Nervios de piedra: todos enteros menos uno, al que le falta la clave.
 for k in 5:
  var x:float=x0+k*T+(.32 if k==0 else (-.32 if k==4 else 0.))
  for i in 16:
   if k==2 and i in [7,8,9]:continue
   var a0=PI*i/16.;var a1=PI*(i+1)/16.;var e=[]
   for g in [R-.42,R+.36]:
    for q in [[-.27,a0],[.27,a0],[.27,a1],[-.27,a1]]:e.append(v(Vector2(x+q[0],c-cos(q[1])*g),yy+sin(q[1])*g))
   plano(st,e[0],e[1],e[2],e[3],piedra)
   for q in [[0,4,7,3],[1,5,6,2],[4,5,6,7],[0,1,5,4],[3,2,6,7]]:plano(st,e[q[0]],e[q[1]],e[q[2]],e[q[3]],canto)
 # Plementería: cada tramo, más roto cuanto más cerca del altar.
 var aguanta=[14,11,7,9]
 for k in 4:
  var xa=x0+k*T+.2;var xb=xa+T-.4
  for i in 16:
   for j in 3:
    var falta:float=absf(i-7.5+(j-1)*.8)*2.<=16.-aguanta[k]+rng.randf_range(-1.6,1.6) if k>0 else (i in [9,10] and j==2)
    # A los lados queda la luneta; ahí no hay bóveda.
    if (i<3 or i>12):
     var cuadro=Nivel.MURALES.any(func(m):return m[1]==k and m[2]==(0 if i<3 else 1))
     if not cuadro and j==1 and k!=0:continue
    elif falta:continue
    casco(st,lerpf(xa,xb,j/3.),lerpf(xa,xb,(j+1)/3.),PI*i/16.,PI*(i+1)/16.,R,yy,c,yeso,lomo)
 # Testero del arco toral, con su arco abierto al presbiterio.
 var za:float=Nivel.PRESBITERIO.x;var zb:float=Nivel.PRESBITERIO.y;var radio=(zb-za)*.5
 var t=PackedVector2Array([Vector2(0,-1),Vector2(za-N.position.y,-1)])
 for i in 15:t.append(Vector2(c-N.position.y-cos(PI*i/14.)*radio,3.6+sin(PI*i/14.)*radio))
 t.append_array([Vector2(zb-N.position.y,-1),Vector2(N.size.y,-1),Vector2(N.size.y,Nivel.IMPOSTA)])
 for i in range(1,14):t.append(Vector2(N.size.y*.5+cos(PI*i/14.)*(R+.3),Nivel.IMPOSTA+sin(PI*i/14.)*(R+.3)))
 t.append(Vector2(0,Nivel.IMPOSTA))
 lienzo(st,Vector2(x1+.4,N.position.y),Vector2(x1+.4,N.end.y),.8,y,t,piedra,canto)
 for s in [-1.,1.]:
  var z:float=c+s*(R+Nivel.CAPILLA*.5);bloque(st,Vector2(x1+.4,z),Vector2(.4,Nivel.CAPILLA*.5+.2),0.,y-1.,y+6.6,piedra)
  var pz:float=za-.4 if s<0. else zb+.4;bloque(st,Vector2((x1+Nivel.FONDO)*.5+.3,pz),Vector2((Nivel.FONDO-x1)*.5+.3,.4),0.,y-1.,y+8.6,piedra,tinta(Color("b8a498"),VIEJA))
 bloque(st,Vector2(Nivel.FONDO+.3,c),Vector2(.3,radio+.8),0.,y-1.,y+9.4,piedra)
 # Presbiterio: yeso dorado, altar mayor, retablo y su gradería de velas.
 plano(st,v(Vector2(Nivel.FONDO-.02,za),y+8.6),v(Vector2(Nivel.FONDO-.02,zb),y+8.6),v(Vector2(Nivel.FONDO-.02,zb),y),v(Vector2(Nivel.FONDO-.02,za),y),tinta(Color("e0c080"),CAL))
 bloque(st,Vector2(Nivel.FONDO-1.5,c),Vector2(.6,1.9),0.,y,y+1.,tinta(Color(1.08,1.04,.98),GRANITO));bloque(st,Vector2(Nivel.FONDO-1.5,c),Vector2(.7,2.05),0.,y+1.,y+1.12,tinta(Color("e8dcc4"),LISO))
 bloque(st,Vector2(Nivel.FONDO-1.5,c),Vector2(.42,2.07),0.,y+.4,y+1.13,tinta(Color("5a0f12"),LISO))
 for i in 9:vela(st,v(Vector2(Nivel.FONDO-1.7+(i%3)*.2,c-1.7+i*.425),y+1.13),.18+.12*((i*5)%3))
 # Jambas de la reja y cadena de la lámpara.
 for s in [-1.,1.]:bloque(st,Vector2(x1+.4,c+s*(radio-.24)),Vector2(.4,.24),0.,y,y+3.6,canto)
 for q in Nivel.LAMPARAS:viga(st,v(Vector2(q[0],q[1]),y+q[2]+3.4),v(Vector2(q[0],q[1]),im+R+.2),.03,tinta(Color("1c1816"),LISO))
 for b in Nivel.BANCOS:
  var q=Vector2(b[0],b[1])
  bloque(st,q,Vector2(.24,1.7),0.,y+.40,y+.48,tinta(Color("8a6848"),MADERA));bloque(st,q-Vector2(.27,0),Vector2(.04,1.7),0.,y+.2,y+.98,tinta(Color("7a5a40"),MADERA))
  for e in [-1.6,1.6]:bloque(st,q+Vector2(0,e),Vector2(.3,.06),0.,y,y+.64,tinta(Color("6a4c36"),MADERA))
static func vela(st,p:Vector3,h:float):
 var q=Vector2(p.x-O.x,p.z);bloque(st,q,Vector2(.045,.045),0.,p.y,p.y+h,tinta(Color("e6dcc0"),LISO))
 bloque(st,q,Vector2(.03,.03),.7,p.y+h,p.y+h+.12,tinta(Color(1.,.72,.25),BRASA))
# El arco del pie de la calzada: granito, remate escalonado y medallón.
static func arco(st,l):
 var a:Vector2=Nivel.ARCO[0];var b:Vector2=Nivel.ARCO[1];var L=a.distance_to(b);var y=l.en((a+b)*.5).y;var r:float=Nivel.ARCO_LUZ*.5;var m=L*.5
 var p=PackedVector2Array([Vector2(0,-1),Vector2(m-r,-1)])
 for i in 17:p.append(Vector2(m-cos(PI*i/16.)*r,3.3+sin(PI*i/16.)*r))
 p.append_array([Vector2(m+r,-1),Vector2(L,-1),Vector2(L,6.4),Vector2(L-1.7,6.4),Vector2(L-1.7,7.5),Vector2(m+2.4,7.5),Vector2(m+2.4,8.4),Vector2(m,9.7),Vector2(m-2.4,8.4),Vector2(m-2.4,7.5),Vector2(1.7,7.5),Vector2(1.7,6.4),Vector2(0,6.4)])
 lienzo(st,a,b,1.8,y,p,tinta(Color(1.04,1.,.94),SILLAR),tinta(Color(.86,.82,.78),SILLAR))
 for z in [a.y+1.4,b.y-1.4]:
  bloque(st,Vector2(a.x,z),Vector2(1.08,1.62),0.,y-1.,y+.7,tinta(Color(.92,.9,.88),GRANITO));bloque(st,Vector2(a.x,z),Vector2(1.04,1.56),0.,y+3.1,y+3.4,tinta(Color(1.05,1.,.95),GRANITO))
 bloque(st,(a+b)*.5,Vector2(1.06,L*.5+.12),0.,y+6.36,y+6.62,tinta(Color(1.05,1.,.95),GRANITO))
 for lado in [-1.,1.]:
  var x=a.x+lado*.93
  for i in 3:disco(st,Vector3(x+O.x+lado*.02*i,y+7.9,1.*(a.y+b.y)*.5),[.78,.62,.4][i],[tinta(Color("8f8a80"),LISO),tinta(Color("3a1510"),LISO),tinta(Color("c8380e"),BRASA)][i])
  for z in [a.y+.85,b.y-.85]:bloque(st,Vector2(a.x,z),Vector2(.34,.34),0.,y+6.6,y+7.5,tinta(Color(1.,.96,.9),GRANITO))
 viga(st,v((a+b)*.5,y+9.6),v((a+b)*.5,y+11.1),.05,tinta(Color("1c1816"),LISO));viga(st,v((a+b)*.5-Vector2(0,.42),y+10.6),v((a+b)*.5+Vector2(0,.42),y+10.6),.05,tinta(Color("1c1816"),LISO))
static func disco(st,c:Vector3,r:float,col:Color):
 st.set_color(col);st.set_uv(Vector2.ZERO)
 for i in 14:
  for k in [-1,i,i+1]:st.add_vertex(c if k<0 else c+Vector3(0,sin(TAU*k/14.)*r,cos(TAU*k/14.)*r))
static func casas(st,l,de_piedra:=-1):
 var cal=tinta(Color("efe4d6"),CAL)
 for c in l.CASAS:
  var q=Vector2(c[0],c[1]);var y=l.en(q).y;var h:float=y+l.CASA_ALTO;var n=Vector2(sin(c[4]),cos(c[4]));var u=Vector2(n.y,-n.x);var a:float=c[2]*.5;var d:float=c[3]*.5
  # UV de la cal y la teja: metros entre lo que cubre su lámina.
  var pared=func(p0:Vector2,p1:Vector2,y0:float,y1:float,col:Color,k:=1.):
   st.set_color(col);var w=p0.distance_to(p1)
   for t in [[p0,y1,0.],[p1,y1,w],[p1,y0,w],[p0,y1,0.],[p1,y0,w],[p0,y0,0.]]:st.set_uv(Vector2(t[2]+p0.x,-t[1])*k/3.2);st.add_vertex(v(t[0],t[1]))
  var muro=cal if c[5]!=de_piedra else tinta(Color(1.06,.98,1.04),SILLAR);var k=1. if c[5]!=de_piedra else 3.2
  for par in [[q+u*a+n*d,q+u*a-n*d],[q+u*a-n*d,q-u*a-n*d],[q-u*a-n*d,q-u*a+n*d]]:pared.call(par[0],par[1],y-3.,h,muro,k)
  pared.call(q-u*a+n*d,q+u*a+n*d,y-4.,y+.01,tinta(Color(.60,.52,.50),SILLAR),3.2)
  # Dos aguas con la cumbrera paralela a la calle; hastiales de cal.
  var cumbre=h+d*.42;var vu=.5
  for s in [-1.,1.]:
   st.set_color(tinta(Color.WHITE if (c[5]+int(a))%2 else Color("ead8cc"),ROJA if c[5]<2 else VIEJA))
   var e=[v(q-u*(a+.3)+n*s*(d+vu),h-vu*.42),v(q+u*(a+.3)+n*s*(d+vu),h-vu*.42),v(q+u*(a+.3),cumbre),v(q-u*(a+.3),cumbre)]
   var largo=(d+vu)*1.085
   var uv=[Vector2(0,0),Vector2((a+.3)*2./4.2,0),Vector2((a+.3)*2./4.2,-largo/3.8),Vector2(0,-largo/3.8)]
   for i in [0,1,2,0,2,3]:st.set_uv(uv[i]);st.add_vertex(e[i])
   plano(st,e[0],e[1],e[1]-UP*.12,e[0]-UP*.12,tinta(Color("6b3423"),LISO))
   st.set_color(muro);var g=[v(q+u*a*s+n*d,h),v(q+u*a*s-n*d,h),v(q+u*a*s,cumbre)]
   for p in g:st.set_uv(Vector2(p.x+p.z,-p.y)*k/3.2);st.add_vertex(p)
  var ch=q+u*a*.55-n*d*.4;bloque(st,ch,Vector2(.36,.36),-c[4],h,cumbre+1.1,tinta(Color("e4d8c8"),LISO));bloque(st,ch,Vector2(.46,.46),-c[4],cumbre+1.1,cumbre+1.24,tinta(Color("7a4632"),LISO))
static func pretiles(st):
 var y:float=Nivel.ALTO
 for p in Nivel.PRETIL:
  var c:Vector2=(p[0]+p[1])*.5;var u:Vector2=(p[1]-p[0]).normalized();var m:float=p[0].distance_to(p[1])*.5;var g=u.angle()
  bloque(st,c,Vector2(m,.25),g,-3.,y+.86,tinta(Color(.95,.93,.9),SILLAR));bloque(st,c,Vector2(m+.06,.34),g,y+.86,y+.96,tinta(Color(1.05,1.02,.98),GRANITO))
  # Contrafuertes por fuera y un pilar en cada boca.
  var fuera=Vector2(-u.y,u.x);var centro:Vector2=Nivel.EXPLANADA.get_center()
  if (c+fuera).distance_to(centro)<c.distance_to(centro):fuera=-fuera
  var n=int(m*2./6.)
  for i in range(1,n):bloque(st,p[0]+u*(m*2.*i/n)+fuera*.35,Vector2(.55,.35),g,-3.,y-.5,tinta(Color(.84,.82,.8),SILLAR),tinta(Color(1.,.98,.95),GRANITO))
  for e in [p[0],p[1]]:bloque(st,e,Vector2(.42,.42),g,-3.,y+1.25,tinta(Color(.98,.95,.92),SILLAR),tinta(Color(1.05,1.02,.98),GRANITO))
static func menudo(st,l):
 for q in l.HORNACINAS:
  var y=l.en(q).y;var s=-signf(q.y+.6)
  bloque(st,q,Vector2(.42,.42),0.,y-1.,y+1.,tinta(Color(1.,.97,.93),GRANITO));bloque(st,q,Vector2(.52,.5),0.,y+1.,y+1.1,tinta(Color(1.08,1.04,1.),GRANITO))
  bloque(st,q-Vector2(0,s*.16),Vector2(.42,.24),0.,y+1.1,y+2.2,tinta(Color(1.,.97,.93),GRANITO))
  for e in [-.36,.36]:bloque(st,q+Vector2(e,s*.2),Vector2(.07,.2),0.,y+1.1,y+2.1,tinta(Color(1.,.97,.93),GRANITO))
  bloque(st,q,Vector2(.54,.52),0.,y+2.1,y+2.28,tinta(Color(1.08,1.04,1.),GRANITO));bloque(st,q,Vector2(.26,.26),0.,y+2.28,y+2.5,tinta(Color(1.,.97,.93),GRANITO))
  plano(st,v(q+Vector2(-.29,s*.09),y+2.08),v(q+Vector2(.29,s*.09),y+2.08),v(q+Vector2(.29,s*.09),y+1.12),v(q+Vector2(-.29,s*.09),y+1.12),tinta(Color("8a1c08"),BRASA))
  for e in [-.18,.02,.2]:vela(st,v(q+Vector2(e,s*.25),y+1.1),.16+absf(e)*.6)
# La farola de las Ollerías, la misma lámina que en la ciudad.
static func farolas(raiz:Node3D,l,alto:=4.3):
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y;mat.billboard_keep_scale=true
 mat.albedo_texture=load("res://noche/arcade/recursos_propios/FarolaOllerias2D.png");mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;mat.alpha_scissor_threshold=.4;mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 var quad=QuadMesh.new();quad.size=Vector2(alto*168./823.,alto);quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=quad;mm.instance_count=l.FAROLAS.size()
 for k in l.FAROLAS.size():mm.set_instance_transform(k,Transform3D(Basis(),l.en(l.FAROLAS[k],alto*.5-.08)))
 var m=MultiMeshInstance3D.new();m.name="Farolas";m.multimesh=mm;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(m)
# Figura de bulto, a torno. Espera a su lámina: el sitio y el tamaño ya son los suyos.
static func virgen(st,l):
 var q:Vector2=Nivel.VIRGEN;var y=l.en(q).y
 bloque(st,q,Vector2(1.7,1.7),0.,y-1.,y+.45,tinta(Color(1.,.97,.93),GRANITO));bloque(st,q,Vector2(1.4,1.4),0.,y+.45,y+.8,tinta(Color(1.06,1.02,.98),GRANITO))
 torno(st,v(q,y+.8),[[1.05,0],[.98,2.2],[1.12,2.35],[1.12,2.6]],12,tinta(Color(.98,.96,.94),GRANITO),1.)
 var blanco=tinta(Color("cfc8be"),LISO)
 torno(st,v(q,y+3.4),[[.98,0],[.92,.5],[.80,1.8],[.74,2.9],[.80,3.6],[.62,4.1],[.34,4.35],[.40,4.55],[.42,4.85],[.34,5.15],[.14,5.35],[0.,5.4]],14,blanco,.72)
 torno(st,v(q,y+7.86)+Vector3(-.22,0,0),[[0.,0],[.21,.12],[.23,.34],[.14,.55],[0.,.6]],8,tinta(Color("140c0b"),LISO),1.)
 for e in [-.09,.09]:bloque(st,q+Vector2(-.47,e),Vector2(.03,.035),0.,y+8.2,y+8.27,tinta(Color(1.,.35,.06),BRASA))
 viga(st,v(q+Vector2(-.55,-.5),y+6.3),v(q+Vector2(-.86,0),y+6.85),.13,blanco);viga(st,v(q+Vector2(-.55,.5),y+6.3),v(q+Vector2(-.86,0),y+6.85),.13,blanco)
 for i in 9:
  var a=TAU*i/9.;viga(st,v(q+Vector2(cos(a),sin(a))*.36,y+8.6),v(q+Vector2(cos(a),sin(a))*.52,y+9.15+.2*(i%2)),.035,tinta(Color("3a2820"),LISO))
static func torno(st,o:Vector3,perfil:Array,n:int,col:Color,chato:float):
 st.set_color(col)
 for j in perfil.size()-1:
  for i in n:
   var p=[]
   for k in [[j+1,i],[j+1,i+1],[j,i+1],[j,i]]:
    var a=TAU*k[1]/n;var r:float=perfil[k[0]][0]*(1.+.07*cos(a*7.)*float(n>12));p.append(o+Vector3(cos(a)*r*chato,perfil[k[0]][1],sin(a)*r))
   for k in [0,1,2,0,2,3]:st.set_uv(Vector2(p[k].z,-p[k].y));st.add_vertex(p[k])
static func penas(st,l,tono:=Color(1.12,1.08,1.02)):
 for r in l.PENAS:
  var c=Vector2(r[0],r[1]);var o=l.en(c);var rng=RandomNumberGenerator.new();rng.seed=hash(c)
  st.set_color(tinta(tono*rng.randf_range(.86,1.08),GRANITO))
  var aro=[]
  for j in 4:
   var fila=[];var y=[-.6,.35,.78,1.][j];var k=[1.05,1.,.74,.36][j]
   for i in 9:fila.append(o+Vector3(cos(TAU*i/9.)*r[2]*k*rng.randf_range(.86,1.12),r[3]*y*rng.randf_range(.92,1.06),sin(TAU*i/9.)*r[2]*k*rng.randf_range(.86,1.12)))
   aro.append(fila)
  for j in 3:
   for i in 9:
    var a=aro[j][i];var b=aro[j][(i+1)%9];var d=aro[j+1][i];var e=aro[j+1][(i+1)%9]
    for p in [d,e,b,d,b,a]:st.set_uv(Vector2.ZERO);st.add_vertex(p)
  for i in range(1,8):
   for p in [aro[3][0],aro[3][i],aro[3][i+1]]:st.add_vertex(p)
# Banderines de la romería: verde y blanco entre las casas y en el campamento.
static func banderines(st,l,lista:Array):
 for t in lista:
  var a=l.en(t[0],t[1]);var b=l.en(t[2],t[3]);var n=int(a.distance_to(b)/.85);var ant=a
  for i in range(1,n+1):
   var f=float(i)/n;var p=a.lerp(b,f)-UP*sin(PI*f)*a.distance_to(b)*.06
   viga(st,ant,p,.014,tinta(Color("2a2320"),LISO))
   if (i*7)%9:
    st.set_color(tinta([Color("1f7a3c"),Color("d8d0c0"),Color("7a1420")][i%3],LISO));st.set_uv(Vector2.ZERO)
    for w in [ant.lerp(p,.12),ant.lerp(p,.88),ant.lerp(p,.5)-UP*.62]:st.add_vertex(w)
   ant=p
static func monte(l,calor,hojas:Dictionary,medidas:Array,interior:=true,dibujo:=[0,1,2,3,4,5,6,7])->MultiMeshInstance3D:
 var piezas=[]
 var k=0
 for r in l.ARBOLES+l.MATAS.map(func(m):return [m[0],m[1],m[2],1.5+.5*fmod(absf(m[0]*.37+m[1]*.61),1.)]):
  # La celda es cuadrada y el árbol la llena casi a lo ancho.
  var celda:int=dibujo[r[2]];var lado:float=r[3]/medidas[0][celda]
  piezas.append([Vector2(r[0],r[1]),Vector2(lado,lado),0,celda,1. if celda!=5 else .3])
 for r in l.CARRETAS:
  var lado:float=r[3]/medidas[1][r[2]];piezas.append([Vector2(r[0],r[1]),Vector2(lado,lado),1,r[2],0.])
 # Dentro de la iglesia: lámparas de rueda, candelabros, un banco roto y dos escombros.
 if interior:
  for q in l.LAMPARAS:piezas.append([Vector2(q[0],q[1]),Vector2(3.5,3.94),2,0,0.,q[2]])
  for q in l.ENSERES:piezas.append([Vector2(q[0],q[1]),Vector2(q[3],q[3]*1.125),2,q[2],0.])
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 quad.material=material(preload("res://noche/arcade/santuario_monte.gdshader"),calor,hojas)
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad;mm.instance_count=piezas.size()
 for p in piezas:
  mm.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(p[1].x,p[1].y,1.)),l.en(p[0],p[5] if p.size()>5 else (-.12 if p[2]<2 else -.02))))
  mm.set_instance_custom_data(k,Color(p[2],p[3]+(100 if k%2 else 0),fmod(k*.381966,1.),p[4]));k+=1
 var m=MultiMeshInstance3D.new();m.name="Monte";m.multimesh=mm;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.extra_cull_margin=8.;return m
