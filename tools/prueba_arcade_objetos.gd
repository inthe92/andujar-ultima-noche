extends SceneTree
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Clan=preload("res://noche/cofradia.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func celda(mm:MultiMesh,i:int,esperada:int)->bool:
 # El renderer dummy de headless no devuelve el buffer de la GPU.
 return DisplayServer.get_name()=="headless" or roundi(mm.get_instance_custom_data(i).r*255.)==esperada
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var a=d.acciones;var b=d.botin;var p=sim.players[1]
 var tx=Arte.textura(Arte.OBJETOS);var txb=Arte.textura(Arte.BARRILES)
 check(tx!=null and tx.get_size()==Vector2(768,640) and txb!=null and txb.get_size()==Vector2(1024,768),"Dos atlas transparentes originales")
 check(Arte.icono(Arte.MEDALLA).region==Rect2(128,128,128,128),"Región exacta de medalla, sin rótulos")
 check(b.cuerpo.multimesh.use_custom_data and b.cinta==null and a.bonus.multimesh.use_custom_data and a.bidones.multimesh.use_custom_data,"Una llamada por lote, sin cinta adicional ni mallas nuevas")
 var cam=g.city.cam
 var frente=Vector3(sin(2.46),0,-cos(2.46));var derecha=Vector3(cos(2.46),0,sin(2.46))
 b.cajas.clear();a.premios.clear()
 for i in 3:b.caja(p.p+frente*3.4+derecha*(i-1)*1.1,i)
 for i in 4:a.premios.append({"p":p.p+frente*5.+derecha*(float(i)-1.5)*.8,"k":i,"t":45.})
 b.render();a.render(p)
 check(b.cuerpo.multimesh.visible_instance_count==3 and celda(b.cuerpo.multimesh,0,0) and celda(b.cuerpo.multimesh,1,1) and celda(b.cuerpo.multimesh,2,2),"Cartuchos, balas y células: tres celdas distintas")
 check(a.bonus.multimesh.visible_instance_count==4 and celda(a.bonus.multimesh,0,Arte.BOTA) and celda(a.bonus.multimesh,1,Arte.BOTIQUIN) and celda(a.bonus.multimesh,2,Arte.CALIZ) and celda(a.bonus.multimesh,3,Arte.SELLO),"Premios: bota Berserk, botiquín megasalud, cáliz invulnerabilidad, sello Caos")
 check(a.PREMIOS_ARTE==[Arte.BOTA,Arte.BOTIQUIN,Arte.CALIZ,Arte.SELLO],"Correspondencia fija de los premios y celdas")
 check(a.barriles.size()>0 and a.barriles.size()<=8 and a.bidones.multimesh.visible_instance_count==a.barriles.size(),"Pool de barriles sin sobrepasar 8 plazas")
 var med=Clan.icon();g.add_child(med)
 Clan.animate(med,{"kind":Clan.MEDALLA,"p":p.p+frente*4.+Vector3.UP*1.1,"owner":1},cam,0.)
 check(med.texture==tx and med.region_rect==Arte.region(Arte.MEDALLA+1),"Medalla de proyectil Arcade utiliza el recorte de bronce")
 Clan.animate(med,{"kind":Clan.MEDALLA,"p":p.p,"life":1.},cam,0.)
 check(med.texture==Clan.ICONS,"Historia conserva sus proyectiles originales")
 med.hide()
 var i=0;a.barriles[i].vivo=false;a.render(p)
 check(a.fase_barril(0.)==1 and a.fase_barril(.08)==2 and a.fase_barril(.20)==3 and a.fase_barril(.33)==4 and a.fase_barril(.48)==5 and a.fase_barril(.73)==6 and a.fase_barril(2.73)==7,"Tabla de fases dibujadas en 0.62 s y restos")
 check(celda(a.bidones.multimesh,i,1),"Mecha visual, daño ya resuelto")
 a.reloj+=.08;a.render(p);check(celda(a.bidones.multimesh,i,2),"Dañado visual")
 a.reloj+=.12;a.render(p);check(celda(a.bidones.multimesh,i,3),"Ruptura A")
 a.reloj+=.13;a.render(p);check(celda(a.bidones.multimesh,i,4),"Ruptura B")
 a.reloj+=.15;a.render(p);check(celda(a.bidones.multimesh,i,5),"Ruptura C")
 a.reloj+=.25;a.render(p);check(celda(a.bidones.multimesh,i,6),"Restos inmediatos")
 a.reloj+=2.;a.render(p);check(celda(a.bidones.multimesh,i,7) and not a.barriles[i].vivo and a.bidones.multimesh.visible_instance_count<=8,"Restos decorativos reutilizan la plaza de barril, sin revivirlo")
 if DisplayServer.get_name()!="headless":
  # Plano de prueba de las texturas originales ya colocadas en el juego.
  a.barriles.clear();a.barril_desde.clear()
  for n in 4:a.barriles.append({"p":p.p+frente*7.+derecha*(float(n)-1.5)*1.5,"vivo":true})
  p.hp=84;g.reflect();g.yaw=2.46;g.pitch=-.12;g.arcade_hud.mostrar_fps=false
  g.update_view();b.render();a.render(p);g.hud.queue_redraw()
  for n in 20:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-objetos-escena.png")
  a.barriles[1].vivo=false;a.render(p);a.reloj+=.31;a.render(p)
  for n in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-objetos-detonacion.png")
 g.queue_free();await process_frame
 print("ARCADE OBJETOS · ",errores," fallos");quit(errores)
