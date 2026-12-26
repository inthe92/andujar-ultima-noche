extends SceneTree
# Huecos, familias, mejoras que se van abriendo y guardados de antes de simplificar los créditos.
const Ben=preload("res://noche/arcade/bendiciones.gd")
const Taberna=preload("res://noche/arcade/taberna.gd")
const Desbloqueos=preload("res://noche/arcade/desbloqueos.gd")
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
const RUTA="user://prueba-builds.json"
const TAB="user://prueba-builds-taberna.json"
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func escribir(ruta:String,s:String):
 var f=FileAccess.open(ruta,FileAccess.WRITE);f.store_string(s);f.close()
func borrar():
 for r in [RUTA,TAB]:
  if FileAccess.file_exists(r):DirAccess.remove_absolute(r)
func run():
 borrar()
 # El catálogo cuadra.
 var bien=true;var mal=[]
 for id in Ben.CARTAS:
  var c=Ben.CARTAS[id];var n:int=c.texto.size()
  var toca=1 if c.has("receta") or c.get("pacto",false) else (5 if c.get("arma",false) else 3)
  if n!=toca or not Ben.FAMILIAS.has(c.get("familia","")):bien=false;mal.append(id)
  for r in c.get("receta",[]):
   if not Ben.CARTAS.has(r):bien=false;mal.append(id)
 check(bien,"Armas de cinco niveles, apoyos de tres, y todas con familia %s"%str(mal))
 # Toda mejora se consigue de alguna manera, y una sola.
 var origen:Dictionary={}
 for lista in [Ben.INICIALES,Ben.SUELTAS,Ben.TRATOS,Desbloqueos.LEYENDAS.values()]+Desbloqueos.MAPAS.values().map(func(m):return m.values()):
  for id in lista:origen[id]=int(origen.get(id,0))+1
 for id in Ben.CARTAS:
  if Ben.CARTAS[id].has("receta"):origen[id]=int(origen.get(id,0))+1
 check(origen.size()==Ben.CARTAS.size() and origen.values().all(func(n):return n==1),"Cada mejora se consigue de una sola manera (%d)"%origen.size())
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.begin()
 check(g.desbloqueos.ruta.is_empty(),"Las pruebas no tocan lo ganado por nadie")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var b=d.bendiciones
 b.empezar(d,p,{});b.oferta=[];b.extra=0
 # Primera partida: sólo salen las doce, y nunca lo que no cabe.
 var visto:Dictionary={}
 for i in 300:b.niveles={};b.ofrecer(d,p);for id in b.oferta:visto[id]=true
 check(visto.keys().all(func(id):return id in Ben.INICIALES) and visto.size()==Ben.INICIALES.size(),"La primera noche salen las doce de salida (%d)"%visto.size())
 b.niveles={"animas":1,"rebote":1,"abanico":1,"brasas":1};visto={}
 for i in 200:b.ofrecer(d,p);for id in b.oferta:visto[id]=true
 check(b.puestas("arma").size()==4 and visto.keys().all(func(id):return not Ben.CARTAS[id].get("arma",false) or b.nivel(id)>0),"Con los cuatro huecos de arma llenos no sale una quinta")
 b.compras={"mapas":1};check(b.huecos("arma")==5 and b.huecos("apoyo")==4,"Un mapa completado: quinto hueco de arma")
 b.compras={"mapas":2};check(b.huecos("arma")==5 and b.huecos("apoyo")==5,"Dos: quinto de apoyo")
 b.compras={}
 # Evolucionar libera un hueco.
 b.niveles={"animas":5,"explosivas":5,"rebote":1,"abanico":1};b.oferta=["compana"];var antes:int=b.puestas("arma").size();b.elegir(d,p,0);b.oferta=[]
 check(antes==4 and b.puestas("arma").size()==3 and b.nivel("animas")==5,"La evolución funde dos en un hueco: de %d a %d"%[antes,b.puestas("arma").size()])
 # Un solo pacto a la vez.
 b.niveles={"sangre":1};check(not b.cabe("sed") and b.cabe("botas"),"Sólo cabe un pacto")
 # Familias: dos y cuatro.
 b.niveles={"abanico":1};check(b.bono("acero")==0 and b.aviso_familia("gatillo").begins_with("2 DE ACERO"),"La carta avisa de lo que da juntar dos")
 b.niveles={"abanico":1,"gatillo":1};check(b.bono("acero")==1,"Dos de la familia")
 b.niveles={"abanico":1,"gatillo":1,"cargador":1};check(b.aviso_familia("ojo").begins_with("4 DE ACERO"),"Y de lo que da juntar cuatro")
 b.niveles={"abanico":1,"gatillo":1,"cargador":1,"ojo":1};check(b.bono("acero")==2,"Cuatro de la familia")
 b.niveles={}
 # Desbloqueos: se ganan una vez y quedan guardados.
 var q=Desbloqueos.new(RUTA)
 check(q.ganadas().size()==12 and q.superar("plaza",4).is_empty() and q.superar("plaza",5)==["badajo"] and q.superar("plaza",10)==["traca"] and q.superar("plaza",11).is_empty(),"La oleada 10 de la plaza abre TRACA FINAL, una vez")
 check(q.vencer("olivo")==["ojo"] and q.vencer("olivo").is_empty() and q.vencer("romero").is_empty(),"Vencer al bandolero abre OJO CLÍNICO")
 q=Desbloqueos.new(RUTA);check("traca" in q.ganadas() and "ojo" in q.ganadas() and q.ganadas().size()==15,"Y se conserva al cerrar")
 escribir(RUTA,"{roto");check(Desbloqueos.new(RUTA).ganadas().size()==12,"Archivo roto: las doce de salida, sin caerse")
 escribir(RUTA,'{"olas":{"plaza":"x","nada":7},"leyendas":[3],"regaladas":["trampa","cera"]}');check(Desbloqueos.new(RUTA).ganadas().size()==13,"Lo que no existe no cuenta")
 # En plena partida: se anuncia y ya puede salir.
 b.abiertas=g.desbloqueos.ganadas();d.superadas=10;g.abrir_mejoras(true)
 check("traca" in b.abiertas and d.anuncio.contains("TRACA FINAL"),"Se anuncia y entra en el sorteo")
 # Cartera de antes: se puede comprar lo mismo y no se pierde nada.
 escribir(TAB,'{"cr":50010,"cobrado":2500,"niveles":{"brazo":2,"cartas":2,"pactos":1}}')
 var t=Taberna.new(TAB)
 check(t.cr==2001+240+560 and t.cobrado==100 and t.nivel("brazo")==2 and t.nivel("cartas")==0 and t.nivel("pactos")==3,"Cartera antigua: %d CR y lo comprado se queda"%t.cr)
 check(["cera","vino","ojo","racimo","traca","barril","empujon","despensa"].all(func(id):return id in t.viejas) and "sinfin" not in t.viejas,"Quien ya jugaba conserva sus mejoras")
 var otra=Taberna.new(TAB);check(otra.cr==t.cr and otra.viejas.is_empty() and otra.nivel("pactos")==3,"La conversión se hace una sola vez")
 # Punto de control de antes.
 b.niveles={"animas":3};d.ronda=3;d.superadas=3;d.pendientes=0;d.jefe_derrotado=true;sim.enemies.clear();b.oferta=[];b.extra=0;p.p=d.natal;d.zonas.creditos=300
 var ck=Checkpoint.new("user://prueba_builds_%d.save"%Time.get_ticks_usec())
 check(ck.guardar(sim) and ck.restaurar(sim) and sim.arcade.zonas.creditos==300,"Los créditos nuevos se guardan como son")
 for sitio in ck.datos.values():
  if sitio is Dictionary and sitio.has("moneda"):sitio.erase("moneda");sitio.creditos=7500
 check(ck.valido(ck.datos) and ck.restaurar(sim) and sim.arcade.zonas.creditos==300,"Una partida a medias de antes se convierte")
 ck.borrar();borrar()
 g.queue_free();await process_frame
 print("ARCADE BUILDS · ",errores," fallos");quit(errores)
