extends SceneTree
# Rayos, niebla y fuego con volumen del ordenador: qué entra en el trazado, cuánto pesa
# cada mapa, que el freno los suelta antes que nada y que las demás ediciones ni los cargan.
const Perfil=preload("res://noche/arcade/perfil_deck.gd")
const Rayos=preload("res://noche/arcade/rayos_pc.gd")
const Volumen=preload("res://noche/arcade/volumen_pc.gd")
const Luces=preload("res://noche/arcade/luces_nativas.gd")
const Nvidia=preload("res://noche/arcade/nvidia.gd")
const TOPE={"puente":60000,"plaza":520000,"santuario":60000}
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func nan(v:PackedVector3Array)->bool:
 for i in range(0,v.size(),97):
  if not v[i].is_finite():return true
 return false
func run():
 # Sin gráfica capaz todo esto se queda quieto.
 check(not Rayos.sirve(),"Sin gráfica no hay rayos")
 check(not Nvidia.hay() and not Nvidia.dlss() and not Nvidia.reflex() and Nvidia.estado().is_empty(),"Sin el complemento, DLSS y Reflex dicen que no")
 Nvidia.poner_dlss(true,1);Nvidia.poner_reflex(1,60);Nvidia.corte()
 var baja=true;var e=Perfil.ESCALERA_PC
 for i in range(1,e.size()):baja=baja and e[i][2]<=e[i-1][2] and e[i][3]<=e[i-1][3] and e[i][1]<=e[i-1][1]
 var suelta=-1;var luces=-1
 for i in e.size():
  if suelta<0 and e[i][2]==0:suelta=i
  if luces<0 and e[i][1]<5:luces=i
 check(baja and suelta<=luces,"El freno suelta los rayos antes que las luces")
 check(Perfil.ESCALERA.all(func(p):return p.size()==2) and Perfil.ESCALERA_GL.all(func(p):return p.size()==2),"La Deck y OpenGL no saben de rayos")
 check(Rayos.GASTO.size()==Rayos.NIVELES.size() and Volumen.NIVELES.size()==Volumen.REJILLA.size() and Volumen.FIJOS.size()==4 and Volumen.SOMBRAS.size()==4,"Cada nivel tiene su gasto")
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.checkpoint_arcade=null;g.menu_arcade.persistir=false;g.con_carga=false;g.stop("title")
 for mapa in TOPE:
  g.stop("title");g.iniciar_arcade(false,mapa);g.sim.arcade.pausa=9999.;await process_frame;await process_frame
  var r=Rayos.new();var t=Time.get_ticks_msec();r.recoger(g);t=Time.get_ticks_msec()-t
  var m=r.mudanza
  check(r.triangulos>5000 and r.triangulos<TOPE[mapa] and m.puntos.size()==r.triangulos*3 and not nan(m.puntos),"%s: %d triángulos en %d ms"%[mapa,r.triangulos,t])
  var tonos=m.colores.size()/4;var mayor=0;var validos=true
  for i in range(0,m.cual.size(),53):mayor=maxi(mayor,m.cual[i])
  for i in m.colores.size():validos=validos and is_finite(m.colores[i]) and m.colores[i]>=0.
  check(tonos>3 and mayor<tonos and validos,"%s: %d materiales con su color"%[mapa,tonos])
  if mapa=="puente":
   var lava=false
   for i in tonos:lava=lava or m.colores[i*4+3]>0.
   check(lava,"La lava alumbra")
  r.enabled=false
 # Volumen: un número fijo de piezas, pase lo que pase.
 var l=Luces.new();l.nivel=5;var v=Volumen.new();v.montar(g,l);var piezas=v.raiz.get_child_count()
 check(piezas<=48 and v.fijos.size()==Volumen.FIJOS[3],"%d piezas fijas para niebla, humo y fuego"%piezas)
 var env=Environment.new()
 for n in 4:
  v.poner(n,n>0);v.aire(env);check(env.volumetric_fog_enabled==(n>0) and v.fijos.filter(func(o):return o.shadow_enabled).size()==Volumen.SOMBRAS[n],"Niebla "+Volumen.NIVELES[n])
 for i in 30:v.avanzar(g,.05,env)
 check(v.raiz.get_child_count()==piezas,"No crece jugando")
 v.poner(0,false);v.avanzar(g,.05,env);check(not env.volumetric_fog_enabled and not v.raiz.visible,"Apagado no deja nada encendido")
 l=null;v=null;g.queue_free();await process_frame
 print("ARCADE PORT PC · ",errores," fallos");quit(errores)
