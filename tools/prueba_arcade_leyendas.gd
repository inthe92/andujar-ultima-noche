extends SceneTree
# Jefes de leyenda: arte completo, orden por partida, avisos antes del daño,
# parejas, entierro, cura, peste y rastro. Usa el director y el bucle reales.
const Arms=preload("res://noche/armas.gd")
const Leyendas=preload("res://noche/arcade/leyendas.gd")
const Archivo=preload("res://noche/arcade/archivo_leyendas.gd")
const Checkpoint=preload("res://noche/arcade/checkpoint.gd")
var errores=0
var g;var sim;var d;var p
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func sitio()->Vector3:
 # Un hueco despejado con calle alrededor.
 for q in d.puntos:
  var bien=true
  for i in 8:
   var v=Vector3(cos(i*TAU/8.),0,sin(i*TAU/8.))*7.
   if sim.level.blocked(q+v,.6) or not sim.level.visible(q+Vector3.UP,q+v+Vector3.UP):bien=false;break
  if bien:return q
 return d.natal
func sacar(alias:String,ola:int):
 sim.enemies.clear();sim.bolts.clear();d.leyendas.limpiar()
 d.leyendas.orden=[alias,alias,alias,alias];d.ronda=ola;d.superadas=ola-1;d.pendientes=1;d.elite_pendiente=false;d.jefe_derrotado=false;d.pausa=0.
 p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_invul=0.
 var ok=d.sacar_jefe(sim,p)
 return d.leyendas.jefes[0] if ok else null
func tic(dt:=.05):
 sim.timer+=dt;p.hurt=maxf(0.,p.hurt-dt);sim.monsters(dt);d.leyendas.actualizar(sim,d,p,dt);d.resaca.area.actualizar(sim,dt)
func situar(e,dist:float):
 e.p=centro+Vector3(dist,0,0);e.p.y=sim.level.surface(e.p.x,e.p.z,centro.y);p.p=centro;p.v=Vector3.ZERO
var centro:Vector3
func ejecutar(e):
 for i in 40:
  d.resaca.reducir_vida(e,99999.)
  if e.jefe_fase==3 and e.jefe_stun>0.:break
  e.jefe_stun=0.
 e.jefe_stun=e.jefe_stun_total-1.;d.resaca.dano(sim,d,p,e,10.,-1,true)
func run():
 g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin();sim=g.sim;d=sim.arcade;p=sim.players[1];centro=sitio()
 var dem=d.demonios
 for a in Leyendas.JEFES+["egilona"]:
  var m:Dictionary=dem.manifest.get(a,{})
  var poses:Array=[]
  for at in Leyendas.ATAQUES[a].values():poses.append_array(at.poses)
  check(not m.is_empty() and poses.all(func(x):return m.frames.has(x)) and m.states.death.size()>=4,"Arte completo: "+a)
  check(m.frames.DIRECCION["3"].name=="VISTA7" and m.frames.DIRECCION["5"].name=="VISTA5","Giro correcto: "+a)
 check(Leyendas.ATAQUES.values().all(func(x):return x.values().all(func(at):return at.prep>=.5)),"Todos los ataques avisan al menos medio segundo")
 # Orden
 var vistos={};var parejas=0;var repetidos=0
 for i in 60:
  d.leyendas.barajar(d.rng);var o:Array=d.leyendas.orden
  if Leyendas.DESDE.has(o[0]):parejas+=1
  for a in o:
   if o.count(a)>1:repetidos+=1
   vistos[a]=true
 check(vistos.size()==Leyendas.JEFES.size() and parejas==0 and repetidos==0,"Orden variado, sin repetir y sin parejas en la ola 3")
 # Turnos: en dos partidas completas salen los ocho, y se recuerda al cerrar.
 var turnos=true
 for i in 30:
  Leyendas.vistos=[];var salidos={}
  for partida in 2:
   d.leyendas.barajar(d.rng)
   for a in d.leyendas.orden:salidos[a]=true;Leyendas.presentar(a)
  turnos=turnos and salidos.size()==Leyendas.JEFES.size()
 check(turnos,"Nadie repite hasta que han salido los ocho")
 var memoria="user://qa-turnos-%d.json"%Time.get_ticks_usec()
 Leyendas.recordar(memoria);Leyendas.presentar("olivo");Leyendas.presentar("bruja");Leyendas.recordar(memoria)
 check(Leyendas.vistos.size()==2 and "olivo" in Leyendas.vistos,"Los turnos se recuerdan entre sesiones")
 var f=FileAccess.open(memoria,FileAccess.WRITE);f.store_string("{\"vistos\":[3,\"nadie\",");f.close();Leyendas.recordar(memoria)
 check(Leyendas.vistos.is_empty(),"Un archivo de turnos roto se ignora")
 DirAccess.remove_absolute(ProjectSettings.globalize_path(memoria));Leyendas.recordar("");Leyendas.vistos=[]
 check([5,10,15,20,1,2,4].all(func(o):return d.leyendas.jefe_de(o)==""),"Los grandes jefes y el resto de olas no cambian")
 # Cada ataque: sin daño durante el aviso, daño si te quedas y no si te apartas.
 for a in Leyendas.JEFES+["egilona"]:
  for id in Leyendas.ATAQUES[a]:
   var row:Dictionary=Leyendas.ATAQUES[a][id]
   if row.tipo in ["grito","cura","humo"]:continue
   for quieto in [true,false]:
    var e=sacar("decapitado" if a=="egilona" else a,12)
    if a=="egilona":e=d.leyendas.pareja_viva(e)
    for o in sim.enemies:
     if o.id!=e.id:o.life=0.;o.dead=0.
    sim.enemies=sim.enemies.filter(func(o):return o.life>0.)
    var lejos:float=clampf((row.de+minf(row.a,8.))*.5,2.4,7.) if row.tipo in ["abanico","cabeza","peste","tierra","raices"] else 2.6
    situar(e,lejos);e.delay=99.;tic()
    d.leyendas.iniciar(sim,d,e,p,id)
    var antes=p.hp;var limpio=true;var t=0.;var sentido=1.
    while t<5. and (e.ley.ataque!="" or not sim.bolts.is_empty() or not d.leyendas.nubes.is_empty()):
     if e.ley.paso==0 and t<row.prep*.7 and p.hp<antes:limpio=false
     # A los abanicos se les esquiva al salir; a lo demás, en cuanto avisa.
     if not quieto and t>(row.prep if row.tipo=="abanico" else .2):
      var fuera=Vector3(0,0,1.) if row.tipo!="cono" and row.tipo!="area" else Vector3(-1.,0,.35).normalized()
      # Al llegar al borde del hueco despejado, da la vuelta.
      if p.p.distance_to(centro)>6.2:sentido=-1.
      p.p+=fuera*sentido*6.2*.05;p.p.y=sim.level.surface(p.p.x,p.p.z,centro.y)
     tic();e.delay=99.;t+=.05
    if quieto:check(limpio and p.hp<antes,"%s · %s avisa y alcanza (%d)"%[a,id,antes-p.hp])
    else:check(p.hp==antes,"%s · %s se esquiva corriendo"%[a,id])
 # Entierro
 var s=sacar("serpiente",7);situar(s,6.);d.leyendas.iniciar(sim,d,s,p,"tierra")
 while not s.enterrado:tic()
 var vida=s.life;d.resaca.dano(sim,d,p,s,200.,Arms.RIFLE)
 check(s.life==vida and s.arcade_held and d.jefe(sim)==s,"Bajo tierra no se le puede dar, pero su barra sigue")
 d.reloj_vigilancia=9.;d.vigilar_rezagados(sim,p,.1)
 check(s.enterrado and s.arcade_held,"La vigilancia de rezagados no la desentierra")
 var aviso=false
 for i in 80:
  tic();aviso=aviso or d.resaca.area.indice(s.id)>=0
  if not s.enterrado:break
 check(aviso and not s.enterrado and not s.arcade_held and not sim.level.blocked(s.p,.41),"Sale avisando y en un sitio libre")
 # Nunca se queda bajo tierra si la derriban o vuelve a empezar
 d.leyendas.iniciar(sim,d,s,p,"tierra");while not s.enterrado:tic()
 s.jefe_fase=1;tic();check(not s.enterrado and not s.arcade_held,"Un derribo la saca del túnel")
 # Peste
 var c=sacar("comediante",12);situar(c,6.);c.delay=99.;d.leyendas.iniciar(sim,d,c,p,"peste")
 var hubo=0
 for i in 60:
  tic();c.delay=99.;hubo=maxi(hubo,d.leyendas.nubes.size())
 check(hubo>=1,"La peste deja una nube")
 for i in 120:tic();c.delay=99.
 check(d.leyendas.nubes.is_empty(),"La nube se disipa")
 # Cabeza de ida y vuelta
 var k=sacar("decapitado",12);var reina=d.leyendas.pareja_viva(k);reina.delay=99.;reina.p=centro+Vector3(0,0,30)
 situar(k,6.);p.p+=Vector3(0,0,3.);d.leyendas.iniciar(sim,d,k,p,"cabeza");p.p+=Vector3(0,0,3.5)
 var volo=false;var volvio=false
 for i in 90:
  tic();reina.delay=99.;k.delay=99. if k.ley.ataque=="" else 0.
  volo=volo or d.leyendas.cabezas.has(k.id)
  if volo and k.pose_ley=="ACCION6":volvio=true;break
 check(volo and volvio and sim.bolts.is_empty(),"Lanza la cabeza y la recoge")
 # Cura
 situar(k,3.);reina.p=k.p+Vector3(0,0,2.);k.life=k.jefe_vida*.80;k.delay=99.;reina.delay=0.
 check(d.leyendas.elegir(sim,d,reina,true,4.)=="cura","Egilona cura si él está herido")
 d.leyendas.iniciar(sim,d,reina,p,"cura")
 for i in 40:tic();k.delay=99.
 check(is_equal_approx(k.life,k.jefe_vida*.90),"Cura un décimo de la vida")
 k.life=k.jefe_vida*.70;k.jefe_fase=1;tic();reina.ley.espera.clear()
 check(d.leyendas.elegir(sim,d,reina,true,4.)!="cura","La cura no deshace un derribo")
 k.life=k.jefe_vida*.45;reina.delay=0.;d.leyendas.iniciar(sim,d,reina,p,"cura");var previa=k.life;tic()
 d.resaca.reducir_vida(reina,reina.jefe_vida*.10);tic()
 check(reina.ley.ataque=="" and k.life==previa,"Dispararle corta la cura")
 # Pareja
 for a in ["atlante","decapitado"]:
  var uno=sacar(a,12);var dos=d.leyendas.pareja_viva(uno)
  check(dos!=null and d.vivos(sim)==2 and d.pendientes==0,"Salen los dos: "+a)
  var rapido=dos.brutal_velocidad;ejecutar(uno)
  check(uno.life<=0. and not d.jefe_derrotado and dos.enfurecido and dos.brutal_velocidad>rapido and d.jefe(sim)==dos,"Cae uno y el otro se enfurece: "+a)
  d.tras_tick(sim);check(d.superadas==11,"La oleada no acaba con uno en pie")
  ejecutar(dos);check(dos.life<=0. and d.jefe_derrotado,"Con los dos caídos termina: "+a)
 # Bruja: desaparece y vuelve a la vista, nunca encima
 var bruja=sacar("bruja",7);var bien=true;var movida=0
 for i in 12:
  situar(bruja,3.);bruja.delay=99.;d.leyendas.iniciar(sim,d,bruja,p,"humo");var de:Vector3=bruja.p
  while bruja.ley.ataque!="":tic()
  if bruja.p.distance_to(de)>2.:movida+=1;bien=bien and bruja.p.distance_to(p.p)>4.5 and not sim.level.blocked(bruja.p,.41)
 check(bien and movida>=10,"El humo la lleva a un sitio libre y a distancia (%d/12)"%movida)
 # Olivo: las raíces salen donde estabas, varias veces, y dejan sus púas
 var arbol=sacar("olivo",7);situar(arbol,6.);arbol.delay=99.;d.leyendas.iniciar(sim,d,arbol,p,"raices")
 var sitios={}
 for i in 100:
  sitios[arbol.ley.sitio]=true;p.p.z=centro.z+sin(i*.12)*4.;tic();arbol.delay=99.
  if arbol.ley.ataque=="":break
 check(sitios.size()==2 and d.leyendas.brotes.size()>=5,"Raíces en dos tandas, cada una en su sitio (%d)"%sitios.size())
 for i in 30:tic();arbol.delay=99.
 check(d.leyendas.brotes.is_empty(),"Las púas se retiran")
 # Santa Compaña: la campana trae ánimas
 var guia=sacar("compania",12);situar(guia,6.);d.leyendas.llamar(sim,d,guia,p,"anima")
 var animas=sim.enemies.filter(func(o):return o.brutal=="anima")
 check(animas.size()==2 and animas.all(func(o):return o.lanzador_arcade and o.brutal_proyectil==Leyendas.LLAMA),"La campana llama a las ánimas")
 # Nodriza: refuerzos acotados, farolas y rastro
 var n=sacar("nodriza",7);check(d.leyendas.apagon>0.,"Entra apagando las farolas")
 for i in 8:
  n.ley.espera.clear();d.leyendas.llamar(sim,d,n,p)
 check(d.vivos(sim)<=1+Leyendas.MAX_SIERVOS and d.vivos(sim)>1,"El grito trae refuerzos con tope")
 for vez in 12:
  for o in sim.enemies:
   if o.id!=n.id:o.life=0.
  d.leyendas.llamar(sim,d,n,p)
 check(d.leyendas.siervos<=Leyendas.SIERVOS_TOTAL,"Refuerzos limitados en toda la pelea")
 sim.enemies=[n];situar(n,3.);var premios=d.acciones.premios.size();ejecutar(n)
 check(d.leyendas.huellas.size()>8 and d.acciones.premios.size()==mini(premios+1,d.acciones.MAX_PREMIOS) and d.leyendas.huellas.back()[0].distance_to(d.acciones.premios.back().p)<1.5,"Sus huellas llevan hasta el premio (%d)"%d.leyendas.huellas.size())
 sim.enemies.clear();d.tras_tick(sim);check(d.superadas==7 and "HUELLAS" in d.anuncio,"El rastro se anuncia")
 # Guardado
 d.leyendas.barajar(d.rng);var orden:Array=d.leyendas.orden.duplicate();p.hp=90
 var ruta="user://qa-leyendas.dat";var cp=Checkpoint.new(ruta)
 check(cp.guardar(sim),"Se guarda con leyendas")
 d.leyendas.barajar(d.rng);cp=Checkpoint.new(ruta)
 check(cp.restaurar(sim) and d.leyendas.orden==orden,"Al continuar salen los mismos jefes")
 var viejo=cp.datos.duplicate(true);viejo.erase("leyendas");check(cp.valido(viejo),"Un guardado anterior sigue valiendo")
 viejo.leyendas=["nadie","x","y","z"];check(not cp.valido(viejo),"Un orden manipulado se rechaza")
 cp.borrar()
 # Dibujo: cada pose de ataque resuelve su textura
 var sp=Sprite3D.new();g.city.add_child(sp);var todo=true
 for a in Leyendas.JEFES+["egilona"]:
  sim.add_enemy(centro,2);var e=sim.enemies.back();dem.configurar(e,a,7);d.leyendas.preparar(e)
  for at in Leyendas.ATAQUES[a].values():
   for pose in at.poses:e.pose_ley=pose;todo=todo and dem.dibujar(sp,e,centro+Vector3(0,1,5),1.) and dem.ficha(e,centro+Vector3(0,1,5),1.).frame==pose
 check(todo,"Todas las poses se dibujan")
 d.leyendas.render(g,.05)
 # Memoria: sólo quedan cargados los jefes de esta oleada y la siguiente.
 d.leyendas.orden=["nodriza","decapitado","bruja","olivo"]
 for r in range(1,21):
  d.leyendas.precargar(dem,r)
  for i in 200:
   if dem.precargar_paso(r+1,2,1000000)==0:break
  var listos=true
  var a=d.leyendas.jefe_de(r)
  for alias in Leyendas.SEQUITO.get(a,[a]):
   if a!="":listos=listos and dem.manifest[alias].files.keys().all(func(f):return dem.cache.has(dem.ROOT_PROPIO+alias+"/"+f))
  if a!="":check(listos,"Cargado antes de salir: "+a)
 var restos=0
 for alias in Leyendas.JEFES+["egilona"]:
  for frame in dem.manifest[alias].files:restos+=int(dem.cache.has(dem.ROOT_PROPIO+alias+"/"+frame))
 check(restos==0,"Las láminas de los jefes vencidos se sueltan (%d)"%restos)
 # Archivo de la portada
 var ids=Archivo.FICHAS.map(func(x):return x.id);ids.sort();var todos=Leyendas.JEFES.duplicate();todos.sort()
 check(ids==todos,"El archivo cuenta a los ocho jefes")
 g.stop("title");var m=g.menu_arcade;m.persistir=false
 for tam in [Vector2i(1280,720),Vector2i(844,390),Vector2i(667,375),Vector2i(390,844),Vector2i(360,640)]:
  root.size=tam;await process_frame;g.fit_window();m.abrir_leyendas();var w:float=g.hud.size.x;var h:float=g.hud.size.y;var cabe=true;var menor=99
  for i in Archivo.FICHAS.size():
   m.leyenda=i
   var hoja=Rect2(w*.04,h*.405,w*.92,h*.455) if h>w else Rect2(w*.40,h*.135,w*.565,h*.70)
   var cab=clampi(int(minf(w,h)*.052),20,30);var margen=clampf(hoja.size.x*.045,14.,30.)
   var hueco=Vector2(hoja.size.x-margen*2.,hoja.size.y-10.-cab*2.95)
   var datos=g.arcade_hud.archivo.maquetar(g.arcade_hud.decor,Archivo.FICHAS[i],hueco)
   menor=mini(menor,datos[2]);cabe=cabe and (datos[3].size()+datos[4].size()+1.4)*datos[2]*1.27<=hueco.y+2.
  for i in 3:
   var r:Rect2=m.rectangulo(g,i);cabe=cabe and Rect2(Vector2.ZERO,g.hud.size).encloses(r)
   for j in i:cabe=cabe and not r.intersects(m.rectangulo(g,j))
  check(cabe and menor>=13,"Las historias caben en %s, letra %d"%[g.hud.size,menor])
 m.leyenda=0;m.activar(g,0);check(m.leyenda==7,"Anterior da la vuelta")
 m.activar(g,1);check(m.leyenda==0,"Siguiente da la vuelta")
 m.horizontal(g,1);check(m.leyenda==1,"Las flechas pasan página")
 m.activar(g,2);check(m.vista=="principal","Volver a la portada")
 var antes=Archivo.destacada();Archivo.primera+=1;check(Archivo.destacada()!=antes,"La portada las alterna")
 print("ARCADE LEYENDAS · %d fallos"%errores)
 quit(1 if errores else 0)
