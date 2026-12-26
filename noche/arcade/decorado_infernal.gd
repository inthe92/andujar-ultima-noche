extends RefCounted
## Piras de cadáveres, llamas y ajusticiados. `sitios` decide dónde va cada cosa al
## construir el nivel, antes de la navegación; `montar` lo dibuja en un solo lote.
const UP=Vector3.UP
const RUTA="res://noche/arcade/recursos_propios/"
enum {PILA,LLAMA,FIGURA}
# Celdas de piras.png.
const MONTON=0
const HUESOS=1
const PIRA=2
const BARRICADA=3
const CARRETA=4
const CALAVERAS=5
const CUERPO=6
const HUESITOS=7
const TAMBOR=8
# Celdas de ajusticiados.png.
const ESTACA=0
const PICAS=1
const CRUZ=2
const ASPA=3
const COFRADE=4
const BOCABAJO=5
const JAULA=6
const HORCA=7
const PILA_M=Vector2(3.15,2.275) # metros que ocupa la casilla de 288×208
const LLAMA_M=Vector2(2.6,2.136)
const FIGURA_M=Vector2(2.4,3.2)
# Medio ancho visible, alto visible y radio que estorba el paso.
const PIEZAS={MONTON:[1.39,2.07,1.],HUESOS:[1.48,1.24,.95],PIRA:[1.18,2.19,.8],BARRICADA:[1.47,1.54,1.05],CARRETA:[1.54,1.88,1.1],CALAVERAS:[1.18,1.97,.8],
 CUERPO:[1.25,.77,0.],HUESITOS:[.89,.71,0.],TAMBOR:[1.08,1.20,0.]}
const PASILLO=3.8
const TURNO=[MONTON,PIRA,HUESOS,CARRETA,MONTON,CALAVERAS,BARRICADA,PIRA,MONTON,HUESOS,CALAVERAS,CARRETA]
const RESTOS=[CUERPO,HUESITOS,TAMBOR,HUESITOS,CUERPO]

static func hogueras(nivel,layout)->Array:
 var lista:Array=[]
 for n in nivel.fixtures(layout,"Hogueras"):lista.append(nivel.local_point(n))
 var mundo=layout.get_parent()
 if mundo:
  for n in mundo.get_children():
   if n is Sprite3D and n.get_script() and n.get_script().resource_path.ends_with("hoguera_volumen.gd"):lista.append(n.position)
 return lista

# Busca cerca el primer hueco donde cabe un bulto de radio r.
static func hueco(nivel,p:Vector3,r:float,lejos:=2.4)->Vector3:
 if not nivel.blocked(p,r):return p
 var d=.4
 while d<=lejos:
  for i in 16:
   var q=p+Vector3(cos(i*PI/8.),0.,sin(i*PI/8.))*d
   if not nivel.blocked(q,r):return q
  d+=.4
 return Vector3.INF

# Un bulto no puede cerrar una calle: en cualquier dirección queda paso ancho por
# algún lado (la red de caminos de la horda va de dos en dos metros).
static func deja_paso(nivel,q:Vector3,r:float)->bool:
 var libre:Array=[]
 for i in 16:
  var d=Vector3(cos(i*PI/8.),0.,sin(i*PI/8.));var s=r+.5
  while s<r+PASILLO and not nivel.blocked(q+d*s,.3):s+=.4
  libre.append(s>=r+PASILLO)
 return range(8).all(func(i):return libre[i] or libre[i+8])

static func sitios(nivel,layout)->Array:
 var lista:Array=[];var grandes:Array=[]
 var turno=0;var resto=0
 for origen:Vector3 in hogueras(nivel,layout):
  var p=Vector3(origen.x,0.,origen.z)
  # Sobre un coche o un balcón ya hay algo que arde; si lo retiraron, baja a la calle.
  if origen.y>.5:
   var apoyo:float=nivel.surface(p.x,p.z,origen.y+.6)
   if origen.y>5. or apoyo>.5:
    lista.append({"tipo":-1,"p":Vector3(p.x,origen.y if origen.y>5. else apoyo,p.z),"r":0.});continue
  var pegado=grandes.any(func(q):return q.distance_to(p)<4.2)
  if not pegado:
   # Si la pila larga no cabe, prueba con una estrecha.
   var hecho=false
   for tipo in [TURNO[turno%TURNO.size()],CALAVERAS]:
    var q=hueco(nivel,p,PIEZAS[tipo][0]+.15)
    if q==Vector3.INF or not deja_paso(nivel,q,PIEZAS[tipo][2]) or grandes.any(func(o):return o.distance_to(q)<4.):continue
    lista.append({"tipo":tipo,"p":q,"r":PIEZAS[tipo][2]});nivel.index_wall(nivel.xy(q),nivel.xy(q),PIEZAS[tipo][2],1.3);grandes.append(q);turno+=1;hecho=true;break
   if hecho:continue
  var tipo:int=RESTOS[resto%RESTOS.size()]
  var q=hueco(nivel,p,.95)
  if q!=Vector3.INF and not lista.any(func(o):return o.p.distance_to(q)<2.):lista.append({"tipo":tipo,"p":q,"r":0.});resto+=1
 # Restos sin fuego alrededor de las piras: nadie arde solo en mitad de la calle.
 for i in grandes.size():
  if i%2:continue
  var g:Vector3=grandes[i];var giro=i*2.4
  for k in 8:
   var q=g+Vector3(cos(giro+k*.8),0.,sin(giro+k*.8))*3.1
   if nivel.blocked(q,1.) or lista.any(func(o):return o.p.distance_to(q)<2.4):continue
   lista.append({"tipo":RESTOS[(resto+i)%RESTOS.size()],"p":q,"r":0.,"frio":true});break
 for s in lista:
  if s.p.y<.5:s.p.y=nivel.aceras.altura(s.p)
 # La luz horneada sigue a la hoguera aunque se haya apartado del muro.
 for f in nivel.fires:
  var cerca=lista.filter(func(s):return not s.has("frio") and s.p.distance_to(f[0])<3.)
  if cerca.is_empty():continue
  cerca.sort_custom(func(a,b):return a.p.distance_squared_to(f[0])<b.p.distance_squared_to(f[0]))
  f[0]=Vector3(cerca[0].p.x,f[0].y,cerca[0].p.z)
 lista.append_array(ajusticiados(nivel,lista))
 return lista

static func ajusticiados(nivel,puestos:Array)->Array:
 var lista:Array=[]
 var clavar=func(celda:int,p:Vector3,r:float):
  var q=hueco(nivel,p,.7,1.6)
  if q==Vector3.INF or not deja_paso(nivel,q,r) or (puestos+lista).any(func(o):return Vector2(o.p.x,o.p.z).distance_to(Vector2(q.x,q.z))<2.2):return
  q.y=nivel.aceras.altura(q);lista.append({"figura":celda,"p":q,"r":r});nivel.index_wall(nivel.xy(q),nivel.xy(q),r,2.6)
 for e in nivel.edges:
  var a:Vector3=e[0];var b:Vector3=e[1];var n:Vector3=a.direction_to(b).cross(UP)
  match e[3]:
   "san_miguel":
    clavar.call(CRUZ,a.lerp(b,.42)+n*2.6,.3);clavar.call(CRUZ,a.lerp(b,.93)+n*2.6,.3);clavar.call(ESTACA,a.lerp(b,.16)+n*2.4,.2)
   "palacio":
    clavar.call(PICAS,a.lerp(b,.07)+n*2.4,.45);clavar.call(PICAS,a.lerp(b,.66)+n*2.8,.45)
   "capilla":clavar.call(ASPA,a.lerp(b,.14)+n*2.,.45)
 var arco=preload("res://noche/monumentos.gd").correos(nivel)
 if not arco.is_empty():
  var n:Vector3=arco.u.cross(UP);var alto:float=(444.-250.)*arco.y
  # Bajo la clave cuelgan alto para no tapar el paso; a los lados, de la cornisa.
  lista.append({"figura":JAULA,"p":(arco.a+arco.b)*.5+UP*(alto-.1),"r":0.,"cuelga":true})
  lista.append({"figura":COFRADE,"p":arco.a-arco.u*1.5+n*.45+UP*(arco.cuerpo*.62),"r":0.,"cuelga":true})
  lista.append({"figura":BOCABAJO,"p":arco.b+arco.u*1.5+n*.45+UP*(arco.cuerpo*.62),"r":0.,"cuelga":true})
  for lado in [-1.,1.]:clavar.call(HORCA if lado<0. else ESTACA,(arco.a+arco.b)*.5+arco.u*lado*(arco.ancho*.5+4.2)+n*2.4,.3)
 # De los árboles grandes y de alguna farola.
 var turno=0;var usados:Array=[]
 for t in nivel.trees:
  if t[1]<7. or usados.any(func(q):return q.distance_to(t[0])<17.):continue
  for i in 8:
   var q:Vector3=t[0]+Vector3(cos(i*PI/4.+t[0].x),0.,sin(i*PI/4.+t[0].x))*1.55
   if nivel.blocked(q,.5):continue
   lista.append({"figura":[BOCABAJO,COFRADE,JAULA][turno%3],"p":q+UP*(t[0].y+clampf(t[1]*.62,4.6,5.6)),"r":0.,"cuelga":true});usados.append(t[0]);turno+=1;break
 return lista

static func montar(g):
 var nivel=g.district
 if not nivel or nivel.decorado.is_empty() or g.city.has_node("DecoradoInfernal"):return
 for n in g.find_children("*","Sprite3D",true,false):
  if n.get_script() and n.get_script().resource_path.ends_with("hoguera_volumen.gd"):n.hide()
 var piezas=lote(nivel.decorado,g.city.heat);g.city.add_child(piezas)
 var figuras=nivel.decorado.filter(func(s):return s.has("figura")).size()
 print("ARCADE DECORADO INFERNAL · ",nivel.decorado.filter(func(s):return s.get("tipo",-1)>=0 and s.r>0.).size()," piras · ",figuras," ajusticiados · ",piezas.multimesh.instance_count," planos en un lote")
# Cualquier mapa que traiga su tabla de piras y ajusticiados se dibuja con esto.
static func lote(decorado:Array,calor)->MultiMeshInstance3D:
 var piezas:Array=[]
 var poner=func(p:Vector3,tam:Vector2,hoja:int,celda:int,fase:float,delante:float,lado:=0.,cuelga:=0.):
  piezas.append([Transform3D(Basis.from_scale(Vector3(tam.x,tam.y,1.)),p),Color(hoja,celda,fase,delante),Color(lado,cuelga,0.,1.)])
 for i in decorado.size():
  var s=decorado[i];var fase=fmod(i*.381966,1.);var espejo:int=100 if fase>.5 else 0
  if s.has("figura"):
   var baja=UP*FIGURA_M.y if s.has("cuelga") else UP*.05
   poner.call(s.p-baja,FIGURA_M,FIGURA,s.figura+espejo,fase,0.,0.,1. if s.has("cuelga") else 0.);continue
  if s.tipo<0:
   poner.call(s.p-UP*.12,LLAMA_M*.72,LLAMA,0,fase,.1);continue
  var medio:float=PIEZAS[s.tipo][0];var alto:float=PIEZAS[s.tipo][1]
  poner.call(s.p-UP*.04,PILA_M,PILA,s.tipo+espejo,fase,0.)
  if s.has("frio"):continue
  # Llama grande detrás, dos medianas a los lados y lenguas bajas por delante.
  var escala=medio*2./LLAMA_M.x
  if s.r>0.:
   poner.call(s.p-UP*.1,Vector2(LLAMA_M.x*escala*1.02,maxf(alto*1.55,2.5)),LLAMA,0,fase,-.22)
   poner.call(s.p+UP*alto*.18,LLAMA_M*.62,LLAMA,100,fase+.37,-.10,-medio*.48)
   poner.call(s.p+UP*alto*.12,LLAMA_M*.52,LLAMA,0,fase+.71,-.12,medio*.55)
   poner.call(s.p-UP*.06,LLAMA_M*.36,LLAMA,0,fase+.19,.16,-medio*.62)
   poner.call(s.p-UP*.06,LLAMA_M*.29,LLAMA,100,fase+.55,.20,medio*.30)
  else:
   poner.call(s.p-UP*.06,LLAMA_M*Vector2(.50,.52),LLAMA,0,fase,-.10,medio*.15)
   poner.call(s.p-UP*.06,LLAMA_M*.24,LLAMA,100,fase+.4,.14,-medio*.35)
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/decorado_infernal.gdshader")
 mat.set_shader_parameter("pilas",load(RUTA+"piras.png"));mat.set_shader_parameter("llamas",load(RUTA+"piras_llamas.png"));mat.set_shader_parameter("figuras",load(RUTA+"ajusticiados.png"))
 mat.set_shader_parameter("heat",calor);mat.set_shader_parameter("noche_cine",1.);mat.set_shader_parameter("paleta_arcade",1.)
 quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.use_colors=true;mm.mesh=quad;mm.instance_count=piezas.size()
 for i in piezas.size():
  mm.set_instance_transform(i,piezas[i][0]);mm.set_instance_custom_data(i,piezas[i][1]);mm.set_instance_color(i,piezas[i][2])
 var m=MultiMeshInstance3D.new();m.name="DecoradoInfernal";m.add_to_group("llamas_dibujadas");m.multimesh=mm;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.extra_cull_margin=6.
 return m
