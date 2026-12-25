extends RefCounted
const Arms=preload("res://noche/armas.gd")
const ArteRomero=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const GOLD=Color("#ddb67c")
const WHITE=Color("#f3dfb8")
const RED=Color("#c04d35")
const DARK=Color("#25221ded")
const GUNS=Arms.ARCADE_NAMES
var decor=preload("res://noche/arcade/hud_metal.gd").new()
var indicador_remate=preload("res://noche/arcade/indicador_remate.gd").new()
var mostrar_fps:=true
var portada:Texture2D
var filtro_portada_activo=false
var filtro_portada_anterior=CanvasItem.TEXTURE_FILTER_PARENT_NODE
const PORTADA="res://noche/arcade/marca/logo.png"
var records=preload("res://noche/arcade/records.gd").new()

# El nombre de la calle se busca al avanzar medio metro, no en cada fotograma.
var barrio_nombre:=""
var barrio_en:=Vector3.INF
var barrio_nivel=null
func barrio(g)->String:
 var p:Vector3=g.sim.players[1].p
 if barrio_nivel!=g.sim.level or not barrio_en.is_finite() or barrio_en.distance_squared_to(p)>.25:
  barrio_nivel=g.sim.level;barrio_en=p;barrio_nombre=g.sim.level.district(p)
 return barrio_nombre

func reiniciar():
 records.reiniciar()
 decor.reiniciar_cara()
func guardar(score:int,ola:int,combo:int,victoria_ms:int=0):
 records.guardar(score,ola,combo,victoria_ms)

func dibujar_records(g,w:float,h:float,final:bool):
 var cx=w*.5
 var alto=clampi(int(h*.034),10,18)
 decor.texto_fino(g,records.resumen(),cx,h*.591,w*.94,alto,GOLD)
 decor.texto_fino(g,records.resumen_victoria(),cx,h*.637,w*.94,alto,WHITE)
 if final and not records.nuevos.is_empty():
  decor.texto_fino(g,records.anuncio(),cx,h*.683 if not g.touch else h*.676,w*.94,alto,RED)

func records_portada(g,w:float,h:float,y:float=.12):
 if records.datos.puntos<=0 and records.datos.oleada<=0:return
 decor.texto_fino(g,records.resumen()+" · "+records.tiempo(records.datos.victoria_ms),w*.5,h*y,w*.94,clampi(int(h*.033),10,17),GOLD)

func dibujar(g):
 var w:float=g.hud.size.x;var h:float=g.hud.size.y
 var cx=w*.5
 var d=g.sim.arcade
 if d==null:return
 if g.touch:dibujar_tactil(g,d,w,h);return
 if g.state=="title":
  if g.menu_arcade.vista=="principal":dibujar_portada(g,w,h)
  else:cerrar_portada(g);dibujar_menu_arcade(g,w,h)
  return
 cerrar_portada(g)
 if g.state=="pause":dibujar_menu_arcade(g,w,h);return
 var pad=decor.altura(w,h)
 var y=h-pad
 if g.state=="play":
  g.draw_gun(w,h,h)
  g.screen_damage.veil(g.hud,Vector2(w,h),g.hp,g.clock)
  g.draw_reticle()
  # Cabecera ornamental con cifras dinámicas y la zona de juego despejada.
  var banner=decor.superior(g,d,w,h,mostrar_fps)
  if d.aviso>0. and not g.sim.visita_iglesia:
   g.txt(d.anuncio,cx,banner+25.,clampi(int(w/41.),12,20),WHITE)
  var boss=null if g.sim.visita_iglesia else d.jefe(g.sim)
  if boss!=null:
   var ancho=minf(w*.48,440.);var base=banner+38. if d.aviso>0. else banner+9.
   g.bar(cx-ancho*.5-2.,base,ancho+4.,24.,Color("#21110de8"))
   g.bar(cx-ancho*.5,base+15.,ancho,7.,Color("#492822"))
   var demonio=ArteRomero.icono(ArteRomero.DEMONIO)
   if demonio:g.hud.draw_texture_rect(demonio,Rect2(cx-ancho*.5-29.,base-1.,27.,27.),false)
   g.bar(cx-ancho*.5,base+15.,ancho*clampf(float(boss.life)/float(boss.jefe_vida),0.,1.),7.,RED)
   g.txt("%s · %d / %d"%[boss.jefe_nombre+(" · REMATA" if boss.get("jefe_stun",0.)>0. and boss.get("jefe_fase",0)==3 else (" · ATURDIDO" if boss.get("jefe_stun",0.)>0. else "")),maxi(0,ceili(boss.life)),boss.jefe_vida],cx,base+12.,clampi(int(w/83.),10,15),GOLD)
   if boss.get("jefe_stun",0.)>0. and boss.get("jefe_fase",0)==3:
    g.txt("ACÉRCATE Y EJECUTA · %ds"%ceili(boss.jefe_stun),cx,base+35.,clampi(int(w/83.),10,14),GOLD)
  var ruta="SAN MIGUEL · OLEADA EN PAUSA" if g.sim.visita_iglesia else "SAN MIGUEL · "+("SUPERVIVENCIA INFINITA" if d.victoria else "ÚLTIMA MISA") if d.iglesia else barrio(g)+" · CIUDAD ABIERTA"
  decor.texto_fino(g,ruta,cx,banner+84. if boss!=null else banner+(44. if d.aviso>0. else 16.),w*.7,clampi(int(w/68.),10,15),GOLD)
  if g.weapon.get("impulso_aire",false):
   g.txt("¡IMPULSO!",cx,h*.67,20,Color("#48ebff"))
  decor.dibujar(g,d,w,h,y)
  var p=g.weapon
  var status=""
  if p.get("arcade_berserk",0.)>0.:status+=" · BERSERK %ds"%ceili(p.arcade_berserk)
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
  if not status.is_empty():g.txt(status.trim_prefix(" · "),minf(w*.33,320.),banner+25.,clampi(int(w/100.),9,13),GOLD)
  if g.perfil_deck and g.rueda_deck and not g.rueda_deck.abierta:g.txt("RB MANTÉN · RUEDA",w*.86,banner+25.,13,GOLD)
  if p.get("arcade_kick_fx",0.)>0. and p.get("arcade_remate_fx",0.)<=0.:g.txt("¡PATADA!",cx,h*.67,20,RED)
  indicador_remate.dibujar(g,d,w,y)
  if g.weapon.get("note",0.)>0. and ["MUNICIÓN","SALUD","ESCUDO:","DUAL:","CARGADOR"].any(func(pre):return str(g.weapon.get("msg","")).begins_with(pre)):
   g.txt(g.weapon.msg,cx,h*.68,clampi(int(w/55.),12,19),GOLD)
  if d.caos_tiempo>0.:
   g.bar(0,h-2.,w,2.,GOLD)
   var fuego=ArteRomero.icono(ArteRomero.FUEGO)
   if fuego:g.hud.draw_texture_rect(fuego,Rect2(w-38.,y-36.,32.,32.),false)
  return
 g.bar(0,0,w,h,Color("#100817ed"))
 if g.state=="dead":decor.retrato_tactil(g,Rect2(cx-42.,h*.045,84.,h*.18),0.)
 g.txt("PAUSA" if g.state=="pause" else ("¡ANDÚJAR CONQUISTADA!" if g.state=="won" else "TE HAS QUEDADO SECO"),cx,h*.29,clampi(int(w/17.),24,44),RED)
 g.txt("%07d PUNTOS"%d.puntuacion,cx,h*.42,30,GOLD)
 g.txt("OLA %d   ·   %d BAJAS   ·   RACHA %d"%[d.ronda,g.killed,d.mejor_combo],cx,h*.53,16,WHITE)
 dibujar_records(g,w,h,g.state!="pause")
 var indicacion="E / Y: INFINITO · INTRO / A: NUEVA PARTIDA" if g.state=="won" else "INTRO / A PARA "+("CONTINUAR" if g.state=="pause" else "OTRA RONDA")
 if g.perfil_deck:indicacion="Y: INFINITO · A: NUEVA PARTIDA" if g.state=="won" else "A / START PARA CONTINUAR" if g.state=="pause" else "A: OTRA RONDA"
 if g.state=="dead" and g.checkpoint_disponible():botones_checkpoint(g,w,h)
 else:g.txt(indicacion,cx,h*.78,17,WHITE)

# La vista móvil no dibuja el HUD de escritorio encima de los pulgares.
# Marco superior e inferior compactos de la misma paleta; el centro de
# pantalla queda libre para orientar el arma y leer a los enemigos.
func boton(g,rect:Rect2,etiqueta:String,col:Color=GOLD,activo=false,font=16):
 decor.panel(g,rect,activo)
 decor.texto_fino(g,etiqueta,rect.get_center().x,rect.get_center().y+font*.33,rect.size.x,font,col)

func cerrar_portada(g):
 portada=null
 if filtro_portada_activo:
  g.hud.texture_filter=filtro_portada_anterior
  filtro_portada_activo=false

func dibujar_portada(g,w:float,h:float):
 if not filtro_portada_activo:
  filtro_portada_anterior=g.hud.texture_filter
  g.hud.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  filtro_portada_activo=true
 var cx=w*.5
 g.bar(0,0,w,h,Color("#090609"))
 if portada==null and ResourceLoader.exists(PORTADA):portada=load(PORTADA)
 if portada:
  # Contain mantiene íntegros todos los extremos del emblema y su lema.
  var tam=portada.get_size();var escala=minf(w*.97/tam.x,h*.50/tam.y)
  var medida=tam*escala
  g.hud.draw_texture_rect(portada,Rect2(Vector2(cx-medida.x*.5,h*.025+(h*.50-medida.y)*.5),medida),false)
 else:
  g.txt("ANDOOMJAR",cx,h*.24,clampi(int(w/22.),22,40),RED)
  g.txt("UNA ROMERÍA INFERNAL",cx,h*.32,clampi(int(w/36.),13,23),GOLD)
 var fs=clampi(int(minf(w,h)*.029),12,21)
 g.txt("AVISO IMPORTANTÍSIMO",cx,h*.54,fs,RED)
 decor.texto_fino(g,"Este juego es ficción y humor negro.",cx,h*.58,w*.94,fs,WHITE)
 decor.texto_fino(g,"Si alguien se siente ofendido, lo sentimos mucho.",cx,h*.62,w*.94,fs,WHITE)
 decor.texto_fino(g,"Bueno… que os den.",cx,h*.66,w*.94,fs,GOLD)
 if g.menu_arcade.aviso.is_empty():records_portada(g,w,h,.70)
 filas_menu(g,w,h)
 g.txt("MÚSICA: DAVID KBD · CC BY 4.0",cx,h*.985,clampi(int(h*.024),10,12),Color("#a69c96"))

func filas_menu(g,w:float,h:float):
 var m=g.menu_arcade
 var filas=m.opciones(g)
 var font=clampi(int(minf(w,h)*.034),12,19)
 for i in filas.size():
  var fila=filas[i];var r=m.rectangulo(g,i)
  var col=GOLD if fila.get("activo",true) else Color("#867e72")
  var etiqueta=String(fila.txt)
  if fila.get("ajuste",false):etiqueta="−   "+etiqueta+"   +"
  boton(g,r,etiqueta,col,i==m.seleccionado and fila.get("activo",true),font)
 if not m.aviso.is_empty():
  var base=h*.705 if g.state=="title" else h*.84
  decor.texto_fino(g,m.aviso,w*.5,base,w*.94,clampi(int(h*.029),11,16),GOLD)

func dibujar_menu_arcade(g,w:float,h:float):
 var m=g.menu_arcade;var cx=w*.5
 g.bar(0,0,w,h,Color("#100817f1"))
 if m.vista=="ajustes":
  g.txt("AJUSTES",cx,h*.115,clampi(int(h*.06),22,34),GOLD)
  if g.touch and g.giroscopio.disponible:decor.texto_fino(g,"Giroscopio web: usa el botón superior del navegador.",cx,h*.965,w*.94,clampi(int(w/55.),11,16),WHITE)
  elif not g.touch:decor.texto_fino(g,"Flechas / D-pad · Aceptar / A · Atrás / B",cx,h*.965,w*.94,clampi(int(h*.03),10,16),WHITE)
 elif m.vista=="confirmar":
  g.txt("¿SEGURO?",cx,h*.28,32,RED)
  var mensaje="La partida nueva sustituirá el guardado." if m.confirmar=="nueva" else "La pelea actual no se guarda."
  decor.texto_fino(g,mensaje,cx,h*.43,w*.94,clampi(int(h*.043),13,22),WHITE)
  if m.confirmar=="salir_menu":decor.texto_fino(g,"Conservarás el último punto de control.",cx,h*.49,w*.94,clampi(int(h*.036),12,18),GOLD)
 else:
  g.txt("PAUSA",cx,h*.22,clampi(int(h*.08),26,44),GOLD)
  decor.texto_fino(g,"OLA %d · %d PTS"%[g.sim.arcade.ronda,g.sim.arcade.puntuacion],cx,h*.31,w*.94,clampi(int(h*.045),15,24),WHITE)
  if g.checkpoint_disponible():decor.texto_fino(g,"Punto de control · Ola %d"%g.checkpoint_siguiente(),cx,h*.365,w*.94,clampi(int(h*.033),12,20),GOLD)
 filas_menu(g,w,h)

func botones_checkpoint(g,w:float,h:float):
 var continuar="CONTINUAR · OLA %d"%g.checkpoint_siguiente()
 var nueva="NUEVA PARTIDA"
 if not g.touch:
  continuar+=(" · A" if g.perfil_deck or g.arcade_ultimo_mando else " · INTRO")
  nueva+=(" · Y" if g.perfil_deck or g.arcade_ultimo_mando else " · N")
 boton(g,g.checkpoint_rect(0),continuar,GOLD,true,clampi(int(w/42.),12,18))
 boton(g,g.checkpoint_rect(1),nueva,GOLD,false,clampi(int(w/42.),12,18))

func cabecera_tactil(g,d,w:float)->float:
 var safe=g.pad_input.seguro
 var ancho=w-2.*safe
 var row=44.
 var segundos=int(g.sim.timer)
 var datos=["%d CR"%d.zonas.creditos,"%d BAJAS"%g.killed,"OLA %d/%d · %d"%[d.ronda,d.FINAL_OLA,d.restantes(g.sim)],"%d PTS · ×%d"%[d.puntuacion,d.combo],"%02d:%02d"%[segundos/60,segundos%60]]
 if d.victoria:datos[2]="OLA %d ∞ · %d"%[d.ronda,d.restantes(g.sim)]
 if g.pad_input.size.y>g.pad_input.size.x:
  row=39.

  var anchos=[.26,.28,.46]
  var a=0.
  for i in 3:
   var cw=ancho*anchos[i]
   decor.marco_fino(g,safe+ancho*a,0.,cw,row)
   decor.texto_fino(g,datos[i],safe+ancho*a+cw*.5,25.,cw,17,GOLD)
   a+=anchos[i]
  var limites2=[0.,.45,.72]
  for i in 2:
   var x=safe+ancho*limites2[i];var cw=ancho*(limites2[i+1]-limites2[i])
   decor.marco_fino(g,x,row,cw,row)
   decor.texto_fino(g,datos[i+3],x+cw*.5,row+25.,cw,17,GOLD)
  return row*2.
 var limites=[0.,.20,.43,.65,.85,1.]

 for i in datos.size():
  var x=safe+ancho*limites[i]
  var cw=ancho*(limites[i+1]-limites[i])
  decor.marco_fino(g,x,0.,cw,row)
  decor.texto_fino(g,datos[i],x+cw*.5,25.,cw,18,WHITE if i==3 and d.combo>1 else GOLD)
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
 var municion=ArteRomero.icono(ArteRomero.CALAVERA if g.gun==Arms.BALLESTA else (ArteRomero.CARTUCHOS if g.gun in [Arms.SHOTGUN,Arms.DOBLE] else (2 if g.gun in [Arms.PLASMA,Arms.BFG,Arms.LANZACOHETES] else ArteRomero.BALAS)))
 var arma:Texture2D=decor.icono(g,g.gun)
 var salud=RED if g.hp<30 else WHITE
 var blindaje=WHITE
 var recarga:Rect2=g.pad_input.buttons.reload
 var cambiar:Rect2=g.pad_input.buttons.weapon

 if h>w:
  # Tres secciones, retrato central a caballo entre las dos filas.
  # A izquierda salud y munición; a derecha blindaje y arma.
  var izq=ancho*.405;var der=safe+ancho*.595
  var portrait=Rect2(safe+izq,y,ancho*.19,h-y)
  var estado_h=44.
  var salud_r=Rect2(safe,y,izq,estado_h)
  var blindaje_r=Rect2(der,y,izq,estado_h)
  decor.celda_tactil(g,salud_r,"VIDA",str(g.hp),salud,null,float(g.hp)/100.)
  decor.celda_tactil(g,blindaje_r,"ARMADURA",str(g.armour),blindaje,null,float(g.armour)/100.)
  decor.celda_tactil(g,recarga,"MUNICIÓN",ammo,WHITE,municion)
  decor.celda_tactil(g,cambiar,"ARMA",Arms.ARCADE_NAMES[g.gun],WHITE,arma)
  decor.retrato_tactil(g,portrait,4.)
  return
 var portrait=Rect2(safe,y,h-y,h-y)
 var ancho_est=minf(ancho*.285,255.)
 var salud_r=Rect2(safe+(h-y)*.90,y,ancho_est,(h-y)*.50)
 var blindaje_r=Rect2(salud_r.position.x,y+(h-y)*.50,ancho_est,(h-y)*.50)
 decor.celda_tactil(g,recarga,"MUNICIÓN",ammo,WHITE,municion)
 decor.celda_tactil(g,salud_r,"VIDA",str(g.hp),salud,ArteRomero.icono(ArteRomero.BOTIQUIN),float(g.hp)/100.)
 decor.celda_tactil(g,cambiar,"ARMA",Arms.ARCADE_NAMES[g.gun],WHITE,arma)
 decor.celda_tactil(g,blindaje_r,"ARMADURA",str(g.armour),blindaje,null,float(g.armour)/100.)
 decor.retrato_tactil(g,portrait,16.)

func mandos_tactil(g,d):
 var p=g.pad_input
 var start=p.origin if p.move_id!=-1 else p.centers.move
 var r:float=p.radii.move
 g.hud.draw_circle(start,r,Color("#10101480"))
 g.hud.draw_arc(start,r,0.,TAU,40,GOLD if p.sprinting() else Color("#fff0cfb6"),2.)
 g.hud.draw_circle(start+p.stick*r*.70,r*.40,Color("#fff0cfa7"))
 if p.move_id<0:g.txt("MOVER",start.x,start.y+5.,15,WHITE)
 elif p.sprinting():g.txt("CORRER",start.x,start.y-r-8.,14,GOLD)
 for k in (["fire"] if g.clasico_arcade.activo else ["fire","jump"]):
  var at:Vector2=p.centers[k];var radius:float=p.radii[k]
  var active=p.fire_id>=0 if k=="fire" else p.jump_id>=0
  var c=RED if k=="fire" else GOLD
  g.hud.draw_circle(at,radius,Color("#a43722ce") if active else (Color("#45261eaa") if k=="fire" else Color("#211b17ad")))
  g.hud.draw_arc(at,radius,0.,TAU,36,c,2.)
  g.txt("FUEGO" if k=="fire" else "SALTO",at.x,at.y+5.,17,WHITE)
 boton(g,p.buttons.pause,"PAUSA",GOLD,false)

func dibujar_tactil(g,d,w:float,h:float):
 var p=g.pad_input
 p.layout(g.hud.size)
 var cx=w*.5
 if g.state=="title":
  if g.menu_arcade.vista=="principal":dibujar_portada(g,w,h)
  else:cerrar_portada(g);dibujar_menu_arcade(g,w,h)
  return
 cerrar_portada(g)
 if g.state=="pause":dibujar_menu_arcade(g,w,h);return
 if g.state!="play":
  g.bar(0,0,w,h,Color("#100817ed"))
  if g.state=="dead":decor.retrato_tactil(g,Rect2(cx-42.,h*.045,84.,h*.18),0.)
  g.txt("¡ANDÚJAR CONQUISTADA!" if g.state=="won" else "TE HAS QUEDADO SECO",cx,h*.27,clampi(int(w/17.),24,44),RED)
  g.txt("%07d PUNTOS"%d.puntuacion,cx,h*.41,30,GOLD)
  g.txt("OLA %d · %d BAJAS · RACHA %d"%[d.ronda,g.killed,d.mejor_combo],cx,h*.53,19,WHITE)
  dibujar_records(g,w,h,true)
  if g.state=="won":
   boton(g,p.rect_fin(0),"MODO INFINITO",GOLD,true,18)
   boton(g,p.rect_fin(1),"NUEVA PARTIDA",GOLD,false,18)
  elif g.checkpoint_disponible():botones_checkpoint(g,w,h)
  else:boton(g,p.rect_fin(2),"OTRA RONDA",GOLD,true,20)
  return
 var y=h-p.limite_hud
 g.draw_gun(w,h,h)
 g.screen_damage.veil(g.hud,Vector2(w,h),g.hp,g.clock)
 g.draw_reticle()
 var banner=cabecera_tactil(g,d,w)

 var boss=null if g.sim.visita_iglesia else d.jefe(g.sim)
 if boss!=null:
  var ancho=minf(w*(.72 if h>w else .43),380.)
  g.bar(cx-ancho*.5,banner+5.,ancho,25.,Color("#21110de8"))
  g.bar(cx-ancho*.5,banner+23.,ancho*clampf(float(boss.life)/float(boss.jefe_vida),0.,1.),5.,RED)
  decor.texto_fino(g,boss.jefe_nombre+(" · REMATA" if boss.get("jefe_stun",0.)>0. and boss.get("jefe_fase",0)==3 else (" · ATURDIDO" if boss.get("jefe_stun",0.)>0. else ""))+" · "+str(maxi(0,ceili(boss.life))),cx,banner+22.,ancho,16,GOLD)
 if boss!=null and boss.get("jefe_stun",0.)>0. and boss.get("jefe_fase",0)==3:
  decor.texto_fino(g,"ACÉRCATE Y EJECUTA · %ds"%ceili(boss.jefe_stun),cx,banner+50.,w*(.92 if h>w else .55),15,GOLD)
 elif d.aviso>0. and not g.sim.visita_iglesia:decor.texto_fino(g,d.anuncio,cx,banner+50.,w*(.9 if h>w else .51),19,WHITE)
 var ruta="SAN MIGUEL · OLEADA EN PAUSA" if g.sim.visita_iglesia else "SAN MIGUEL · "+("INFINITO" if d.victoria else "ÚLTIMA MISA") if d.iglesia else barrio(g)+" · CIUDAD ABIERTA"
 decor.texto_fino(g,ruta,cx,banner+68. if boss!=null else banner+(65. if d.aviso>0. else 17.),w*.9 if h>w else w*.45,15,GOLD)
 var estado=""
 if g.weapon.get("arcade_berserk",0.)>0.:estado="BERSERK %ds"%ceili(g.weapon.arcade_berserk)
 if g.weapon.get("arcade_invul",0.)>0.:estado+=(" · " if not estado.is_empty() else "")+"INVULNERABLE"
 if not estado.is_empty():decor.texto_fino(g,estado,cx,banner+88. if boss!=null or d.aviso>0. else banner+35.,w*.45,14,GOLD)
 if d.caos_tiempo>0.:g.bar(0,h-2.,w,2.,GOLD)
 if g.weapon.get("impulso_aire",false):g.txt("¡IMPULSO!",cx,h*.63,20,Color("#48ebff"))
 pie_tactil(g,d,w,h,y)
 mandos_tactil(g,d)
 var objetivo=indicador_remate.objetivo_tactil(g)
 if objetivo!=null:
  var r=indicador_remate.rect_tactil(g)
  boton(g,r,"EJECUTAR" if objetivo.get("jefe_arcade",false) else "REMATAR",GOLD,true,clampi(int(r.size.x*.10),14,20))

func contar_armas(mask:int)->int:
 var n=0
 for i in Arms.ARCADE_ACTIVAS:
  if mask&(1<<i):n+=1
 return n
