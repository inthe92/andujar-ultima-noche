extends RefCounted
const FILE="user://escritorio.cfg"
const RES=[Vector2i(960,540),Vector2i(1280,720),Vector2i(1280,800),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
const LABEL=["Perfil","Pantalla","Resolución","Escala 3D","Sombras","Resplandor","Niebla volumétrica","Sincronización","Volumen","Sensibilidad","Postprocesado"]
const OPTIONS=[["Ahorro","Equilibrado","Alto"],["Ventana","Sin bordes","Completa"],["960 × 540","1280 × 720","1280 × 800","1600 × 900","1920 × 1080","2560 × 1440"],["50 %","67 %","80 %","100 %"],["Bajas","Medias","Altas"],["No","Sí"],["No","Sí"],["No","Sí"],["0","10","20","30","40","50","60","70","80","90","100"],["60 %","80 %","100 %","120 %","150 %"],["No","Cine","PS1"]]
var v=[1,0,1,2,1,1,0,1,8,2,1]
func _init():
 var cfg=ConfigFile.new()
 if cfg.load(FILE)==OK:
  for i in v.size():v[i]=clampi(int(cfg.get_value("perfil",str(i),v[i])),0,OPTIONS[i].size()-1)

func cambiar(g,i,d):
 v[i]=posmod(v[i]+d,OPTIONS[i].size())
 if i==0:
  v[3]=[1,2,3][v[0]]
  v[4]=v[0]
  v[5]=int(v[0]>0)
  v[6]=int(v[0]==2)
 var cfg=ConfigFile.new()
 for j in v.size():cfg.set_value("perfil",str(j),v[j])
 cfg.save(FILE)
 aplicar(g,i in [1,2])

func aplicar(g,ventana):
 var w=g.get_window()
 if ventana:
  w.mode=Window.MODE_FULLSCREEN if v[1]==2 else Window.MODE_WINDOWED
  if v[1]!=2:
   w.borderless=v[1]==1
   w.size=RES[v[2]]
   w.move_to_center()
 w.scaling_3d_scale=[.5,.67,.8,1.][v[3]]
 w.positional_shadow_atlas_size=[512,1024,2048][v[4]]
 w.mesh_lod_threshold=[3.,1.5,1.][v[4]]
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v[7] else DisplayServer.VSYNC_DISABLED)
 var atmosfera=g.get_node("Atmosfera")
 var env=atmosfera.environment
 if atmosfera.has_method("aplicar_postprocesado"):atmosfera.aplicar_postprocesado(v[10],v[0]==0)
 env.glow_enabled=v[5]==1
 if RenderingServer.get_current_rendering_method()=="forward_plus":
  env.volumetric_fog_enabled=v[6]==1
  env.volumetric_fog_density=.008
  env.volumetric_fog_length=42.
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,v[8]*.1)))

func gain():
 return [.6,.8,1.,1.2,1.5][v[9]]
