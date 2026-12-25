extends SceneTree
# Peso al andar, gesto al atacar y tamaño constante, sin saltos ni efecto en las reglas.
const Behavior=preload("res://noche/conducta.gd")
const Demonios=preload("res://noche/arcade/demonios.gd")
const DT=1./60.
const CAM=Vector3(0,1.5,0)
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func enemigo(alias:String)->Dictionary:
 var row=Demonios.ESPECIES[alias]
 return {"id":3,"brutal":alias,"brutal_altura":row.alto,"brutal_flota":row.get("flota",0.),"brutal_maza":row.get("maza",false),"brutal_bolt":row.bolt,"brutal_windup":row.get("windup",.78),"brutal_release":row.get("release",.23),"arcade_especial":row.get("especial",false),"brutal_rumbo":Vector3.BACK,"life":100.,"flash":0.,"charge":0.,"release":0.,"stride":0.,"phase":0.,"p":Vector3(0,0,-9)}
func _initialize():
 var dem=Demonios.new();dem.cargar()
 var sp=Sprite3D.new()
 for alias in Demonios.ESPECIES:
  var e=enemigo(alias);var reloj=0.;var salto=0.;var alto=[INF,-INF];var lado=[INF,-INF];var frente=[INF,-INF];var previa=null;var en_suelo=true
  var row=Demonios.ESPECIES[alias]
  # Anda tres segundos, recibe un golpe, ataca y vuelve a andar.
  for i in 420:
   var ataca=i>=240 and i<330
   e.flash=.1 if i>=180 and i<188 else 0.
   e.charge=maxf(0.,(290-i)*DT) if ataca else 0.
   e.release=maxf(0.,(330-i)*DT) if ataca and i>=290 else 0.
   Behavior.walk_cycle(e,0. if ataca or e.flash>0. else row.vel*DT)
   e.p.z+=e.stride;var origen:Vector3=e.p;reloj+=DT
   dem.dibujar(sp,e,CAM,reloj)
   en_suelo=en_suelo and e.p==origen
   var info=dem.ficha(e,CAM,reloj);var d:Vector3=sp.position-e.p-Vector3.UP*info.pie*float(e.brutal_altura)/info.ref
   if previa!=null:salto=maxf(salto,(d-previa).length())
   previa=d
   if i<180:
    alto=[minf(alto[0],d.y),maxf(alto[1],d.y)];lado=[minf(lado[0],d.x),maxf(lado[1],d.x)]
   if ataca:frente=[minf(frente[0],d.z),maxf(frente[1],d.z)]
   if e.p.z>-1.5:e.p.z=-9.
  var una=dem.manifest[alias].states.walk.size()==1
  var pisa=alto[1]-alto[0]>.02*row.alto if una else alto[1]-alto[0]<.001
  var embiste=frente[0]<-.05 and (frente[1]>.2 if row.get("maza",false) or row.bolt<0 else frente[1]<=.001)
  check(en_suelo and pisa and embiste and salto<.06,"%s: sube %.0f cm, carga %.0f cm, gesto de %.0f a %.0f cm, salto máximo %.1f cm"%[alias,(alto[1]-alto[0])*100.,(lado[1]-lado[0])*100.,frente[0]*100.,frente[1]*100.,salto*100.])
 var m=enemigo("mayordomo_caos");m.stride=.02
 var anda=dem.ficha(m,CAM,0.);m.release=.2;var pega=dem.ficha(m,CAM,0.)
 check(is_equal_approx(anda.ref/pega.ref,1.3),"El Mayordomo conserva su tamaño al atacar")
 var quieto=enemigo("herrero_yunque");quieto.jefe_stun=1.;quieto.jefe_stun_total=2.;quieto.stride=.02;quieto.charge=.3
 for i in 30:dem.gesto(quieto,dem.ficha(quieto,CAM,0.),CAM,i*DT)
 check(quieto.gesto_paso==0. and quieto.gesto_empuje==0.,"Un jefe aturdido no anda ni embiste")
 sp.free()
 print("ARCADE GESTOS · ",errores," fallos");quit(errores)
