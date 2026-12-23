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
 if g.touch:dibujar_tactil(g,d,w,h);return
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

# La vista móvil no dibuja el HUD de escritorio encima de los pulgares.
# Marco superior e inferior compactos de la misma paleta; el centro de
# pantalla queda libre para orientar el arma y leer a los enemigos.
func boton(g,rect:Rect2,etiqueta:String,col:Color=GOLD,activo=false,font=16):
 g.hud.draw_rect(rect,Color("#5b3024de") if activo else Color("#211b17b8"))
 g.hud.draw_rect(rect,col,false,2.)
 decor.texto_fino(g,etiqueta,rect.get_center().x,rect.get_center().y+font*.33,rect.size.x,font,col)

func cabecera_tactil(g,d,w:float)->float:
 var safe=g.pad_input.seguro
 var ancho=w-2.*safe
 var row=44.
 var r=d.resaca
 var segundos=int(g.sim.timer)
 var datos=["%d CR · Z%d/5"%[d.zonas.creditos,d.zonas.zona+1],"NV %d · %d/%d XP"%[r.nivel,r.xp,r.coste()],"OLA %d/%d · %d"%[d.ronda,d.FINAL_OLA,d.restantes(g.sim)],"%d PTS · ×%d"%[d.puntuacion,d.combo],"%02d:%02d"%[segundos/60,segundos%60]]
 if d.victoria:datos[2]="OLA %d ∞ · %d"%[d.ronda,d.restantes(g.sim)]
 var limites=[0.,.20,.43,.65,.85,1.]
 g.bar(0,0,w,row,Color("#1c1813e8"))
 for i in datos.size():
  var x=safe+ancho*limites[i]
  var cw=ancho*(limites[i+1]-limites[i])
  decor.marco_fino(g,x,0.,cw,row)
  decor.texto_fino(g,datos[i],x+cw*.5,25.,cw,18,RED if i==3 and d.combo>1 else GOLD)
  if i==1:decor.medidor(g,x+10.,row-9.,cw-20.,3.,float(r.xp)/r.coste(),Color("#6ed0be"))
 return row

func pie_tactil(g,d,w:float,h:float,y:float):
 var safe=g.pad_input.seguro
 var ancho=w-2.*safe
 var p=g.weapon
 var ammo=str(Arms.loaded(p)) if Arms.firearm(g.gun) else "∞"
 if g.gun==Arms.SIDEARM:ammo+=" / ∞"
 elif g.gun==Arms.SHOTGUN:ammo+=" / %d"%maxi(0,p.ammo-p.tube)
 elif g.gun==Arms.RIFLE:ammo+=" / %d"%p.reserve
 elif g.gun>=Arms.COUNT and Arms.firearm(g.gun):ammo+=" / %d"%p.arcade_reserva[g.gun]
 var etiquetas=["SALUD","MUNICIÓN","ARMA","BLINDAJE","BAJAS"]
 var valores=["%d%%"%g.hp,ammo,Arms.ARCADE_NAMES[g.gun],"%d%%"%g.armour,str(g.killed)]
 var limites=[0.,.18,.39,.66,.84,1.]
 g.bar(0,y,w,h-y,Color("#1c1813f4"))
 for i in etiquetas.size():
  var x=safe+ancho*limites[i]
  var cw=ancho*(limites[i+1]-limites[i])
  decor.marco_fino(g,x,y,cw,h-y)
  decor.texto_fino(g,etiquetas[i],x+cw*.5,y+20.,cw,15,GOLD)
  var col=RED if i==0 and g.hp<30 else WHITE
  decor.texto_fino(g,valores[i],x+cw*.5,y+45.,cw,23 if i!=2 else 18,col)
  if i==0:decor.medidor(g,x+10.,h-9.,cw-20.,3.,float(g.hp)/100.,Color("#84c46d") if g.hp>=30 else RED)
  if i==3:decor.medidor(g,x+10.,h-9.,cw-20.,3.,float(g.armour)/100.,Color("#93b4bb"))

func mandos_tactil(g,d):
 var p=g.pad_input
 var start=p.origin if p.move_id!=-1 else p.centers.move
 var r:float=p.radii.move
 g.hud.draw_circle(start,r,Color("#17141180"))
 g.hud.draw_arc(start,r,0.,TAU,40,GOLD if p.sprinting() else Color("#d0bfa1b6"),2.)
 g.hud.draw_circle(start+p.stick*r*.70,r*.40,Color("#e4c487a7"))
 if p.move_id<0:g.txt("MOVER",start.x,start.y+5.,15,WHITE)
 elif p.sprinting():g.txt("CORRER",start.x,start.y-r-8.,14,GOLD)
 for k in ["fire","jump"]:
  var at:Vector2=p.centers[k];var radius:float=p.radii[k]
  var active=p.fire_id>=0 if k=="fire" else p.jump_id>=0
  var c=RED if k=="fire" else GOLD
  g.hud.draw_circle(at,radius,Color("#a43722ce") if active else (Color("#75291ba8") if k=="fire" else Color("#211b17ad")))
  g.hud.draw_arc(at,radius,0.,TAU,36,c,2.)
  g.txt("FUEGO" if k=="fire" else "SALTO",at.x,at.y+5.,17,WHITE)
 boton(g,p.buttons.reload,"RECARGA",GOLD,g.weapon.get("stage_r",0)!=0)
 boton(g,p.buttons.weapon,"CAMBIAR",GOLD,false)
 var cerca=d.zonas.cerca(g.sim.players[1].p)
 boton(g,p.buttons.interact,"ABRIR" if cerca else "USAR",GOLD,cerca)
 boton(g,p.buttons.pause,"PAUSA",GOLD,false)
 boton(g,p.buttons.extra,"CERRAR" if p.opciones_abiertas or p.arsenal_abierto else "ACCIONES",GOLD,p.opciones_abiertas or p.arsenal_abierto)
 if p.opciones_abiertas:
  g.hud.draw_rect(p.marco_extra,Color("#16120eea"));g.hud.draw_rect(p.marco_extra,GOLD,false,2.)
  g.txt("ACCIONES EXTRA",p.marco_extra.get_center().x,p.marco_extra.position.y+20.,16,GOLD)
  var etiquetas={"kick":"PATADA","grenade":"PETARDO","light":"LINTERNA","dual":"DUAL","shield":"ESCUDO","roll_left":"ESQUIVA ←","roll_right":"ESQUIVA →","ads":"APUNTAR","crouch":"AGACHAR","arsenal":"ARSENAL"}
  for k in p.extras:
   var sel=(p.apuntando and k=="ads") or (p.agachado and k=="crouch")
   boton(g,p.extras[k],etiquetas[k]+(" ✓" if sel else ""),GOLD,sel,15)
 elif p.arsenal_abierto:
  g.hud.draw_rect(p.marco_armas,Color("#16120eea"));g.hud.draw_rect(p.marco_armas,GOLD,false,2.)
  g.txt("TOCA UN ARMA DESBLOQUEADA",p.marco_armas.get_center().x,p.marco_armas.position.y+20.,16,GOLD)
  for i in p.armas:
   var own=bool(g.weapon.get("owned",1)&(1<<int(i)))
   boton(g,p.armas[i],Arms.ARCADE_NAMES[int(i)] if own else "NV %d"%Arms.ARCADE_NIVELES[int(i)],GOLD if own else Color("#887b69"),own and g.selected_weapon()==int(i),15)

func dibujar_tactil(g,d,w:float,h:float):
 var p=g.pad_input
 p.layout(g.hud.size)
 var cx=w*.5
 if h>w:
  g.bar(0,0,w,h,Color("#100817ed"))
  g.txt("GIRA EL MÓVIL",cx,h*.40,clampi(int(w/15.),19,32),GOLD)
  g.txt("Juega en horizontal",cx,h*.50,18,WHITE)
  g.txt("La partida espera mientras giras.",cx,h*.57,14,WHITE)
  return
 if g.state=="title":
  g.bar(0,0,w,h,Color("#090609"))
  g.txt("AVISO IMPORTANTÍSIMO",cx,h*.20,clampi(int(w/22.),22,40),RED)
  g.txt("Este juego es ficción y humor negro.",cx,h*.35,24,WHITE)
  g.txt("Si alguien se siente ofendido,",cx,h*.45,24,WHITE)
  g.txt("lo sentimos muchísimo. De verdad.",cx,h*.51,24,WHITE)
  g.txt("Bueno… que os den.",cx,h*.64,30,GOLD)
  boton(g,Rect2(cx-150.,h*.70,300.,65.),"TOCA PARA JUGAR",GOLD,true,22)
  g.txt("MÚSICA: DAVID KBD · CC BY 4.0",cx,h*.96,12,Color("#a69c96"))
  return
 if g.state=="pause":
  g.draw_settings(cx,h*.5)
  return
 if g.state!="play":
  g.bar(0,0,w,h,Color("#100817ed"))
  g.txt("¡ANDÚJAR CONQUISTADA!" if g.state=="won" else "TE HAS QUEDADO SECO",cx,h*.27,clampi(int(w/17.),24,44),RED)
  g.txt("%07d PUNTOS"%d.puntuacion,cx,h*.41,30,GOLD)
  g.txt("OLA %d · %d BAJAS · RACHA %d"%[d.ronda,g.killed,d.mejor_combo],cx,h*.53,19,WHITE)
  g.txt("RÉCORD %d"%record,cx,h*.62,17,GOLD)
  if g.state=="won":
   boton(g,p.rect_fin(0),"MODO INFINITO",GOLD,true,18)
   boton(g,p.rect_fin(1),"NUEVA PARTIDA",GOLD,false,18)
  else:boton(g,p.rect_fin(2),"OTRA RONDA",GOLD,true,20)
  return
 var y=h-p.limite_hud
 g.draw_gun(w,h,y)
 g.screen_damage.veil(g.hud,Vector2(w,y),g.hp,g.clock)
 g.draw_reticle()
 var banner=cabecera_tactil(g,d,w)
 var boss=d.jefe(g.sim)
 if boss!=null:
  var ancho=minf(w*.43,380.)
  g.bar(cx-ancho*.5,banner+5.,ancho,25.,Color("#21110de8"))
  g.bar(cx-ancho*.5,banner+23.,ancho*clampf(float(boss.life)/float(boss.jefe_vida),0.,1.),5.,RED)
  decor.texto_fino(g,boss.jefe_nombre+" · "+str(maxi(0,ceili(boss.life))),cx,banner+22.,ancho,16,GOLD)
 if d.aviso>0.:decor.texto_fino(g,d.anuncio,cx,banner+50.,w*.51,19,WHITE)
 var r=d.resaca
 if r.aviso_t>0.:decor.texto_fino(g,r.aviso,cx,banner+73.,w*.53,16,Color("#4de6ff"))
 var z=d.zonas
 var ruta="%d/5 · %s"%[z.zona+1,z.NOMBRES[z.zona]]
 if not z.final_abierto():ruta+=" → %d CR"%z.precio()
 elif d.victoria:ruta+=" · INFINITO"
 else:ruta+=" · OLA 20"
 decor.texto_fino(g,ruta,cx,y-32.,w*.45,15,GOLD)
 if z.cerca(g.sim.players[1].p):
  var prompt="TOCA ABRIR · %d CR"%z.precio() if z.creditos>=z.precio() else "FALTAN %d CR"%(z.precio()-z.creditos)
  if d.superadas<z.requisito():prompt="SUPERA LA OLEADA %d"%z.requisito()
  decor.texto_fino(g,prompt,cx,h*.58,w*.52,22,WHITE)
 var estado="%d PETARDOS"%g.weapon.get("arcade_granadas",0)
 if g.weapon.get("arcade_dual",false):estado+=" · DUAL"
 if g.weapon.get("arcade_berserk",0.)>0.:estado+=" · BERSERK"
 if g.weapon.get("arcade_invul",0.)>0.:estado+=" · INVULNERABLE"
 if g.weapon.get("arcade_escudo",-1)>=0:estado+=" · ESCUDO %d"%g.weapon.arcade_escudo_hp
 decor.texto_fino(g,estado,cx,y-10.,w*.45,14,GOLD)
 if d.caos_tiempo>0.:g.bar(0,y-3.,w,3.,GOLD)
 if g.weapon.get("impulso_aire",false):g.txt("¡IMPULSO!",cx,h*.63,20,Color("#48ebff"))
 if g.weapon.get("arcade_kick_fx",0.)>0.:g.txt("¡PATADA!",cx,h*.67,20,RED)
 pie_tactil(g,d,w,h,y)
 if r.pendiente():dibujar_ofertas(g,r,w,h)
 else:mandos_tactil(g,d)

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
 g.txt("TOCA UNA TARJETA" if g.touch else "1 / 2 / 3  ·  CLIC  ·  ← → + A",w*.5,h*.86,clampi(int(w/49.),12,21),GOLD)

func arma_siguiente(n:int)->String:
 for i in Arms.ARCADE_COUNT:
  if Arms.ARCADE_NIVELES[i]>n:return "%s NV%d"%[Arms.ARCADE_NAMES[i],Arms.ARCADE_NIVELES[i]]
 return "COMPLETO"
