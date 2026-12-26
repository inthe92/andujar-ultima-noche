extends RefCounted
const Idioma=preload("res://noche/idioma/idioma.gd")
# Ajustes del ordenador por secciones. Aquí se decide qué filas hay y qué hace cada una;
# dibujarlas y moverse por ellas es cosa de menu_principal y hud.
const Teclas=preload("res://noche/arcade/teclas.gd")
const Nvidia=preload("res://noche/arcade/nvidia.gd")
const Rayos=preload("res://noche/arcade/rayos_pc.gd")
const Volumen=preload("res://noche/arcade/volumen_pc.gd")
const SECCIONES=[["pantalla_pc","PANTALLA"],["graficos_pc","GRÁFICOS"],["sonido_pc","SONIDO"],["controles_pc","CONTROLES"],["juego_pc","JUEGO"]]
const TITULOS={"pantalla_pc":"PANTALLA","graficos_pc":"GRÁFICOS","sonido_pc":"SONIDO","controles_pc":"CONTROLES","juego_pc":"JUEGO","teclas_pc":"TECLAS"}
const SIN_VULKAN="Tu gráfica ha arrancado en OpenGL. Actualiza sus controladores para tener luces y sombras."
const SIN_RAYOS="Tu gráfica no tiene trazado de rayos por hardware, o el juego no ha arrancado con Vulkan."
var esperando:=-1 # acción que espera tecla
var musica:=10
var efectos:=10
var callar:=true # en silencio cuando la ventana no está delante
var teclas=Teclas.new()
static func si(v:bool)->String:return "SÍ" if v else "NO"
static func es(v:String)->bool:return TITULOS.has(v)
func padre(v:String)->String:return "controles_pc" if v=="teclas_pc" else "ajustes"

func filas(g,vista:String)->Array:
 var f=g.grafica;var a=[]
 match vista:
  "ajustes":
   for s in SECCIONES:a.append({"id":s[0],"txt":s[1]})
   a.append(Idioma.fila())
  "pantalla_pc":
   var pide:int=f.LIMITES[f.limite_pc];var dl:bool=f.usa_dlss()
   a=[{"id":"pantalla","txt":"PANTALLA · "+("COMPLETA" if f.completa else "VENTANA")},
    {"id":"ventana","txt":"TAMAÑO DE VENTANA · "+f.rotulo_ventana(f.ventana),"ajuste":true,"activo":not f.completa,"porque":"A pantalla completa se usa la resolución del monitor. Baja la nitidez si va justo."}]
   if DisplayServer.get_screen_count()>1:a.insert(1,{"id":"monitor","txt":"MONITOR · %d"%(g.get_window().current_screen+1),"ajuste":true})
   a.append({"id":"escalado","txt":"ESCALADO · "+(f.ESCALADOS[f.escalado] if f.vulkan else "SIN VULKAN"),"ajuste":true,"activo":f.vulkan,"porque":SIN_VULKAN})
   if dl:a.append({"id":"dlss","txt":"CALIDAD DE DLSS · "+Nvidia.CALIDADES[f.dlss],"ajuste":true})
   else:a.append({"id":"nitidez","txt":"NITIDEZ · "+("AUTOMÁTICA" if f.nitidez==0 else "%d%%"%roundi(f.NITIDECES[f.nitidez]*100.)),"ajuste":true})
   if Nvidia.reflex():a.append({"id":"reflex","txt":"NVIDIA REFLEX · "+Nvidia.REFLEX[f.reflex],"ajuste":true})
   a.append({"id":"limite","txt":"LÍMITE DE FPS · "+("PANTALLA" if pide==0 and f.vsync else ("SIN LÍMITE" if pide==0 else str(pide))),"ajuste":true})
   a.append({"id":"vsync","txt":"SINCRONIZACIÓN VERTICAL · "+si(f.vsync)})
   a.append({"id":"brillo","txt":"BRILLO · %d%%"%roundi(f.BRILLOS[f.brillo]*100.),"ajuste":true})
   a.append({"id":"campo","txt":"CAMPO DE VISIÓN · %d°"%f.CAMPOS[f.campo],"ajuste":true})
  "graficos_pc":
   var v:bool=f.vulkan;var r:bool=v and Rayos.sirve()
   var no={"ajuste":true,"activo":v,"porque":SIN_VULKAN};var solo={"activo":v,"porque":SIN_VULKAN}
   var fila=func(id:String,txt:String,mas:Dictionary)->Dictionary:
    var d=mas.duplicate();d.id=id;d.txt=txt;return d
   a=[fila.call("calidad","CALIDAD · "+f.calidad_txt(),no),
    fila.call("efectos","LUCES Y SOMBRAS · "+(f.EFECTOS[f.efectos] if v else "SIN VULKAN"),no),
    {"id":"rayos","txt":"TRAZADO DE RAYOS · "+(Rayos.NIVELES[f.rayos] if r else "NO"),"ajuste":true,"activo":r,"porque":SIN_VULKAN if not v else SIN_RAYOS},
    fila.call("niebla","NIEBLA CON VOLUMEN · "+Volumen.NIVELES[f.niebla],no),
    fila.call("fuego","FUEGO CON VOLUMEN · "+si(f.fuego),solo),
    {"id":"bordes","txt":"BORDES · "+f.BORDES[f.bordes],"ajuste":true,"activo":v and not (f.escalado>0),"porque":SIN_VULKAN if not v else "FSR 2 y DLSS ya suavizan los bordes. Con FSR 1 puedes elegir."},
    {"id":"filtrado","txt":"FILTRO DE TEXTURAS · "+("NO" if f.filtrado==0 else "%d×"%(1<<f.filtrado)),"ajuste":true},
    fila.call("brillos","RESPLANDOR · "+f.BRILLO_LUZ[f.brillos],no),
    fila.call("pelicula","GRANO Y VIÑETA · "+si(f.pelicula),solo),
    fila.call("movimiento","MOVIMIENTO · "+si(f.movimiento),solo)]
  "sonido_pc":
   a=[{"id":"vol","txt":"VOLUMEN GENERAL · %d%%"%(g.menu_arcade.volumen*10),"ajuste":true},{"id":"musica","txt":"MÚSICA · %d%%"%(musica*10),"ajuste":true},
    {"id":"sonidos","txt":"EFECTOS · %d%%"%(efectos*10),"ajuste":true},{"id":"callar","txt":"SILENCIO EN SEGUNDO PLANO · "+si(callar)}]
  "controles_pc":
   a=[{"id":"h","txt":"SENSIBILIDAD H · %d%%"%roundi(100*g.pad_input.GAIN[g.pad_input.sensitivity[0]]),"ajuste":true},
    {"id":"v","txt":"SENSIBILIDAD V · %d%%"%roundi(100*g.pad_input.GAIN[g.pad_input.sensitivity[1]]),"ajuste":true},
    {"id":"invert","txt":"INVERTIR EJE V · "+si(g.pad_input.invert)},
    {"id":"apuntar_fijo","txt":"APUNTAR · "+("ALTERNAR" if teclas.apuntar_fijo else "MANTENER")},
    {"id":"agachar_fijo","txt":"AGACHARSE · "+("ALTERNAR" if teclas.agachar_fijo else "MANTENER")},
    {"id":"correr_siempre","txt":"CORRER SIEMPRE · "+si(teclas.correr_siempre)},
    {"id":"teclas_pc","txt":"CAMBIAR TECLAS"}]
  "teclas_pc":
   for i in Teclas.ACCIONES.size():
    var x=Teclas.ACCIONES[i];a.append({"id":"tecla","n":i,"txt":x[0]+" · "+("…" if esperando==i else Teclas.nombre(teclas.de[x[1]]))})
   a.append({"id":"teclas_fabrica","txt":"RESTAURAR","activo":teclas.cambiadas(),"porque":"Ya están las de fábrica."})
  "juego_pc":
   if "clasico_arcade" in g and g.clasico_arcade:a.append({"id":"clasico","txt":"MODO CLÁSICO DOOM · "+si(g.clasico_arcade.activo)})
   if "actualizador" in g and g.actualizador:a.append({"id":"actualizaciones","txt":"ACTUALIZAR · "+g.actualizador.MODOS[g.actualizador.modo]})
   a.append({"id":"fabrica","txt":"RESTAURAR TODOS LOS AJUSTES"})
 a.append({"id":"volver","txt":"VOLVER"});return a

# true si la fila era de aquí.
func pulsar(g,m,fila:Dictionary,paso:int)->bool:
 var f=g.grafica
 if TITULOS.has(fila.id):m.vista=fila.id;m.seleccionado=0;m.aviso="";return true
 match String(fila.id):
  "calidad":f.poner_calidad(posmod((f.calidad() if f.calidad()>=0 else 2)+paso,f.CALIDADES.size()));f.fijar_nitidez(g)
  "rayos":f.rayos=posmod(f.rayos+paso,4);f.fijar_nitidez(g)
  "niebla":f.niebla=posmod(f.niebla+paso,4);f.fijar_nitidez(g)
  "fuego":f.fuego=not f.fuego;f.fijar_nitidez(g)
  "bordes":f.bordes=posmod(f.bordes+paso,f.BORDES.size());f.aplicar(g)
  "filtrado":f.filtrado=posmod(f.filtrado+paso,5);f.aplicar(g)
  "brillos":f.brillos=posmod(f.brillos+paso,3);f.aplicar(g)
  "pelicula":f.pelicula=not f.pelicula;f.aplicar(g)
  "movimiento":f.movimiento=not f.movimiento;f.aplicar(g)
  "dlss":f.dlss=posmod(f.dlss+paso,Nvidia.CALIDADES.size());f.aplicar(g)
  "reflex":f.reflex=posmod(f.reflex+paso,3);f.ritmo()
  "brillo":f.brillo=clampi(f.brillo+paso,0,f.BRILLOS.size()-1);f.dar_brillo(g)
  "campo":f.campo=clampi(f.campo+paso,0,f.CAMPOS.size()-1)
  "monitor":
   var w:Window=g.get_window();w.current_screen=posmod(w.current_screen+paso,DisplayServer.get_screen_count());f.ritmo()
  "musica":musica=clampi(musica+paso,0,10);sonar()
  "sonidos":efectos=clampi(efectos+paso,0,10);sonar();g.audio("recoge",-8.,1.)
  "callar":callar=not callar
  "agachar_fijo","apuntar_fijo","correr_siempre":teclas.set(fila.id,not teclas.get(fila.id));teclas.soltar()
  "tecla":esperando=fila.n;m.aviso="Pulsa la tecla o el botón del ratón para «%s». Escape, cancelar."%Teclas.ACCIONES[fila.n][0]
  "teclas_fabrica":teclas.restaurar();m.aviso="Teclas de fábrica."
  "fabrica":restaurar(g,m);m.aviso="Todo como salió de fábrica."
  _:return false
 if fila.id!="tecla":m.guardar_prefs(g)
 return true

# Mientras se espera una tecla, todo lo que se pulse es para eso.
func capturar(g,m,e:InputEvent)->bool:
 if esperando<0:return false
 if e is InputEventMouseMotion or not e.is_pressed() or e.is_echo():return true
 if (e is InputEventKey and e.keycode==KEY_ESCAPE) or e is InputEventJoypadButton or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):esperando=-1;m.aviso="";return true
 var k=Teclas.codigo(e)
 if k==0:m.aviso="Esa está reservada. Prueba con otra.";return true
 var otra=teclas.poner(Teclas.ACCIONES[esperando][1],k)
 m.aviso="" if otra.is_empty() else "«%s» se queda con la que tenía esta."%otra
 esperando=-1;m.guardar_prefs(g);return true

func sonar():
 for par in [["ArcadeFX",-8.,efectos],["ArcadeMusica",0.,musica]]:
  var b=AudioServer.get_bus_index(par[0])
  if b>=0:AudioServer.set_bus_volume_db(b,par[1]+linear_to_db(maxf(.00001,par[2]*.1)))
func restaurar(g,m):
 var f=g.grafica;f.de_fabrica();m.volumen=10;musica=10;efectos=10;callar=true;teclas.restaurar()
 for c in ["agachar_fijo","apuntar_fijo","correr_siempre"]:teclas.set(c,false)
 g.pad_input.sensitivity=[2,2];g.pad_input.invert=false
 m.aplicar_volumen(g);sonar();aplicar_todo(g)
func aplicar_todo(g):
 var f=g.grafica;f.ritmo();f.aplicar(g);f.dar_brillo(g)

const DE_IMAGEN=["nitidez","limite_pc","ventana","vsync","rayos","niebla","fuego","bordes","filtrado","brillos","pelicula","movimiento","dlss","reflex","brillo","campo"]
func leer(g,cfg:ConfigFile):
 var f=g.grafica;var tope={"nitidez":f.NITIDECES.size(),"limite_pc":f.LIMITES.size(),"ventana":f.VENTANAS.size(),"rayos":4,"niebla":4,"bordes":f.BORDES.size(),"filtrado":5,"brillos":3,"dlss":6,"reflex":3,"brillo":f.BRILLOS.size(),"campo":f.CAMPOS.size()}
 for c in DE_IMAGEN:
  var v=cfg.get_value("imagen",c,f.get(c))
  f.set(c,clampi(int(v),0,tope[c]-1) if tope.has(c) else bool(v))
 musica=clampi(int(cfg.get_value("audio","musica",10)),0,10);efectos=clampi(int(cfg.get_value("audio","efectos",10)),0,10);callar=bool(cfg.get_value("audio","callar",true))
 teclas.leer(cfg);sonar()
func guardar(g,cfg:ConfigFile):
 for c in DE_IMAGEN:cfg.set_value("imagen",c,g.grafica.get(c))
 for c in ["musica","efectos","callar"]:cfg.set_value("audio",c,get(c))
 teclas.guardar(cfg)
