extends SceneTree
# Piras y ajusticiados: se dibujan en un lote, no cierran calles y no pisan nada que se coja.
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 var l=g.sim.level;var d=g.sim.arcade
 var piras=l.decorado.filter(func(s):return s.get("tipo",-1)>=0 and s.r>0.);var figuras=l.decorado.filter(func(s):return s.has("figura"))
 check(piras.size()>=20 and figuras.size()>=10,"%d piras y %d ajusticiados"%[piras.size(),figuras.size()])
 var lote=g.city.get_node_or_null("DecoradoInfernal")
 check(lote!=null and lote.multimesh.instance_count<400 and lote.multimesh.mesh.get_surface_count()==1,"Todo en un solo lote de menos de 400 planos")
 # Sin decorado la misma ciudad tiene que tener los mismos barrios alcanzables.
 var limpio=load("res://noche/centro.gd").new(g.get_node("Centro"),true,true,false)
 var antes=alcance(limpio,d.natal);var ahora=alcance(l,d.natal)
 check(ahora.size()>antes.size()*.93,"Se llega a toda la ciudad: %d de %d puntos"%[ahora.size(),antes.size()])
 var perdidos=antes.filter(func(q):return not l.blocked(q,.64) and ahora.all(func(o):return o.distance_squared_to(q)>16.))
 check(perdidos.is_empty(),"Ningún rincón queda aislado: %s"%[perdidos.slice(0,5)])
 var cerca:Array=[]
 for s in l.decorado:
  if s.p.y>.6 or s.has("cuelga") or s.r<=0.:continue
  if s.p.distance_to(d.natal)<6.:cerca.append(["inicio",s.p])
  for fila in [d.pickups.objetos,d.acciones.barriles,d.cofres.lista,g.sim.impulsos.pads,d.tejados.subidas]:
   for o in fila:
    if o.p.y<3. and Vector2(o.p.x-s.p.x,o.p.z-s.p.z).length()<s.r+.5:cerca.append([o.p,s.p])
 check(cerca.is_empty(),"Nada que coger queda dentro de una pira: %s"%[cerca])
 check(figuras.filter(func(s):return s.has("cuelga")).all(func(s):return s.p.y-3.2>=1.2),"Los ahorcados cuelgan por encima del paso")
 print("ARCADE DECORADO · ",errores," fallos");quit(errores)
func alcance(l,natal:Vector3)->Array:
 var origen=l.nodes.get_closest_point(natal);var visto={origen:true};var cola=[origen];var i=0;var res:Array=[]
 while i<cola.size():
  var id=cola[i];i+=1;res.append(l.nodes.get_point_position(id))
  for j in l.nodes.get_point_connections(id):
   if not visto.has(j):visto[j]=true;cola.append(j)
 return res
