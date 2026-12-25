extends Node3D
# Local cosmetics. Bounded sprays. Once a body has landed only the renderer handles it.
const Clan=preload("res://noche/cofradia.gd")
const Arms=preload("res://noche/armas.gd")
const CAP=144
const CAP_ARCADE=48
const RESTOS_ARCADE=36
const CAP_MOVIL=24
const RESTOS_MOVIL=20
# Atlas propio de adornos, energía y salpicadura roja de monstruos ficticios.
# La cabeza separada se omite; la derrota conserva su animación de ceniza.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const FRAGMENTOS="res://noche/arcade/recursos_propios/fragmentos_demonios.png"
const FC=192
const GARRA=1
const ALA=2
const PEZUNA=3
const ARMADURA=4
const CUERNO=5
const CADENA=6
const BACULO=7
const SANGRE=8
const HUMO=9
const CHISPA=10
const BRASAS=11
const FAMILIAS_FRAGMENTO={
 "paloma":[ALA,CUERNO],"cantora_saetas":[ALA,CADENA],"demonio_alada":[ALA,GARRA,CUERNO],
 "caballo":[PEZUNA,ARMADURA,CUERNO],"cofrade":[ARMADURA,CADENA,BACULO],"cofrade_maza":[ARMADURA,CUERNO,CADENA],
 "nazareno_fuego":[BACULO,CADENA,ARMADURA],"portador_trono":[ARMADURA,CADENA,CUERNO],"mayordomo_caos":[ARMADURA,CUERNO,BACULO],
 "virgen_noche":[ARMADURA,BACULO,CADENA],"herrero_yunque":[ARMADURA,CADENA,CUERNO],"puntero_cruz":[BACULO,CADENA,ARMADURA],
 "tamborilero_animas":[CADENA,CUERNO,ARMADURA],"romero":[CUERNO,CADENA],"romera":[CUERNO,CADENA],"borracha_infernal":[CADENA,CUERNO],
 "nodriza":[CADENA,BACULO],"egilona":[CADENA,BACULO],"serpiente":[GARRA,CADENA,CUERNO],"atlante":[ARMADURA,CUERNO],"decapitado":[ARMADURA,CADENA],"comediante":[BACULO,CADENA],"bruja":[BACULO,CADENA],"olivo":[BACULO,CUERNO],"compania":[BACULO,CADENA],"anima":[CADENA]
}
var arcade_ligero=false
var movil_ligero=false
var limpieza_tiempo=0.
var remains=[]
var settling=[]
var seen={}
var previous={}
var impactos_previos={}
var pieces=[]
var cursor=0
var seed_fx=RandomNumberGenerator.new()
var drops=[]
var pool
var fragmentos:Texture2D
var remate_seq_visto:=0
var remates_pendientes:Array=[]
var remates_fx:=0

const UP=Vector3.UP
func _ready():
	seed_fx.seed=883
	if arcade_ligero:
		fragmentos=Arte.textura(FRAGMENTOS)
	else:
		for i in 4:drops.append(stain(20))
		pool=puddle()

func stain(n):
	var im=Image.create(n,n,false,Image.FORMAT_RGBA8)
	var palette=[Color("390e22"),Color("681129"),Color("a51021"),Color("dc2021"),Color("ff6d52")]
	for j in 9:
		var center=Vector2.ONE*n*.5
		if j>0:center+=Vector2.RIGHT.rotated(rand(-PI,PI))*rand(.09,.46)*n
		var radius=n*(.24 if j==0 else rand(.015,.13))
		for x in range(maxi(0,int(center.x-radius-1)),mini(n,ceili(center.x+radius+1))):
			for y in range(maxi(0,int(center.y-radius-1)),mini(n,ceili(center.y+radius+1))):
				var rel=(Vector2(x,y)-center)/radius
				if rel.length()>rand(.8,1.12):continue
				var c=2
				if rel.y<-.3:c+=1
				if rel.y>.48:c-=1
				if rel.y<-.55 and rel.x<0:c+=1
				im.set_pixel(x,y,palette[c])
	return ImageTexture.create_from_image(im)

func reset():
	for b in remains:b.node.queue_free()
	settling.clear()
	remains.clear()
	cursor=0
	seen.clear()
	previous.clear()
	impactos_previos.clear()
	remate_seq_visto=0;remates_pendientes.clear();remates_fx=0
	for b in pieces:
		b.node.visible=false
		b.life=0.

func rand(a,b):return seed_fx.randf_range(a,b)

func emit(tex,p,v,floor_y,size,duration,flat=false,permanent=false,prioridad=0):
	var b
	var limite=CAP_MOVIL if movil_ligero else (CAP_ARCADE if arcade_ligero else CAP)
	var limite_restos=RESTOS_MOVIL if movil_ligero else RESTOS_ARCADE
	if permanent and arcade_ligero and remains.size()>=limite_restos:
		b=remains.pop_front()
		settling.erase(b)
		remains.append(b)
		settling.append(b)
	elif permanent or pieces.size()<limite:
		var sp=Sprite3D.new()
		add_child(sp)
		sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b={"node":sp}
		sp.visibility_range_end=22. if movil_ligero else 38.
		sp.visibility_range_end_margin=3.
		if permanent:
			remains.append(b)
			settling.append(b)
		else:pieces.append(b)
	else:
		# La piscina no crece por el remate. Una chispa ordinaria nunca
		# sobrescribe sangre/fragmentos prioritarios aún visibles del remate.
		var slot=cursor
		if arcade_ligero:
			var hallado=false
			for i in limite:
				if pieces[slot].life<=0. or int(pieces[slot].get("prioridad",0))<=prioridad:
					hallado=true;break
				slot=(slot+1)%limite
			if not hallado:return null
		b=pieces[slot]
		cursor=(slot+1)%limite
	var node=b.node
	node.material_override=null
	node.region_enabled=false
	node.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	node.texture=tex
	node.alpha_scissor_threshold=.43
	node.modulate=Color.WHITE
	node.pixel_size=size/tex.get_height()
	node.position=p
	node.visible=true
	node.flip_h=false
	b.floor_y=floor_y
	b.flat=flat
	b.v=v
	b.life=duration
	b.turn=rand(-8.,8.)
	b.angle=rand(-PI,PI)
	b.rest=flat
	b.bounced=false
	b.size=node.pixel_size
	b.age=0.
	b.flotante=false
	b.fx_arcade=false
	b.prioridad=prioridad
	b.remate_seq=0
	b.min_cerca=.12
	b.opacidad_fx=1.
	return b

func spray(p,amount,base):
	if movil_ligero:amount=mini(6,maxi(2,roundi(amount*.18)))
	elif arcade_ligero:amount=mini(12,maxi(3,roundi(amount*.27)))
	for j in amount:
		var vel=Vector3(rand(-3.1,3.1),rand(.65,5.3),rand(-3.1,3.1))
		emit(drops[j%4],p,vel,base,rand(.09,.32),rand(1.3,4.4))

# Los fragmentos y fogonazos comparten exactamente la piscina anterior de
# 48 (Mac/Deck) o 24 (móvil). No se añaden restos permanentes ni luces.
func fragmento(celda:int,p:Vector3,v:Vector3,base:float,tam:float,duracion:float,flotante=false,prioridad=0,remate_seq=0):
	if not fragmentos:return null
	var limite=CAP_MOVIL if movil_ligero else CAP_ARCADE
	while pieces.size()>limite:
		var sobrante=pieces.pop_back();sobrante.node.queue_free()
	cursor=posmod(cursor,limite)
	var b=emit(fragmentos,p,v,base,tam,duracion,false,false,prioridad)
	if b==null:return null
	var sp:Sprite3D=b.node
	sp.region_enabled=true
	sp.region_rect=Rect2(celda%4*FC,floori(float(celda)/4.)*FC,FC,FC)
	sp.pixel_size=tam/FC
	sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sp.alpha_scissor_threshold=.22
	if flotante:sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
	b.size=sp.pixel_size;b.flotante=flotante;b.fx_arcade=true;b.celda=celda;b.remate_seq=remate_seq
	return b

func marca_roja(game,p:Vector3,tam:float,duracion:float,prioridad:int,remate_seq=0):
	# Marca horizontal en el suelo de vida finita; comparte la misma piscina.
	var suelo:float=game.sim.level.surface(p.x,p.z,p.y+.10)+.075
	var b=fragmento(SANGRE,Vector3(p.x,suelo,p.z),Vector3.ZERO,suelo,tam,duracion,true,prioridad,remate_seq)
	if b==null:return
	b.rest=true;b.flat=true;b.turn=0.;b.opacidad_fx=.72
	b.node.modulate=Color(.62,.42,.42,.72)
	b.node.basis=Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.BACK,b.angle)

func evento_remate(game)->Dictionary:
	if game.sim==null or not game.sim.players.has(1):return {}
	return game.sim.players[1].get("arcade_remate_evento",{})

func agendar_remate(game,e=null)->bool:
	var evento=evento_remate(game)
	if evento.is_empty():return false
	var coincide=e!=null and e.id==evento.get("id",-1)
	var seq=int(evento.get("seq",0))
	if seq>remate_seq_visto:
		remate_seq_visto=seq
		var altura:float=float(e.get("brutal_altura",2.0)) if coincide else 2.0
		# Sangre y sonido llegan con el golpe. El momento se lee del propio evento:
		# la cámara externa lo adelanta si consigue su encuadre.
		if remates_pendientes.size()>=3:remates_pendientes.pop_front()
		remates_pendientes.append({"evento":evento,"t":0.,"alto":altura})
	return coincide

func estallido_remate(game,pendiente:Dictionary):
	var e:Dictionary=pendiente.evento
	var p:Vector3=e.victima
	var h:float=pendiente.alto
	var seq:int=e.get("seq",0)
	var at=p+UP*h*.55
	var base=p.y+.058
	var cantidad=3 if movil_ligero else 5
	# Gran salpicadura centrada y detalles rojos fugaces; a diferencia de
	# sangre ordinaria, mantienen lectura a corta distancia sin cebar la vista.
	var principal=fragmento(SANGRE,at,UP*.24,base,1.08 if movil_ligero else 1.28,.92,true,3,seq)
	if principal!=null:principal.min_cerca=.68;principal.opacidad_fx=.95
	for j in cantidad:
		var punto=at+Vector3(rand(-.24,.24),rand(-.16,.22),rand(-.24,.24))
		var vel=Vector3(rand(-2.2,2.2),rand(.35,2.3),rand(-2.2,2.2))
		fragmento(SANGRE,punto,vel,base,rand(.19,.42),rand(.45,.84),false,3,seq)
	var piezas:Array=FAMILIAS_FRAGMENTO.get(str(e.get("alias","")),[CUERNO,CADENA,ARMADURA])
	for j in (1 if movil_ligero else 2):
		fragmento(piezas[j%piezas.size()],at,Vector3(rand(-2.,2.),rand(1.,2.8),rand(-2.,2.)),base,rand(.34,.55),1.25,false,3,seq)
	marca_roja(game,p,1.55 if movil_ligero else 1.9,3.0,3,seq)
	remates_fx+=1
	game.audio("impacto",-8.,rand(.83,1.2))

func impacto_arcade(game,e,p:Vector3,hit:bool):
	# La simulación y el director de demonios ya resuelven daño, derribo y
	# muerte; esta función sólo lee el evento y usa imágenes fugaces.
	var h:float=float(e.get("brutal_altura",.65 if e.k==Clan.BIRD else Clan.HEIGHT[e.k]))
	var base:float=p.y+.058
	var at:Vector3=e.get("impacto",p+UP*h*.63)
	if e.life>0:
		if hit:
			var fuerte=bool(e.get("jefe_arcade",false)) or e.get("cut",false)
			fragmento(SANGRE,at,Vector3(rand(-.3,.3),rand(.12,.6),rand(-.3,.3)),base,rand(.65,.94) if fuerte else rand(.48,.72),.52,true,1)
			if fuerte or int(e.get("golpes",0))%3==0:
				fragmento(CHISPA,at,UP*.36,base,.38,.28,true,0)
		return
	if seen.has(e.id):return
	seen[e.id]=true
	var heavy=bool(e.get("jefe_arcade",false)) or e.death in [2,Arms.CUT_DEATH]
	var remate=agendar_remate(game,e)
	if not remate:game.audio("impacto",-8. if heavy else -13.,rand(.83,1.2))
	if not fragmentos or remate:return
	var piezas:Array=FAMILIAS_FRAGMENTO.get(str(e.get("brutal","")),[CUERNO,CADENA,ARMADURA])
	var origen=p+UP*h*.52
	if not remate:
		fragmento(SANGRE,origen,UP*.18,base,rand(.85,1.12) if heavy else rand(.60,.88),.65,true,2)
		if not movil_ligero and heavy:fragmento(SANGRE,origen+UP*.2,Vector3(rand(-1.,1.),.55,rand(-1.,1.)),base,.42,.55,false,2)
		marca_roja(game,p,rand(1.05,1.4) if heavy else rand(.75,1.),2.3,1)
	var cantidad=2 if movil_ligero else (4 if heavy else 3)
	for j in cantidad:
		var celda:int=piezas[(j+seed_fx.randi_range(0,piezas.size()-1))%piezas.size()]
		var vel=Vector3(rand(-2.2,2.2),rand(.8,2.6),rand(-2.2,2.2))
		fragmento(celda,origen,vel,base,rand(.23,.44),rand(.7,1.45),false,0)
	fragmento(HUMO,origen,UP*.72,base,rand(.68,.92),1.0,true,0)
	if not movil_ligero or heavy:fragmento(BRASAS,origen,UP*.38,base,rand(.52,.75),.7,true,0)

func impact(game,e,p):
	var id=e.id
	var hit=e.flash>previous.get(id,0.)+.005
	if e.has("golpes"):
		hit=e.golpes>impactos_previos.get(id,0)
		impactos_previos[id]=e.golpes
	previous[id]=e.flash
	if arcade_ligero:
		impacto_arcade(game,e,p,hit)
		return
	var h=Clan.HEIGHT[e.k]
	var high=e.death==1
	var floor_y=p.y+.058
	if e.k==Clan.BIRD:
		if hit:spray(p+UP*.25,6,.05)
		if e.has("reparto") or e.get("arcade_muerte_registrada",false):return
		if e.life<=0 and not seen.has(id):
			seen[id]=true
			var body=emit(Clan.Fauna.ART,p,Vector3.DOWN,.06,.65,INF,false,true)
			Clan.dress(body.node,e.k,false,0,2.)
			body.node.region_enabled=true
			body.size=body.node.pixel_size
		return
	if e.life>0:
		if hit:spray(e.get("impacto",p+UP*(h*.68)),35 if e.get("cut",false) else 9,floor_y)
		return
	if seen.has(id):return
	seen[id]=true
	var cut=e.death==Arms.CUT_DEATH
	var heavy=e.death==2 or cut
	game.audio("impacto",-8. if heavy else -13.,rand(.83,1.2))
	if cut:
		spray(p+UP*(h*.42),62,floor_y)
		spray(p+UP*(h*.82),32,floor_y)
	else:spray(e.get("impacto",p+UP*(h*(.84 if high else .56))),43 if heavy else 26,floor_y)
	var pool_size=rand(3.35,4.35) if cut else rand(2.35,3.12)
	emit(pool,p+UP*.057,Vector3.ZERO,floor_y,pool_size,INF,true,true)
	if e.has("mordisco") or e.has("reparto") or e.has("brutal") or e.get("arcade_muerte_registrada",false):return # El propio modelo cae y permanece en el suelo.
	if arcade_ligero:
		# Un cadáver retro apoyado, no seis miembros suspendidos indefinidamente.
		var body=emit(Clan.ORIGINAL,p+UP*.063,Vector3.ZERO,floor_y,h,INF,true,true)
		body.node.region_enabled=true
		Clan.dress(body.node,e.k,false)
		body.size=body.node.pixel_size
		return
	# Disjoint areas of the current costume, relative to the 512px source cell.
	var head=Rect2(161,0,190,118)
	if e.k==3:head=Rect2(201,0,158,203)
	if e.k in [6,7]:head=Rect2(155,0,200,138)
	var zones=[head,Rect2(32,118,123,204),Rect2(355,118,133,204),Rect2(155,118,200,204),Rect2(79,322,177,190),Rect2(256,322,177,190)]
	if e.k==3:
		zones=[head,Rect2(65,84,136,229),Rect2(359,84,112,229),Rect2(201,203,158,110),Rect2(92,313,164,199),Rect2(256,313,164,199)]
	elif high:zones=[head,Rect2(36,head.end.y,440,512-head.end.y)]

	if e.k>=9:
		zones=[Rect2(0,0,222,235),Rect2(222,144,167,90),Rect2(0,235,191,277),Rect2(191,234,201,125),Rect2(392,212,120,160),Rect2(191,359,206,153)]
	if not heavy and not high:zones=[Rect2(0,0,512,512)]
	if cut:
		# Two extra separations, with a fixed maximum of eight costume fragments.
		var divided=[]
		var splits=0
		for zone in zones:
			if splits<2 and zone.size.y>=160. and zone.size.x>=120.:
				var half_y=floorf(zone.size.y*.53)
				divided.append(Rect2(zone.position,Vector2(zone.size.x,half_y)))
				divided.append(Rect2(zone.position+Vector2(0,half_y),Vector2(zone.size.x,zone.size.y-half_y)))
				splits+=1
			else:divided.append(zone)
		zones=divided
	var right=game.side(game.yaw)
	for i in zones.size():
		var zone=zones[i]
		var point=zone.get_center()/512.
		var cell=Clan.region(e.k,false)
		var start=p+Clan.display_height(e.k)*(right*(point.x-.5)*cell.size.aspect()+UP*(1.-point.y))
		var v=right*((point.x-.5)*rand(4.,8.))+game.forward(game.yaw)*rand(.3,1.9)
		v.y=rand(3.,6.) if cut else (rand(2.,4.7) if heavy or (high and i==0) else rand(.1,1.5))
		var b=emit(Clan.ORIGINAL,start,v,floor_y+.002+i*.002,h,INF,false,true)
		var sp=b.node
		sp.region_enabled=true
		Clan.dress(sp,e.k,false)
		sp.region_rect=Rect2(cell.position+cell.size*zone.position/512.,zone.size*cell.size/512.)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://noche/desgarro.gdshader")
		mat.set_shader_parameter("skin",sp.texture)
		mat.set_shader_parameter("cutoff",sp.alpha_scissor_threshold)
		var start_uv=sp.region_rect.position/sp.texture.get_size()
		var extent=sp.region_rect.size/sp.texture.get_size()
		mat.set_shader_parameter("crop",Vector4(start_uv.x,start_uv.y,extent.x,extent.y))
		sp.material_override=mat
		b.size=sp.pixel_size
		b.angle=0.
		b.turn=rand(-6.,6.) if heavy or (high and i==0) else rand(-1.1,1.1)

# Reloj común de eventos de presentación. La ruta congelada llama sólo
# avanzar_remate: los efectos de la horda no avanzan ni caducan durante ella.
func preparar_remates(dt,game):
	agendar_remate(game)
	for i in range(remates_pendientes.size()-1,-1,-1):
		var r=remates_pendientes[i];r.t+=dt
		if r.t>=float(r.evento.get("contacto",0.)):
			estallido_remate(game,r);remates_pendientes.remove_at(i)

func avanzar_remate(dt,game):
	if not arcade_ligero:return
	preparar_remates(dt,game)
	# Sólo las partículas que pertenecen al evento actual: ni un remate
	# anterior ni las salpicaduras normales envejecen mientras se congela.
	for b in pieces:
		if b.life>0. and int(b.get("remate_seq",0))==remate_seq_visto and remate_seq_visto>0:
			_move_piece(dt,game,b)

func advance(dt,game):
	if arcade_ligero:
		# Con la toma en marcha sólo cuenta su propio reloj (avanzar_remate): el
		# fotograma que la inicia no debe adelantar la sangre al golpe.
		var en_toma:bool=game.sim!=null and game.sim.players.has(1) and float(game.sim.players[1].get("arcade_remate_fx",0.))>0.
		preparar_remates(0. if en_toma else dt,game)
		limpieza_tiempo+=dt
		if limpieza_tiempo>=1.:
			limpieza_tiempo=0.
			var vivos:Dictionary={}
			for e in game.foes:vivos[e.id]=true
			for tabla in [seen,previous,impactos_previos,game.enemy_sounds]:
				for id in tabla.keys():
					if not vivos.has(id):tabla.erase(id)
	for i in range(settling.size()-1,-1,-1):
		var b=settling[i]
		_move_piece(dt,game,b)
		if b.rest and b.age>.55:settling.remove_at(i)
	for b in pieces:
		if b.life>0:_move_piece(dt,game,b)

func _move_piece(dt,game,b):
	var sp=b.node
	b.life-=dt
	b.age+=dt
	if b.life<=0:
		sp.visible=false
		return
	if b.get("flotante",false):
		sp.position+=b.v*dt
		b.angle+=b.turn*dt*.16
		sp.modulate.a=float(b.get("opacidad_fx",1.))*clampf(b.life/.25,0.,1.)
	elif not b.rest:
		b.v.y-=14.*dt
		b.angle+=b.turn*dt
		var q=sp.position+b.v*dt
		if game.has_method("draw_arena"):
			if game.sim.level.blocked(q,.06):
				q.x=sp.position.x
				q.z=sp.position.z
				b.v.x*=-.38
				b.v.z*=-.38
			b.floor_y=game.sim.level.surface(q.x,q.z,b.floor_y)+.061+(sp.get_instance_id()%25)*.001
		if q.y<b.floor_y:
			q.y=b.floor_y
			if not b.bounced and sp.region_enabled:
				b.v*=.34
				b.v.y=absf(b.v.y)
				b.bounced=true
			else:b.rest=true
		sp.position=q
	var facing=Basis(Vector3.RIGHT,-PI*.5) if b.rest else game.camera.basis
	sp.basis=facing*Basis(Vector3.BACK,b.angle)
	if b.rest and not sp.region_enabled and not b.flat:
		sp.modulate=Color("902c3b")
	var close=1. if is_inf(b.life) else clampf(sp.position.distance_to(game.camera.position)*.64,float(b.get("min_cerca",.12)),1.)
	sp.pixel_size=b.size*close*minf(1.,b.life*3.)*(minf(1.,.28+b.age*1.6) if b.flat else 1.)

# Irregular central pool with narrow trails, separate droplets and a broken wet rim.
func puddle():
	var im=Image.create(144,144,false,Image.FORMAT_RGBA8)
	var colors=[Color("340e1c"),Color("510f20"),Color("780d1d"),Color("a30f1a"),Color("e34228")]
	for i in 145:
		var angle=rand(-PI,PI)
		var d=rand(18.,65.)
		var r=rand(1.,3.8) if i>30 else rand(4.,14.)
		if i<11:
			d=rand(0.,24.)
			r=rand(13.,24.)
		var c=Vector2(72,72)+Vector2.RIGHT.rotated(angle)*d
		var length_=r*rand(1.,2.)
		for x in range(maxi(0,int(c.x-length_-2)),mini(144,ceili(c.x+length_+2))):
			for y in range(maxi(0,int(c.y-length_-2)),mini(144,ceili(c.y+length_+2))):
				var u=(Vector2(x,y)-c).rotated(-angle)/Vector2(length_,r)
				var f=u.length()+rand(-.09,.09)
				if f>=1.:continue
				var shade=0 if f>.92 else (1 if f>.76 else 2)
				if u.y<-.32 and f<.87:shade=4 if f>.77 and rand(0.,1.)>.61 else 3
				if im.get_pixel(x,y).a<.2 or f<.69:im.set_pixel(x,y,colors[shade])
	return ImageTexture.create_from_image(im)
