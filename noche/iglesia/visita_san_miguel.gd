extends Node3D
signal salir
@export var modo_embebido=false
@onready var player:CharacterBody3D=$Visitante
@onready var cam:Camera3D=$Visitante/Camara
var angulo=0.
var giro=0.
var velocidad=3.0
var mando=0
var activa=true
var aviso:Label
var velas_luz:Array[OmniLight3D]=[]
var velas_base:Array[float]=[]
var tiempo_velas=0.
var acumulado_velas=0.
func _ready():
 if Engine.is_editor_hint():return
 cam.current=true
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 var capa=CanvasLayer.new()
 add_child(capa)
 aviso=Label.new()
 aviso.text="SAN MIGUEL   ·   E / Y: volver a la calle" if modo_embebido else "SAN MIGUEL   ·   WASD / mando   ·   ESC: salir"
 aviso.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 aviso.modulate=Color(.92,.86,.75,.9)
 aviso.add_theme_font_size_override("font_size",16)
 capa.add_child(aviso)
 aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
 aviso.position.y=20
 var velas=get_node_or_null("VelasDelPasillo")
 if velas:
  for child in velas.get_children():
   if child is OmniLight3D:
    velas_luz.append(child)
    velas_base.append(child.light_energy)
func _process(dt):
 if not activa:return
 tiempo_velas+=dt
 acumulado_velas+=dt
 if acumulado_velas<.10:return
 acumulado_velas=0.
 for i in velas_luz.size():
  velas_luz[i].light_energy=velas_base[i]*(.94+.045*sin(tiempo_velas*7.9+float(i)*1.6)+.025*sin(tiempo_velas*13.4+float(i)*.83))
func _input(e):
 if not activa:return
 if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  angulo-=e.relative.x*.0022
  giro=clampf(giro-e.relative.y*.0022,-1.23,1.23)
 elif e is InputEventJoypadMotion:mando=e.device
 elif e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE or (e.keycode==KEY_E and player.position.z>16.):
   cerrar()
 elif e is InputEventJoypadButton and e.pressed:
  if e.button_index==JOY_BUTTON_B or (e.button_index==JOY_BUTTON_Y and player.position.z>16.):cerrar()
func cerrar():
 if modo_embebido:
  activa=false
  salir.emit()
 else:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  get_tree().quit()
func _physics_process(dt):
 if not activa:return
 if aviso:aviso.visible=player.position.z>15.5
 var a=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
 if not Input.get_connected_joypads().is_empty():
  var left=Vector2(Input.get_joy_axis(mando,JOY_AXIS_LEFT_X),Input.get_joy_axis(mando,JOY_AXIS_LEFT_Y))
  var right=Vector2(Input.get_joy_axis(mando,JOY_AXIS_RIGHT_X),Input.get_joy_axis(mando,JOY_AXIS_RIGHT_Y))
  if left.length()>.16:a+=left
  if right.length()>.16:
   angulo-=right.x*dt*2.15
   giro=clampf(giro-right.y*dt*1.7,-1.23,1.23)
 angulo+=dt*1.8*(float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT)))
 giro=clampf(giro+dt*1.2*(float(Input.is_key_pressed(KEY_PAGEUP))-float(Input.is_key_pressed(KEY_PAGEDOWN))),-1.23,1.23)
 player.rotation.y=angulo
 cam.rotation.x=giro
 var direction=player.basis*Vector3(a.limit_length(1.).x,0,a.limit_length(1.).y)
 var speed=velocidad*(1.55 if Input.is_key_pressed(KEY_SHIFT) else 1.)
 player.velocity.x=direction.x*speed
 player.velocity.z=direction.z*speed
 player.velocity.y-=dt*16.
 if player.is_on_floor():player.velocity.y=-.1
 player.move_and_slide()
 if player.position.y<-3.:player.position=Vector3(0,.1,17.1)
