extends SceneTree
# El Fogonero, jefe del final de La Subida: que salga él, cada ataque quieto y esquivando, el horno
# abierto como punto débil, el cambio de aspecto y que se le pueda derrotar.
const Arms=preload("res://noche/armas.gd")
const F=preload("res://noche/arcade/fogonero.gd")
var errores:=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func mandos(axes:=Vector2.ZERO,dir:=Vector2.ZERO)->Dictionary:return {"axes":axes,"dir":dir,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
func pasos(n:int,m:Dictionary):
 for i in n:g.sim.step({1:m},1./60.)
func run():
 root.size=Vector2i(1053,486)
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.checkpoint_arcade=null
 g.stop("title");g.iniciar_arcade(false,"subida")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var l=sim.level;var c=d.cuesta;var ley=d.leyendas
 d.ronda=l.OLAS-1;d.superadas=d.ronda;ley.fijo={};d.pausa=.01;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear()
 for i in 60*30:
  p.safe=9.;pasos(1,mandos())
  if d.ronda==l.OLAS:break
 check(d.ronda==l.OLAS and ley.jefe_de(l.OLAS)=="fogonero" and ley.jefe_de(l.OLAS-1)!="fogonero" and "fogonero" not in ley.JEFES,"En la última oleada le toca al Fogonero, y sólo ahí")
 var S:float=l.largo*.5
 var limpio=func(s:float,lado:float):
  sim.enemies.clear();sim.bolts.clear();ley.limpiar();d.infierno.limpiar();d.infierno.pausa=999.;d.siguiente=99.;d.pendientes=9;c.rivales.ola=d.ronda;c.rivales.quedan=0;c.rodantes.ola=d.ronda;c.rodantes.reloj=999.;c.rodantes.vivos.clear();c.lava_s=S-60.
  p.p=l.en(l.sitio(s,lado));p.v=Vector3.ZERO;p.vy=0.;p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_roll=0.
 var sale=func(s:float,lado:float,fase:=0):
  d.sacar_leyenda(sim,p,l.en(l.sitio(s,lado)),"fogonero");var e=ley.jefes[0];e.p=l.en(l.sitio(s,lado));e.delay=99.;e.jefe_fase=fase;e.ley.fase=fase;return e
 limpio.call(S,0.);var e=sale.call(S+10.,0.)
 check(e.jefe_nombre=="EL FOGONERO" and e.brutal_altura>=4.2 and e.life>300 and d.anuncio.contains("FOGONERO"),"Sale con su nombre, %.1f m y %d de vida"%[e.brutal_altura,e.life])
 # Los tres aspectos.
 var vistas:=[]
 for f in 3:e.jefe_fase=f;vistas.append(d.demonios.ficha(e,p.p,0.).frame)
 check(vistas==["DIRECCION","TIBIAS","ROJAS"],"Se va encendiendo con cada fase: %s"%[vistas])
 var ataca=func(que:String,lejos:float,fase:int,esquiva:Callable)->Dictionary:
  limpio.call(S,0.);var b=sale.call(S+lejos,0.,fase);ley.iniciar(sim,d,b,p,que);var aviso:=0;var poses:={};var cerca:=INF
  for i in 60*5:
   d.siguiente=99.;aviso+=int(b.ley.ataque!="" and b.ley.paso==0);poses[b.pose_ley]=1;pasos(1,esquiva.call(b,i));cerca=minf(cerca,(b.p-p.p).length())
   if b.ley.ataque=="":break
  # Lo que ya vuela tiene que llegar.
  for i in 50:d.siguiente=99.;b.delay=9.;pasos(1,esquiva.call(b,300+i))
  return {"hp":p.hp,"aviso":aviso,"poses":poses.keys(),"cerca":cerca,"b":b}
 var quieto=func(_b,_i):return mandos()
 var lado_=func(_b,_i):return mandos(Vector2(1,0),Vector2(l.rumbo(c.s),0.))
 var atras=func(_b,_i):return mandos(Vector2(0,1),Vector2(l.rumbo(c.s),0.))
 for caso in [["mazazo",3.,0,atras],["latigo",3.6,0,atras],["gancho",11.,0,lado_],["horno",11.,0,lado_],["aliento",6.,1,lado_],["carrera",10.,1,lado_]]:
  var a=ataca.call(caso[0],caso[1],caso[2],quieto);var b=ataca.call(caso[0],caso[1],caso[2],caso[3]);var row=ley.ATAQUES.fogonero[caso[0]]
  check(a.aviso>=45 and a.hp<100 and a.hp>=45 and b.hp>=(85 if caso[0] in ["aliento","horno"] else 100) and row.poses.all(func(x):return x in a.poses),"%s: avisa %.1f s; quieto quedan %d, esquivando %d"%[caso[0],a.aviso/60.,a.hp,b.hp])
  if caso[0]=="gancho":check(a.cerca<4.2 and a.cerca>2. and "ARRASTRA" in a.poses,"El gancho te arrastra hasta %.1f m"%a.cerca)
 # Suelta si se le hace daño.
 limpio.call(S,0.);e=sale.call(S+13.,0.);ley.iniciar(sim,d,e,p,"gancho");var preso:=false
 for i in 60*5:
  d.siguiente=99.;pasos(1,mandos())
  if int(e.ley.get("preso",0))!=0:
   preso=true;d.resaca.dano(sim,d,p,e,e.jefe_vida*.06,Arms.PISTOL)
  if e.ley.ataque=="":break
 check(preso and (e.p-p.p).length()>7.,"Si le disparas te suelta (a %.1f m)"%(e.p-p.p).length())
 # El horno abierto.
 limpio.call(S,0.);e=sale.call(S+9.,0.);p.safe=99.
 var pega=func()->int:e.jefe_aguante=999.;var v:int=e.life;d.resaca.dano(sim,d,p,e,20.,Arms.PISTOL);return v-e.life
 var cerrado:int=pega.call();e.pose_ley="ABRE";var abierto:int=pega.call();e.pose_ley="";check(abierto>=cerrado*1.5,"Con el horno abierto duele más: %d y %d"%[cerrado,abierto])
 # Contra un muro, de rodillas.
 limpio.call(S,0.);e=sale.call(S+3.,0.,1);p.p=l.en(l.sitio(S+3.,l.ancho(S+3.)-2.));p.safe=99.;ley.iniciar(sim,d,e,p,"carrera");var rodilla:=false
 for i in 60*5:
  d.siguiente=99.;p.safe=9.;pasos(1,mandos());rodilla=rodilla or e.pose_ley=="RODILLA"
  if e.ley.ataque=="":break
 check(rodilla,"Si se estampa se queda de rodillas")
 # Al cambiar de fase ruge, y hasta el final.
 limpio.call(S,0.);e=sale.call(S+9.,0.);p.safe=99.;var ruge:=false;var fases:={};var t:=0
 for i in 60*90:
  d.siguiente=99.;p.safe=9.;pasos(1,mandos());ruge=ruge or e.pose_ley=="RUGE";fases[int(e.jefe_fase)]=1;t=i
  # Como todos los jefes: el último derribo pide rematarlo.
  if int(e.jefe_fase)==3 and e.jefe_stun>0. and e.jefe_stun<e.jefe_stun_total-1.:d.resaca.dano(sim,d,p,e,10.,-1,true)
  elif i%6==0 and e.life>0.:d.resaca.dano(sim,d,p,e,e.jefe_vida*.02,Arms.RIFLE)
  if e.life<=0.:break
 check(ruge and fases.size()==4 and e.life<=0. and not is_nan(p.p.x),"Ruge al cambiar de fase y cae (%d s, fases %s)"%[t/60,fases.keys()])
 pasos(90,mandos());check(d.jefe_derrotado,"Su caída cuenta como la del jefe")
 # Suelto un minuto, contra alguien que se mueve: no se atasca y usa de todo.
 limpio.call(S,0.);e=sale.call(S+9.,0.,2);e.delay=0.;var usados:={}
 for i in 60*45:
  d.siguiente=99.;p.hp=100;p.safe=9.;e.life=e.jefe_vida*.3
  if e.ley.ataque!="":usados[e.ley.ataque]=1
  pasos(1,mandos(Vector2(1. if int(i/80)%2==0 else -1.,.6 if int(i/200)%2==0 else -.6),Vector2(l.rumbo(c.s),0.)))
 check(usados.size()>=5 and sim.bolts.size()<=40 and not l.blocked(e.p,.3),"En 45 s usa %d ataques distintos: %s"%[usados.size(),usados.keys()])
 print("ARCADE FOGONERO · %d fallos"%errores);quit(1 if errores else 0)
