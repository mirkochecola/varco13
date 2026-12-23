extends Node3D
# Common circuit. Player ticks submit their intent, the physical switch advances once per frame.
const BASE=Vector3(2.35,0,4.25)
const APPROACH=BASE+Vector3.BACK*1.52
const DURATION=1.65
var g
var lever=Node3D.new()
var held=false
var progress=0.
var lights=[]
var neon=[]
var label
var diode
var beacon
var indicator=[]
var status_mat
var sequence
var relays=[]
var humming=AudioStreamPlayer3D.new()
func part(p,size,key):
	var n=g.map.block(BASE+p,size,key)
	n.reparent(self)
	return n
func setup(game):
	g=game
	var m=g.map
	# Existing emergency fittings stay live. The room lights and vendor signs share the mains.
	for l in m.find_children("*","OmniLight3D",true,false):
		if l.light_color.r>.82 and l.light_color.g<.35:continue
		lights.append(l)
	for key in ["tube","amber","blue","frost","haz","lightbox"]:
		var material=m.mat[key]
		neon.append([material,material.albedo_color])
	for material in g.fx.materials.values():
		if material.emission_enabled:neon.append([material,material.albedo_color])
	status_mat=m.surface("switch_lamp","fa9326",.28,.2,1.9)
	m.block(BASE+Vector3(0,1.16,0),Vector3(1.47,2.32,.82),"steel",true)
	part(Vector3(0,1.19,.425),Vector3(1.35,2.18,.06),"petrol")
	part(Vector3(0,1.39,.47),Vector3(.63,.91,.095),"black")
	part(Vector3(0,.35,.47),Vector3(1.17,.48,.06),"steel")
	for i in 7:part(Vector3(0,.179+.053*i,.508),Vector3(.94,.022,.03),"black")
	for s in [-1,1]:
		part(Vector3(.625*s,1.49,.47),Vector3(.039,1.24,.058),"yellow")
		for i in 4:
			part(Vector3(.47*s,1.09+.178*i,.47),Vector3(.123,.14,.088),"steel")
			part(Vector3(.47*s,1.08+.178*i,.53),Vector3(.064,.061,.052),"iron")
		for i in 3:
			var bottom=BASE+Vector3(s*(.55-i*.14),2.28,-.14)
			m.tube(bottom,bottom+Vector3.UP*2.88,.045,"iron" if i else "pipe")
	part(Vector3(0,2.016,.456),Vector3(1.23,.271,.063),"black")
	label=m.label(BASE+Vector3(0,2.01,.50),"CORRENTE   /   B3",.193,Color("ffc270"))
	label.shaded=false
	part(Vector3(0,2.346,0),Vector3(1.58,.096,.96),"iron")
	diode=part(Vector3(0,2.439,0),Vector3(.307,.16,.28),"switch_lamp")
	for i in 8:
		indicator.append(part(Vector3((i-3.5)*.136,.782,.465),Vector3(.11,.057,.032),"black"))
	lever.position=BASE+Vector3(0,1.39,.6)
	add_child(lever)
	for s in [-1,1]:
		var arm=m.block(lever.position+Vector3(s*.163,.184,0),Vector3(.047,.395,.056),"steel")
		arm.reparent(lever)
	var handle=m.block(lever.position+Vector3.UP*.357,Vector3(.512,.104,.096),"yellow")
	handle.reparent(lever)
	for i in [-2,-1,0,1,2]:m.block(handle.position+Vector3(i*.074,0,.05),Vector3(.026,.101,.008),"black",false,Vector3(0,0,.32)).reparent(lever)
	beacon=m.bulb(BASE+Vector3(0,2.18,1.08),Color("ff9839"),2.6,4.1)
	m.PROP.make(m,"portable_generator",BASE+Vector3(0,0,-1.03),1.46,PI*.5)
	m.block(BASE+Vector3(0,.45,-1.03),Vector3(1.08,.90,1.53),"iron",true).hide()
	var path="res://assets/radio/grid_hum.wav"
	if ResourceLoader.exists(path):
		humming.stream=load(path)
		humming.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		humming.stream.loop_end=roundi(humming.stream.get_length()*humming.stream.mix_rate)
		humming.position=BASE
		humming.volume_db=-18
		humming.max_distance=13
		add_child(humming)
func set_live(on):
	for l in lights:l.visible=on
	for pair in neon:
		pair[0].emission_enabled=on
		pair[0].albedo_color=pair[1] if on else pair[1].darkened(.81)
	g.map.district.air.ambient_light_energy=.215 if on else .094
	g.map.case_model.visible=on
	g.map.case_body.get_child(0).collision_layer=1 if on else 0
	for i in g.map.signs.size():
		if is_instance_valid(g.map.signs[i]):g.map.signs[i].visible=on
	for n in g.fx.displays:n.visible=on
	label.text="RETE   /   ATTIVA" if on else "CORRENTE   /   B3"
	label.modulate=Color("82e5bd") if on else Color("ffc270")
	beacon.light_color=Color("70f7bf") if on else Color("ff913b")
	status_mat.albedo_color=beacon.light_color
	status_mat.emission=beacon.light_color
	for idx in indicator.size():indicator[idx].material_override=status_mat if on else g.map.mat.black
func reset(showcase):
	if sequence and sequence.is_valid():sequence.kill()
	held=false
	progress=0.
	humming.stop()
	lever.rotation.x=.37 if showcase else PI-.37
	set_live(showcase)
	beacon.light_energy=.45 if showcase else 2.6
func interact(p,use):
	var delta=p.position-BASE
	var in_reach=delta.z>.38 and delta.length()<2.42
	if not in_reach:
		if use and not p.use_lock:p.note("MANCA CORRENTE   /   SEGUI IL GPS")
		return
	p.hint="Tieni "+g.settings.key_for(p,"use")+"    /    Ripristina la corrente   "+str(roundi(progress*100))+"%"
	if use and not p.bag.opened and not p.downed:held=true
func step(dt):
	if g.powered:return
	beacon.light_energy=2.2+.67*sin(g.played*6.6)
	var before=progress
	progress=move_toward(progress,1. if held else 0.,dt*(1./DURATION if held else 1.65))
	held=false
	if before==progress:return
	lever.rotation.x=lerpf(PI-.37,.37,smoothstep(.03,1.,progress))
	for i in indicator.size():indicator[i].material_override=status_mat if progress*8.>=i+1 else g.map.mat.black
	if int(before*8.)<int(progress*8.):g.audio("metal",.6+progress*.56,-14,BASE)
	if progress>=1.:g.restore_grid()
func switch_on():
	set_live(true)
	progress=1.
	beacon.light_energy=.55
	g.audio("power",.7,-6)
	if humming.stream:humming.play()
	sequence=create_tween()
	sequence.set_parallel(true)
	for l in g.map.lamps:
		l.visible=false
		var lag=clampf(l.position.distance_to(BASE)*.028,0.,1.4)
		sequence.tween_callback(l.show).set_delay(lag)
		sequence.tween_callback(l.hide).set_delay(lag+.074)
		sequence.tween_callback(l.show).set_delay(lag+.134)
	sequence.tween_property(lever,"rotation:x",.23,.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

