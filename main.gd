extends Node3D
var map=preload("res://depot.gd").new()
var ui
var media={}
var samples={}
var players=[]
var mobs=[]
var views=[]
var supplies=[]
var posters=[]
var t=0.
var played=0.
var mode="menu"
var wave=0
var finished=0
var settings=preload("res://settings.gd").new()
var voices=preload("res://radio.gd").new()
var weapon_scenes=[]
var drops=0
var wallets=[0,0]
var split_offer={}
var roulette={}
var gear=false
var final_hold=0.
var fx
var loot_limit=1
var killed=0
var wait=0.
var delay=0.
var to_spawn=0
var shake=true
var job=0
var code=[7,8,9]
var progress=0
var core
var upload=0.
var case_pos=0
var box_lock=0.
var best=0
var stash=[[],[]]
var savepath="user://deposito.cfg"
var sound
var pads=[]
var music
var temp=[]
var qa=false
var picked=0
var alone=false
var help=false
const OP=preload("res://operator.gd")
const INF=preload("res://infected.gd")
const BAG=preload("res://bag.gd")
func _ready():
	qa=not OS.get_environment("VARCO_QA").is_empty()
	if qa:savepath=OS.get_environment("VARCO_QA").path_join("deposito-test.cfg")
	settings.g=self
	var cfg=ConfigFile.new()
	if cfg.load(savepath)==OK:
		best=cfg.get_value("base","record",0)
		wallets=cfg.get_value("base","wallets",[cfg.get_value("base","bank",0),0])
		settings.load_cfg(cfg)
		stash=cfg.get_value("base","stash",[[],[]])
		shake=cfg.get_value("base","bodycam",true)
	for num in [9,8,1,2,6,7,10,11,12]:
		media[num]=load("res://assets/z"+str(num)+".glb")
	for clip in ["tone","alarm","hit","howl","power","shot","buck","step","snap"]:
		samples[clip]=load("res://assets/"+clip+".wav")
	for num in 8:
		var file="res://assets/gun"+str(num)+".glb"
		weapon_scenes.append(load(file) if ResourceLoader.exists(file) else preload("res://assets/carbine.glb"))
	for id in ["blast","bandage","ring","loot","equip","swish","metal","perk","open","roll","geiger","snarl0","snarl1","snarl2","gun0","gun1","gun2","gun3","gun4","gun5","gun6"]:
		samples[id]=load("res://assets/radio/"+id+".wav")
	add_child(voices)
	voices.init(self)
	add_child(map)
	map.build()
	fx=preload("res://field.gd").new()
	add_child(fx)
	fx.init(self)
	map.rebuild_obstacles()
	var overlay=CanvasLayer.new()
	overlay.layer=20
	add_child(overlay)
	ui=preload("res://ui.gd").new()
	ui.g=self
	overlay.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	create_views(1)
	music=AudioStreamPlayer.new()
	music.stream=preload("res://assets/room.wav")
	music.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	music.stream.loop_end=music.stream.get_length()*music.stream.mix_rate
	music.volume_db=-21
	add_child(music)
	music.play()
	Input.joy_connection_changed.connect(reconnect)
	get_window().focus_exited.connect(func():
		if not qa and mode=="active":pause(true))
	reset_menu()
	print("VARCO READY pads=",Input.get_connected_joypads()," path=",savepath)

func save_record():
	var cfg=ConfigFile.new()
	cfg.set_value("base","record",best)
	cfg.set_value("base","wallets",wallets)
	settings.store_cfg(cfg)
	cfg.set_value("base","stash",stash)
	cfg.set_value("base","bodycam",shake)
	if cfg.save(savepath)!=OK:push_error("Impossibile salvare il deposito")

func create_views(count):
	for p in players:
		remove_child(p)
		p.queue_free()
	for v in views:
		remove_child(v)
		v.queue_free()
	views.clear()
	players.clear()
	for i in count:
		var frame=SubViewportContainer.new()
		add_child(frame)
		frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
		frame.size=Vector2(1440,810./count)
		frame.position.y=i*frame.size.y
		frame.stretch=true
		var vp=SubViewport.new()
		frame.add_child(vp)
		vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		vp.world_3d=get_viewport().world_3d
		vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
		views.append(frame)
		var p=OP.new()
		add_child(p)
		players.append(p)
		p.setup(self,i,vp,count==2)
	reconnect(0,true)

func reconnect(_id,connected):
	pads=Input.get_connected_joypads()
	for p in players:
		p.device=-1
		if pads.size()>=2:p.device=pads[p.slot]
		elif pads.size()==1 and p.slot==1:p.device=pads[0]
		elif pads.size()==1 and players.size()==1 and alone:p.device=pads[0]
	if not connected and mode=="active":pause(true)

func display_gun(parent,id):
	var n=weapon_scenes[id].instantiate()
	parent.add_child(n)
	for k in ["Grip","Support"]:
		var x=n.find_child(k,true,false)
		if x:x.hide()
	return n
func award(by,e,head):
	var pts=500 if e.boss else (150 if head else 100)
	by.points+=pts
	by.kills+=1
	by.hit=.24
	by.confirm=true
	killed+=1
	if head:by.heads+=1
	by.note("+%d PT    /    "%pts+("COLOSSO" if e.boss else ("TESTA" if head else "INFETTO")))
	if e.keeper:core_fell(e.position)
	if not e.boss and drops<loot_limit and randf()<.092:
		drops+=1
		drop_item(e.position,[0,3,3,2,4,8].pick_random())
	voices.tell(by,"head" if head else "kill")
func clear_run():
	fx.reset()
	voices.silence()
	gear=false
	final_hold=0.
	split_offer={}
	roulette={}
	for i in 3:map.open_city(i,false,true)
	for i in 4:map.wing_active(i,false)
	map.suit_taken(false)
	map.case_model.show()
	for e in mobs:
		if is_instance_valid(e):e.hide();e.queue_free()
	for o in supplies:
		o.node.hide()
		o.node.queue_free()
	for o in posters:o.hide();o.queue_free()
	if is_instance_valid(core):core.hide();core.queue_free()
	for q in temp:
		if is_instance_valid(q):q.queue_free()
	temp.clear()
	posters.clear()
	mobs.clear()
	supplies.clear()
	map.door(false,true)
	map.second(false,true)
	map.move_case(0)
	map.signs[2].text="13  /  750"
	map.signs[5].text="02  /  1250"

func reset_menu():
	clear_run()
	if players.size()!=1 or mode!="menu":create_views(1)
	mode="menu"
	help=false
	ui.sel=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var p=players[0]
	p.position=Vector3(-1,0,9.3)
	p.cam.position=Vector3(-1.,1.52,9.3)
	p.weapon.hide()
	p.torch.light_energy=1.6
	p.cam.fov=52
	for data in [[-.49,8.26,0,2],[1.7,5.1,2,7],[-1.28,3.8,1,2]]:
		var e=spawn(Vector3(data[0],0,data[1]),data[2],data[3])
		e.rotation.y=PI-.35
		e.anim.speed_scale=.18
	map.district.fallout(0.,0)
	map.update(0.)
func start(count,pad_start=false):
	clear_run()
	alone=pad_start
	create_views(count)
	mode="active"
	help=false
	played=0
	upload=0.
	wave=0
	finished=0
	killed=0
	job=0
	progress=0
	case_pos=0
	box_lock=0
	voices.start()
	picked=0
	code.shuffle()
	for p in players:
		p.points=wallets[p.slot]
		wallets[p.slot]=0
		p.position=Vector3((p.slot-.5)*2.71 if count==2 else 0.,.05,13.4)
		p.yaw=-.14 if p.slot==0 else .19
		p.pose(.01,0.)
		p.use_lock=true
	for i in map.caches.size():
		var pos=map.caches[i]
		drop_item(Vector3(pos.x,pos.y*2+.06,pos.z),[3,5,7,0,6,2,0,7,8,3][i])
	make_posters()
	begin_wave()
	if not qa:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	save_record()

func pause(yes):
	mode="paused" if yes else "active"
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if yes or qa else Input.MOUSE_MODE_CAPTURED
	help=false
	ui.sel=0
	voices.mic.stream_paused=yes
	voices.score.stream_paused=yes
	for e in mobs:e.anim.active=not yes
	for p in players:
		if p.operator_anim:p.operator_anim.active=not yes

func finish(win):
	if mode!="active":return
	mode="win" if win else "dead"
	voices.silence()
	ui.sel=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	best=maxi(best,finished)
	for e in mobs:e.anim.active=false
	if win:
		for p in players:
			for item in p.bag.entries:
				if item.id==7:wallets[p.slot]+=250
				else:stash[p.slot].append(item.id)
				picked+=1
	audio("tone" if win else "alarm",.61,-6)
	save_record()

func spawn(at,kind,skin=-1):
	var e=INF.new()
	add_child(e)
	e.setup(self,at,kind,wave,skin)
	mobs.append(e)
	return e
func spawn_location():
	var places=map.RIFTS.slice(0,8)
	places.append_array(map.city_spawns())
	if map.gate_up:places.append_array(map.RIFTS.slice(8,10))
	if map.exit_open:places.append(map.RIFTS[10])
	places.shuffle()
	if job==12:
		places=places.filter(func(pt):return pt.x<14. and pt.x> -14. and pt.z<0.)
	for pt in places:
		if players.all(func(p):return p.position.distance_to(pt)>7.) and players.any(func(p):return p.position.distance_to(pt)<34.) and mobs.all(func(e):return e.fallen or e.position.distance_to(pt)>1.3):return pt
	return places[0]
func special(guardian):
	var e=spawn(spawn_location(),2)
	e.make_boss((520+44*wave if guardian else 1260+wave*104)*(1.55 if players.size()==2 else 1.),guardian)
	e.enter(.96)
	e.pace=1.98 if guardian else minf(3.1,2.1+wave*.018)
	audio("howl",.61,-3)
	return e
func begin_wave():
	wave+=1
	wait=0.
	delay=.8
	to_spawn=(4+2*wave)+(3+wave if players.size()==2 else 0)
	drops=0
	loot_limit=mini(3,1+int(wave/6))
	voices.round_music(wave)
	if wave%5==0:
		for j in int(wave/5):special(false)
	voices.tell(players[(wave-1)%players.size()],"boss" if wave%5==0 else "wave")
	audio("alarm",1.,-15)
	for p in players:
		if p.downed:p.revive()
		p.reserve+=6 if p.gun==6 else 12
		p.note("ONDATA %02d"%wave+("   /   COLOSSO" if wave%5==0 else ""))
func active_count():
	return mobs.filter(func(e):return not e.fallen).size()
func waves(dt):
	if wait>0 and job!=12:
		wait-=dt
		if wait<=0:begin_wave()
		return
	delay-=dt
	if to_spawn>0 and delay<=0 and active_count()<12:
		var pt=spawn_location()
		
		var k=2 if wave>2 and randf()<.21 else (1 if wave>=2 and randf()<.34 else 0)
		var e=spawn(pt,k)
		e.enter(.85)
		if randf()<.27:audio("howl",randf_range(.8,1.19),-14,e.position)
		to_spawn-=1
		delay=maxf(.46,1.49-wave*.087)
	if to_spawn==0 and active_count()==0 and job!=12:
		finished=wave
		wait=22. if finished>=5 else 11.
		for p in players:
			if p.downed:p.revive()
			p.hp=mini(p.maxhp,p.hp+15)
			p.note("AREA SICURA  /  +15 SALUTE")
		audio("tone",.83,-7)
func core_fell(pt):
	job=3
	core=map.block(pt+Vector3.UP*.46,Vector3(.34,.48,.34),"blue")
	map.label(core.position+Vector3.UP*.56,"NUCLEO",.23,map.CYAN).reparent(core)
const JOBS=["Accendi la radio del deposito","Sintonizza il ricevitore","Elimina il Custode","Raccogli il nucleo","Inserisci il nucleo","Difendi il terminale","Avvia le pompe","Allinea l’antenna","Riattiva l’ospedale","Indossa la tuta NBC","Stabilizza il reattore","Raggiungi il SAS 02","Difendi l’uscita"]
const TASKS=[6,7,8,10]
const GATES=[2,5,23,24,25]
func next_door():
	if job>=1 and (job>=2 or code[progress]==9) and not map.gate_up:return 2
	if job>=7:
		if not map.exit_open:return 5
		if not map.city_open[0]:return 23
	if job>=8 and not map.city_open[1]:return 24
	if job>=10 and not map.city_open[2]:return 25
	return -1
func goal():
	var door=next_door()
	if door>=0:return "Apri "+title(door)+"  /  %d PT"%price(door)
	match job:
		1:return "Sintonizza "+title(code[progress])+"   %d/3"%(progress+1)
		5:return "Difendi il terminale  %d%%"%int(upload*100./18.)
		11:if finished<5:return "Supera la quinta ondata"
		12:return "Resta al SAS  /  %02d s"%ceili(maxf(0.,20.-final_hold))
	return JOBS[job]
func marker():
	var door=next_door()
	if door>=0:
		if door<17:return map.STOCK[door]+Vector3.BACK*.64
		return map.CITY_DOORS[door-23]+Vector3.LEFT*1.25
	match job:
		0:return map.STOCK[6]
		1:return map.STOCK[code[progress]]
		2:
			for e in mobs:
				if is_instance_valid(e) and e.keeper and not e.fallen:return e.position
		3:if is_instance_valid(core):return core.position
		4,5:return map.STOCK[10]
		6,7,8,10:return map.WING_TASKS[TASKS.find(job)]+Vector3.BACK*1.04
		9:return map.SUIT+Vector3.BACK*1.13
	return map.STOCK[4]
func broadcast(msg):
	for p in players:p.note(msg)
func advance(n,bonus):
	job=n
	for p in players:
		p.points+=bonus
		p.note("+%d PT   /   "%bonus+goal().to_upper())
	audio("power",1.17,-10)
func price(i):
	if i>22:return map.CITY_PRICES[i-23]
	return map.PRICES[i] if i<17 else fx.PRICES[i-17]
func title(i):
	if i>22:return map.CITY_NAMES[i-23]
	if i in [14,15,16]:return OP.GUNS[i-13]
	return map.PLACES[i] if i<17 else fx.EXTRA_NAMES[i-17]
func door_open(i):
	if i==2:return map.gate_up
	if i==5:return map.exit_open
	return map.city_open[i-23]
func open_panel(p,i,split):
	if door_open(i):return
	if i==5 and not map.gate_up:return
	if i==23 and not map.exit_open:p.note("SBLOCCA PRIMA IL SAS 02");return
	if i>=24 and not map.city_open[i-24]:return
	if i==25 and not gear:p.note("SERVE LA TUTA NBC DELL’OSPEDALE");return
	var offer=split_offer.get("door",-1)==i
	var mate=players[1-p.slot] if players.size()>1 else null
	var accept=offer and split_offer.actor!=p
	var buyer=mate if accept else p
	var fuse=buyer.bag.find(6)
	var cost=price(i)-(150 if fuse!=null else 0)
	if mate and split and not accept:
		if p.points<cost/2:p.note("SERVONO %d PT PER LA QUOTA"%(cost/2));return
		split_offer={"door":i,"actor":p,"cost":cost,"until":played+22.}
		broadcast("50/50   /   "+mate.label_name+" CONFERMA A "+title(i))
		return
	if accept:
		if cost!=split_offer.cost or mate.downed:split_offer={};p.note("RIPETERE LA PROPOSTA");return
		if p.points<cost/2 or mate.points<cost/2:broadcast("SERVONO %d PT A TESTA"%(cost/2));return
		mate.points-=cost/2
		p.points-=cost/2
	else:
		if p.points<cost:p.note("MANCANO %d PT"%(cost-p.points));return
		p.points-=cost
	split_offer={}
	if fuse!=null:buyer.bag.entries.erase(fuse)
	if i==2:map.door(true)
	elif i==5:map.second(true)
	else:map.open_city(i-23)
	if i<17:map.signs[i].text="APERTO"
	broadcast(title(i)+" APERTO"+("   /   −%d A TESTA"%(cost/2) if accept else ""))
	audio("open",.72,-6)
func use_station(p,i,split=false):
	if i in GATES:open_panel(p,i,split);return
	var cost=price(i)
	if p.points<cost:p.note("MANCANO %d PT"%(cost-p.points));return
	var sound_id="loot"
	match i:
		0:p.reserve+=90
		1:
			if p.hp>=p.maxhp:p.note("SALUTE AL MASSIMO");return
			p.hp=p.maxhp
			sound_id="bandage"
			voices.tell(p,"med")
		3:
			if p.upgraded:p.note("POTENZIAMENTO GIÀ ATTIVO");return
			p.upgraded=true
			p.ammo=p.capacity()
			voices.tell(p,"upgrade")
			p.note("DANNI E CARICATORE AUMENTATI")
		4:
			if job!=11 or finished<5 or not map.exit_open:p.note(goal());return
			if not assembled():p.note("RIUNITE LA SQUADRA ALL’USCITA");return
			job=12
			to_spawn+=8+4*players.size()
			wait=0.
			broadcast("EVACUAZIONE  /  DIFENDI IL SAS PER 20 S")
			sound_id="alarm"
		6:
			if job==0:advance(1,150)
			broadcast("  →  ".join(code.map(func(n):return map.PLACES[n])))
		7,8,9:
			if job!=1:p.note("RICEVITORE INATTIVO");return
			if i!=code[progress]:
				progress=0
				broadcast("SEGNALE PERSO  /  RIPETI LA SEQUENZA")
				return
			progress+=1
			if progress==3:
				advance(2,450)
				special(true)
				broadcast("CUSTODE RILEVATO")
			else:broadcast("FREQUENZA AGGANCIATA")
		10:
			if job!=4:p.note("SERVE IL NUCLEO DEL CUSTODE");return
			job=5
			upload=0.
			wait=0.
			to_spawn+=5
			broadcast("DIFENDI IL TERMINALE  /  18 S")
		11,12,13,17:
			if i in p.perks:p.note("GIÀ ATTIVO");return
			p.perks.append(i)
			if i==11:p.maxhp=160;p.hp=160
			p.note(title(i)+"  /  ATTIVO")
			voices.tell(p,"perk")
			sound_id="perk"
		18,19:
			if p.grenades[i-18]>=4:p.note("LIMITE RAGGIUNTO");return
			p.grenades[i-18]+=1
			p.note("+1 "+title(i))
			sound_id="metal"
		_:
			p.equip(i-13 if i<17 else [0,4,5][i-20])
			if players.size()>1:voices.tell(players[1-p.slot],"gift")
	p.points-=cost
	audio(sound_id,1.,-8)
func gamble(p,roll=-1):
	if p.points<350:p.note("SERVONO 350 PT");return
	if box_lock>0 or not roulette.is_empty():return
	box_lock=3.35
	p.points-=350
	if roll<0:roll=randi_range(0,4)
	var pool=[0,1,2,3,4,5]
	for entry in p.weapons:pool.erase(entry[0])
	roulette={"id":-1 if roll==0 else pool.pick_random(),"actor":p,"turns":-1}
func interaction(p,use,dt):
	var pressed=use and not p.use_lock and not p.bag.opened
	var key=settings.key_for(p,"use")
	for q in players:
		if q==p or not q.downed:continue
		if q.position.distance_to(p.position)<2.33 and trace(p.position+Vector3.UP,q.position+Vector3.UP,1).is_empty():
			p.hint="Tieni "+key+"  /  Soccorso  %d%%"%int(q.rescue*50.)
			q.rescue+=dt if use else -q.rescue
			if q.rescue>=2:q.revive()
			return
		q.rescue=0.
	if job==3 and core.position.distance_to(p.position)<2.3:
		p.hint=key+"   Nucleo"
		if pressed:core.queue_free();advance(4,200)
		return
	if job in TASKS and next_door()<0:
		var j=TASKS.find(job)
		if p.position.distance_to(map.WING_TASKS[j])<2.39:
			p.hint=key+"   "+JOBS[job]
			if pressed:
				map.wing_active(j,true)
				advance(job+1,[550,850,950,1250][j])
			return
	if job==9 and p.position.distance_to(map.SUIT)<2.4:
		p.hint=key+"   Tute NBC  /  squadra"
		if pressed:
			gear=true
			map.suit_taken(true)
			for member in players:member.set_nbc()
			advance(10,1000)
		return
	var nearest=-1
	var radius=2.24
	for i in 26:
		if i in GATES and door_open(i):continue
		if (i in [5,9,10,12,13,16] and not map.gate_up) or (i==4 and not map.exit_open):continue
		if i in [7,8,9] and job>1:continue
		if i==6 and job>1 or i==10 and job>4:continue
		if i==20 and not map.city_open[0] or i==21 and not map.city_open[1] or i==22 and not map.city_open[2]:continue
		if i in [8,18,19] and p.position.z< -8.:continue
		if i in [12,16] and p.position.z> -8.:continue
		var pt=map.STOCK[i] if i<17 else (fx.EXTRA[i-17] if i<23 else map.CITY_DOORS[i-23])
		var dist=p.position.distance_to(pt)
		if dist<radius:nearest=i;radius=dist
	if nearest>=0:
		var i=nearest
		var cost=price(i)-(150 if i in GATES and p.bag.find(6)!=null else 0)
		p.hint=key+"   "+title(i)+("    %d PT"%cost if cost>0 else "")
		if i in [11,12,13,17]:p.hint+="   /   "+["+60 salute","Corsa e ricarica","+32% danni","Recupero salute"][[11,12,13,17].find(i)]
		if i in GATES and players.size()==2:
			if split_offer.get("door",-1)==i and split_offer.actor!=p:p.hint=key+"   Conferma 50/50   /   %d PT"%(split_offer.cost/2)
			else:p.hint+="    •    "+settings.key_for(p,"aim")+" + "+key+"   50/50"
		if pressed:use_station(p,i,p.old_controls.get("aim",false))
		return
	if p.position.distance_to(map.case_model.position)<2.33:
		p.hint=key+"   Cassa ignota   /   350 PT" if box_lock<=0 else "ESTRAZIONE IN CORSO"
		if pressed:gamble(p)
		return
	for o in supplies:
		if (p.position+Vector3.UP*.86).distance_to(o.node.position)>2.16:continue
		p.hint=key+"   Raccogli   /   "+BAG.NAMES[o.id]
		if pressed:
			if p.bag.pickup(o.id):
				supplies.erase(o)
				o.node.queue_free()
				audio("loot",.79+.085*o.id,-9)
				voices.tell(p,"loot")
				p.note("+ "+BAG.NAMES[o.id])
			else:p.note("ZAINO PIENO")
		return
func assembled():
	return players.all(func(p):return not p.downed and p.position.distance_to(map.STOCK[4])<4.4)
func throw_grenade(p,id):fx.toss(p,id)
func eject(p):fx.casing(p)
func impact_at(shot):fx.impact(shot)


func drop_item(pt,id):
	var n=Node3D.new()
	add_child(n)
	n.position=pt+Vector3.UP*.16
	map.PROP.make(n,map.PROP.ITEMS[id],Vector3.DOWN*.16,.42,.27)
	map.block(n.position+Vector3.UP*.32,Vector3(.057,.057,.057),"amber").reparent(n)
	var l=map.label(n.position+Vector3.UP*.41,BAG.NAMES[id],.115,Color(BAG.COL[id]))
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.shaded=false
	l.visibility_range_end=6.
	l.reparent(n)
	supplies.append({"id":id,"node":n})

# Adapted from the MIT Perk Poster Challenge by Fearlessninja98, 2025 (studio/LICENSE).
func make_posters():
	for i in 4:
		var s=-1 if i%2==0 else 1
		var z=[-5.,2.7,7.3,18.1][i]+randf_range(-.5,.5)
		var n=map.block(Vector3(s*12.84,2.36,z),Vector3(.096,.96,.96),"yellow",true)
		map.label(n.position+Vector3(-s*.072,0,0),"+",.62,Color.BLACK,-s*PI/2).reparent(n)
		posters.append(n)
func check_target(node):
	if node not in posters:return false
	posters.erase(node)
	node.hide()
	node.queue_free()
	if posters.is_empty():
		for p in players:p.points+=325
	broadcast("BERSAGLI   /  +325 PT A TESTA" if posters.is_empty() else "BERSAGLI   %d / 4"%(4-posters.size()))
	audio("tone",1.55,-6)
	return true

func trace(a,b,mask):
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,mask))
func spray(at,tint,n):
	var puff=GPUParticles3D.new()
	add_child(puff)
	puff.position=at
	puff.amount=n
	puff.lifetime=.27
	puff.one_shot=true
	puff.explosiveness=.98
	var pm=ParticleProcessMaterial.new()
	pm.direction=Vector3.UP
	pm.spread=100.
	pm.initial_velocity_min=.81
	pm.initial_velocity_max=2.84
	pm.gravity=Vector3.DOWN*6.8
	puff.process_material=pm
	var b=BoxMesh.new()
	b.size=Vector3(.025,.038,.019)
	b.material=StandardMaterial3D.new()
	b.material.albedo_color=tint
	puff.draw_pass_1=b
	puff.finished.connect(puff.queue_free)
	puff.emitting=true
func audio(id,speed,db,at=null):
	var player=AudioStreamPlayer.new()
	add_child(player)
	if id=="howl":id="snarl"+str(randi()%3)
	player.stream=samples[id]
	player.volume_db=db
	if at!=null and players.size()>0:
		var dist=50.
		for p in players:dist=minf(dist,p.position.distance_to(at))
		player.volume_db-=minf(21.,dist*1.06)
	player.pitch_scale=speed
	player.finished.connect(player.queue_free)
	player.play()
func _physics_process(dt):
	t+=dt
	ui.queue_redraw()
	if mode=="menu":
		var p=players[0]
		p.cam.rotation=Vector3(.03+sin(t*.27)*.011,-.11+sin(t*.25)*.051,.023)
		p.lens.set_shader_parameter("tick",t)
		map.update(t)
		return
	if mode!="active":return
	played+=dt
	map.district.fallout(played,wave)
	map.update(t)
	box_lock-=dt
	mobs=mobs.filter(func(e):return is_instance_valid(e))
	voices.step(dt)
	fx.update(dt)
	if split_offer and played>split_offer.until:split_offer={}
	for p in players:
		if (map.hazard(p.position) or p.position.distance_to(map.CITY_DOORS[2])<3.) and int(played)!=int(played-dt):
			audio("geiger",randf_range(.8,1.3),-10)
			if not gear:p.wound(12);p.note("RADIAZIONI  /  TROVA LE TUTE NBC")
		p.tick(dt)
		if mode!="active":return
	for e in mobs:e.move_ai(dt)
	if players.all(func(p):return p.downed):
		finish(false)
		return
	if job==5 and players.any(func(p):return not p.downed and p.position.distance_to(map.STOCK[10])<4.8):
		upload+=dt
		if upload>=18:
			advance(6,650)
	if job==12:
		if assembled():
			final_hold+=dt
			if final_hold>=20.:finish(true);return
		elif int(played)!=int(played-dt):broadcast("RIUNITEVI AL SAS PER RIPRENDERE IL CONTO")
	waves(dt)

func _input(ev):
	var k=ev.keycode if ev is InputEventKey and ev.pressed and not ev.echo else -1
	var b=ev.button_index if ev is InputEventJoypadButton and ev.pressed else -1
	if k==KEY_F11:
		get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if mode!="active":
		ui.handle(ev,k,b)
		return
	if k==KEY_ESCAPE or b==JOY_BUTTON_START:pause(true);return
	var first=players[0]
	if ev is InputEventMouseMotion and first.device<0 and not first.bag.opened and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if first.stunned<1.3 and not first.downed:first.turn(ev.relative*.0021*(1.-.52*first.aim)*settings.scale_look(first))
	if k<0 and b<0:return
	for p in players:
		var action=""
		if not p.bag.opened:continue
		if p.device>=0 and b>=0 and ev.device==p.device:
			action={JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_RIGHT:"right",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_A:"use",JOY_BUTTON_X:"move",JOY_BUTTON_Y:"rotate",JOY_BUTTON_B:"drop",JOY_BUTTON_RIGHT_SHOULDER:"stash"}.get(b,"")
		if p.device<0 and k>=0:
			if p.slot==0:
				action={KEY_W:"up",KEY_S:"down",KEY_A:"left",KEY_D:"right",KEY_E:"use",KEY_R:"rotate",KEY_Q:"move",KEY_G:"drop",KEY_Z:"stash"}.get(k,"")
			else:
				action={KEY_UP:"up",KEY_DOWN:"down",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_H:"use",KEY_P:"rotate",KEY_U:"move",KEY_O:"drop",KEY_L:"stash"}.get(k,"")
		if action!="":p.bag.action(action)

