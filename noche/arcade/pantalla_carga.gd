extends CanvasLayer
const Idioma=preload("res://noche/idioma/idioma.gd")
# Entre el menú y la partida: lee láminas, armas y sonidos, levanta el mapa y dibuja
# una vez, por detrás, cada sombreador. Así nada de eso da un tirón en plena horda.
# La segunda vez en el mismo mapa no aparece: ya está todo.
const Mapas=preload("res://noche/arcade/mapas.gd")
const Bordes=preload("res://noche/arcade/bordes.gd")
const LETRA=preload("res://noche/tipos/cormorantgaramond.ttf")
const LAMINAS="res://noche/arcade/recursos_propios/carga/"
# Qué parte de la lámina queda en el centro cuando la pantalla es vertical.
const FOCO={"plaza":.39,"subida":.475}
const SOMBREADORES="res://noche/arcade/"
const ORO=Color("#e7bd77")
const ALMA=Color("#f1e6d2")
const TENUE=Color("#b3a48c")
const NOCHE=Color("#080606")
const PASO_USEC=13000 # por fotograma: la barra se mueve y el sistema no lo da por colgado
const SUELTAS=["res://noche/arcade/recursos_propios/taberna.webp","res://noche/arcade/recursos_propios/efectos_originales.png","res://noche/arcade/recursos_propios/pentagrama_spawn.png","res://noche/arcade/recursos_propios/lava/salpicaduras.webp"]
const CONSEJOS=["Los demonios también salen de la lava. Mira las burbujas.","En el aire no pueden esquivar: dispárales mientras saltan.","Las placas naranjas te lanzan. Las azules te suben a los tejados.","Rodar te libra de casi todo, hasta de las grietas.","Remata a los que se tambalean.","La Taberna guarda tus mejoras de una partida a otra.","Lo que brilla en rojo es un arma. Ve a por ella.","Los barriles no distinguen entre romero y demonio.","Limpia la oleada y se guarda la partida."]
enum {LEER,LEVANTAR,CALENTAR,ESPERAR,SALIR}
static var retenido:Array=[] # lo leído se queda: soltarlo sería volver a leerlo
static var base_lista:=false
var g
var destino:=""
var luego:Callable
var fase:=LEER
var bloquea:=true # la partida espera
var tareas:Array=[] # [rótulo, función]
var hechas:=0
var rotulo:="PREPARANDO LA ROMERÍA"
var muestras:Array=[]
var vistas:=0
var total_muestras:=1
var montaje:Node3D
var rumbo:=Vector2.ZERO
var avance:=0.
var visto:=0.
var reloj:=0.
var alfa:=1.
var lienzo:Control
var estampa:Texture2D
var consejo:=0
var pintados:=0
var ms:=0
static func ligera()->bool:return OS.has_feature("web") or OS.has_feature("mobile") or "--tactil" in OS.get_cmdline_user_args()

func empezar(juego,mapa:String,despues:Callable):
 g=juego;destino=mapa;luego=despues;layer=90;name="PantallaCarga";ms=Time.get_ticks_msec();consejo=randi()%CONSEJOS.size()
 var arte=LAMINAS+mapa+".webp";estampa=load(arte if ResourceLoader.exists(arte) else LAMINAS+"inicio.webp")
 lienzo=Control.new();lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);lienzo.mouse_filter=Control.MOUSE_FILTER_STOP;lienzo.draw.connect(pintar);add_child(lienzo)
 if not base_lista:apuntar()
 g.hud.queue_redraw()
func apuntar():
 var d=g.sim.arcade;var dem=d.demonios;var vista=g.vista_brutal
 var ley=preload("res://noche/arcade/leyendas.gd")
 # En ordenador caben todos los jefes a la vez. En el móvil y la web se siguen
 # leyendo de dos en dos entre oleadas, como hasta ahora: la memoria manda.
 ley.todas=not ligera()
 for alias in dem.manifest:
  if dem.ESPECIES[alias].ola>=99 and not ley.todas:continue
  for f in dem.manifest[alias].files:tareas.append(["DESPERTANDO A LOS DEMONIOS",func():dem.textura(alias,f)])
 if vista and vista.cargar():
  for grupo in vista.manifest.sets:
   for f in vista.manifest.sets[grupo].frames:tareas.append(["CARGANDO LAS ARMAS",func():vista._textura(grupo,f)])
  for s in vista.manifest.get("sounds",{}):tareas.append(["AFINANDO LOS GRITOS",func():vista.sonido(s)])
 for ruta in SUELTAS:
  if ResourceLoader.exists(ruta):tareas.append(["ENCENDIENDO LAS HOGUERAS",func():retenido.append(load(ruta))])
 tareas.append(["ABRIENDO SAN MIGUEL",func():retenido.append(load("res://noche/iglesia/SanMiguel.tscn"))])

func _process(dt):
 reloj+=dt
 match fase:
  LEER:
   var t0=Time.get_ticks_usec()
   if pintados>=2: # antes de trabajar, que se vea la pantalla
    while hechas<tareas.size() and Time.get_ticks_usec()-t0<PASO_USEC:rotulo=tareas[hechas][0];tareas[hechas][1].call();hechas+=1
   pintados+=1
   avance=.55*hechas/maxf(1.,tareas.size())
   if pintados>2 and hechas>=tareas.size():
    base_lista=true;fase=LEVANTAR;pintados=0;avance=.55
    rotulo="LEVANTANDO "+str(Mapas.ficha(destino).nombre) if Mapas.existe(destino) else "ABRIENDO LA PUERTA"
  LEVANTAR:
   pintados+=1
   if pintados==3:luego.call();preparar_muestras();fase=CALENTAR;avance=.70;rotulo="ENCENDIENDO LA LAVA"
  CALENTAR:calentar()
  ESPERAR:pass
  SALIR:
   alfa-=dt/.28
   if alfa<=0.:queue_free();return
 visto=move_toward(visto,avance,dt*maxf(.35,(avance-visto)*7.));lienzo.queue_redraw()

# --- Calentar -------------------------------------------------------------------
# Una muestra diminuta de cada sombreador delante de la cámara, y una vuelta entera
# al sitio donde se empieza. La pantalla de carga lo tapa todo.
func preparar_muestras():
 muestras.clear();vistas=0
 rumbo=Vector2(g.yaw,g.pitch)
 var cam:Camera3D=g.camera
 if cam==null:return
 montaje=Node3D.new();cam.add_child(montaje);montaje.position=Vector3(0,0,-2.5);montaje.scale=Vector3.ONE*.02
 var ya={}
 for n in g.find_children("*","GeometryInstance3D",true,false):
  if n is GPUParticles3D or n is CPUParticles3D:continue
  var vacio:bool=n is MultiMeshInstance3D and n.multimesh and n.multimesh.visible_instance_count==0
  if n.is_visible_in_tree() and not vacio:continue
  var clave=firma(n)
  if clave.is_empty() or ya.has(clave):continue
  ya[clave]=true;muestras.append(n)
 if not g.has_meta("sombreadores_listos"):
  g.set_meta("sombreadores_listos",true)
  for f in ResourceLoader.list_directory(SOMBREADORES):
   # Los de PC se dibujan solos, a pantalla completa, si la edición los usa.
   if f.ends_with(".gdshader") and not f.contains("nativ") and not f.contains("volumen"):muestras.append(SOMBREADORES+f)
  muestras.append("sprite");muestras.append("sprite_rgba")
 total_muestras=maxi(1,muestras.size())
static func firma(n)->String:
 var m=n.material_override
 if m==null and n is MeshInstance3D and n.mesh and n.mesh.get_surface_count()>0:m=n.get_active_material(0)
 if m==null and n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh and n.multimesh.mesh.get_surface_count()>0:m=n.multimesh.mesh.surface_get_material(0)
 if m is ShaderMaterial and m.shader:return n.get_class()+str(m.shader.get_rid())
 if m is BaseMaterial3D:return n.get_class()+str([m.transparency,m.shading_mode,m.billboard_mode,m.blend_mode,m.cull_mode,m.emission_enabled])
 return "Sprite3D"+str([n.shaded,n.billboard,n.transparent,n.alpha_cut,n.no_depth_test,n.double_sided,n.texture_filter]) if n is Sprite3D else ("Label3D"+str([n.shaded,n.billboard,n.alpha_cut,n.no_depth_test]) if n is Label3D else "")
func colgar(n:Node3D):
 if n is GeometryInstance3D:n.extra_cull_margin=1000.;n.visibility_range_begin=0.;n.visibility_range_end=0.
 n.visible=true;montaje.add_child(n);n.transform=Transform3D.IDENTITY
func lote(malla:Mesh,mat:Material,colores:=true,datos:=true)->MultiMeshInstance3D:
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=colores;mm.use_custom_data=datos;mm.mesh=malla;mm.instance_count=1;mm.set_instance_transform(0,Transform3D.IDENTITY)
 var n=MultiMeshInstance3D.new();n.multimesh=mm;n.material_override=mat;return n
func muestra(que):
 if que is String:
  if que.begins_with("sprite"):
   var s=Sprite3D.new();s.texture=load(SUELTAS[3]);s.hframes=4;s.vframes=2;s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;Bordes.sprite(s,que=="sprite_rgba");colgar(s);return
  var sh=load(que) as Shader
  if sh==null:return
  retenido.append(sh)
  var mat=ShaderMaterial.new();mat.shader=sh
  if sh.get_mode()==Shader.MODE_CANVAS_ITEM:
   var c=ColorRect.new();c.size=Vector2(2,2);c.material=mat;c.show_behind_parent=true;c.set_meta("muestra",true);lienzo.add_child(c)
  elif sh.get_mode()==Shader.MODE_SPATIAL:
   # Quien lee INSTANCE_CUSTOM va siempre en lote; compilar las dos formas sería doble espera.
   var q=QuadMesh.new()
   if sh.code.contains("INSTANCE_CUSTOM"):colgar(lote(q,mat))
   else:
    var m=MeshInstance3D.new();m.mesh=q;m.material_override=mat;colgar(m)
  return
 if not is_instance_valid(que):return
 if que is MultiMeshInstance3D:
  if que.multimesh and que.multimesh.mesh and que.multimesh.transform_format==MultiMesh.TRANSFORM_3D:colgar(lote(que.multimesh.mesh,que.material_override,que.multimesh.use_colors,que.multimesh.use_custom_data))
 elif que is MeshInstance3D:
  if que.mesh==null:return
  var m=MeshInstance3D.new();m.mesh=que.mesh;m.material_override=que.material_override
  for i in que.get_surface_override_material_count():m.set_surface_override_material(i,que.get_surface_override_material(i))
  colgar(m)
 elif que is Sprite3D or que is Label3D:
  var s=que.duplicate(0);colgar(s)
const PACIENCIA="La primera vez puede tardar un par de minutos. No lo cierres"
const VUELTA=8
func calentar():
 var juega:bool=g.state=="play"
 for n in lienzo.get_children():
  if n.has_meta("muestra"):n.queue_free()
 if is_instance_valid(montaje):
  for n in montaje.get_children():n.queue_free()
 var t0=Time.get_ticks_usec()
 for i in 3:
  if muestras.is_empty() or Time.get_ticks_usec()-t0>PASO_USEC:break
  muestra(muestras.pop_back())
 vistas+=1
 if juega and vistas<=VUELTA:
  g.yaw=rumbo.x+TAU*(vistas/float(VUELTA));g.pitch=.12;g.update_view()
 avance=.70+.30*minf(1.-float(muestras.size())/total_muestras,vistas/float(VUELTA+1))
 if muestras.is_empty() and vistas>VUELTA:
  if is_instance_valid(montaje):montaje.queue_free()
  if juega:g.yaw=rumbo.x;g.pitch=rumbo.y;g.update_view()
  avance=1.;acabar()
func acabar():
 g.cargado[destino]=true;print("ARCADE CARGA · ",destino," · ",Time.get_ticks_msec()-ms," ms · ",hechas," láminas y sonidos · ",total_muestras," muestras")
 # El navegador sólo entrega el ratón a cambio de un clic hecho ahora.
 if OS.has_feature("web") and not g.touch and g.state=="play":
  fase=ESPERAR;rotulo="HAZ CLIC PARA ENTRAR";Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 else:soltar()
func soltar():
 fase=SALIR;bloquea=false;g.carga=null;g.hud.queue_redraw()
func entrada(e:InputEvent):
 if fase!=ESPERAR or not e.is_pressed() or e.is_echo():return
 if e is InputEventMouseButton or e is InputEventKey or e is InputEventJoypadButton or e is InputEventScreenTouch:
  g.clear_input();Input.mouse_mode=Input.MOUSE_MODE_CAPTURED;soltar()

# --- Dibujo ---------------------------------------------------------------------
func texto(s:String,x:float,y:float,ancho:float,cuerpo:int,col:Color):
 s=Idioma.t(s)
 while cuerpo>11 and LETRA.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo).x>ancho:cuerpo-=1
 var m=LETRA.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo).x;var en=Vector2(roundf(x-m*.5),roundf(y))
 lienzo.draw_string_outline(LETRA,en,s,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo,clampi(int(cuerpo*.28),4,9),NOCHE);lienzo.draw_string(LETRA,en,s,HORIZONTAL_ALIGNMENT_LEFT,-1,cuerpo,col)
func pintar():
 lienzo.modulate.a=clampf(alfa,0.,1.)
 var t=lienzo.size;var lado=minf(t.x,t.y);var x=t.x*.5
 lienzo.draw_rect(Rect2(Vector2.ZERO,t),NOCHE)
 if estampa:
  # La estampa llena la pantalla y se acerca muy despacio.
  var tam=estampa.get_size();var k=maxf(t.x/tam.x,t.y/tam.y)*(1.02+.02*minf(reloj,8.)/8.)
  var r=Rect2(clampf(t.x*.5-tam.x*k*FOCO.get(destino,.5),t.x-tam.x*k,0.),(t.y-tam.y*k)*.5,tam.x*k,tam.y*k);lienzo.draw_texture_rect(estampa,r,false,Color(.94,.92,.92))
 # Lo de abajo se apaga para que se lean el nombre y la barra.
 for f in [[.56,.0,.74,.86],[.74,.86,1.02,.96]]:
  var de_=Color(NOCHE,f[1]);var a_=Color(NOCHE,f[3])
  lienzo.draw_polygon(PackedVector2Array([Vector2(0,t.y*f[0]),Vector2(t.x,t.y*f[0]),Vector2(t.x,t.y*f[2]),Vector2(0,t.y*f[2])]),PackedColorArray([de_,de_,a_,a_]))
 var c=clampi(int(lado*.090),24,68);var y=t.y*.775
 texto(str(Mapas.ficha(destino).nombre) if Mapas.existe(destino) else ("COOPERATIVO" if destino=="coop" else "ANDOOMJAR"),x,y,t.x*.9,c,ORO)
 var w=minf(t.x*.78,lado*1.15);var h=maxf(8.,lado*.020);var b=Rect2(x-w*.5,y+lado*.045,w,h)
 lienzo.draw_rect(b.grow(3.),Color("#5b4630"));lienzo.draw_rect(b.grow(1.5),NOCHE)
 var lleno=Rect2(b.position,Vector2(w*clampf(visto,0.,1.),h));lienzo.draw_rect(lleno,Color("#a3240f"));lienzo.draw_rect(Rect2(lleno.position,Vector2(lleno.size.x,h*.45)),Color("#f0702a"))
 if visto>.01 and visto<.995:lienzo.draw_rect(Rect2(lleno.end.x-2.,b.position.y-2.,4.,h+4.),Color("#ffe2a0"))
 var cuerpo=clampi(int(lado*.034),14,24);var brilla=fase==ESPERAR
 texto(rotulo if brilla else "%s · %d %%"%[rotulo,int(visto*100.)],x,b.end.y+cuerpo*1.55,t.x*.92,int(cuerpo*(1.35 if brilla else 1.)),Color(ORO,.65+.35*sin(reloj*5.)) if brilla else ALMA)
 # En PC y Mac, la primera vez se compilan los efectos con la barra parada: se avisa antes.
 texto(PACIENCIA if fase in [LEVANTAR,CALENTAR] and not OS.has_feature("web") else CONSEJOS[(consejo+int(reloj/4.5))%CONSEJOS.size()],x,minf(t.y-cuerpo*.8,b.end.y+cuerpo*3.3),t.x*.92,cuerpo,TENUE)
