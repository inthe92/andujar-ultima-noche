extends SceneTree
# --script tools/prueba_romeros.gd -- --centro --solo --historia
const A=preload("res://noche/infectados/mordisco.gd")
const DT=1./60.
var g
var s
var p
var errores=0

func _initialize():run.call_deferred()

func check(ok,label):
 if not ok:
  errores+=1
  push_error(label)

func foto(e,tag):
 var d=e.p-p.p
 g.yaw=atan2(d.x,-d.z)
 g.pitch=-.11
 g.reflect()
 g._process(DT)
 if DisplayServer.get_name()=="headless":return
 for i in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/romeria-"+tag+".png")

func impactos(e,arma,altura,esperados):
 # Dispara contra un blanco inmóvil en Ollerías, sin saltarse la cadencia.
 p.gun=arma
 p.owned|=1<<arma
 p.cool=0.
 p.mag=s.Arms.PISTOL
 p.rifle=s.Arms.CLIP
 p.tube=s.Arms.TUBE
 var dir=p.p.direction_to(e.p)
 p.dir=Vector2(atan2(dir.x,-dir.z),atan2(altura-1.48,p.p.distance_to(e.p)))
 var n=0
 while e.life>0 and n<esperados+1:
  var vida=e.life
  s.shoot(p,dir,dir.cross(Vector3.UP))
  if e.life>=vida:break
  n+=1
  for i in 64:s.Arms.step(p,DT,arma,false,false)
 print(s.Arms.NAMES[arma]," · altura ",altura," · impactos ",n)
 check(n==esperados and e.life<=0,"Umbral de impactos con "+s.Arms.NAMES[arma])

func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.muted=true
 g.begin()
 s=g.sim
 p=s.players[1]
 var m=s.rescue
 p.p=m.targets[m.FIESTA]
 m.advance(s,DT)
 g.get_node("Centro/Enemigos/Prologo/PrimerAgenteOllerias").habilitado=true # fixture aislada para probar infectados
 p.p=m.pistola
 m.use(s)
 s.enemies.clear()
 m.primer_encuentro(s) # fixture de batalla, no reanimación en esta prueba
 var primero=s.enemies[0]
 check(primero.k==s.Clan.POLICE and primero.mordisco.corredor and primero.life==A.VIDA,"Primer encuentro en Ollerías")
 p.p=m.targets[m.VOCES]
 m.use(s)
 m.use(s)
 g.story_view.reset_preview(g)
 m.banner=0.
 var nuevos=s.enemies.filter(func(e):return e.puesto in m.RELEVO and e.has("reparto"))
 print("Relevos ",nuevos.size()," de ",s.enemies.size())
 check(nuevos.size()==12 and s.enemies.size()==27,"Población")
 for e in nuevos:
  check(e.k==m.RELEVO[e.puesto] and e.k not in m.RELEVO,"Tipo de sustituto")
  check(not s.level.blocked(e.p,.6),"Posición libre "+str(e.p))
 var archivo=preload("res://noche/portada/archivo.gd").new()
 archivo.carpeta="user://relevo_%s/"%Time.get_ticks_usec()
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(archivo.carpeta))
 check(archivo.registrar(s,true),"Guardar puestos")
 var ficha=archivo.leer(s)[0]
 var antes=s.enemies.map(func(e):return [e.k,e.puesto,e.life,e.has("mordisco") and e.mordisco.tamborilero])
 g.story_view.limpiar_agentes()
 s.enemies.clear()
 archivo.restaurar(g,ficha)
 p=s.players[1]
 primero=s.enemies[0]
 check(antes==s.enemies.map(func(e):return [e.k,e.puesto,e.life,e.has("mordisco") and e.mordisco.tamborilero]),"Puestos al cargar")
 var dir=DirAccess.open(archivo.carpeta)
 for file in dir.get_files():dir.remove(file)
 DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo.carpeta))
 p.p=Vector3(16,0,-62)
 p.safe=0.
 var inicio=primero.p
 g.reflect()
 for i in 60:
  s.timer+=DT
  s.monsters(DT)
  g.story_view.patrullas(g)
 print("Avance en un segundo ",inicio.distance_to(primero.p))
 check(inicio.distance_to(primero.p)>4.8 and primero.mordisco.corriendo,"Persecución en carrera")
 await foto(primero,"carrera")
 var sombra=g.story_view.agentes[primero.id].pisada
 check(sombra.farola!=null and sombra.nodo.visible and sombra.direccion.length()>.1,"Proyección en Ollerías")
 for e in s.enemies.filter(func(k):return k.puesto in m.RELEVO and k.has("reparto")):
  var actor=g.story_view.agentes[e.id].actor
  check(actor.modelo.scene_file_path.contains("/reparto/"),"Modelo de relevo")
 for i in 145:
  s.timer+=DT
  s.monsters(DT)
  g.story_view.patrullas(g)
  if p.hp<100:break
 check(p.hp==88,"Mordisco al alcanzar al jugador")
 p.p=primero.p+Vector3(1.2,0,1.6)
 for valores in [[0,1.55,5],[0,.94,8],[1,1.25,5],[4,1.55,5]]:
  var blanco=primero.duplicate()
  blanco.mordisco=A.new(false,true)
  s.enemies=[blanco]
  impactos(blanco,valores[0],valores[1],valores[2])
 g.queue_free()
 await process_frame
 print("Relevos de Historia · fallos ",errores)
 quit(int(errores>0))
