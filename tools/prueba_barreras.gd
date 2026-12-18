extends SceneTree
# Drop one instance at a time into a temporary copy. No changes are saved.
const Level=preload("res://noche/centro.gd")
var failures=0

func _initialize():
 run.call_deferred()

func check(ok,label):
 if not ok:
  failures+=1
  push_error(label)

func run():
 var game=preload("res://noche/centro.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 var layout=game.get_node("Centro")
 var straw=preload("res://noche/atrezzo/Suelo/PajaSuelta.tscn").instantiate()
 layout.get_node("Hogueras").add_child(straw)
 var mixed=Level.new(layout,false)
 check(mixed.fires.size()==game.district.fires.size() and mixed.STARTS.size()>0,"Paja tratada como fuego")
 straw.free()
 var folder=Node3D.new()
 layout.add_child(folder)
 folder.position=Vector3(-36,0,88)
 folder.rotation.y=.27
 var total=0
 var base="res://noche/atrezzo/"
 for family in DirAccess.get_directories_at(base):
  for filename in DirAccess.get_files_at(base+family):
   if not filename.ends_with(".tscn"):continue
   var prop=load(base+family+"/"+filename).instantiate()
   folder.add_child(prop)
   if not prop.has_node("Barrera"):
    check(not Level.new(layout,false).blocked(folder.position),filename+" no debe bloquear")
    prop.free()
    continue
   total+=1
   prop.position=Vector3(.32,0,-.45)
   prop.rotation.y=.78
   prop.scale=Vector3.ONE*1.14
   var level=Level.new(layout,filename=="BarracaDardos.tscn")
   var center=prop.global_position
   var side=prop.global_basis.x.normalized()
   var front=prop.global_basis.z.normalized()
   var width=prop.get_node("Barrera/Limite").shape.size.x*prop.global_basis.x.length()
   var top=prop.get_node("Barrera/Limite").shape.size.y*prop.global_basis.y.length()
   check(level.blocked(center),filename+" centro")
   check(level.blocked(center+side*(width*.5-.05),.01),filename+" borde")
   check(not level.blocked(center+side*(width*.5+.5)),filename+" rodear")
   check(level.surface(center.x,center.z,top+.1)>top-.001,filename+" aterrizaje")
   var half_depth=prop.get_node("Barrera/Limite").shape.size.z*prop.global_basis.z.length()*.5
   for sign_ in [-1,1]:
    var a=center+front*sign_*(2.+half_depth)
    var b=center-front*sign_*(2.+half_depth)
    var p=level.slide(a,b-a)
    check((p-center).dot(front)*sign_>half_depth+.33 and p.distance_to(a)>.8,filename+" carrera")
    check(not level.visible(a+Vector3.UP*.5,b+Vector3.UP*.5),filename+" impacto")
    check(level.visible(a+Vector3.UP*(top+.05),b+Vector3.UP*(top+.05)),filename+" sobre el objeto")
    var q=level.slide(p,-front*sign_*.3+side*.3)
    check((q-p).dot(side)>.24,filename+" deslizamiento")
   if level.nodes.get_point_count()>0:
    var graph=level.nodes
    var path=graph.get_point_path(graph.get_closest_point(center+front*4),graph.get_closest_point(center-front*4))
    check(path.size()>1,"IA sin ruta")
    for j in path.size()-1:
     check(level.visible(path[j],path[j+1]),"IA cruza el puesto")
   prop.position+=Vector3(0,0,6)
   var moved=Level.new(layout,false)
   check(not moved.blocked(center) and moved.blocked(prop.global_position),filename+" movimiento independiente")
   prop.free()
 check(total==11,"Número de obstáculos")
 print("Centro · ",total," obstáculos · ",failures," fallos")
 quit(1 if failures else 0)
