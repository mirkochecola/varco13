extends CharacterBody3D
var g
var bag=preload("res://bag.gd").new()
var melee=0.
var slot
var cam
var lens
var weapon
var magazine
var support
var avatar
var partner_mark
var flash
var torch
var muzzle
var view
var yaw=0.
var pitch=-.023
var stride=0.
var kicked=0.
var bob=0.
var sway=Vector2.ZERO
var aim=0.
var moving=0.
var cooldown=0.
var reloading=0.
var hp=100
var hurt=0.
var ammo=30
var reserve=120
var kills=0
var heads=0
var gun=6
var perks=[]
var maxhp=100
var points=0
var grenades=[0,0]
var throw_time=0.
var throw_type=0
var stunned=0.
var swap_time=0.
var slot_gun=0
var weapons=[]
var old_controls={}
var bag_lock=false
var pose_id=0
var stance=0.
var impact=0.
var airborne=false
var pace=0.
var kick_x=0.
var dry=0.
var carrying=false
var blade
var slide
var pump
var hitbox
var longarm
var skin=0
var reload_duration=1.6
var walk_amount=0.
var no_damage=0.
var close_wall=0.
var old_pose=0
var injured_dir=0.
const GUNS=["M4A1","MP5","M870","AK-47","AUG","M249","COLT 1911"]
const MAG=[30,30,8,30,30,72,8]
const DAMAGE=[46,32,28,66,74,60,55]
const RATE=[.091,.074,.72,.112,.095,.086,.205]
const LOAD=[1.86,1.63,.57,2.18,1.93,3.8,1.38]
const KICK=[.037,.031,.072,.054,.04,.05,.058]
const TIPS=[.52,.345,.617,.56,.54,.645,.168]
const NAMES=["SOKOLOV","LIN","HADDAD","MOREAU"]
const ORIGIN=["RUSSIA","CINA","GIORDANIA","FRANCIA"]
const COLORS=[Color("91a883"),Color("769cac"),Color("c49f63"),Color("8891b3")]
var uniform
var primary_color=Color.WHITE
func set_nbc():
	if uniform:uniform.set_shader_parameter("dye",Color("d69237"))
	if partner_mark:partner_mark.text=label_name+"  / NBC"

func backup():
	weapons[slot_gun]=[gun,ammo,reserve,upgraded]
func show_gun(id):
	if is_instance_valid(weapon):
		weapon.hide()
		weapon.queue_free()
	gun=id
	weapon=g.weapon_scenes[id].instantiate()
	cam.add_child(weapon)
	magazine=weapon.find_child("Magazine",true,false)
	support=weapon.find_child("Support",true,false)
	slide=weapon.find_child("Slide",true,false)
	pump=weapon.find_child("Pump",true,false)
	for mesh in weapon.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2<<slot
		for i in mesh.mesh.get_surface_count():
			var material=mesh.mesh.surface_get_material(i)
			if material.resource_name=="Ripstop":
				material=material.duplicate()
				material.albedo_color=primary_color
				mesh.set_surface_override_material(i,material)
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muzzle=MeshInstance3D.new()
	muzzle.mesh=SphereMesh.new()
	muzzle.mesh.radius=.028
	muzzle.mesh.height=.088
	muzzle.layers=2<<slot
	muzzle.material_override=g.map.mat.amber
	weapon.add_child(muzzle)
	muzzle.position=Vector3(0,.067 if id==6 else 0.,-TIPS[id]-.029)
	muzzle.hide()
	if is_instance_valid(avatar):
		if is_instance_valid(longarm):longarm.queue_free()
		longarm=g.display_gun(avatar,id)
		longarm.position=Vector3(.089,1.294,-.43)
		for o in longarm.find_children("*","MeshInstance3D",true,false):o.layers=16<<(1-slot)
	weapon.visible=not downed
func equip(id):
	backup()
	var existing=-1
	for i in weapons.size():
		if weapons[i][0]==id:existing=i
	if existing>=0:
		weapons[existing][2]+=3*MAG[id]
		slot_gun=existing
	else:
		if weapons.size()==1:weapons.append([]);slot_gun=1
		weapons[slot_gun]=[id,MAG[id],MAG[id]*4,false]
	restore_weapon()
	g.voices.tell(self,"upgrade")
func restore_weapon():
	var rec=weapons[slot_gun]
	ammo=rec[1]
	reserve=rec[2]
	upgraded=rec[3]
	reloading=0.
	swap_time=.235
	aim=0.
	show_gun(rec[0])
	g.audio("equip",1.,-10)
	note(GUNS[gun])
func swap():
	if weapons.size()<2:note("SECONDO SLOT LIBERO");return
	if swap_time>0:return
	backup()
	slot_gun=1-slot_gun
	restore_weapon()
func change_stance(id):
	var h=[1.79,1.23,.67][id]
	if id<pose_id and not g.trace(position+Vector3.UP*.36,position+Vector3.UP*(h+.04),1).is_empty():return
	pose_id=id
	hitbox.shape.height=h
	hitbox.position.y=h*.5
func consume_ammo():
	if ammo<=0:
		if dry<=0:
			g.voices.tell(self,"empty")
			dry=2.
		reload_gun()
		if not reloading:
			g.audio("snap",1.3,-13)
			cooldown=.37
		return false
	ammo-=1
	cooldown=RATE[gun]*(.84 if upgraded else 1.)
	muzzle.show()
	flash.light_energy=5.1
	kicked=minf(kicked+KICK[gun],.094)
	kick_x+=randf_range(-.005,.005)
	g.audio("gun"+str(gun),randf_range(.961,1.032),-7,position+Vector3.UP)
	g.eject(self)
	return true


var downed=false
var rescue=0.
var hit=0.
var confirm=false
var upgraded=false
var use_lock=false
var reload_lock=false
var torch_lock=false
var notice=""
var display_time=0.
var hint=""
var sprint=false
var device=-1
var testing={}
var label_name=""
var operator_anim

func setup(game,idx,viewport,duo):
	g=game
	bag.setup(self)
	slot=idx
	view=viewport
	skin=g.settings.choices[slot]
	label_name=NAMES[skin]
	primary_color=COLORS[skin]
	ammo=8
	reserve=64
	weapons=[[6,ammo,reserve,false]]
	collision_layer=2
	collision_mask=1
	floor_snap_length=.25
	var col=CollisionShape3D.new()
	hitbox=col
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.34
	col.shape.height=1.79
	add_child(col)
	col.position.y=.9
	cam=Camera3D.new()
	view.add_child(cam)
	cam.current=true
	cam.near=.04
	cam.far=75.
	cam.cull_mask=1|(2<<idx)|(16<<idx)
	cam.fov=52 if duo else 71
	blade=g.weapon_scenes[7].instantiate()
	cam.add_child(blade)
	blade.hide()
	for mesh in blade.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2<<slot
		for i in mesh.mesh.get_surface_count():
			var material=mesh.mesh.surface_get_material(i)
			if material.resource_name=="Ripstop":
				material=material.duplicate()
				material.albedo_color=primary_color
				mesh.set_surface_override_material(i,material)
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash=OmniLight3D.new()
	cam.add_child(flash)
	flash.position=Vector3(.09,0,-.94)
	flash.light_color=Color("ffb260")
	flash.omni_range=6.
	flash.light_energy=0.
	torch=SpotLight3D.new()
	cam.add_child(torch)
	torch.position=Vector3(.09,-.08,-.14)
	torch.spot_range=19.
	torch.spot_angle=25.
	torch.spot_angle_attenuation=2.2
	torch.light_energy=4.5
	torch.light_color=Color("e5f1ff")
	torch.shadow_enabled=true
	torch.shadow_bias=.06
	torch.light_cull_mask=1|8|16|32
	torch.light_volumetric_fog_energy=.13
	if duo:
		avatar=preload("res://assets/operative.glb").instantiate()
		add_child(avatar)
		operator_anim=avatar.find_children("*","AnimationPlayer",true,false)[0]
		for a in ["Listen","Rush","Walk","Crouch","Prone","Reload","Jump"]:operator_anim.get_animation(a).loop_mode=Animation.LOOP_LINEAR
		operator_anim.play("Listen")
		uniform=preload("res://kit.gd").dress(avatar,skin,16<<(1-idx))
		partner_mark=Label3D.new()
		partner_mark.font=g.map.FONT
		partner_mark.font_size=64
		partner_mark.pixel_size=.0035
		partner_mark.layers=16<<(1-idx)
		partner_mark.text=label_name
		partner_mark.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		partner_mark.modulate=Color("80eeff") if idx==0 else Color("ffcd75")
		add_child(partner_mark)
		partner_mark.position.y=2.08
	show_gun(6)
	var overlay=CanvasLayer.new()
	view.add_child(overlay)
	var effect=ColorRect.new()
	overlay.add_child(effect)
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	effect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens=ShaderMaterial.new()
	lens.shader=preload("res://lens.gdshader")
	effect.material=lens

func note(s):
	notice=s
	display_time=1.88

func wound(value):
	if downed:return
	no_damage=0.
	var stopped=mini(value,bag.shield)
	bag.shield-=stopped
	value-=stopped
	bag.infection=minf(100.,bag.infection+value*.38)
	hp=maxi(0,hp-value)
	hurt=1.
	g.audio("hit",.78,-4)
	if hp>0:g.voices.tell(self,"hurt")
	if hp==0:
		g.voices.tell(self,"down")
		downed=true
		bag.opened=false
		rescue=0.
		reloading=0.
		weapon.hide()
		torch.hide()
		if avatar:
			avatar.rotation.x=1.49
			avatar.position.y=.22
			partner_mark.text="SOCCORSO"
			partner_mark.position.y=.92

func revive():
	downed=false
	hp=70
	hurt=0.
	rescue=0.
	weapon.show()
	torch.show()
	if avatar:
		avatar.rotation.x=0.
		avatar.position.y=0.
		partner_mark.text=label_name+("  / NBC" if g.gear else "")
		partner_mark.position.y=2.08
	g.voices.tell(self,"thanks")
	note("IN SERVIZIO")
	g.audio("tone",1.,-8)

func key(k):return Input.is_physical_key_pressed(k)
func pad(k):return device>=0 and Input.is_joy_button_pressed(device,k)
func axis(k):return Input.get_joy_axis(device,k)
func dead(v):
	return v.normalized()*clampf((v.length()-.17)/.83,0.,1.)
func controls():
	return testing if testing.size() else g.settings.read_input(self)
func turn(delta):
	yaw-=delta.x
	pitch=clampf(pitch-delta.y,-1.31,1.31)
	sway=(sway+delta*.22).limit_length(.041)

func capacity():return MAG[gun]+(10 if upgraded else 0)
func reload_gun():
	if reloading>0 or ammo==capacity():return
	if reserve<=0:
		note("RISERVA VUOTA  /  CERCA MUNIZIONI")
		return
	reload_duration=LOAD[gun]
	reloading=reload_duration
	g.audio("snap",.82,-8)

func shoot():
	if not consume_ammo():return
	for index in (8 if gun==2 else 1):bullet(index)
func bullet(index):
	var origin=cam.global_position
	var ray=-cam.global_basis.z
	if device>=0 or slot==1:
		var best=.985 if slot==1 and device<0 else .996
		for e in g.mobs:
			if e.fallen:continue
			var target=e.position+Vector3.UP*1.29
			var rank=ray.dot(origin.direction_to(target))
			if rank>best and g.trace(origin,target,1).is_empty():
				best=rank
				ray=origin.direction_to(target)
	if index==0 and moving>.52 and aim<.28:
		ray=(ray+cam.global_basis.x*randf_range(-.012,.012)+cam.global_basis.y*randf_range(-.012,.012)).normalized()
	if index>0:ray=(ray+cam.global_basis.x*randf_range(-.076,.076)+cam.global_basis.y*randf_range(-.074,.074)).normalized()
	var shot=g.trace(origin,origin+ray*64,5)
	if not shot.is_empty():
		if g.check_target(shot.collider.get_parent()):return
		if shot.collider in g.mobs:
			var head=shot.position.y-shot.collider.model.global_position.y>1.418*shot.collider.scale.y
			hit=.145
			confirm=false
			shot.collider.hurt(self,DAMAGE[gun]*(1.62 if upgraded else 1.)*(1.32 if 13 in perks else 1.)*(3 if head else 1),head,shot.position)
		else:g.impact_at(shot)

func tick(dt):
	var c=controls()
	if c.get("bag",false) and not bag_lock:bag.action("bag")
	bag_lock=c.get("bag",false)
	var block_input=bag.opened or downed or stunned>1.3
	if block_input:c={"move":Vector2.ZERO,"look":Vector2.ZERO,"fire":false,"aim":false,"reload":false,"use":false,"run":false,"lamp":false}
	var press={}
	for k in ["jump","prone","crouch","frag","stun","switch","melee","fire"]:
		press[k]=c.get(k,false) and not old_controls.get(k,false)
	old_controls=c.duplicate()
	for k in ["melee","display_time","hit","cooldown","dry","swap_time","throw_time","stunned"]:
		set(k,maxf(0.,get(k)-dt))
	no_damage+=dt
	if not downed:
		bag.tick(dt)
		if 17 in perks and no_damage>5 and hp<maxhp and int(no_damage*7)!=int((no_damage-dt)*7):hp+=1
	if press.switch:swap()
	if press.crouch:change_stance(0 if pose_id==1 else 1)
	if press.prone:change_stance(0 if pose_id==2 else 2)
	if press.jump and is_on_floor():
		if pose_id:change_stance(0)
		else:
			velocity.y=5.1
			g.audio("step",.81,-12,position)
	if throw_time<=0 and (press.frag or press.stun):
		var id=int(press.stun)
		if grenades[id]>0:
			grenades[id]-=1
			throw_type=id
			throw_time=.64
			reloading=0.
			g.audio("equip",1.3,-10)
		else:note("GRANATE ESAURITE")
	if not downed and throw_time<=.32 and throw_time+dt>.32:g.throw_grenade(self,throw_type)
	if press.melee and melee<=0 and throw_time<=0:
		melee=.59
		reloading=0.
		g.audio("swish",1.,-9,position)
	if not downed and melee<=.38 and melee+dt>.38:
		var distance=2.31
		var target=null
		for e in g.mobs:
			var delta=e.position-position
			delta.y=0
			if not e.fallen and delta.length()<distance and (-basis.z).dot(delta.normalized())>.49 and g.trace(position+Vector3.UP,e.position+Vector3.UP,1).is_empty():
				target=e
				distance=delta.length()
		if target:
			target.hurt(self,92,false,target.position+Vector3.UP*1.14)
			g.audio("hit",1.21,-4,position)
	hurt=maxf(0,hurt-dt*1.29)
	flash.light_energy=maxf(0,flash.light_energy-dt*109.)
	if flash.light_energy<3:muzzle.hide()
	if c.look.length()>.01:turn(c.look*Vector2(2.56,1.84)*dt*(1.-aim*.58))
	rotation.y=yaw
	sprint=c.run and not c.aim and not c.fire and c.move.length()>.05 and pose_id==0
	var move=c.move.limit_length()
	var speed=[(7.46 if 12 in perks else 6.42) if sprint else (2.43 if c.aim else 4.12),2.18,1.09][pose_id]
	var dest=basis*Vector3(move.x,0,move.y)*speed*(.34 if stunned>0 else 1.)
	velocity.x=move_toward(velocity.x,dest.x,dt*(34. if is_on_floor() else 9.))
	velocity.z=move_toward(velocity.z,dest.z,dt*(34. if is_on_floor() else 9.))
	velocity.y=maxf(-18.,velocity.y-dt*16.8)
	if not is_on_floor():airborne=true
	move_and_slide()
	if is_on_floor() and airborne:
		impact=.088
		airborne=false
		g.audio("step",.79,-12,position)
	impact=move_toward(impact,0.,dt*.5)
	stance=move_toward(stance,float(pose_id),dt*4.8)
	var ground_speed=Vector2(velocity.x,velocity.z).length()
	moving=lerpf(moving,clampf(ground_speed/4.,0,1) if is_on_floor() else 0.,dt*10.)
	pace=move_toward(pace,1. if sprint else 0.,dt*6.8)
	var old=stride
	stride+=dt*(10.15+pace*3.4)*moving
	if int(stride/PI)>int(old/PI):g.audio("step",randf_range(.85,1.17),-16+pace*2.,position)
	aim=move_toward(aim,1. if c.aim and not block_input and reloading<=0 and throw_time<=0 and melee<=0 and swap_time<=0 else 0.,dt*(8. if gun==6 else 5.86))
	sway=sway.lerp(Vector2.ZERO,minf(1.,dt*10.))
	kicked=move_toward(kicked,0.,dt*.37)
	kick_x=move_toward(kick_x,0.,dt*.031)
	pose(dt,move.x)
	hint=""
	if downed:return
	if c.lamp and not torch_lock:
		torch.visible=not torch.visible
		g.audio("snap",1.38,-17)
	torch_lock=c.lamp
	if c.reload and not reload_lock and not melee and not throw_time:reload_gun()
	reload_lock=c.reload
	if reloading>0:
		if gun==2 and c.fire and ammo:reloading=0.;return
		var before=reloading
		reloading=maxf(0.,reloading-dt*(1.6 if 12 in perks else 1.))
		if before>reload_duration*.37 and reloading<=reload_duration*.37:g.audio("snap",1.,-7)
		if reloading<=0:
			var n=mini(1 if gun==2 else capacity()-ammo,reserve)
			ammo+=n
			reserve-=n
			g.audio("equip",1.42,-12)
			if gun==2 and ammo<capacity() and reserve>0:reload_gun()
	elif c.fire and cooldown<=0 and melee<=0 and throw_time<=0 and swap_time<=0:
		shoot()
	g.interaction(self,c.use,dt)
	use_lock=c.use

func pose(dt,strafe):
	var b=(1.-aim*.87)*(1. if g.shake else .13)
	bob=lerpf(bob,strafe*.03,dt*6.)
	cam.fov=lerpf(53. if g.players.size()>1 else 70.,41. if g.players.size()>1 else 53.,aim)+pace*3.5
	var crouch=clampf(stance,0.,1.)
	var prone=clampf(stance-1.,0.,1.)
	var shake=sin(stride*2.)*moving
	var height=1.53-.48*crouch-.62*prone
	cam.position=position+Vector3(0.,.42 if downed else height+shake*.022*b-impact,0.)
	cam.rotation=Vector3(pitch+kicked*.37+sin(stride)*moving*.008*b,yaw+kick_x,(-bob+sin(stride)*.017*moving)*b+(.25 if downed else 0.)+sin(g.t*7.)*minf(stunned,.2)*.2)
	if avatar and not downed:
		partner_mark.position.y=height+.46
		var clip=("Rush" if pace>.4 else "Walk") if moving>.1 else "Listen"
		if pose_id:clip="Prone" if pose_id==2 else "Crouch"
		elif airborne:clip="Jump"
		elif reloading>0:clip="Reload"
		if operator_anim.current_animation!=clip:operator_anim.play(clip,.17)
		operator_anim.speed_scale=(1.6/reload_duration if reloading>0 else (.12 if pose_id and moving<.05 else .94+pace*.24))
		longarm.position=Vector3(.06,1.28-.47*crouch-.53*prone+shake*.014,-.38-.12*crouch-.59*prone)
		longarm.rotation.z=.38*sin(PI*reloading/reload_duration)
	var rp=1.-reloading/reload_duration
	var dip=sin(rp*PI)
	var high=Vector3(.095,-.177,-.396) if gun==6 else Vector3(.162,-.227,-.488)
	if g.players.size()>1:high.y+=.018
	var near=g.trace(cam.position,cam.position-cam.global_basis.z*.77,1)
	close_wall=move_toward(close_wall,1. if not near.is_empty() and not aim and not cooldown else 0.,dt*6.)
	var run=pace*(1.-aim)
	var draw_back=clampf(swap_time/.235,0.,1.)
	var wave=Vector3(sin(stride)*.015*moving-sway.x+bob,-sway.y-.011*shake+.0024*sin(g.t*2.7),.015*sin(stride+.33)*moving)*b
	weapon.position=high.lerp(Vector3(0,-.097,-.40 if gun==6 else -.479),aim)+wave+Vector3(.048*dip-.079*run,-.033*dip-.052*run-impact-.26*draw_back-.26*sin(throw_time/.64*PI),kicked+.086*close_wall+.039*run)
	weapon.rotation=Vector3(kicked*.97-.046*b+.22*dip-.52*draw_back-.56*close_wall-.09*run,.107*(1.-aim)-dip*.42+.47*run+kick_x,.044*b+dip*.81+.47*run+sin(stride)*.047*run)
	var mag_down=pow(maxf(0.,sin(clampf((rp-.08)*1.39,0.,1.)*PI)),2.)
	if magazine:magazine.position=Vector3(-.052*mag_down,-.254*mag_down,.044*mag_down) if gun!=2 else Vector3.ZERO
	var cycle=sin(PI*clampf((.64-cooldown)/.47,0,1)) if gun==2 else 0.
	if support:support.position=Vector3(.06*dip,-.185*mag_down,.132*dip+cycle*.095)
	if slide:slide.position.z=.043*maxf(0.,kicked/.058 if ammo else 1.-dip)
	if pump:pump.position.z=.095*cycle
	blade.visible=melee>0 and not downed
	weapon.visible=not blade.visible and not downed
	if blade.visible:
		var u=(.59-melee)/.59
		var lunge=smoothstep(.04,.37,u)*(1.-smoothstep(.41,1.,u))
		blade.position=Vector3(.31-.145*lunge,-.32+.215*lunge,-.31-.38*lunge)
		blade.rotation=Vector3(-.14*lunge,.27-.2*lunge,-.6+.58*lunge)
	lens.set_shader_parameter("strength",1. if g.shake else .08)
	lens.set_shader_parameter("hurt",hurt)
	lens.set_shader_parameter("dazzle",minf(.96,stunned*.6))
	lens.set_shader_parameter("night",.39 if downed else 0.)
	lens.set_shader_parameter("tick",g.t)

