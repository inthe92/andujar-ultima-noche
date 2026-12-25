extends SceneTree
# Cada cambio de pose del arma asienta en una décima y el motor no se congela.
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const Arms=preload("res://noche/armas.gd")
const DT=1./120.
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func _initialize():
 var v=Vista.new();v.cargar()
 for arma in [Arms.SIDEARM,Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE,Arms.BALLESTA,Arms.LANZACOHETES]:
  var grupo:String=v.ALIAS[arma]
  var cargas=[];cargas.resize(Arms.ARCADE_COUNT);cargas.fill(1)
  var p={"arcade":true,"gun":arma,"swap_time":0.,"swap_from":arma,"stage_r":0,"progress":0.,"cool":0.,"shot":0.,"shots":0,"arcade_cargas":cargas}
  var reloj=5.;v.asiento(grupo,v.fotograma(p,arma,reloj),true,reloj);reloj+=1.
  check(v.asiento(grupo,v.fotograma(p,arma,reloj),true,reloj)==0.,grupo+" quieta en reposo")
  p.arcade_ciclo=Arms.cadencia(p,arma);p.cool=p.arcade_ciclo;p.shots=1
  var maximo=0.;var previo=0.;var subida=0.;var n=0;var ultima="";var poses=0
  while p.cool>0.:
   var pose:String=v.fotograma(p,arma,reloj);var a:float=v.asiento(grupo,pose,true,reloj)
   if pose!=ultima:poses+=1;ultima=pose
   else:subida=maxf(subida,previo-a);n+=1 if a>previo else 0
   maximo=maxf(maximo,a);previo=a;p.cool-=DT;reloj+=DT
  check(is_equal_approx(maximo,v.GOLPE[grupo]) and n==0 and subida<.012,"%s: %d poses, golpe %.1f %% y vuelta sin tirones (%.2f %% por paso)"%[grupo,poses,maximo*100.,subida*100.])
 for arma in [Arms.BRUSH,Arms.DESBROZADORA]:
  var p={"arcade":true,"gun":arma,"swap_time":0.,"stage_r":0,"progress":0.,"cool":0.,"shot":0.,"shots":0}
  var vistas={}
  for i in 30:vistas[v.fotograma(p,arma,i*DT)]=true
  check(vistas.size()==2,v.ALIAS[arma]+" vibra al ralentí")
  check(v.asiento(v.ALIAS[arma],"otra",true,9.)==0.,v.ALIAS[arma]+" sin golpe añadido")
 print("ARCADE ARMAS FLUIDAS · ",errores," fallos");quit(errores)
