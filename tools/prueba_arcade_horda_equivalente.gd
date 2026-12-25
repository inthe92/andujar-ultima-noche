extends SceneTree
# Las consultas rápidas de la horda deben responder lo mismo que las sencillas.
# Aquí vive la versión directa de cada una, sólo como referencia.
var errores:=0
var azar:=RandomNumberGenerator.new()
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
# Tejados sin índice: todos los polígonos y todas las tablas, uno por uno.
func en_cubierta(l,p:Vector3)->bool:
 for i in l.tejados.lista.size():
  var t=l.tejados.lista[i]
  if Geometry2D.is_point_in_polygon(l.xy(p),t.pol) and t.caja.has_point(l.xy(p)):return p.y>=l.tejados.suelo(i,l.xy(p))-l.tejados.PASO or l.tejados.tabla_en(p)>-INF
 return l.tejados.tabla_en(p)>-INF
# Bajo cubierta: el segmento a pasos cortos contra la altura de cada faldón. 1 tapa,
# 0 no toca y -1 sólo roza el alero o una cumbrera: ahí las dos respuestas valen.
func forjado(l,a:Vector3,b:Vector3)->int:
 if maxf(a.y,b.y)<8.:return 0
 var n=maxi(1,ceili(l.xy(a).distance_to(l.xy(b))/.1));var peor=0;var toca=false
 for i in l.tejados.lista.size():
  var roce=0
  for k in n+1:
   var p=a.lerp(b,float(k)/n)
   if not Geometry2D.is_point_in_polygon(l.xy(p),l.tejados.lista[i].pol):continue
   var hondo:float=l.tejados.suelo(i,l.xy(p))-p.y
   toca=toca or hondo>0.;roce+=int(hondo>.12)
  peor=maxi(peor,roce)
 return 1 if peor>8 else -1 if toca else 0
func bloqueado(l,p:Vector3,r:float)->bool:
 if l.arcade_bloqueado(p,r):return true
 if p.y>7.:
  for line in l.cells.get(Vector2i((l.xy(p)/8.).floor()),[]):
   if p.y>line[3] or p.y<line[5]:continue
   if l.closest(p,line).distance_squared_to(l.xy(p))<(r+line[2])**2:return true
  return not en_cubierta(l,p) and not l.inside(l.xy(p))
 if p.y>=l.Roof.HEIGHT and l.Roof.on_deck(p):return false
 var q=l.xy(p)
 if not l.BOUNDS.has_point(q):return true
 for line in l.cells.get(Vector2i((q/8.).floor()),[]):
  if p.y>line[3] or p.y<line[5]:continue
  if l.closest(p,line).distance_squared_to(q)<(r+line[2])**2:return true
 return not l.inside(q)
func visible(l,a:Vector3,b:Vector3)->bool:
 if not l.arcade_camino_abierto(a,b) or forjado(l,a,b)>0:return false
 var start=l.xy(a);var end=l.xy(b)
 if start.is_equal_approx(end):return true
 var steps=maxi(1,ceili(start.distance_to(end)/3.));var prev=start
 for i in range(1,steps+1):
  var next=start.lerp(end,float(i)/steps)
  var low=Vector2i((prev.min(next)/8.).floor());var high=Vector2i((prev.max(next)/8.).floor())
  for ix in range(low.x,high.x+1):
   for iz in range(low.y,high.y+1):
    for line in l.cells.get(Vector2i(ix,iz),[]):
     if line[4]!=null:
      if line[4].hit(a,b):return false
     elif line[2]>0:
      var near=Geometry2D.get_closest_point_to_segment(line[0],prev,next)
      var y=lerpf(a.y,b.y,start.distance_to(near)/start.distance_to(end))
      if near.distance_squared_to(line[0])<line[2]*line[2] and y<line[3] and y>=line[5]:return false
     else:
      var crossing=Geometry2D.segment_intersects_segment(prev,next,line[0],line[1])
      if crossing==null:continue
      var height=line[3]
      if l.has_roof and height==l.Roof.RAIL_TOP:
       var x=(l.Roof.FRAME.inverse()*l.v(crossing)).x
       if x>l.Roof.LEFT and x<l.Roof.LADDER:height=l.Roof.HEIGHT
      var y=lerpf(a.y,b.y,start.distance_to(crossing)/start.distance_to(end))
      if y<height and y>=line[5]:return false
  prev=next
 return true
# Dentro de una calzada sólo si también cae en su caja: Godot da por interior
# algún punto alineado con una esquina aunque esté a decenas de metros.
func en_calzada(aceras,q:Vector2)->bool:
 for poligono in aceras.carriles:
  var caja=Rect2(poligono[0],Vector2.ZERO)
  for v in poligono:caja=caja.expand(v)
  if caja.grow(.01).has_point(q) and Geometry2D.is_point_in_polygon(q,poligono):return true
 return false
func punto(l,alto:=1.2)->Vector3:
 var ids=l.nodes.get_point_ids()
 var p:Vector3=l.nodes.get_point_position(ids[azar.randi_range(0,ids.size()-1)])
 return p+Vector3(azar.randf_range(-4.,4.),azar.randf_range(0.,alto),azar.randf_range(-4.,4.))
func estado_sprite(sp:Sprite3D)->Array:
 return [sp.texture,sp.region_enabled,sp.region_rect,sp.flip_h,sp.pixel_size,sp.offset,sp.position,sp.visible,sp.alpha_scissor_threshold]
func run():
 azar.seed=20261225
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var l=sim.level;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1]
 var malos=0;var si=0
 for i in 4000:
  var q=punto(l);var r=[.34,.2,.55,.82][i%4];var debe=bloqueado(l,q,r)
  si+=int(debe);malos+=int(l.blocked(q,r)!=debe)
 check(malos==0 and si>400 and si<3600,"Choque igual en 4000 puntos (%d ocupados, %d distintos)"%[si,malos])
 malos=0;si=0
 for i in 3000:
  var a=punto(l,2.);var b=a+Vector3(azar.randf_range(-28.,28.),azar.randf_range(-.6,.6),azar.randf_range(-28.,28.));var debe=visible(l,a,b)
  si+=int(debe);malos+=int(l.visible(a,b)!=debe and forjado(l,a,b)>=0)
 check(malos==0 and si>150 and si<2850,"Visión igual en 3000 rayos (%d despejados, %d distintos)"%[si,malos])
 malos=0;si=0
 var aceras=l.aceras
 for i in 6000:
  var q=punto(l,0.);var debe=en_calzada(aceras,l.xy(q))
  si+=int(debe);malos+=int((aceras.altura(q)==aceras.CALZADA)!=debe)
 check(malos==0 and si>100,"Calzada igual en 6000 puntos (%d dentro, %d distintos)"%[si,malos])
 # Separación: ninguna pareja que se roce puede faltar en la lista.
 sim.enemies.clear()
 for i in 36:
  sim.add_enemy(p.p+Vector3(azar.randf_range(-5.,5.),0.,azar.randf_range(-5.,5.)),2);dem.configurar(sim.enemies.back(),dem.ESPECIES.keys()[i%16],10)
 sim.preparar_vecinos(1./60.)
 var faltan=0;var roces=0;var pares=0
 for e in sim.enemies:
  var ids=sim.vecinos[e.id].map(func(o):return o.id);pares+=ids.size()
  if e.id in ids:faltan+=1
  for o in sim.enemies:
   if o.id==e.id or e.p.distance_squared_to(o.p)>=.71:continue
   roces+=1;faltan+=int(not o.id in ids)
 check(roces>10 and faltan==0 and pares<36*35,"Vecinos: %d roces, %d perdidos, %d parejas en vez de %d"%[roces,faltan,pares,36*35])
 # Un sprite que se reutiliza debe quedar como uno recién creado.
 dem.precargar()
 var usado=Sprite3D.new();root.add_child(usado);malos=0
 for i in 900:
  var e=sim.enemies[(i/25)%sim.enemies.size()]
  e.phase=azar.randf_range(0.,40.);e.stride=azar.randf_range(0.,1.);e.p=punto(l,.5)
  e.flash=.1 if i%5==0 else 0.;e.charge=.3 if i%7==0 else 0.;e.release=.1 if i%11==0 else 0.
  var cam=e.p+Vector3(azar.randf_range(-9.,9.),1.5,azar.randf_range(-9.,9.));var reloj=azar.randf_range(0.,90.)
  var nuevo=Sprite3D.new()
  var a=dem.dibujar(usado,e,cam,reloj);var b=dem.dibujar(nuevo,e,cam,reloj)
  if a!=b or estado_sprite(usado)!=estado_sprite(nuevo):malos+=1
  nuevo.free()
 check(malos==0,"900 poses sobre un sprite reutilizado, iguales a uno nuevo (%d distintas)"%malos)
 usado.free()
 # Rótulos: la medida recordada es la que saldría al medir otra vez.
 var decor=g.arcade_hud.decor if g.arcade_hud else null
 if decor==null:check(false,"No se encuentra el HUD Arcade")
 else:
  malos=0
  for i in 700:
   var s="OLA %d · RESERVA"%(i%350);var w=40.+float(i%9)*15.;var f=10+i%12
   var sz=f
   while sz>8 and decor.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w-8.:sz-=1
   var medida=decor.encajar(s,w,f)
   if int(medida.x)!=sz or not is_equal_approx(medida.y,decor.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x):malos+=1
  check(malos==0 and decor.medidas.size()<=decor.MAX_MEDIDAS,"Rótulos iguales y memoria acotada (%d medidas)"%decor.medidas.size())
 print("ARCADE HORDA EQUIVALENTE · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
