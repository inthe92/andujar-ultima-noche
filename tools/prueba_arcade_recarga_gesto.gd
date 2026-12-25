extends SceneTree
# La recarga es un movimiento seguido, empieza y acaba en su sitio y no enseña el corte del brazo.
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const Arms=preload("res://noche/armas.gd")
const DT=1./60.*1.7
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func jugador(arma:int)->Dictionary:
 var cargas=[];cargas.resize(Arms.ARCADE_COUNT);cargas.fill(0)
 return {"arcade":true,"gun":arma,"swap_time":0.,"stage_r":0,"progress":0.,"cool":0.,"shot":0.,"shots":0,"arcade_cargas":cargas}
func _initialize():
 var v=Vista.new();v.cargar()
 for arma in [Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE,Arms.BALLESTA,Arms.LANZACOHETES]:
  var grupo:String=v.ALIAS[arma];var p=jugador(arma);var cero=v.gesto_recarga(grupo,p)==Vector3.ZERO
  var reposo:String=v.fotograma(p,arma,0.);var previo=Vector3.ZERO;var salto=0.;var giro=0.;var baja=0.;var vistos=[];var cambio_bajo=true;var antes=reposo;var suelto=0
  for etapa in ([Arms.OPEN,Arms.INSERT,Arms.INSERT,Arms.CLOSE] if arma==Arms.SHOTGUN else [Arms.MAG]):
   p.stage_r=etapa;p.progress=0.
   while p.progress<Arms.TIMES[etapa]:
    if etapa==Arms.MAG and arma>=Arms.COUNT and p.progress>=.64:p.arcade_cargas[arma]=1
    var pose:String=v.fotograma(p,arma,0.);var g:Vector3=v.gesto_recarga(grupo,p)
    if pose!=antes:
     vistos.append(pose);cambio_bajo=cambio_bajo and maxf(g.y,previo.y)>.02;antes=pose
    salto=maxf(salto,absf(g.y-previo.y));giro=maxf(giro,absf(g.z));baja=maxf(baja,g.y);previo=g
    # Con el giro aplicado, las esquinas de abajo no suben respecto a la pose quieta.
    var pol=[]
    for q in [Vector2(300,250),Vector2(620,250),Vector2(620,560),Vector2(300,560)]:pol.append({"p":q,"uv":Vector2.ZERO})
    v.mover_esquinas(pol,g,540.,Vector2(480,540));suelto+=int(minf(pol[2].p.y,pol[3].p.y)<559.99)
    p.progress+=DT
  p.stage_r=0;p.progress=0.
  var vuelve=previo.length()<.03 and v.gesto_recarga(grupo,p)==Vector3.ZERO
  check(cero and vuelve and salto<.075 and cambio_bajo and baja>.04 and suelto==0,"%s: %s, baja %.0f %%, gira %.0f°, paso máximo %.1f %%"%[grupo,"→".join(vistos),baja*100.,rad_to_deg(giro),salto*100.])
 for arma in [Arms.SIDEARM,Arms.RIFLE]:
  var p=jugador(arma);p.stage_r=Arms.MAG;p.progress=.4;p.arcade=arma==Arms.SIDEARM
  check(v.gesto_recarga(v.ALIAS[arma],p)==Vector3.ZERO,"Sin gesto: "+("pistola, ya tiene quince poses" if p.arcade else "fuera de Arcade"))
 var q=jugador(Arms.RIFLE);q.stage_r=Arms.MAG;q.progress=.4;q.swap_time=.1
 check(v.gesto_recarga("fusil",q)==Vector3.ZERO,"Cambiar de arma corta el gesto")
 print("ARCADE RECARGA GESTO · ",errores," fallos");quit(errores)
