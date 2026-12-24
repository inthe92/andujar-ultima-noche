extends SceneTree
const H=preload("res://noche/arcade/haptica.gd")
const A=preload("res://noche/armas.gd")
var errores=0
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func _initialize():
 var h=H.new()
 var p={"shots":0,"collect":0,"leaps":0,"kills":0}
 var prev=[0,0,0,0]
 check(h.observar(p,prev,false,true)==0,"Sin vibración inicial")
 p.shots=1
 check(h.observar(p,prev,false,true)==H.DISPARO,"Solo disparo confirmado")
 check(h.observar(p,prev,false,false)==0,"Pausa sin vibración")
 p.arcade_confirm_seq=1;p.arcade_confirm_kind=1
 check(h.observar(p,prev,false,true)==H.IMPACTO,"Acierto diferenciado")
 check(h.observar(p,[1,0,0,0],false,true)==0,"Acierto no se repite")
 p.kills=1;p.collect=1
 check(h.observar(p,prev,true,true)==H.HERIDA,"Daño prevalece sobre baja y recogida")
 check(h.observar(p,prev,false,true)==H.BAJA,"Baja prevalece sobre recogida")
 check(h.observar(p,[1,0,0,1],false,true)==H.RECOGIDA,"Recogida diferenciada")
 check(H.perfil(H.DISPARO,A.DOBLE).z>H.perfil(H.DISPARO,A.SIDEARM).z,"Perfiles distintos por arma")
 check(h.admitir(H.DISPARO,A.RIFLE,1.).z>0.,"Primer pulso corto")
 check(h.admitir(H.DISPARO,A.RIFLE,1.04)==Vector3.ZERO,"Ráfagas limitadas")
 check(h.admitir(H.HERIDA,A.RIFLE,1.05).z>0.,"Daño importante no queda silenciado")
 check(h.admitir(H.DISPARO,A.RIFLE,1.09)==Vector3.ZERO,"No interrumpir herida con disparos")
 check(h.admitir(H.DISPARO,A.RIFLE,1.2).z>0.,"Vuelve tras la pausa")
 h.cancelar()
 check(h.admitir(H.DISPARO,A.RIFLE,.1).z>0.,"Reinicio limpia bloqueo")
 for gun in A.ARCADE_ACTIVAS:
  var perfil=H.perfil(H.DISPARO,gun)
  check(perfil.z>0. and perfil.z<.15 and perfil.x<=1. and perfil.y<=1.,"Pulso acotado "+str(gun))
 print("ARCADE HAPTICA · ",errores," fallos");quit(errores)
