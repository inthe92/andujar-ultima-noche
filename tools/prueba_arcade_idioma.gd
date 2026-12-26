extends SceneTree
## El inglés llega a todo lo que Arcade enseña y no cambia nada por dentro.
const Idioma=preload("res://noche/idioma/idioma.gd")
# Lo que parece texto y no sale en pantalla: rutas, claves, nombres de poses y de sistema.
const CALLAR=["ARCADE ","res://","user://","http","shader_type","OK ","window.","navigator.","INSTANCE_","ALPHA_"]
const CLAVES=["VISTA","ACCION","MARCHA","HUMO","USERNAME","USER","REQUISITO","ANDOOMJAR","ESCUDO:","CLAVES"]
const SIN_TEXTO=["qa_local.gd"] # sólo en la compilación de pruebas del Mac
var g
var errores=0
func _initialize():run.call_deferred()
func check(v:bool,msg:String):
 print("OK " if v else "FALLO ",msg)
 if not v:errores+=1
func faltan(que:String):
 # Los renglones partidos ya van en inglés: no cuentan.
 var f=Idioma.faltan.keys().filter(func(x):return not en_otra(x));f.sort()
 check(f.is_empty(),que+(" sin inglés: "+" | ".join(PackedStringArray(f)) if not f.is_empty() else ": todo en inglés"));Idioma.faltan.clear()
func en_otra(x:String)->bool:
 for k in Idioma.memoria:
  if k!=x and Idioma.memoria[k]!=k and String(Idioma.memoria[k]).contains(x.strip_edges()):return true
 return false
func visible(s:String)->bool:
 for c in CALLAR:
  if s.contains(c):return false
 var solo=RegEx.create_from_string("%[+\\-0-9.]*[sdf]|%%|[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]").sub(s,"",true).strip_edges()
 if solo.length()<3 or solo.rstrip("0123456789") in CLAVES or s in CLAVES:return false
 var mayus=solo==solo.to_upper()
 return mayus or (s.contains(" ") and RegEx.create_from_string("[a-záéíóúñ]{2,} [a-záéíóúñ]").search(s)!=null)
# Todo literal visible de noche/arcade pasa por la tabla, con números y nombres de mentira.
func literales():
 var lit=RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
 for dir in ["res://noche/arcade/","res://noche/actualizar/"]:
  for f in DirAccess.get_files_at(dir):
   if not f.ends_with(".gd") or f in SIN_TEXTO:continue
   for l in FileAccess.get_file_as_string(dir+f).split("\n"):
    var limpia=l.strip_edges()
    if limpia.begins_with("#") or limpia.contains("print(") or limpia.contains("push_") or limpia.contains("preload("):continue
    for m in lit.search_all(l):
     var s=m.get_string(1).c_unescape()
     if not visible(s):continue
     s=RegEx.create_from_string("%[+\\-0-9]*\\.1f").sub(s,"1.5",true)
     s=RegEx.create_from_string("%[+\\-0-9.]*d").sub(s,"7",true).replace("%%","%").replace("%s","SAN MIGUEL")
     # Si acaba o empieza en espacio, le falta un trozo que se pega al dibujar.
     if s.ends_with(" "):s+="SAN MIGUEL"
     if s.begins_with(" "):s="SAN MIGUEL"+s
     # Un hueco puede ser un nombre o una cifra: basta con que valga de una forma.
     var antes=Idioma.faltan.duplicate();Idioma.t(s)
     if Idioma.faltan.size()==antes.size():continue
     var con_nombre=Idioma.faltan;Idioma.faltan=antes.duplicate();Idioma.t(s.replace("SAN MIGUEL","7"))
     if Idioma.faltan.size()==antes.size():continue
     Idioma.faltan=antes.duplicate();Idioma.t(s.replace("7SAN MIGUEL","7 / 20").replace("SAN MIGUEL","7"))
     if Idioma.faltan.size()==antes.size():continue
     Idioma.faltan=con_nombre;print("   ",f,": ",s)
# Los huecos tienen que ser los mismos en los dos idiomas.
func tabla():
 var mal=[];var spanish=[]
 for k in ORIGEN:
  if k.count("#")!=String(ORIGEN[k]).count("#") or k.count("*")!=String(ORIGEN[k]).count("*"):mal.append(k)
  if RegEx.create_from_string("[¿¡]").search(ORIGEN[k]):spanish.append(k)
 check(mal.is_empty(),"Mismos números y nombres en los dos idiomas "+str(mal))
 check(spanish.is_empty(),"Signos españoles fuera del inglés "+str(spanish))
var ORIGEN:Dictionary=load("res://noche/idioma/ingles.gd").TEXTOS
func pinta(que:String):
 g.hud.queue_redraw()
 for i in 2:await process_frame
 faltan(que)
func frases():
 for par in [["OLEADA 7 · ¡NOCHE DE LOCURA!","WAVE 7 · NIGHT OF MADNESS!"],["CONTINUAR · OLA 12","CONTINUE · WAVE 12"],["¡CAE EGILONA! QUEDA DECAPITADO DEL ALCÁZAR","EGILONA IS DOWN! HEADLESS MAN OF THE ALCÁZAR REMAINS"],
  ["¡BOMBA INFERNAL EN CALLE OLLERÍAS!","HELL BOMB AT CALLE OLLERÍAS!"],["BRUJA DE ANDÚJAR ALFA","ALPHA WITCH OF ANDÚJAR"],["¡ARMA ENCONTRADA · ESCOPETA DOBLE!","WEAPON FOUND · SUPER SHOTGUN!"],["+20 % de daño con todas las armas","+20 % damage with every weapon"],
  ["TABERNA · 1.250 CR","TAVERN · 1.250 CR"],["ENCAJA CON ABANICO Y BALAS EXPLOSIVAS","COMBINES WITH SPREAD AND EXPLOSIVE BULLETS"],["¡PASO ABIERTO!  SUBE, QUE VIENE LA LAVA","THE WAY IS OPEN!  CLIMB, THE LAVA IS COMING"],["¡CARRETA KAMIKAZE!  REVIÉNTALA O SAL DEL CÍRCULO","KAMIKAZE WAGON!  BLOW IT UP OR LEAVE THE CIRCLE"]]:
  var sale=Idioma.t(par[0]);check(sale==par[1],par[0]+" → "+sale)
 Idioma.elegir(1);check(Idioma.t("NUEVA PARTIDA")=="NUEVA PARTIDA","En español no se toca nada")
 check(preload("res://noche/arcade/hud_metal.gd").miles(12500)=="12.500","Miles con punto en español")
 Idioma.elegir(2);check(preload("res://noche/arcade/hud_metal.gd").miles(12500)=="12,500","Miles con coma en inglés")
func run():
 Idioma.empezar();check(not Idioma.ingles,"Las pruebas arrancan en español")
 Idioma.elegir(2);Idioma.vigilar=true
 tabla();frases();Idioma.faltan.clear();literales();faltan("Literales de Arcade")
 root.size=Vector2i(1280,720)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size)
 var m=g.menu_arcade;m.persistir=false;Idioma.elegir(2);g.stop("title");Idioma.faltan.clear()
 await pinta("Portada")
 for v in ["ajustes","taberna","mapas","coop","confirmar"]:
  m.vista=v;m.seleccionado=0;m.aviso="";await pinta("Pantalla "+v)
 for i in m.Archivo.FICHAS.size():
  m.abrir_leyendas();m.leyenda=i;await pinta("Leyenda "+str(i+1))
 # Las cartas, sus familias y la taberna, texto a texto: en pantalla sólo salen unas pocas.
 Idioma.elegir(2);Idioma.faltan.clear();Idioma.memoria.clear();Idioma.vigilar=true
 var b=g.sim.arcade.bendiciones
 for grupo in [b.CARTAS,b.RACIONES]:
  for id in grupo:
   Idioma.t(grupo[id].nombre)
   for x in grupo[id].texto:Idioma.t(x)
 for f in b.FAMILIAS:
  Idioma.t(b.FAMILIAS[f].nombre+" · APOYO")
  if b.FAMILIAS[f].has("dos"):Idioma.t("2 DE %s: %s"%[b.FAMILIAS[f].nombre,b.FAMILIAS[f].dos]);Idioma.t("4 DE %s: %s"%[b.FAMILIAS[f].nombre,b.FAMILIAS[f].cuatro])
 for x in g.taberna.ARTICULOS:
  Idioma.t(x.nombre)
  for y in x.get("textos",[x.get("texto","")]):Idioma.t(y)
 for x in ["Arma 2 de 4 · Apoyo 1 de 4 · la partida espera","¡VIENEN MÁS!","¡MEJORA NUEVA!  BALA REBOTADA"]:Idioma.t(x)
 for x in Idioma.faltan:print("SIN INGLÉS ",x)
 check(Idioma.faltan.is_empty(),"Mejoras, familias y taberna: todo en inglés");Idioma.vigilar=false
 # La fila de Ajustes cambia el idioma y se guarda.
 m.vista="ajustes";var fila=m.opciones(g).map(func(o):return o.id).find("idioma");check(fila>=0,"Ajustes tiene la fila de idioma")
 m.persistir=true;m.prefs_ruta=OS.get_temp_dir().path_join("andoomjar-idioma-"+str(Time.get_ticks_usec())+".cfg")
 Idioma.elegir(1);m.activar(g,fila,1);check(Idioma.ingles and Idioma.modo==2,"La fila pasa a inglés")
 Idioma.elegir(1);m.configurar(g,true);check(Idioma.ingles,"Al volver sigue en inglés")
 DirAccess.remove_absolute(m.prefs_ruta);m.persistir=false;Idioma.elegir(1)
 g.queue_free();await process_frame
 print("ARCADE IDIOMA · ",errores," fallos");quit(errores)
