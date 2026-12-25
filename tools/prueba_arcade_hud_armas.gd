extends SceneTree
const Hud=preload("res://noche/arcade/hud_metal.gd")
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const Arms=preload("res://noche/armas.gd")
var errores=0
func check(ok:bool,msg:String):
 if not ok:errores+=1;print("FALLO ",msg)
func _initialize():
 var hud=Hud.new()
 var vista=Vista.new()
 check(vista.cargar(),"Manifiesto de armas")
 var n=0
 for medidas in [Vector2(1280,720),Vector2(1280,590),Vector2(486,1053),Vector2(640,360)]:
  var tactil=medidas!=Vector2(1280,720)
  var vertical=medidas.y>medidas.x
  var alto=102. if tactil and vertical else (68. if tactil else hud.altura(medidas.x,medidas.y))
  var bottom=medidas.y-alto
  check(alto<=102. and alto<medidas.y*.24,"Barra compacta "+str(medidas))
  for grupo in ["pistola","escopeta","fusil","doble","ballesta","punos_berserk"]:
   var s=vista.manifest.sets[grupo]
   for nombre in s.frames:
    var f=s.frames[nombre];var tex=vista._textura(grupo,nombre)
    var logico=Vector2(tex.get_size())/float(f.get("density",1))
    if f.has("logical_size"):logico=Vector2(f.logical_size[0],f.logical_size[1])
    var recarga=nombre in s.states.get("reload",[]) and nombre not in s.states.get("idle",[])
    var estado={"stage_r":Arms.MAG if recarga else 0,"progress":.45}
    var enc=vista.encuadre_pose(grupo,medidas.x,medidas.y,bottom,tactil,estado,f,logico)
    var r=Rect2(Vector2(enc.x,enc.y)+Vector2(f.x,f.y)*enc.z,logico*enc.z)
    check(r.position.y>=0. and r.position.x>=5. and r.end.x<=medidas.x-5. and r.position.y<bottom,"Arma entera visible "+grupo+"/"+nombre+" "+str(medidas))
    # El extremo del brazo queda detrás de la barra incluso en ADS.
    check(r.end.y-minf(medidas.x,medidas.y)*.015>=bottom-1.,"Extremo del brazo oculto "+grupo+"/"+nombre+" "+str(medidas))
    n+=1
 for medidas in [Vector2(1053,486),Vector2(486,1053)]:
  var bottom=medidas.y-(102. if medidas.y>medidas.x else 68.)
  for grupo in ["sierra","desbrozadora","lanzacohetes"]:
   var g=vista.manifest.sets[grupo]
   for nombre in g.frames:
    var f=g.frames[nombre];var tex=vista._textura(grupo,nombre)
    var logico=Vector2(tex.get_size())/float(f.get("density",1))
    var recarga=nombre in g.states.get("reload",[]) and nombre not in g.states.get("idle",[])
    var enc=vista.encuadre_pose(grupo,medidas.x,medidas.y,bottom,true,{"stage_r":Arms.MAG if recarga else 0,"progress":.45},f,logico)
    var pol=vista.contorno_sierra(f,tex.get_size(),Vector2(enc.x,enc.y),enc.z,Rect2(0,0,medidas.x,bottom+1.),grupo)
    check(pol.size()>=3 and pol.all(func(v):return v.p.x>=-.01 and v.p.x<=medidas.x+.01 and v.p.y>=-.01 and v.p.y<=bottom+1.01 and v.uv.x>=-.001 and v.uv.x<=1.001 and v.uv.y>=-.001 and v.uv.y<=1.001),"Herramienta sin salir del encuadre "+grupo+"/"+nombre)
    n+=1
 for grupo in ["pistola","escopeta","fusil","doble","ballesta"]:
  var g=vista.manifest.sets[grupo]
  var nombre=g.states.reload[0];var f=g.frames[nombre]
  var tex=vista._textura(grupo,nombre);var logico=Vector2(tex.get_size())/float(f.get("density",1))
  if f.has("logical_size"):logico=Vector2(f.logical_size[0],f.logical_size[1])
  var a=vista.encuadre_pose(grupo,1280,590,522.,true,{"stage_r":0},f,logico)
  var b=vista.encuadre_pose(grupo,1280,590,522.,true,{"stage_r":Arms.MAG,"progress":.5},f,logico)
  # Doble y ballesta se apartan poco: más allá, el panel de vida tapaba la mano.
  check(absf((a.x+160*a.z)-(b.x+160*b.z))>(40. if grupo in ["pistola","escopeta","fusil"] else 5.),"Recarga lateral visible "+grupo)
  check(b.z<a.z,"Recarga no tapa tanto campo "+grupo)
 print("Poses y tamaños verificados: ",n)
 print("ARCADE HUD ARMAS · ",errores," fallos");quit(errores)
