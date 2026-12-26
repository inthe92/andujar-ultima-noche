extends RefCounted
# Pickups de mapa (independientes de las cajas temporales de los enemigos).
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const TEX="res://noche/arcade/recursos_propios/pickups_armas_giro.png"
const TEX_BALLESTA="res://noche/arcade/recursos_propios/armas/ballesta/pickup.png"
const GIRO_COLS=8
const GIRO_FILAS=6
const GIRO_CELDA=256
const GIRO_PERIODO=1.8
const FILA_ARMA={Arms.DOBLE:0,Arms.SHOTGUN:1,Arms.RIFLE:2,Arms.BRUSH:3,Arms.DESBROZADORA:4,Arms.LANZACOHETES:5}
const TAM_ARMA={Arms.DOBLE:1.45,Arms.SHOTGUN:1.45,Arms.RIFLE:1.60,Arms.BRUSH:1.15,Arms.DESBROZADORA:1.65,Arms.LANZACOHETES:1.55}
const MAX_ARMAS=6
const MAX_SENALES=7
const RADIO_SENAL=.82
const ALTURA_SENAL=2.65
# Señal de cada arma. Lista para coger: círculo encendido y columna de casi ocho
# metros, que asoma por encima de naranjos y coches. Sellada: baja y apagada.
const SENAL_LISTA=Color(1.35,1.15,1.,2.6)
const SENAL_SELLADA=Color(.78,.66,.95,.85)
const ALTO_LISTA=3.
const LEJOS_MARCA=5.
const TEX_SELLO="res://noche/arcade/recursos_propios/pentagrama_spawn.png"
const MAX_SUMINISTROS=31
const SECRETOS=[Vector3(-19,0,-58),Vector3(53,0,-35),Vector3(-24,0,20),Vector3(55,0,67),Vector3(-45,0,86)]
const ARTE_SECRETOS=[Arte.CRUZ,Arte.BAUL,Arte.ESCUDO,Arte.COMBUSTIBLE,Arte.ARMADURA]
const RADIO=1.35
# Oleadas que hay que superar para romper el sello de cada arma. Cada una llega
# justo antes de los demonios a los que mejor castiga. La pistola no se sella.
const DE_SERIE={Arms.SHOTGUN:0,Arms.RIFLE:2,Arms.BRUSH:3,Arms.DOBLE:5,Arms.DESBROZADORA:6,Arms.BALLESTA:8,Arms.LANZACOHETES:9}
static var REQUISITO:Dictionary=DE_SERIE # un mapa corto puede traer el suyo
const RADIO_CARTEL=4.5
const TINTE_SELLO=Color(.58,.52,.66)
# Recorrido aproximado desde Ollerías hasta Plaza de España, donde empieza la
# partida. Los sitios no cambian: los guardados los reconocen por su posición.
# Cada ancla se ajusta al nodo alcanzable libre más cercano.
const ANCLAS=[Vector3(-3,0,-77),Vector3(10,0,-58),Vector3(29,0,-37),Vector3(33,0,-9),Vector3(3,0,12),Vector3(50,0,22),Vector3(-12,0,43),Vector3(26,0,67),Vector3(-32,0,100)]
var objetos:Array=[]
var tiempo:=0.
var acumulado:=0.
var superadas:=0
var cartel:=""
var vista:Node3D
var armas:MultiMeshInstance3D
var suministros:MultiMeshInstance3D
var ballesta:Sprite3D
var senales:MultiMeshInstance3D
var encendidas:=0 # señales de armas que ya se pueden coger
func libre(l,puntos:Array,at:Vector3,min_dist:float)->Vector3:
 var mejor=Vector3.INF;var score=INF
 for q in puntos:
  if l.blocked(q,.48) or objetos.any(func(d):return d.p.distance_squared_to(q)<min_dist*min_dist):continue
  var dist=q.distance_squared_to(at)
  if dist<score:score=dist;mejor=q
 return mejor
func agregar(l,puntos,at,gun:int,k:int,espera:float,min_dist:float):
 var q=libre(l,puntos,at,min_dist)
 if q==Vector3.INF:return
 objetos.append({"p":q,"gun":gun,"k":k,"espera":espera,"t":0.})
const ARMAS=[Arms.LANZACOHETES,Arms.BALLESTA,Arms.DOBLE,Arms.SHOTGUN,Arms.RIFLE,Arms.BRUSH,Arms.DESBROZADORA]
# Mapas con sus sitios ya apuntados: mismo surtido que en la ciudad.
func repartir(l,puntos:Array):
 REQUISITO=l.REQUISITO if "REQUISITO" in l else DE_SERIE
 objetos.clear();tiempo=0.;acumulado=0.;superadas=0;cartel=""
 for i in ARMAS.size():agregar(l,puntos,l.en(l.ARMAS[i]),ARMAS[i],-1,0.,5.)
 for i in l.SUMINISTROS.size():
  var k:int=[0,1,0,1,Arte.BOTIQUIN,1,0][i%7]
  agregar(l,puntos,l.en(l.SUMINISTROS[i]),-1,4 if i==9 else k,85. if i==9 else (70. if k==Arte.BOTIQUIN else 48.+(i%3)*5.),3.)
 for i in l.TESOROS.size():agregar(l,puntos,l.en(l.TESOROS[i]),-1,Arte.MEDALLA if i==0 else 2,80. if i==0 else 0.,3.)
 for i in l.SECRETOS.size():
  var q=libre(l,puntos,l.en(l.SECRETOS[i]),4.)
  if q!=Vector3.INF:objetos.append({"p":q,"gun":-1,"k":ARTE_SECRETOS[i],"secreto":i,"espera":0.,"t":0.})
func preparar(l,puntos:Array,natal:Vector3):
 REQUISITO=DE_SERIE
 objetos.clear();tiempo=0.;acumulado=0.;superadas=0;cartel=""
 # Siete armas en calles separadas. Cuanto antes se rompe su sello, más cerca
 # de la plaza: la escopeta al lado y el lanzacohetes al fondo de Ollerías.
 var sitios=[0,2,4,8,6,7,5]
 for i in ARMAS.size():
  agregar(l,puntos,ANCLAS[sitios[i]],ARMAS[i],-1,0.,6.)
 for i in ANCLAS.size():
  var k:int=[0,0,1,1,1,0,1,1,0][i]
  agregar(l,puntos,ANCLAS[i]+Vector3(4 if i%2==0 else -4,0,3),-1,4 if i==5 else k,85. if i==5 else 48.,3.)
  agregar(l,puntos,ANCLAS[i]+Vector3(-6 if i%2==0 else 6,0,-4),-1,k,58.,3.)
 for i in [0,2,4,6,8]:
  agregar(l,puntos,ANCLAS[i]+Vector3(0,0,7),-1,Arte.BOTIQUIN,70.,3.)
 agregar(l,puntos,Vector3(20,0,35),-1,Arte.MEDALLA,80.,3.)
 # Tesoros de un solo uso, alejados de la línea principal de suministros.
 # La búsqueda se restringe a puntos conectados y libres como los pickups normales.
 agregar(l,puntos,Vector3(24,0,78),-1,2,0.,4.)
 agregar(l,puntos,Vector3(-36,0,108),-1,2,0.,4.)
 var puntos_secretos=puntos.filter(func(q):return q.distance_squared_to(natal)>15.*15.)
 for i in SECRETOS.size():
  var q=libre(l,puntos_secretos,SECRETOS[i],7.)
  if q!=Vector3.INF and q.distance_squared_to(natal)>15.*15.:
   objetos.append({"p":q,"gun":-1,"k":ARTE_SECRETOS[i],"secreto":i,"espera":0.,"t":0.})
func interior(l,puntos:Array,natal:Vector3):
 objetos.clear();tiempo=0.;acumulado=0.;superadas=0;cartel=""
 for i in range(3):
  agregar(l,puntos,natal+Vector3((i-1)*3.,0,-3.),-1,i%2,42.,2.)
  agregar(l,puntos,natal+Vector3((i-1)*5.,0,-21.),-1,(i+1)%2,58.,2.)
 agregar(l,puntos,natal+Vector3(0,0,-11.),-1,Arte.BOTIQUIN,65.,2.)
 agregar(l,puntos,natal+Vector3(0,0,-29.),-1,Arte.MEDALLA,80.,2.)
 agregar(l,puntos,natal+Vector3(5,0,-24.),-1,2,0.,2.)
static func sellada(gun:int,olas:int)->bool:return olas<int(REQUISITO.get(gun,0))
# Armas cuyo sello se rompe exactamente al superar esa oleada y siguen en la calle.
func liberadas(ola:int)->Array:return objetos.filter(func(d):return d.gun>=0 and d.t==0. and int(REQUISITO.get(d.gun,0))==ola)
func ganar_arma(p,gun:int)->bool:
 if gun==Arms.SIDEARM or not gun in Arms.ARCADE_ACTIVAS or p.owned&(1<<gun):return false
 p.owned|=1<<gun
 match gun:
  Arms.SHOTGUN:p.tube=Arms.TUBE;p.ammo=mini(Arms.ARCADE_MAX_CARTUCHOS,p.ammo+16)
  Arms.RIFLE:p.rifle=30;p.reserve=mini(Arms.ARCADE_MAX_BALAS,p.reserve+35)
  _:
   if gun>=Arms.COUNT and Arms.firearm(gun):
    p.arcade_cargas[gun]=Arms.ARCADE_CARGA[gun]
    p.arcade_reserva[gun]=mini(Arms.ARCADE_RES_MAX[gun],p.arcade_reserva[gun]+Arms.ARCADE_RES_INI[gun])
 return true
func actualizar(sim,p,botin,dt):
 tiempo+=dt;acumulado+=dt;superadas=sim.arcade.superadas
 if acumulado<.12:return
 var paso=acumulado;acumulado=0.;cartel=""
 for d in objetos:
  if d.t>0.:
   d.t=maxf(0.,d.t-paso)
   continue
  if d.t<0.:continue
  if d.gun>=0 and sellada(d.gun,superadas):
   if d.p.distance_squared_to(p.p)<RADIO_CARTEL*RADIO_CARTEL and sim.level.visible(p.p+Vector3.UP*.35,d.p+Vector3.UP*.35):cartel="%s %s · SUPERA LA OLEADA %d"%[Arms.ARCADE_NAMES[d.gun],"SELLADO" if d.gun in [Arms.RIFLE,Arms.LANZACOHETES] else "SELLADA",REQUISITO[d.gun]]
   continue
  if d.p.distance_squared_to(p.p)>RADIO*RADIO:continue
  if not sim.level.visible(p.p+Vector3.UP*.35,d.p+Vector3.UP*.35):continue
  var recogido=false;var mensaje=""
  if d.gun>=0:
   recogido=ganar_arma(p,d.gun);mensaje="¡ARMA ENCONTRADA · "+Arms.ARCADE_NAMES[d.gun]+"!"
  elif d.has("secreto"):
   sim.arcade.acciones.otorgar(sim.arcade,p,d.secreto,true)
   recogido=true;mensaje=sim.arcade.anuncio
  elif d.k==Arte.BOTIQUIN:
   var tope:int=p.get("arcade_vida_max",100)
   if p.hp<tope and not p.get("arcade_sed",false):p.hp=mini(tope,p.hp+25);recogido=true;mensaje="BOTIQUÍN +25"
  elif d.k==Arte.MEDALLA:
   if p.armour<100:p.armour=mini(100,p.armour+25);recogido=true;mensaje="BLINDAJE +25"
  else:
   recogido=botin.reponer(p,d.k);mensaje="MUNICIÓN · "+botin.NOMBRES[d.k]
  if recogido:
   d.t=d.espera if d.espera>0. else -1.
   p.collect+=1;p.note=2.;p.msg=mensaje
# Cada frame es una vista real distinta; el reloj de simulación también
# respeta la pausa de la oleada y las visitas a San Miguel.
static func celda_arma(gun:int,reloj:float)->int:
 if not FILA_ARMA.has(gun):return -1
 var fila:int=FILA_ARMA[gun]
 var fase=floori(fposmod(reloj+fila*.13,GIRO_PERIODO)*GIRO_COLS/GIRO_PERIODO)
 return fila*GIRO_COLS+clampi(fase,0,GIRO_COLS-1)
static func tam_arma(gun:int)->float:return TAM_ARMA.get(gun,1.35)
static func ancla_arma(base:Vector3,gun:int)->Vector3:
 # Celdas cuadradas y ancla inferior común; no sobrevolar las calles.
 return base+Vector3.UP*(tam_arma(gun)*(240.-128.)/256.+.025)
# Geometría propia: círculo y estrella de cinco puntas sobre el suelo,
# más una columna translúcida que se desvanece arriba. Sin luces, partículas
# ni texturas adicionales. La profundidad del mundo oculta ambos tras paredes.
static func material_senal(aditivo:bool)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD if aditivo else BaseMaterial3D.BLEND_MODE_MIX
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.vertex_color_use_as_albedo=true
 return m
static func quad_senal(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,ab:Color,cd:Color):
 for v in [a,b,c,a,c,d]:
  st.set_color(ab if v==a or v==b else cd)
  st.add_vertex(v)
static func trazo_senal(st:SurfaceTool,a:Vector3,b:Vector3,ancho:float,col:Color):
 var perpendicular=(b-a).cross(Vector3.UP).normalized()*ancho*.5
 quad_senal(st,a-perpendicular,b-perpendicular,b+perpendicular,a+perpendicular,col,col)
static func punto_senal(angulo:float,radio:float,y:=.0)->Vector3:
 return Vector3(cos(angulo)*radio,y,sin(angulo)*radio)
static func malla_senal()->ArrayMesh:
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var mat=material_senal(false)
 var tex=Arte.textura(TEX_SELLO)
 if tex:
  # Cuarta pose del propio atlas del usuario: anillo completo, fuego y
  # runas. UV de la región no transparente (sin copiar ni duplicar el atlas).
  mat.albedo_texture=tex
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
  mat.albedo_color=Color(1.,.60,.43,.98)
  st.set_material(mat)
  var esquinas=[Vector3(-.92,0.,-.92),Vector3(.92,0.,-.92),Vector3(.92,0.,.92),Vector3(-.92,0.,.92)]
  var origen=Vector2(780.,49.);var fin=Vector2(1011.,309.)
  var uv=[origen,Vector2(fin.x,origen.y),fin,Vector2(origen.x,fin.y)]
  for i in [0,1,2,0,2,3]:
   st.set_uv(uv[i]/Vector2(1024.,832.));st.set_color(Color.WHITE);st.add_vertex(esquinas[i])
 else:
  st.set_material(material_senal(true))
  var rojo=Color(1.,.045,.025,.78)
  var halo=Color(1.,.025,.01,.16)
  for i in 32:
   var a=TAU*float(i)/32.;var b=TAU*float(i+1)/32.
   trazo_senal(st,punto_senal(a,RADIO_SENAL),punto_senal(b,RADIO_SENAL),.045,rojo)
   trazo_senal(st,punto_senal(a,RADIO_SENAL+.06),punto_senal(b,RADIO_SENAL+.06),.04,halo)
  for i in 5:
   var a=-PI*.5+TAU*float(i)/5.;var b=-PI*.5+TAU*float((i+2)%5)/5.
   trazo_senal(st,punto_senal(a,RADIO_SENAL-.10),punto_senal(b,RADIO_SENAL-.10),.07,halo)
   trazo_senal(st,punto_senal(a,RADIO_SENAL-.10,.002),punto_senal(b,RADIO_SENAL-.10,.002),.035,rojo)
 var mesh=st.commit()
 # Indicador vertical de baja opacidad: brillante en la base, invisible
 # arriba. No oculta el sprite ni aumenta el coste al número de enemigos.
 # Sólo se dibuja la pared del fondo: el arma queda siempre por delante.
 var fondo=material_senal(false);fondo.cull_mode=BaseMaterial3D.CULL_FRONT
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_material(fondo)
 var bandas=[Vector2(.025,.25),Vector2(.35,.15),Vector2(1.65,.075),Vector2(ALTURA_SENAL,0.)]
 for i in 16:
  var a=TAU*float(i)/16.;var b=TAU*float(i+1)/16.
  for j in bandas.size()-1:
   var bajo:Vector2=bandas[j];var alto:Vector2=bandas[j+1]
   quad_senal(st,punto_senal(a,RADIO_SENAL-.06,bajo.x),punto_senal(b,RADIO_SENAL-.06,bajo.x),punto_senal(b,RADIO_SENAL-.06,alto.x),punto_senal(a,RADIO_SENAL-.06,alto.x),Color(1.,.06,.025,bajo.y),Color(1.,.06,.025,alto.y))
 st.commit(mesh)
 return mesh
func montar_senales():
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=malla_senal()
 mm.instance_count=MAX_SENALES;mm.visible_instance_count=0
 senales=MultiMeshInstance3D.new();senales.name="SenalesArmas";senales.multimesh=mm
 senales.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 vista.add_child(senales)
func montar(parent:Node3D):
 if parent.has_node("PickupsMapa"):parent.get_node("PickupsMapa").free()
 vista=Node3D.new();vista.name="PickupsMapa";parent.add_child(vista)
 armas=Arte.lote(vista,TEX,GIRO_COLS,GIRO_FILAS,MAX_ARMAS)
 suministros=Arte.lote(vista,Arte.OBJETOS,Arte.COLS,Arte.FILAS,MAX_SUMINISTROS)
 ballesta=Sprite3D.new();ballesta.name="BallestaPickup";ballesta.texture=Arte.textura(TEX_BALLESTA)
 if ballesta.texture==null:ballesta.texture=Arte.icono(Arte.CALAVERA)
 if ballesta.texture:ballesta.pixel_size=1.35/ballesta.texture.get_width()
 ballesta.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;ballesta.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 ballesta.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(ballesta);ballesta.hide()
 montar_senales()
# El arma más cercana que ya se puede coger y aún no llevas, para el indicador.
var vale:=Callable() # la cuesta: ni tras la barricada ni bajo la lava
func a_mano(at:Vector3)->bool:return not vale.is_valid() or vale.call(at)
func proxima(p)->Dictionary:
 var mejor={};var dist=INF
 for d in objetos:
  if d.gun<0 or d.t!=0. or sellada(d.gun,superadas) or p.owned&(1<<d.gun) or not a_mano(d.p):continue
  var q:float=d.p.distance_to(p.p)
  if q<dist:dist=q;mejor=d
 return {"p":mejor.p,"gun":mejor.gun,"dist":dist} if not mejor.is_empty() and dist>LEJOS_MARCA else {}
func render():
 if not is_instance_valid(vista):return
 var cam=vista.get_viewport().get_camera_3d()
 var ai=0;var si=0;var mi=0;encendidas=0
 if is_instance_valid(ballesta):ballesta.hide()
 for d in objetos:
  if d.t!=0.:continue
  # Sellada: se ve apagada, con el círculo y la columna tenues.
  var sello:bool=d.gun>=0 and sellada(d.gun,superadas)
  if d.gun>=0 and is_instance_valid(senales) and mi<MAX_SENALES:
   var pulso=1.+.10*sin(tiempo*3.)
   var base=Basis.from_scale(Vector3(1.,1.,1.) if sello else Vector3(1.25*pulso,ALTO_LISTA,1.25*pulso))
   senales.multimesh.set_instance_transform(mi,Transform3D(base,d.p+Vector3.UP*.035))
   senales.multimesh.set_instance_color(mi,SENAL_SELLADA if sello else SENAL_LISTA);mi+=1
   if not sello:encendidas+=1
  var at:Vector3=d.p+Vector3.UP*(.40+.085*sin(tiempo*2.+d.p.x))
  if d.gun==Arms.BALLESTA and is_instance_valid(ballesta):
   ballesta.position=d.p+Vector3.UP*(.60+.08*sin(tiempo*2.));ballesta.modulate=TINTE_SELLO if sello else Color.WHITE;ballesta.show()
  elif d.gun>=0 and armas:
   var celda=celda_arma(d.gun,tiempo)
   if celda<0:continue
   var tam=tam_arma(d.gun)
   Arte.poner(armas,ai,celda,ancla_arma(d.p,d.gun),Vector2(tam,tam),cam,1. if sello else 0.);ai+=1
  elif d.gun<0 and suministros:
   var celda:int=Arte.CALAVERA if d.k==4 and not d.has("secreto") else (Arte.CHALECO if d.k==Arte.MEDALLA else d.k)
   if d.k==Arte.BOTIQUIN and int(absf(d.p.x))%2==0:celda=Arte.CALIZ
   var tam:=.95 if d.has("secreto") else .75
   Arte.poner(suministros,si,celda,at,Vector2(tam,tam),cam);si+=1
 if is_instance_valid(senales):senales.multimesh.visible_instance_count=mi
 if armas:armas.multimesh.visible_instance_count=ai
 if suministros:suministros.multimesh.visible_instance_count=si
