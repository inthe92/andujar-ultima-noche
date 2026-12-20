extends RefCounted

# Local +Z points through the snout. Rendering, shots and venom share these poses.
const HEIGHT=22.
# The crown sits 1.8 m above the pivot at the resting pitch of 0.32 rad.
const JAW=HEIGHT-1.80
const NECK_SCALE=JAW/21.25
const RELEASE=.76
const CONTACT=Vector3(-6.1,JAW-1.,-3.7)
const LIPS=Vector3(0,-1.03,3.37)
const RADII=[1.93,2.1,1.98,1.81,1.95,2.69,3.21,3.13,2.37,1.51]
const DEPTH=[1.95,1.84,1.73,1.6,1.6,1.78,1.86,1.84,1.68,1.36]

# Keep the coil on the original pit. The upper body leans towards the
# editable helipad after the helicopter falls. The front parapet is local Z=0.
const EDGE_DISTANCE=8.45
static func approach(m):
	return smoothstep(4.95,m.INTRO,m.INTRO-m.entrance)

static func anchor(m):
	var pad=m.Roof.FRAME.inverse()*m.Roof.PAD
	var offset=(m.boss.p.x-m.PIT.x)*.65
	var edge=m.Roof.FRAME*Vector3(pad.x+offset,0.,-EDGE_DISTANCE)
	return m.boss.p.lerp(edge,approach(m))

static func facing(m):
	var target=m.venom if m.flight>0. else m.Roof.PAD
	var z=(target-anchor(m))*Vector3(1,0,1)
	z=Vector3.BACK if z.length_squared()<.001 else z.normalized()
	if m.entrance>0.:
		# Follow the helicopter, turn towards the plaza, then face the roof.
		var t=m.INTRO-m.entrance
		var start=atan2(CONTACT.x,CONTACT.z)+TAU
		var yaw=lerpf(start,2.95,smoothstep(2.65,4.1,t))
		yaw=lerp_angle(yaw,atan2(z.x,z.z),smoothstep(4.95,m.INTRO,t))
		z=Vector3.BACK.rotated(Vector3.UP,yaw)
	return Basis(Vector3.UP.cross(z),Vector3.UP,z)

static func age(m):
	return m.flight-m.warning if m.warning>0. else 3.

static func head(m,t):
	var wind=smoothstep(0.,.55,t)
	var strike=smoothstep(.55,RELEASE,t)
	var recover=1.-smoothstep(RELEASE+.12,RELEASE+.71,t)
	var back=(wind-strike)*recover
	var thrust=strike*recover
	var frame=facing(m)
	var drop=clampf((JAW-m.venom.y)*.19,1.,3.8)
	var center=anchor(m)+Vector3.UP*(JAW+1.55*back-drop*thrust)+frame.z*(1.82-3.1*back+1.43*thrust)
	var aim=m.venom-center
	var pitch=clampf(atan2(-aim.y,aim.dot(frame.z))-.13,.12,1.1)
	var rest=lerpf(.16,.32,approach(m))
	return Transform3D(frame*Basis(Vector3.RIGHT,rest-.53*back+(pitch-rest)*thrust),center)

static func look_from(m,eye):
	var target=head(m,age(m))*Vector3(0,-.48,2.38)
	var aim=target-eye
	return Vector2(atan2(aim.x,-aim.z),atan2(aim.y,Vector2(aim.x,aim.z).length()))

static func spine(m,h):
	var f=facing(m)
	var lean=anchor(m)-m.boss.p
	var shift=h.origin-anchor(m)-Vector3.UP*JAW
	var points=[m.PIT+Vector3.UP*.15,
		m.PIT+f*Vector3(.66,2.,1.4),
		m.PIT.lerp(m.boss.p,.23)+f*Vector3(1.28,3.93,2.24),
		m.PIT.lerp(m.boss.p,.39)+f*Vector3(1.46,6.,2.16),
		m.PIT.lerp(m.boss.p,.65)+f*Vector3(.64,8.9,.53)+lean*.23,
		m.boss.p+f*Vector3(-.84,12.6,-1.7)+shift*.17+lean*.54,
		m.boss.p+f*Vector3(-1.42,16.,-2.82)+shift*.44+lean*.82,
		m.boss.p+f*Vector3(-1.39,18.05,-2.64)+shift*.63+lean*.93,
		m.boss.p+f*Vector3(-.84,19.95,-1.55)+shift*.81+lean*.98,
		h.origin-f.z*.46]
	for i in points.size()-1:
		points[i].y*=NECK_SCALE
	return points

# Horizontal slices bound the moving S-curve. Only the two skull volumes
# count as headshots. A pellet always stops at its first contact.
static func targets(m):
	var h=head(m,age(m))
	var points=spine(m,h)
	var rows=[]
	for i in points.size()-1:
		var low=points[i].y
		var high=points[i+1].y
		var p=points[i].lerp(points[i+1],.5)
		p.y=low
		rows.append([p,(RADII[i]+RADII[i+1])*.5,high-low,false])
	for depth in [.36,2.38]:
		var p=h*Vector3(0,.52,depth)
		rows.append([p-Vector3.UP*1.28,2.3 if depth<1. else 1.56,2.56,true])
	return rows
