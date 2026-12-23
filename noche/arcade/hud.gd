extends RefCounted
const Arms=preload("res://noche/armas.gd")
const GOLD=Color("#ffce57")
const WHITE=Color("#fff2db")
const RED=Color("#ff5a37")
const DARK=Color("#170c17ee")
const GUNS=Arms.ARCADE_NAMES
const RECORD="user://arcade-record.txt"
var record:=0
func _init():
 if FileAccess.file_exists(RECORD):record=maxi(0,int(FileAccess.get_file_as_string(RECORD)))
func reiniciar():pass
func guardar(score:int):
 if score<=record:return
 record=score
 var f=FileAccess.open(RECORD,FileAccess.WRITE)
 if f:f.store_string(str(record))
func dibujar(g):
 var w:float=g.hud.size.x;var h:float=g.hud.size.y
 var cx=w*.5
 var d=g.sim.arcade
 if d==null:return
 if g.state=="title":
  # Aviso único, instantáneo, sin vídeo, logo ni introducción narrativa.
  g.bar(0,0,w,h,Color("#090609"))
  var fs=clampi(int(w/33.),14,27)
  g.txt("AVISO IMPORTANTÍSIMO",cx,h*.20,clampi(int(w/22.),22,40),RED)
  g.txt("Este juego es ficción y humor negro.",cx,h*.35,fs,WHITE)
  g.txt("Si alguien se siente ofendido,",cx,h*.45,fs,WHITE)
  g.txt("lo sentimos muchísimo. De verdad.",cx,h*.51,fs,WHITE)
  g.txt("Bueno… que os den.",cx,h*.64,clampi(int(w/24.),21,36),GOLD)
  g.txt("INTRO / CLIC / A PARA JUGAR",cx,h*.83,clampi(int(w/37.),13,19),WHITE)
  g.txt("MÚSICA: DAVID KBD · CC BY 4.0",cx,h*.96,12,Color("#a69c96"))
  return
 var pad=72.
 var y=h-pad
 if g.state=="play":
  g.draw_gun(w,h,y)
  g.screen_damage.veil(g.hud,Vector2(w,y),g.hp,g.clock)
  g.draw_reticle()
  # Upper score and wave only; no compass, objectives or long text.
  g.bar(cx-minf(160.,w*.38),4.,minf(320.,w*.76),49.,DARK)
  g.txt(("OLA %02d · INFINITO · RESTAN %d"%[d.ronda,d.restantes(g.sim)]) if d.victoria else ("OLA %02d/%02d   ·   RESTAN %d"%[d.ronda,d.FINAL_OLA,d.restantes(g.sim)]),cx,24.,18,GOLD)
  g.txt("%07d PTS"%d.puntuacion,cx,45.,19,WHITE)
  g.txt("%d CR"%d.zonas.creditos,minf(w*.18,114.),25.,18,GOLD)
  var fps=Engine.get_frames_per_second()
  g.txt("%d FPS"%fps,w-52.,20.,12,Color("#8df5a4") if fps>=120 else GOLD)
  if d.combo>1 and d.combo_tiempo>0.:
   g.txt("RACHA ×%d"%d.combo,cx,82.,28,RED)
   g.bar(cx-64,87,128.*d.combo_tiempo/3.7,4.,GOLD)
  if d.caos_tiempo>0.:
   var x=w*.13
   g.txt("CAOS  ×2",x,101.,19,RED)
   g.bar(x-48,107.,96.*clampf(d.caos_tiempo/8.,0.,1.),5.,GOLD)
  if d.aviso>0.:
   g.txt(d.anuncio,cx,115.,clampi(int(w/41.),12,20),WHITE)
  var z=d.zonas
  var ruta="%d/5 · %s"%[z.zona+1,z.NOMBRES[z.zona]]
  if not z.final_abierto():ruta+="  →  %s · %d CR"%[z.siguiente(),z.precio()]
  else:ruta+=" · "+("SUPERVIVENCIA INFINITA" if d.victoria else "SUPERA LA OLA 20 EN LA PLAZA")
  g.txt(ruta,cx,y-15.,clampi(int(w/55.),10,16),GOLD)
  if z.cerca(g.sim.players[1].p):
   var prompt="E / Y · ABRIR POR %d CR"%z.precio() if z.creditos>=z.precio() else "FALTAN %d CR"% (z.precio()-z.creditos)
   if d.superadas<z.requisito():prompt="SUPERA LA OLA %d"%z.requisito()
   g.txt(prompt,cx,h*.58,clampi(int(w/32.),14,23),WHITE)
  if g.weapon.get("impulso_aire",false):
   g.txt("¡IMPULSO!",cx,h*.67,20,Color("#48ebff"))
  g.bar(0,y,w,pad,DARK)
  g.bar(0,y,w,3.,RED)
  var p=g.weapon
  var municion="∞"
  match g.gun:
   Arms.SHOTGUN:municion="%d / %d"%[p.tube,maxi(0,p.ammo-p.tube)]
   Arms.RIFLE:municion="%d / %d"%[p.rifle,p.reserve]
   Arms.SIDEARM:municion="%d / ∞"%p.mag
   Arms.BRUSH:municion="∞"
   Arms.SHAKER:municion="∞"
  if g.gun>=Arms.COUNT:municion="%d / ∞"%Arms.loaded(p)
  for i in 4:
   var at=w*(float(i)+.5)/4.
   g.txt(["VIDA","ARMADURA",GUNS[g.gun],"BAJAS"][i],at,y+22,13,GOLD)
   g.txt([str(g.hp),str(g.armour),municion,str(g.killed)][i],at,y+51,25,RED if i==0 and g.hp<30 else WHITE)
  if d.caos_tiempo>0.:
   g.bar(0,y-3,w,3.,GOLD)
  var r=d.resaca
  var x2=w*.13;var ancho=minf(176.,w*.23)
  g.txt("NV %d · %d/%d XP"%[r.nivel,r.xp,r.coste()],x2,53.,14,Color("#4de6ff"))
  g.bar(x2-ancho*.5,58.,ancho,5.,DARK)
  g.bar(x2-ancho*.5,58.,ancho*clampf(float(r.xp)/r.coste(),0.,1.),5.,Color("#4de6ff"))
  g.txt("SIGUIENTE ARMA: "+arma_siguiente(r.nivel),x2,76.,clampi(int(w/100.),9,12),WHITE)
  g.txt("%02d:%02d"%[int(g.sim.timer)/60,int(g.sim.timer)%60],w-52.,37.,13,WHITE)
  var j=0
  for i in range(3,8):
   if r.rangos[i]==0:continue
   g.txt(("%s ★"%r.EVOLUCIONES[i][1]) if r.evolucionados.has(i) else "%s %d"%[r.TITULOS[i],r.rangos[i]],w-minf(w*.17,125.),48.+18.*j,clampi(int(w/90.),9,13),r.color(i))
   j+=1
  if r.aviso_t>0.:g.txt(r.aviso,cx,h*.25,clampi(int(w/34.),12,24),Color("#4de6ff"))
  if r.pendiente():dibujar_ofertas(g,r,w,h)
  elif g.touch:g.draw_pad()
  return
 g.bar(0,0,w,h,Color("#100817ed"))
 g.txt("PAUSA" if g.state=="pause" else ("¡ANDÚJAR CONQUISTADA!" if g.state=="won" else "TE HAS QUEDADO SECO"),cx,h*.29,clampi(int(w/17.),24,44),RED)
 g.txt("%07d PUNTOS"%d.puntuacion,cx,h*.42,30,GOLD)
 g.txt("OLA %d   ·   %d BAJAS   ·   RACHA %d"%[d.ronda,g.killed,d.mejor_combo],cx,h*.53,16,WHITE)
 g.txt("RÉCORD %d"%record,cx,h*.62,17,GOLD)
 g.txt("E / Y: INFINITO · INTRO / A: NUEVA PARTIDA" if g.state=="won" else "INTRO / A PARA "+("CONTINUAR" if g.state=="pause" else "OTRA RONDA"),cx,h*.78,17,WHITE)

func dibujar_ofertas(g,r,w:float,h:float):
 g.bar(0,0,w,h,Color("#0c0819f2"))
 g.txt("¡SUBES DE NIVEL!",w*.5,h*.14,clampi(int(w/24.),24,48),GOLD)
 g.txt("NIVEL %d · ELIGE TU PRÓXIMA LOCURA"%r.nivel,w*.5,h*.24,clampi(int(w/40.),13,23),WHITE)
 for i in r.ofertas.size():
  var id:int=r.ofertas[i]
  var left=w*(float(i)/3.+.025);var cw=w*.283
  var centre=left+cw*.5;var top=h*.32;var height=h*.43
  var col=r.color(id)
  g.bar(left-3,top-3,cw+6,height+6,col if i==r.seleccion else Color("#63566b"))
  g.bar(left,top,cw,height,Color("#1c1729"))
  g.txt(str(i+1),centre,top+height*.19,clampi(int(w/27.),21,40),col)
  g.txt(r.titulo(id),centre,top+height*.43,clampi(int(w/68.),11,19),col)
  g.txt(r.rango_texto(id),centre,top+height*.57,clampi(int(w/62.),12,20),WHITE)
  g.txt(r.descripcion(id),centre,top+height*.72,clampi(int(w/80.),10,16),WHITE)
  if not r.pista(id).is_empty():g.txt(r.pista(id),centre,top+height*.88,clampi(int(w/96.),9,13),Color("#92b5cd"))
 g.txt("1 / 2 / 3  ·  CLIC  ·  ← → + A",w*.5,h*.86,clampi(int(w/49.),12,21),GOLD)

func arma_siguiente(n:int)->String:
 for i in Arms.ARCADE_COUNT:
  if Arms.ARCADE_NIVELES[i]>n:return "%s NV%d"%[Arms.ARCADE_NAMES[i],Arms.ARCADE_NIVELES[i]]
 return "COMPLETO"
