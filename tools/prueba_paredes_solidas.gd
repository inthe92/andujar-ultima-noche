extends SceneTree
# Toda pared dibujada a la altura del cuerpo tiene que parar a quien la cruza.
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 var arco=preload("res://noche/monumentos.gd").correos(g.sim.level) # su hueco es transparente
 var l=g.sim.level;var fallos:={};var miradas=0
 for m in g.city.get_children():
  if not m is MeshInstance3D or not m.mesh or str(m.name).begins_with("Sang"):continue
  for s in m.mesh.get_surface_count():
   var mat=m.mesh.surface_get_material(s)
   if not mat is ShaderMaterial or not mat.shader.resource_path.ends_with("fachada.gdshader"):continue
   var ar=m.mesh.surface_get_arrays(s);var vs:PackedVector3Array=ar[Mesh.ARRAY_VERTEX];var ix=ar[Mesh.ARRAY_INDEX]
   var total:int=ix.size() if ix else vs.size()
   for k in range(0,total,3):
    var t=[]
    for j in 3:t.append(m.global_transform*vs[ix[k+j] if ix else k+j])
    var n:Vector3=(t[1]-t[0]).cross(t[2]-t[0])
    if n.length()<.2 or absf(n.normalized().y)>.2:continue
    n.y=0.;n=n.normalized()
    var bajo=minf(t[0].y,minf(t[1].y,t[2].y));var alto=maxf(t[0].y,maxf(t[1].y,t[2].y))
    if bajo>1. or alto<1.6:continue
    # Corte del triángulo a un metro del suelo.
    var corte:Array=[]
    for j in 3:
     var a:Vector3=t[j];var b:Vector3=t[(j+1)%3]
     if (a.y-1.)*(b.y-1.)<=0. and absf(a.y-b.y)>.001:corte.append(a.lerp(b,(1.-a.y)/(b.y-a.y)))
    if corte.size()<2:continue
    var largo:float=corte[0].distance_to(corte[1])
    for i in maxi(1,int(largo/.5)):
     var q:Vector3=corte[0].lerp(corte[1],(i+.5)/maxi(1,int(largo/.5)));q.y=0.
     if [[arco.a,arco.b],[arco.ra,arco.rb]].any(func(h):return Geometry3D.get_closest_point_to_segment(q,h[0],h[1]).distance_to(q)<.1):continue
     miradas+=1
     var libre=true
     for d in [-.9,-.6,-.3,0.,.3,.6,.9]:
      if l.blocked(q+n*d,.34):libre=false;break
     if libre:fallos[q.snappedf(.5)]=[m.name,q.snappedf(.1)]
 for q in fallos:print("ATRAVESABLE ",fallos[q][1]," ",fallos[q][0])
 print("PAREDES · ",miradas," tramos mirados · ",fallos.size()," fallos");quit(mini(fallos.size(),1))
