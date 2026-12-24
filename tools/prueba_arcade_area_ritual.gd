extends SceneTree
const Area=preload("res://noche/arcade/area_ritual.gd")
class Suelo:
 func surface(_x,_z,_y):return .17
var errores=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func _initialize():run.call_deferred()
func run():
 var parent=Node3D.new();root.add_child(parent)
 var a=Area.new();a.montar(parent)
 check(is_instance_valid(a.lote) and a.lote.multimesh.instance_count==12,"Un lote de quads con atlas y capacidad de 12")
 var at=Vector3(4.,1.,-5.)
 var enemigo={"id":1,"life":100.,"charge":1.0,"jefe_stun":0.}
 var sim={"enemies":[enemigo],"level":Suelo.new()}
 check(a.iniciar(1,at,3.5,1.) and a.fotograma(a.efectos[0])==2,"Advertencia empieza en primer círculo completo")
 var f=a.efectos[0]
 check(is_equal_approx(a.lado(f,2)*a.RADIO_PX[2]/a.CELDA,3.5),"Radio real del aviso coincide con la circunferencia de la textura")
 a.actualizar(sim,.76);a.render({})
 check(a.fotograma(f)==5 and f.at==at and is_equal_approx(f.suelo,.17) and a.lote.multimesh.visible_instance_count==1,"Último aviso conserva centro fijo y suelo")
 a.iniciar(1,Vector3.ZERO,10.,2.)
 check(a.fotograma(f)==5 and f.at==at and f.radio==3.5,"No reinicia una advertencia ya activa")
 enemigo.charge=0.
 check(a.impacto(1,at,3.5) and a.fotograma(a.efectos[0])==6,"Impacto usa primera pose posterior sin crear daño")
 sim.enemies=[];a.actualizar(sim,1.05)
 check(a.efectos.size()==1 and a.fotograma(a.efectos[0])>=21 and a.opacidad(a.efectos[0])<.5,"Impacto continúa aun sin enemigo y se desvanece")
 a.actualizar(sim,.2);a.render({})
 check(a.efectos.is_empty() and a.lote.multimesh.visible_instance_count==0,"Restos desaparecen en 1.2 s")
 enemigo.charge=1.;sim.enemies=[enemigo]
 a.iniciar(1,at,3.5,1.);enemigo.jefe_stun=1.;a.actualizar(sim,.1)
 check(a.efectos.is_empty(),"Aturdimiento cancela círculo sin impacto")
 enemigo.jefe_stun=0.;a.iniciar(1,at,3.5,1.);enemigo.life=0.;a.actualizar(sim,.1)
 check(a.efectos.is_empty(),"Muerte cancela círculo sin impacto")
 enemigo.life=100.;a.iniciar(1,at,3.5,1.);enemigo.charge=0.;a.actualizar(sim,.1)
 check(a.efectos.is_empty(),"Interrupción de carga cancela círculo sin impacto")
 for i in 12:a.iniciar(i,at,3.5,1.)
 check(not a.iniciar(13,at,3.5,1.) and a.efectos.size()==12,"Límite conserva todos los avisos ya activos")
 a.impacto(0,at,3.5)
 check(a.iniciar(13,at,3.5,1.) and a.efectos.size()==12 and a.indice(0)<0,"Recicla impacto, nunca aviso")
 a.limpiar()
 check(a.efectos.is_empty(),"Limpiar al cambiar escena")
 parent.queue_free();await process_frame
 print("ARCADE ÁREA RITUAL · ",errores," fallos");quit(errores)
