extends RefCounted
const Arms=preload("res://noche/armas.gd")
const ArteRomero=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const GOLD=Color("#ffce57")
const WHITE=Color("#fff2db")
const RED=Color("#ff5a37")
const DARK=Color("#25221ded")
const GUNS=Arms.ARCADE_NAMES
const RECORD="user://arcade-record.txt"
var decor=preload("res://noche/arcade/hud_romero.gd").new()
var mostrar_fps:=true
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
 var pad=decor.altura(w,h)
 var y=h-pad
 if g.state=="play":
  g.draw_gun(w,h,y)
  g.screen_damage.veil(g.hud,Vector2(w,y),g.hp,g.clock)
  g.draw_reticle()
  # Estadísticas dentro de un marco continuo del mismo material inferior.
  var r=d.resaca
  var banner=decor.superior(g,d,w,h,mostrar_fps,arma_siguiente(r.nivel))
  if d.aviso>0.:
   g.txt(d.anuncio,cx,banner+25.,clampi(int(w/41.),12,20),WHITE)
  var boss=d.jefe(g.sim)
  if boss!=null:
   var ancho=minf(w*.48,440.);var base=banner+65. if r.aviso_t>0. else (banner+38. if d.aviso>0. else banner+9.)
   g.bar(cx-ancho*.5-2.,base,ancho+4.,24.,Color("#21110de8"))
   g.bar(cx-ancho*.5,base+15.,ancho,7.,Color("#492822"))
   var demonio=ArteRomero.icono(ArteRomero.DEMONIO)
   if demonio:g.hud.draw_texture_rect(demonio,Rect2(cx-ancho*.5-29.,base-1.,27.,27.),false)
   g.bar(cx-ancho*.5,base+15.,ancho*clampf(float(boss.life)/float(boss.jefe_vida),0.,1.),7.,RED)
   g.txt("%s · %d / %d"%[boss.jefe_nombre,maxi(0,ceili(boss.life)),boss.jefe_vida],cx,base+12.,clampi(int(w/83.),10,15),GOLD)
  var z=d.zonas
  var ruta="%d/5 · %s"%[z.zona+1,z.NOMBRES[z.zona]]
  if not z.final_abierto():ruta+="  →  %s · %d CR"%[z.siguiente(),z.precio()]
  else:ruta+=" · "+("SUPERVIVENCIA INFINITA" if d.victoria else "SUPERA LA OLA 20 EN LA PLAZA")
  g.txt(ruta,cx,y-29.,clampi(int(w/55.),10,16),GOLD)
  if z.cerca(g.sim.players[1].p):
   var prompt="E / Y · ABRIR POR %d CR"%z.precio() if z.creditos>=z.precio() else "FALTAN %d CR"% (z.precio()-z.creditos)
   if d.superadas<z.requisito():prompt="SUPERA LA OLA %d"%z.requisito()
   g.txt(prompt,cx,h*.58,clampi(int(w/32.),14,23),WHITE)
  if g.weapon.get("impulso_aire",false):
   g.txt("¡IMPULSO!",cx,h*.67,20,Color("#48ebff"))
  decor.dibujar(g,d,w,h,y)
  var p=g.weapon
  var status="G / ↑: %d PETARDOS"%p.get("arcade_granadas",0)
  if p.get("arcade_dual",false):status+=" · DUAL"
  if p.get("arcade_berserk",0.)>0.:status+=" · BERSERK"
  if p.get("arcade_invul",0.)>0.:status+=" · INVULNERABLE"
  if p.get("arcade_escudo",-1)>=0:
   status+=" · ESCUDO %d"%p.arcade_escudo_hp
   var retenido=d.acciones.buscar_escudo(g.sim,p)
   if retenido!=null:
    var info=d.demonios.info_frame(retenido,g.pos,g.clock)
    if not info.is_empty():
     var tam:Vector2=info.tex.get_size();var alto=w*.15;var ancho=alto*tam.x/tam.y
     g.hud.draw_texture_rect(info.tex,Rect2(w*.13,y-alto,ancho,alto),false)
    else:
     var region=preload("res://noche/cofradia.gd").region(retenido.k,false)
     if retenido.k<3:g.hud.draw_texture_rect_region(preload("res://noche/romeros.png"),Rect2(w*.1,y-w*.15,w*.15,w*.15),region)
  g.txt(status,minf(w*.2,175.),y-12.,clampi(int(w/100.),9,13),GOLD)
  if p.get("arcade_kick_fx",0.)>0.:g.txt("¡PATADA!",cx,h*.67,20,RED)
  if g.weapon.get("note",0.)>0. and ["MUNICIÓN","ESCUDO:","DUAL:","CARGADOR"].any(func(pre):return str(g.weapon.get("msg","")).begins_with(pre)):
   g.txt(g.weapon.msg,cx,h*.68,clampi(int(w/55.),12,19),GOLD)
  if d.caos_tiempo>0.:
   g.bar(0,y-3,w,3.,GOLD)
   var fuego=ArteRomero.icono(ArteRomero.FUEGO)
   if fuego:g.hud.draw_texture_rect(fuego,Rect2(w-38.,y-36.,32.,32.),false)
  if r.aviso_t>0.:g.txt(r.aviso,cx,banner+52.,clampi(int(w/34.),12,24),Color("#4de6ff"))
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
 g.bar(0,0,w,h,Color("#14110df2"))
 g.txt("¡SUBES DE NIVEL!",w*.5,h*.14,clampi(int(w/24.),24,48),GOLD)
 g.txt("NIVEL %d · ELIGE TU PRÓXIMA LOCURA"%r.nivel,w*.5,h*.24,clampi(int(w/40.),13,23),WHITE)
 for i in r.ofertas.size():
  var id:int=r.ofertas[i]
  var left=w*(float(i)/3.+.025);var cw=w*.283
  var centre=left+cw*.5;var top=h*.32;var height=h*.43
  var col=r.color(id)
  g.bar(left-3,top-3,cw+6,height+6,col if i==r.seleccion else Color("#887044"))
  g.bar(left,top,cw,height,Color("#343326"))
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
