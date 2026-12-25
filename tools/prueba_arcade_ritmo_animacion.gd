extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const Demonios=preload("res://noche/arcade/demonios.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func run():
 var v=Vista.new()
 check(v.cargar(),"Manifiesto original FPP")
 for gun in [Arms.SIDEARM,Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE,Arms.LANZACOHETES]:
  var grupo=Vista.ALIAS[gun];var lista:Array=v.manifest.sets[grupo].states.fire
  var ciclo=float(Arms.ARCADE_CAD[gun]);var duracion=ciclo if gun in [Arms.SIDEARM,Arms.SHOTGUN] else minf(.55 if gun==Arms.LANZACOHETES else (.46 if gun==Arms.DOBLE else .21),ciclo)
  var p={"gun":gun,"arcade":true,"shots":1,"arcade_ciclo":ciclo,"cool":ciclo,"stage_r":0,"swap_time":0.}
  var vistas={};var ultimo=0;var orden=true;var flash=0
  for i in range(ceil(duracion*120.)):
   p.cool=maxf(0.,ciclo-float(i)/120.)
   var pose=v.fotograma(p,gun,0.)
   if pose.begins_with("destello"):flash+=1
   var idx=lista.find(pose)
   if idx<ultimo:orden=false
   ultimo=maxi(ultimo,idx);vistas[pose]=true
  check(vistas.has(lista.front()) and lista.all(func(x):return vistas.has(x)) and orden and flash<=8,"Todas las poses, destello breve, orden cronológico: "+grupo)
 var p={"gun":Arms.BRUSH,"ammo":24,"arcade":true,"owned":Arms.ARCADE_MASCARA,"cool":0.,"shot":0.,"shots":0}
 Arms.init(p)
 var sec:Array=v.manifest.sets.sierra.states.fire
 var vistas={};var continuo=true;var previo=0.
 for i in 55:
  if Arms.step(p,1./60.,Arms.BRUSH,true,false):Arms.consume(p)
  vistas[v.fotograma(p,Arms.BRUSH,0.)]=true
  if i>0 and p.arcade_anim_sierra<previo:continuo=false
  previo=p.arcade_anim_sierra
 check(continuo and p.shots>=6 and sec.all(func(x):return vistas.has(x)),"Motosierra recorre todas las poses sin reiniciar en cada contacto")
 for i in 15:Arms.step(p,1./60.,Arms.BRUSH,false,false)
 check(p.arcade_anim_sierra==0. and v.fotograma(p,Arms.BRUSH,0.) in v.manifest.sets.sierra.states.idle,"Soltar gatillo devuelve reposo")
 var d=Demonios.new();d.cargar()
 check(d.manifest.size()==d.ESPECIES.size(),"Elenco original íntegro")
 for alias in d.manifest:
  var row:Dictionary=d.manifest[alias];var e={"p":Vector3.ZERO,"id":1,"k":d.ESPECIES[alias].k,"life":100.,"charge":0.,"release":0.,"flash":0.,"stride":0.,"phase":0.,"dead":0.}
  d.configurar(e,alias,15);e.life=0.;var vistas_muerte:Dictionary={}
  var anterior=-1;var orden=true
  for i in 35:
   e.fase_muerte_visual=float(i)/34.
   var info=d.info_frame(e,Vector3.BACK,0.)
   if info.is_empty():orden=false;continue
   var idx=row.states.death.find(info.frame)
   if idx<anterior:orden=false
   anterior=idx;vistas_muerte[info.frame]=true
  check(orden and row.states.death.all(func(x):return vistas_muerte.has(x)),"Muerte conserva todas las poses y orden: "+alias)
  e.life=50.;e.jefe_arcade=true;e.charge=.20;e.flash=.10
  var alerta=d.info_frame(e,Vector3.BACK,0.)
  check(not alerta.is_empty() and row.states.attack.has(alerta.frame),"Golpe durante aviso de jefe conserva telegráfico: "+alias)
 print("ARCADE RITMO ANIMACION · ",errores," fallos");quit(errores)
