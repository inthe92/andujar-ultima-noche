extends RefCounted
var num=1
var id=0
func tecla(b):
 return {JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_X:KEY_R,JOY_BUTTON_Y:KEY_I,JOY_BUTTON_BACK:KEY_M,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_RIGHT_SHOULDER:KEY_Q,JOY_BUTTON_LEFT_SHOULDER:KEY_SPACE}.get(b,KEY_NONE)

func evento(g,e):
 id=e.device
 var k=tecla(e.button_index)
 if e.button_index==JOY_BUTTON_LEFT_SHOULDER and g.map:k=KEY_MINUS
 if e.button_index==JOY_BUTTON_RIGHT_SHOULDER and g.map:k=KEY_EQUAL
 var m=g.sim.rescue
 if m.puzzle and m.step_id==m.CUADRO:num=maxi(1,num)
 if m.puzzle and e.pressed and k!=KEY_ESCAPE:
  var panel=m.step_id==m.CUADRO
  var cols=3 if panel else 5
  var first=1 if panel else 0
  if k==KEY_ENTER:k=KEY_0+num
  elif k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
   num=first+posmod(num-first+{KEY_UP:-cols,KEY_DOWN:cols,KEY_LEFT:-1,KEY_RIGHT:1}[k],10-first)
   return
 if k==KEY_NONE:return
 var key=InputEventKey.new()
 key.set_meta("mando",true)
 key.keycode=k
 key.pressed=e.pressed
 g._input(key)

func axes(a):
 var v=Vector2(Input.get_joy_axis(id,a),Input.get_joy_axis(id,a+1))
 return v.normalized()*clampf((v.length()-.2)/.8,0.,1.)
