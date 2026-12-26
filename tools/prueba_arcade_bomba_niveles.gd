extends SceneTree
# La Bomba Infernal como mejora: cuántas salen, cuántos hongos y cuántas oleadas arrasa.
const Taberna=preload("res://noche/arcade/taberna.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
var sim;var p;var d;var g;var b
func paso(bomba=false,fuego=false):
 sim.step({1:{"axes":Vector2.ZERO,"dir":Vector2(.4,0),"fire":fuego,"jump":false,"fast":false,"gun":p.gun,"reload":false,"bomba":bomba}},1./60.)
func vivos()->int:return sim.enemies.filter(func(e):return e.life>0.).size()
func colocar(nivel:int,ola:int,limpias:int,faltan:int,cuantos:int):
 sim.enemies.clear();b.limpiar();d.presentacion.limpiar();d.bendiciones.compras={"bomba":nivel} if nivel>0 else {}
 d.bendiciones.empuje=0;d.bendiciones.bajas=0;d.bendiciones.ganadas=0;d.bendiciones.oferta=[];d.bendiciones.extra=0;b.proxima=b.PRIMERA
 d.ronda=ola;d.superadas=limpias;d.pendientes=faltan;d.pausa=0. if limpias<ola else 9.;d.siguiente=99.;d.jefe_derrotado=limpias==ola;d.elite_pendiente=false
 p.p=d.natal;p.hp=100;p.kills=0;p.arcade_bomba=1;d.zonas.creditos=0
 for i in cuantos:d.nacer(sim,p,d.puntos[(i*97)%d.puntos.size()],["romero","cofrade","romera"][i%3])
# Detona y espera a volver. Devuelve cuánto dura y cuántos hongos ha habido a la vez.
func detonar(salta:=false)->Array:
 paso(true);var tics=0;var hongos=0;var tope=0
 while b.fase!="" and tics<900:
  d.siguiente=maxf(d.siguiente,9.);var antes=vivos()
  paso(false,salta and b.fase=="onda" and b.t>1.);tics+=1
  hongos=maxi(hongos,b.setas.size());tope=maxi(tope,antes-vivos())
 return [tics/60.,hongos,tope]
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true;g.menu_arcade.persistir=false
 g.begin();await process_frame
 sim=g.sim;d=sim.arcade;p=sim.players[1];b=d.bomba;d.bendiciones.empezar(d,p,{"bomba":1})
 # La Taberna.
 var a=Taberna.articulo("bomba");var resto=Taberna.ARTICULOS.filter(func(x):return x.id!="bomba").map(func(x):return x.precios.back())
 check(a.precios.size()==3 and a.precios[0]>resto.max(),"Es la mejora más cara: %s CR"%str(a.precios))
 var t=Taberna.new();t.cr=Taberna.TOPE;var textos:=[]
 for i in 3:textos.append(t.texto("bomba"));t.comprar("bomba")
 check(t.completo("bomba") and textos[0]!=textos[1] and textos[1]!=textos[2] and t.texto("bomba")==textos[2] and t.texto("botica")!="","Cada nivel cuenta lo suyo")
 # Cuántas salen.
 for nivel in [0,1]:
  colocar(nivel,b.PRIMERA,b.PRIMERA-1,5,0);p.arcade_bomba=0;b.empieza_ola(sim,d,p);var hay:bool=not b.objeto.is_empty();b.recoger(d,p);p.arcade_bomba=0
  d.ronda=19;b.empieza_ola(sim,d,p)
  check(hay and b.objeto.is_empty(),"Una por noche, %s"%("sin mejora" if nivel==0 else "también comprada"))
 # Sin comprar: sólo lo que hay en la calle.
 colocar(0,7,6,10,12);var r=detonar()
 check(r[1]==1 and p.kills==12 and d.superadas==6 and d.ronda==7 and d.pendientes>=10,"Sin comprar: un hongo, la calle limpia y la oleada sigue (%.1f s) %s"%[r[0],[r[1],p.kills,d.superadas,d.ronda,d.pendientes]])
 var corto:float=r[0]
 colocar(1,7,6,10,12);r=detonar();check(r[1]==1 and d.superadas==8,"Nivel 1: un hongo y dos oleadas")
 # Nivel 2: tres oleadas.
 colocar(2,7,6,10,12);var debe:int=22+d.tamano(8)+d.tamano(9);r=detonar()
 check(r[1]==2 and r[2]<=b.POR_TIC,"Nivel 2: dos hongos (%.1f s)"%r[0])
 check(d.ronda==9 and d.superadas==9 and p.kills==debe and b.caidos==debe,"Arrasa las oleadas 7, 8 y 9: %d demonios"%p.kills)
 check(d.zonas.creditos>=debe and d.bendiciones.empuje in [2,3] and d.bendiciones.oferta.size()>=3 and d.bendiciones.extra==0,"Paga y deja una sola mano, tres veces más fuerte")
 check(d.pausa>8. and d.pausa<=d.REPOSO_OLA+.1 and d.cuenta_atras(sim)>0,"El contador empieza al volver: %.1f s"%d.pausa)
 var ck=preload("res://noche/arcade/checkpoint.gd").new("user://prueba_niveles_%d.save"%Time.get_ticks_usec())
 check(ck.guardar(sim) and ck.valido(ck.datos) and ck.restaurar(sim) and d.superadas==9 and b.nivel==2,"El punto de control entiende el salto");ck.borrar();p=sim.players[1]
 d.pausa=.01;d.bendiciones.oferta=[];paso();paso();check(d.ronda==10 and d.pendientes>0,"Y sigue por la oleada 10")
 # Nivel 3: cuatro, sin pasar de la puerta de San Miguel.
 colocar(3,7,6,10,12);r=detonar()
 check(r[1]==8 and r[2]<=b.POR_TIC and d.superadas==10 and b.saltadas.size()==4,"Nivel 3: ocho hongos y cuatro oleadas, %d demonios (%.1f s)"%[p.kills,r[0]])
 check(b.proxima>19,"Y no hay otra esa noche")
 var largo:float=r[0]
 colocar(3,17,16,8,12);r=detonar(true)
 check(d.superadas==19 and not d.iglesia and not sim.finished,"La última misa no se salta")
 check(r[0]<largo-2. and corto<largo,"Disparar corta la vista larga: %.1f s"%r[0])
 # Entre oleadas se lleva las siguientes.
 colocar(2,5,5,0,0);r=detonar();check(d.superadas==8,"En el descanso arrasa las tres que vienen")
 # El andamio del Ayuntamiento no tapa la vuelta.
 check(not b.vetados.is_empty(),"El andamio está localizado")
 if not b.vetados.is_empty():
  var q:Vector3=b.vetados[0].get_center();q.y=0.;b.mira=q;b.nivel=1;b.apuntar(sim,d)
  check(not b.tapado(b.meta) and b.meta.distance_to(q)<14.,"Se cae al lado, a %.1f m"%b.meta.distance_to(q))
 # San Miguel: caen todos, pero el jefe final sale a pelear.
 sim.enemies.clear();d.ronda=19;d.superadas=19;d.jefe_derrotado=true;b.limpiar()
 check(g.entrar_iglesia_arcade(),"Entra en San Miguel");d.iglesia=true;p=sim.players[1]
 d.ronda=20;d.jefe_derrotado=false;d.pendientes=30;d.elite_pendiente=true;d.siguiente=99.;p.arcade_bomba=1;d.bendiciones.compras={"bomba":3}
 r=detonar();check(d.pendientes==1 and d.superadas==19 and not sim.finished,"Queda La Falsa Virgen")
 g.free();await process_frame
 print("ARCADE BOMBA NIVELES · %d fallos"%errores);quit(errores)
