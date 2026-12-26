extends SceneTree
# Pantalla de carga: aparece una vez por mapa, espera con la partida parada, deja todo
# leído y no estorba a reintentar, al cooperativo ni a las pruebas automáticas.
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func esperar(tope:=600)->int:
 var n=0
 while g.carga and n<tope:await process_frame;n+=1
 return n
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 var Carga=load("res://noche/arcade/pantalla_carga.gd");var L=load("res://noche/arcade/leyendas.gd")
 g.stop("title");g.iniciar_arcade(false,"plaza");check(g.state=="play" and g.carga==null,"Las pruebas automáticas entran sin pantalla")
 g.con_carga=true;g.stop("title");g.iniciar_arcade(false,"puente")
 check(g.carga!=null and g.state=="title" and g.mapa=="plaza","Al elegir mapa sale la pantalla y aún no hay partida")
 var capa=g.carga;var antes=0.;var baja=false;var tarda=0;var capa_muestras=0
 await process_frame;await process_frame
 g._input(InputEventKey.new());check(g.state=="title","Lo que se pulse mientras no llega al menú")
 while g.carga and tarda<600:
  if capa.avance<antes-.001:baja=true
  antes=capa.avance;capa_muestras=maxi(capa_muestras,capa.total_muestras);await process_frame;tarda+=1
 check(g.state=="play" and g.mapa=="puente" and not baja,"La barra sólo avanza y acaba en la partida (%d fotogramas)"%tarda)
 check(capa_muestras>40,"Los sombreadores se dibujan una vez por detrás (%d muestras)"%capa_muestras)
 var dem=g.sim.arcade.demonios;var faltan=0
 for alias in dem.manifest:
  for f in dem.manifest[alias].files:faltan+=int(not dem.cache.has(dem.ROOT_PROPIO+alias+"/"+f))
 check(faltan==0 and L.todas,"Todos los demonios y jefes leídos (%d por leer)"%faltan)
 var v=g.vista_brutal;var sin_arma=0
 for grupo in v.manifest.sets:
  for f in v.manifest.sets[grupo].frames:sin_arma+=int(not v.cache.has(grupo+"/"+f))
 check(sin_arma==0,"Todas las poses de armas leídas (%d por leer)"%sin_arma)
 check(g.sim.timer<.2 and g.sim.players[1].hp==100 and g.sim.enemies.is_empty(),"La partida no ha corrido por detrás (%.2f s)"%g.sim.timer)
 g.stop("title");g.iniciar_arcade(false,"puente");check(g.carga==null and g.state=="play","Repetir el mismo mapa entra directo")
 g.stop("title");g.iniciar_arcade(false,"santuario");var otra=g.carga
 check(otra!=null and otra.tareas.is_empty(),"Otro mapa sólo levanta lo suyo");await esperar();check(g.state=="play" and g.mapa=="santuario","Y se juega")
 g.stop("title");g.menu_arcade.vista="principal";var i=g.menu_arcade.opciones(g).map(func(f):return f.id).find("coop")
 if i>=0:
  g.menu_arcade.puntero(g,g.menu_arcade.rectangulo(g,i).get_center());check(g.carga!=null,"El cooperativo carga antes de buscar partida");await esperar()
  check(g.state=="title" and g.menu_arcade.vista=="coop","Y deja en su menú")
 # Se dibuja en cualquier pantalla.
 g.cargado.clear();var bien=true
 for t in [Vector2i(390,844),Vector2i(844,390),Vector2i(1280,800),Vector2i(1920,1080)]:
  root.size=t;g.stop("title");g.iniciar_arcade(false,"plaza");await process_frame;await process_frame
  bien=bien and g.carga!=null and g.carga.lienzo.size.is_equal_approx(Vector2(root.get_visible_rect().size));await esperar();g.cargado.clear()
 check(bien,"Ocupa la pantalla entera en vertical y en horizontal")
 print("ARCADE CARGA PANTALLA · %d fallos"%errores);quit(1 if errores else 0)
