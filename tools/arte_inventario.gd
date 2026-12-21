extends SceneTree
# Dibujar el perfil de la escopeta con veta de nogal y acero desgastado.
var img=Image.create(1100,240,false,Image.FORMAT_RGBA8)
var noise=FastNoiseLite.new()
func franja(x0,x1,y0,y1,b0,b1,wood=false):
 for x in range(x0,x1):
  var t=float(x-x0)/(x1-x0)
  var y=lerpf(y0,y1,t)
  var b=lerpf(b0,b1,t)
  for j in range(roundi(y),roundi(b)):
   var u=(j-y)/(b-y)
   var n=noise.get_noise_2d(x*.14,j+sin(x*.02)*2)*.24+randfn(0,.054)
   var f=.26+.38*sin(PI*u)+.68*exp(-absf(u-.25)*21)+n
   if wood:f=.28+.73*sin(PI*pow(maxf(0,u),.68))+n+.13*sin(j*1.6+noise.get_noise_2d(x*.2,j)*11)
   if u<.034:f=randf_range(.8,1.55)
   if u>.95:f*=.37
   img.set_pixel(x,j,(Color("995538") if wood else Color("797b80"))*f+Color(0,0,0,1))
func _initialize():render.call_deferred()
func render():
 seed(17)
 noise.frequency=.11
 franja(75,580,80,80,106,106)
 franja(50,74,43,43,64,64)
 franja(17,565,58,58,80,80)
 franja(110,126,56,56,111,111)
 franja(261,492,77,77,123,123,true)
 for i in range(276,481,8):franja(i,i+3,78,78,122,122)
 franja(488,699,53,53,119,119)
 franja(693,746,53,69,119,105)
 franja(528,645,64,64,88,88)
 franja(536,639,67,67,85,85)
 franja(585,606,116,116,135,135)
 franja(605,618,131,131,146,146)
 franja(617,680,142,142,151,151)
 franja(644,653,115,115,135,135)
 franja(648,666,132,135,136,139)
 franja(674,705,115,111,151,151)
 franja(698,742,55,68,153,167,true)
 franja(742,765,68,74,167,134,true)
 franja(765,828,74,65,134,144,true)
 franja(828,855,65,51,144,153,true)
 franja(855,1058,51,79,153,217,true)
 franja(1058,1079,78,81,218,220)
 img.save_png("res://noche/medalla/nogal.png")
 var vp=SubViewport.new()
 vp.size=Vector2i(640,420)
 vp.transparent_bg=true
 vp.own_world_3d=true
 root.add_child(vp)
 var cam=Camera3D.new()
 vp.add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=1.5
 cam.position=Vector3(0,1.4,2.)
 cam.look_at(Vector3.ZERO)
 var obj=MeshInstance3D.new()
 vp.add_child(obj)
 for key in ["Cartuchos","Balas"]:
  obj.mesh=load("res://noche/suministros/"+key+".res")
  obj.scale=Vector3.ONE*1.12/obj.mesh.get_aabb().size.x
  obj.rotation.y=-.44
  obj.position=-(obj.basis*obj.mesh.get_aabb().get_center())
  vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  for i in 4:await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://noche/medalla/"+key+".png")
 quit()
