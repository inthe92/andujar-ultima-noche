extends RefCounted
# Compact snapshots. Geometry and pickup positions are identical on all peers.
const Behavior=preload("res://noche/conducta.gd")
const INTEGER=["rifle","reserve","owned","hp","armour","gun","ammo","kills","collect","shots","leaps","mag","tube","stage_r"]
const REAL=["cool","shot","hurt","hit","angle","step","safe","respawn","progress","swap_time"]
static func vector(out,v):
	for k in 3:out.put_16(roundi(v[k]*256))
static func read_vector(buf):
	return Vector3(buf.get_16(),buf.get_16(),buf.get_16())/256.
# Wing frames repeat every four steps. Walking uses sin(phase/2).
static func cycle(kind):
	return 4. if kind==Behavior.Clan.BIRD else TAU*2.

static func write(sim):
	var buf=StreamPeerBuffer.new()
	buf.put_u32(sim.tick)
	buf.put_u8(sim.bells)
	buf.put_u8(int(sim.finished))
	buf.put_u8(sim.players.size())
	for id in sim.players:
		var p=sim.players[id]
		buf.put_u32(id)
		vector(buf,p.p)
		vector(buf,p.v)
		buf.put_float(p.dir.x)
		buf.put_float(p.dir.y)
		# Dry reload, electric hit, previous weapon, blood on the two tools.
		buf.put_u8(int(p.dry) | (int(p.shocked)<<1) | ((p.swap_from&3)<<2) | ((p.swap_from&4)<<4) | (p.brush_blood<<4) | (p.shaker_blood<<5))
		# Four bits of head durability, four of spare inventory.
		buf.put_u8(p.brush_left | (p.brush_spares<<4))
		buf.put_u8(floori(p.shaker_battery))
		for key in INTEGER:buf.put_u16(p[key])
		for key in REAL:buf.put_float(p[key])
	buf.put_u8(sim.enemies.size())
	for e in sim.enemies:
		vector(buf,e.p)
		buf.put_u8(e.id)
		buf.put_u8(e.k | (e.death<<4))
		# Bits 4–6 hold the six police poses; bit 7 records cutter contact.
		buf.put_u8(int(e.awake) | (int(e.charge>0.)<<1) | (int(e.release>0.)<<2) | (int(e.stride>0.)<<3) | (Behavior.pose(e)<<4) | (int(e.get("cut",false))<<7))
		buf.put_u8(clampi(ceili(e.life),0,255))
		buf.put_u8(roundi(e.flash*255))
		buf.put_u8(roundi(e.dead*255))
		buf.put_u16(floori(fposmod(e.phase,cycle(e.k))*65536./cycle(e.k)))
	# One availability bit per fixed item leaves room for six pickups
	# within the 1200-byte budget, including the rooftop guards' loot.
	for start in range(0,sim.items.size(),8):
		var mask=0
		for i in range(start,mini(start+8,sim.items.size())):
			if sim.items[i].wait>0:mask|=1<<(i-start)
		buf.put_u8(mask)
	buf.put_u8(sim.drops.size())
	for drop in sim.drops:
		# Signed X/Z in sixteenths of a metre, height in eighths.
		var x=roundi(drop.p.x*16.)&4095
		var z=roundi(drop.p.z*16.)&4095
		var y=clampi(roundi(drop.p.y*8.),0,127)
		buf.put_u32(x|(z<<12)|(y<<24)|(drop.kind<<31))
	buf.put_u8(sim.bolts.size())
	for b in sim.bolts:
		vector(buf,b.p)
		buf.put_u8(b.kind)
	if sim.duel:sim.duel.write(buf,sim.players)
	elif sim.rescue:sim.rescue.write(buf)
	return buf.data_array
static func apply(sim,bytes):
	var buf=StreamPeerBuffer.new()
	buf.data_array=bytes
	var stamp=buf.get_u32()
	if stamp<=sim.tick:return false
	sim.tick=stamp
	sim.bells=buf.get_u8()
	sim.finished=bool(buf.get_u8())
	sim.players.clear()
	for i in buf.get_u8():
		var id=buf.get_u32()
		var p={"p":read_vector(buf),"v":read_vector(buf),"dir":Vector2(buf.get_float(),buf.get_float()),"msg":"RECOGIDO"}
		var flags=buf.get_u8()
		p.dry=bool(flags&1)
		p.shocked=bool(flags&2)
		p.swap_from=((flags>>2)&3)|((flags>>4)&4)
		p.brush_blood=int(bool(flags&16))
		p.shaker_blood=int(bool(flags&32))
		var brush=buf.get_u8()
		p.brush_left=brush&15
		p.brush_spares=brush>>4
		p.shaker_battery=float(buf.get_u8())
		for key in INTEGER:p[key]=buf.get_u16()
		for key in REAL:p[key]=buf.get_float()
		sim.players[id]=p
	sim.enemies.clear()
	for i in buf.get_u8():
		var point=read_vector(buf)
		var key=buf.get_u8()
		var tag=buf.get_u8()
		var flags=buf.get_u8()
		sim.enemies.append({"p":point,"id":key,"k":tag&15,"death":tag>>4,"remote_pose":(flags>>4)&7,"awake":bool(flags&1),"charge":float(bool(flags&2)),"release":float(bool(flags&4)),"stride":float(bool(flags&8)),"cut":bool(flags&128),"life":buf.get_u8(),"flash":buf.get_u8()/255.,"dead":buf.get_u8()/255.,"phase":buf.get_u16()*cycle(tag&15)/65536.})
	var unavailable=0
	for i in sim.items.size():
		if i%8==0:unavailable=buf.get_u8()
		sim.items[i].wait=(unavailable>>(i%8))&1
	sim.drops.clear()
	for i in buf.get_u8():
		var packed=buf.get_u32()
		var x=(packed&4095)
		var z=(packed>>12)&4095
		var point=Vector3(x-4096 if x>=2048 else x,((packed>>24)&127)*2,z-4096 if z>=2048 else z)/16.
		sim.drops.append({"p":point,"kind":packed>>31,"wait":0.,"dropped":true})
	sim.bolts.clear()
	for i in buf.get_u8():sim.bolts.append({"p":read_vector(buf),"kind":buf.get_u8()})
	if sim.duel:sim.duel.read(buf,sim.players)
	elif buf.get_available_bytes()==preload("res://noche/evacuacion.gd").SYNC_BYTES:
		if not sim.rescue:
			sim.rescue=preload("res://noche/evacuacion.gd").new()
			sim.rescue.setup(sim.level)
		sim.rescue.read(buf)
	return true
