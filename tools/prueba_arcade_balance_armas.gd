extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Demonios=preload("res://noche/arcade/demonios.gd")
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func arma(gun:int,arcade=true)->Dictionary:
 return {"gun":gun,"arcade":arcade,"shots":1,"mag":15,"arcade_dual":false}
func golpe(gun:int,dist:float=2.,arcade=true,cabeza=false)->float:
 var e={"id":1,"life":200.}
 var h=Arms.trace([[dist,0.,1.05,.42,2.,e,cabeza]],arma(gun,arcade))
 return 0. if h.is_empty() else h[0][1]
func _initialize():
 var pistola=golpe(Arms.SIDEARM)
 var simple=golpe(Arms.SHOTGUN)
 var doble=golpe(Arms.DOBLE)
 var rifle=golpe(Arms.RIFLE)
 var romero=roundi(Demonios.ESPECIES.romero.hp*(.70+.045))
 var romera=roundi(Demonios.ESPECIES.romera.hp*(.70+.045*3))
 check(pistola==8. and ceili(romero/pistola)==6 and ceili(romera/pistola)>=8,"Pistola básica: seis disparos de torso al romero de ola 1, ocho a la romera de ola 3")
 check(golpe(Arms.SIDEARM,2.,true,true)>pistola,"La pistola aún premia apuntar a la cabeza")
 check(simple>=romera and golpe(Arms.SHOTGUN,15.)<simple,"Escopeta potente de cerca, dispersión a distancia")
 check(doble>simple and rifle>pistola and rifle/Arms.cadencia(arma(Arms.RIFLE),Arms.RIFLE)>5.*pistola/Arms.cadencia(arma(Arms.SIDEARM),Arms.SIDEARM),"Doble supera impacto simple; fusil supera ampliamente daño sostenido de pistola")
 check(golpe(Arms.BRUSH,1.)>pistola and golpe(Arms.BRUSH,5.)==0.,"Motosierra potente pero estrictamente cuerpo a cuerpo")
 check(golpe(Arms.DESBROZADORA,2.)>golpe(Arms.BRUSH,2.) and golpe(Arms.DESBROZADORA,5.)==0.,"Desbrozadora: barrido cercano")
 check(golpe(Arms.SIDEARM,2.,false)==25. and golpe(Arms.RIFLE,2.,false)==105. and golpe(Arms.SHOTGUN,2.,false)==simple,"Historia conserva el daño original")
 print("ARCADE BALANCE ARMAS · ",errores," fallos");quit(errores)
