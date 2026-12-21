extends SceneTree
# Toma de revisión del primer encuentro. Simula las entradas del jugador a 60 Hz.
# godot --fixed-fps 30 --write-movie revision/ollerias.avi --script tools/toma_ollerias.gd -- --centro --solo --historia
var g
var s
var p
var m
var enemigo
var primer=-1.
var detectado=-1.
var fin=-1.
var cmd={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"gun":0,"fast":false,"reload":false}
var frame=0
var ultimo=-1
func _initialize():run.call_deferred()
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.begin()
 g.muted=false
 s=g.sim
 p=s.players[1]
 m=s.rescue
 p.p=m.targets[0]
 m.advance(s,.1)
 m.elapsed_act=14.
 m.elapsed=18.
 p.p=m.pistola
 m.use(s)
 m.advance(s,.1)
 m.banner=0.
 enemigo=s.enemies[0]
 print("pistola ",p.p," e ",enemigo.p)
 p.p=Vector3(32,0,-44)
 g.story_view.reset_preview(g)
 g.yaw=-.73
 g.pitch=-.22
 g.reflect()
 while frame<660:
  for i in 2:tick(frame/30.+i/60.)
  g._process(1./30.)
  if fin>0 and frame/30.-fin>2.9:break
  frame+=1
  await process_frame
 g.queue_free()
 await process_frame
 await process_frame
 quit()
func tick(t):
 var d=enemigo.p-p.p
 var dist=d.length()
 if m.fallo_ollerias>0. and primer<0.:primer=t
 if enemigo.awake and detectado<0.:detectado=t
 if enemigo.life<=0 and fin<0.:fin=t
 var estado=enemigo.mordisco.estado
 if frame%30==0 or estado!=ultimo:
  print("%.2f "%t,p.p," z ",enemigo.p," d %.2f "%dist,"fase ",estado," hp ",p.hp," mag ",p.mag," vida ",enemigo.life," luz ",primer)
  ultimo=estado
 var mira=atan2(d.x,-d.z)
 var altura=1.49
 var inclinacion=atan2(altura-1.48,dist)-.062
 if detectado<0.:
  mira=-.78+.054*sin(t*1.72)
  inclinacion=-.19+.163*smoothstep(0.,2.8,t)
  if primer>0.:
   var giro=sin(PI*clampf((t-primer)/1.9,0.,1.))
   mira-=.23*giro
   inclinacion+=.142*giro
 elif fin>0.:
  inclinacion-=.38*smoothstep(fin+.1,fin+1.6,t)
 else:
  inclinacion=atan2(altura-1.48,dist)+.015*cos(t*4.)
 g.yaw=lerp_angle(g.yaw,mira,.123)
 g.pitch=lerpf(g.pitch,inclinacion,.093)
 cmd.dir=Vector2(g.yaw,g.pitch)
 cmd.axes=Vector2.ZERO
 if detectado<0. and t>.48:
  cmd.axes=Vector2.UP*(.76 if primer<0. else .57)
  if primer>0 and t-primer<1.38:cmd.axes=Vector2.ZERO
 elif detectado>0 and t-detectado>1.55 and (fin<0. or t-fin<.38):
  cmd.axes=Vector2(-.52,.68) if fin<0. else Vector2.DOWN*.66
 cmd.fire=fin<0. and detectado>0. and t-detectado>3.55 and (p.shots>=2 or fposmod(t-detectado-3.55,.47)<.09)
 s.step({1:cmd},1./60.)
 g.reflect()
