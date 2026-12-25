extends SceneTree
# Marcos de pantalla: cuándo salen, cuánto duran y que nunca tapan el centro.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var M=load("res://noche/arcade/marcos.gd");var m=M.new();var dano=load("res://noche/dano_pantalla.gd").new()
 var p={"arcade_llamas":0.,"arcade_berserk":0.,"arcade_invul":0.,"arcade_chorro":0.};var t=[10.]
 var pasa=func(s:float,vida:int):
  for i in roundi(s*60.):t[0]+=1./60.;dano.advance(1./60.);m.avanzar(p,dano,vida,t[0])
 for k in M.ORDEN:
  var tex=m.textura(k);check(tex!=null and tex.get_size()==Vector2(1024,576),"Lámina de "+k)
  if tex==null:continue
  var im=tex.get_image();if im.is_compressed():im.decompress()
  var centro=0;var borde=0
  for x in range(0,1024,16):
   for y in range(0,576,16):
    if im.get_pixel(x,y).a>.1:
     if absf(x-512.)<300. and absf(y-288.)<165.:centro+=1
     else:borde+=1
  check(centro==0 and borde>60,"El centro de %s queda libre (%d muestras al borde)"%[k,borde])
 pasa.call(.5,100);check(m.fuerza.values().all(func(v):return v==0.),"Sin daño ni poderes no hay marco")
 dano.impact(25,0,0.,0.);pasa.call(.05,75);var pico:float=m.fuerza[M.SANGRE]
 pasa.call(1.2,75);check(pico>.8 and m.fuerza[M.SANGRE]==0.,"Un golpe fuerte mancha y se limpia en un segundo")
 dano.impact(3,0,0.,0.);pasa.call(.05,72);check(m.fuerza[M.SANGRE]<pico and m.fuerza[M.SANGRE]>.3,"Un golpe leve mancha menos")
 pasa.call(1.2,72);dano.impact(0,20,0.,0.);pasa.call(.05,72);check(m.fuerza[M.SANGRE]<.5,"Si lo para el chaleco, casi no hay sangre")
 pasa.call(1.5,20);check(m.fuerza[M.SANGRE]>.15 and m.fuerza[M.SANGRE]<.7,"Con la vida en las últimas queda un latido")
 pasa.call(1.,60);check(m.fuerza[M.SANGRE]==0.,"Al curarse desaparece")
 p.arcade_llamas=10.;pasa.call(.6,100);var reposo:float=m.fuerza[M.FUEGO];p.arcade_chorro=1.;pasa.call(.6,100)
 check(reposo>.3 and m.fuerza[M.FUEGO]>reposo,"El fuego crece al disparar el lanzallamas")
 p.arcade_llamas=0.;p.arcade_chorro=0.;p.arcade_berserk=8.;p.arcade_invul=8.;pasa.call(.6,100)
 check(m.fuerza[M.FUEGO]==0. and m.fuerza[M.BERSERK]>.6 and m.fuerza[M.ORO]>.6,"Berserk e invulnerabilidad, cada uno el suyo")
 p.arcade_berserk=2.;var bajo=1.;var alto=0.
 for i in 90:pasa.call(1./60.,100);bajo=minf(bajo,m.fuerza[M.BERSERK]);alto=maxf(alto,m.fuerza[M.BERSERK])
 check(alto-bajo>.25,"Parpadea cuando se acaba")
 t[0]=0.;m.avanzar(p,dano,100,0.);check(is_finite(m.fuerza[M.ORO]),"Reiniciar el reloj no lo rompe")
 m.limpiar();check(m.fuerza.values().all(func(v):return v==0.),"Se puede limpiar")
 # En el HUD real, horizontal y vertical.
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin();g.weapon.arcade_invul=8.;g.weapon.arcade_llamas=8.
 for i in 20:g.clock+=.05;g.hud.queue_redraw();await process_frame
 check(g.arcade_hud.marcos.fuerza[M.ORO]>.5 and g.arcade_hud.marcos.fuerza[M.FUEGO]>.3,"El HUD los dibuja en partida")
 print("ARCADE MARCOS · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
