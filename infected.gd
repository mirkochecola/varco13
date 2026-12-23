extends CharacterBody3D
var g
var body_hit
var keeper=false
var boss=false
var skeleton
var model
var anim
var hp=90.
var pace=1.5
var variant=0
var timer=0.
var stagger=0.
var seek=0.
var swing=-1.
var struck=false
var path=PackedVector2Array()
var aim
var fallen=false
var death=0.
var guide=0.
func setup(game,pt,k,phase,skin=-1):
	g=game
	position=pt
	variant=k
	hp=(76+phase*9)*[1.,.84,1.86][k]
	pace=(1.34+phase*.14)*[1.,1.62,.79][k]
	collision_layer=4
	collision_mask=1
	var shape=CapsuleShape3D.new()
	shape.radius=.31
	shape.height=1.79
	var c=CollisionShape3D.new()
	c.shape=shape
	body_hit=c
	add_child(c)
	c.position.y=.9
	var skin_id=([9,8,1,10,11].pick_random() if k==0 else ([2,12].pick_random() if k==1 else [6,7].pick_random()))
	if skin>0:skin_id=skin
	model=g.media[skin_id].instantiate()
	add_child(model)
	skeleton=model.find_children("*","Skeleton3D",true,false)[0]
	anim=model.find_children("*","AnimationPlayer",true,false)[0]
	for o in model.find_children("*","MeshInstance3D",true,false):
		for j in o.mesh.get_surface_count():
			var base=o.mesh.surface_get_material(j)
			if base.resource_name in ["Suit","Weathered skin","HiVis"]:
				var m=base.duplicate()
				if base.resource_name=="Suit":m.albedo_color=[Color("646e64"),Color("934730"),Color("bc8525")][variant]
				if base.resource_name=="Weathered skin":m.albedo_color=Color("ebe7e0")
				if base.resource_name=="HiVis":m.albedo_color=[Color("cec49e"),Color("efab41"),Color("de5026")][variant]
				o.set_surface_override_material(j,m)
	for clip in ["Listen","Rush"]:anim.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
	anim.play("Listen")
	anim.seek(randf(),true)
	if k==2:model.scale=Vector3(1.22,1.06,1.22)
	guide=randf_range(-1.,1.)
	_skin()

var hp_max=0.
var health_strip
var health_label
var fear_glow
var severed={}
var sections={}
var debris=[]
var entry=0.
var entry_duration=.85
var entry_from=Vector3.ZERO
var blind=0.
var limp=false
var accelerating=0.
var haste=0.
var enraged=false
var delay_glow=0.
var scaled=1.
var bleeding=0.
func _skin():
	for clip in ["Walk","Limp","Stun"]:
		if anim.has_animation(clip):anim.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
	hp_max=hp
	for obj in model.find_children("*","MeshInstance3D",true,false):
		if obj.name in ["Forearm_R_mesh","Forearm_L_mesh","Shin_L_mesh","Shin_R_mesh","Skull"]:sections[obj.name]=obj
		for i in obj.mesh.get_surface_count():
			var base=obj.mesh.surface_get_material(i)
			if not base or not base.resource_name in ["Canvas","Jeans","Dry skin","Weathered skin"]:continue
			var mat=base.duplicate()
			mat.albedo_color=Color("dfd5bf") if base.resource_name=="Canvas" else Color("cdc7b7")
			if base.resource_name=="Weathered skin":mat.albedo_color=Color("f7f0dd")
			mat.roughness=.53 if base.resource_name in ["Dry skin","Weathered skin"] else .76
			mat.normal_enabled=true
			mat.normal_texture=preload("res://assets/floor_normal.jpg")
			mat.normal_scale=.20 if base.resource_name=="Weathered skin" else .28
			obj.set_surface_override_material(i,mat)

func make_boss(max_hp,is_keeper=false):
	boss=true
	keeper=is_keeper
	hp=maxf(float(max_hp),380.)
	hp_max=hp
	pace=1.98 if keeper else 2.43
	scaled=1.24 if keeper else 1.36
	scale=Vector3.ONE*scaled
	model.scale=Vector3(1.39,1.08,1.34)
	health_label=Label3D.new()
	health_label.font=preload("res://assets/BarlowCondensed-Bold.ttf")
	health_label.font_size=58
	health_label.pixel_size=.0033
	health_label.outline_size=14
	health_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	health_label.modulate=Color("ffd2a5")
	health_label.position=Vector3.UP*2.186
	add_child(health_label)
	health_strip=MeshInstance3D.new()
	var strip=QuadMesh.new()
	strip.size=Vector2(2.08,.111)
	health_strip.mesh=strip
	var m=ShaderMaterial.new()
	m.shader=preload("res://infected_health.gdshader")
	m.set_shader_parameter("blood",Color("ff782e" if keeper else "f13424"))
	health_strip.material_override=m
	health_strip.position=Vector3.UP*2.025
	health_strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(health_strip)
	fear_glow=OmniLight3D.new()
	fear_glow.position=Vector3(0,1.42,-.49)
	fear_glow.light_color=Color("ff381c")
	fear_glow.omni_range=2.26
	fear_glow.light_energy=1.15
	fear_glow.shadow_enabled=false
	add_child(fear_glow)
	for part in model.find_children("*","MeshInstance3D",true,false):
		for n in part.mesh.get_surface_count():
			var base=part.mesh.surface_get_material(n)
			if not base or base.resource_name not in ["Cloudy iris","Canvas","Gas mask","Hood canvas"]:continue
			var enhanced=base.duplicate()
			if base.resource_name=="Cloudy iris":
				enhanced.emission_enabled=true
				enhanced.emission=Color("ff8a24")
				enhanced.emission_energy_multiplier=6.9
			else:
				enhanced.albedo_color=Color("b38c69") if keeper else Color("72483a")
				enhanced.normal_enabled=true
				enhanced.normal_texture=preload("res://assets/steel_normal.jpg")
				enhanced.normal_scale=.75
			part.set_surface_override_material(n,enhanced)
	_update_bar()

func _update_bar():
	if not health_strip:return
	health_strip.visible=hp>0
	health_label.visible=hp>0
	fear_glow.visible=hp>0
	health_strip.material_override.set_shader_parameter("ratio",clampf(hp/hp_max,0.,1.))
	health_label.text=("CUSTODE" if keeper else ("COLOSSO  /  FURIA" if enraged else "COLOSSO"))+"   %d  /  %d"%[maxi(0,ceili(hp)),ceili(hp_max)]

func enter(seconds=.8):
	if fallen:return
	entry=maxf(.1,seconds)
	if anim.has_animation("Enter"):anim.play("Enter",.056,.733/entry)
	rotation.y=PI if position.z<0 else 0.
	entry_duration=entry
	entry_from=Vector3.DOWN*1.18
	if g.map is Node:
		var openings=g.map.district.broken_windows
		if openings.has(position):
			var dir=openings[position]
			rotation.y=atan2(-dir.x,-dir.z)
			entry_from=-dir/scaled
			entry_from.y=.19
	model.position=entry_from
	body_hit.position=model.position+Vector3.UP*.9

func stun(seconds=2.5):
	if fallen:return
	entry=0.
	model.position=Vector3.ZERO
	body_hit.position=Vector3.UP*.9
	blind=maxf(blind,seconds*(.49 if boss else 1.))
	stagger=0.
	swing=-1.
	velocity=Vector3.ZERO
	if anim.has_animation("Stun"):anim.play("Stun",.091)

func _joint(bone):
	var i=skeleton.find_bone(bone)
	if i<0:return global_transform
	return skeleton.global_transform*skeleton.get_bone_global_pose(i)

func _blood(pt,amount,dir):
	var burst=CPUParticles3D.new()
	add_child(burst)
	burst.global_position=pt
	burst.local_coords=false
	burst.amount=amount
	burst.one_shot=true
	burst.explosiveness=.94
	burst.lifetime=.44
	burst.direction=(dir+Vector3.UP*.43).normalized()
	burst.spread=51.
	burst.initial_velocity_min=.46
	burst.initial_velocity_max=3.92
	burst.gravity=Vector3.DOWN*10.4
	burst.scale_amount_min=.38
	burst.scale_amount_max=1.24
	burst.color=Color("bd1109")
	burst.color_initial_ramp=Gradient.new()
	burst.color_initial_ramp.set_color(0,Color("984646"))
	burst.color_initial_ramp.set_color(1,Color.WHITE)
	burst.particle_flag_align_y=true
	var drop=SphereMesh.new()
	drop.radius=.021
	drop.height=.096
	drop.radial_segments=5
	drop.rings=2
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.28
	drop.material=mat
	burst.mesh=drop
	burst.emitting=true
	burst.finished.connect(burst.queue_free)

func _pool(pt,amount):
	var stain=MeshInstance3D.new()
	var blob=CylinderMesh.new()
	blob.top_radius=.31
	blob.bottom_radius=.31
	blob.height=.005
	blob.radial_segments=12
	stain.mesh=blob
	stain.material_override=g.map.mat.stain
	stain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stain)
	stain.top_level=true
	stain.position=Vector3(pt.x,position.y+.022,pt.z)
	stain.rotation.y=randf_range(-PI,PI)
	stain.scale=Vector3(.09,.55,.09)
	stain.create_tween().tween_property(stain,"scale",Vector3(amount,.7,.62*amount),.55)
	if not fallen:
		var fade=stain.create_tween()
		fade.tween_interval(3.)
		fade.tween_property(stain,"scale",Vector3(.005,.2,.005),.35)
		fade.tween_callback(stain.queue_free)

func _sever(section,impulse):
	if section in severed or not sections.has(section):return
	var original=sections[section]
	var bone="Head" if section=="Skull" else section.trim_suffix("_mesh")
	var socket=_joint(bone)
	var i=skeleton.find_bone(bone)
	if i<0:return
	var rest=skeleton.get_bone_global_rest(i)
	var pivot=Node3D.new()
	add_child(pivot)
	pivot.top_level=true
	pivot.global_transform=socket
	var copy=MeshInstance3D.new()
	copy.mesh=original.mesh
	pivot.add_child(copy)
	copy.transform=rest.affine_inverse()
	for n in copy.mesh.get_surface_count():copy.set_surface_override_material(n,original.get_surface_override_material(n))
	original.hide()
	severed[section]=true
	var speed=impulse.normalized()*randf_range(1.02,2.17)+Vector3(randf_range(-.7,.7),randf_range(1.27,2.69),randf_range(-.71,.71))
	debris.append({"node":pivot,"vel":speed,"spin":Vector3(randf_range(2.,6.),randf_range(-6.,-2.),randf_range(-5.,5.)),"radius":.145 if section=="Skull" else .087,"life":3.2})
	_blood(socket.origin,32,impulse)
	_pool(socket.origin,.86)
	bleeding=.76
	if section.begins_with("Shin"):limp=true

func _ballistics(dt):
	for item in debris.duplicate():
		item.life-=dt
		var p=item.node
		if item.life<=0:
			debris.erase(item)
			p.queue_free()
			continue
		item.vel.y-=11.4*dt
		p.position+=item.vel*dt
		if p.position.y<item.radius:
			p.position.y=item.radius
			item.vel.y*=-.23
			item.vel.x*=.8
			item.vel.z*=.8
			item.spin*=.76
		p.rotation+=item.spin*dt
		if item.life<.48:p.position.y-=dt
	if not fallen and bleeding>0 and floori(bleeding*12.)!=floori((bleeding-dt)*12.):
		_blood(position+Vector3.UP*1.1,4,Vector3.DOWN)
	bleeding-=dt

func _locomotion(dt,dist):
	if boss and not enraged and hp<hp_max*.43:
		enraged=true
		pace*=1.24
		_update_bar()
		g.audio("howl",.51,-4,position)
	var furthest=dist>6. and not enraged
	var start_running=not limp and (variant==1 or enraged or (not furthest and dist>1.82 and hp>=hp_max*.5))
	haste=move_toward(haste,1. if start_running else 0.,dt*(1.9 if start_running else 3.2))
	if limp:
		return pace*(.29 if severed.has("Shin_L_mesh") or severed.has("Shin_R_mesh") else .62)
	return pace*lerpf(.86,1.34,haste)

func _animate_move():
	var speed=Vector2(velocity.x,velocity.z).length()
	var clip="Listen"
	var factor=1.
	if speed>.3:
		clip="Limp" if limp else ("Rush" if haste>.48 or speed>2.31 else "Walk")
		if not anim.has_animation(clip):clip="Rush"
		factor=clampf(speed/(.88 if clip=="Limp" else (2.43 if clip=="Rush" else 1.39)),.65,1.47)
	if anim.current_animation!=clip:
		var phase=anim.current_animation_position/maxf(.1,anim.current_animation_length) if anim.current_animation in ["Walk","Limp","Rush"] else 0.
		anim.play(clip,.21,factor)
		if phase>0. and clip!="Listen":anim.seek(anim.get_animation(clip).length*phase)


func move_ai(dt):
	_ballistics(dt)
	if fallen:
		death+=dt
		model.position.y=-maxf(0.,death-3.)
		if death>3.7:queue_free()
		return
	if entry>0:
		entry=maxf(0.,entry-dt)
		model.position=entry_from*smoothstep(0.,1.,entry/entry_duration)
		body_hit.position=model.position+Vector3.UP*.9
		return
	if blind>0:
		blind-=dt
		return
	if health_strip:
		delay_glow+=dt
		fear_glow.light_energy=(1.61 if enraged else 1.05)+sin(delay_glow*5.7)*.36
	timer-=dt
	seek-=dt
	stagger-=dt
	if stagger>0:
		velocity=velocity.move_toward(Vector3.ZERO,dt*4.)
		move_and_slide()
		return
	if seek<0 or not is_instance_valid(aim) or aim.downed:
		seek=randf_range(.23,.41)
		aim=null
		var cost=1e6
		for p in g.players:
			if p.downed:continue
			var d=p.position.distance_to(position)
			if d<cost:
				aim=p
				cost=d
		if aim==null:return
		path=g.map.grid.get_point_path(g.map.nearest_cell(position),g.map.nearest_cell(aim.position))
	if aim==null:return
	var delta=aim.position-position
	delta.y=0
	var dist=delta.length()
	var a=Vector3.UP*1.14
	var los=dist<9 and g.trace(position+a,aim.position+a,1).is_empty()
	var direction=delta.normalized()
	while path.size()>0 and path[0].distance_to(Vector2(position.x,position.z))<.39:path.remove_at(0)
	if not los and path.size():
		direction=(Vector3(path[0].x,position.y,path[0].y)-position).normalized()
	elif dist>2.35:
		direction=direction.rotated(Vector3.UP,guide*.29)
	rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1,dt*9.))
	if dist<1.46 and los and timer<=0:
		swing=0.
		timer=1.41
		struck=false
		anim.play("Claw",.12)
		if randf()<.41:g.audio("howl",.82+randf()*.3,-11,position)
	if swing>=0.:
		swing+=dt
		if swing>.43 and not struck:
			struck=true
			if dist<1.93 and los:aim.wound(43 if boss else 27 if variant==2 else 16)
		if swing>.79:swing=-1.
		velocity=Vector3.ZERO
		return
	var speed=_locomotion(dt,dist)
	var desired=direction*speed if dist>1.14 or not los else Vector3.ZERO
	for other in g.mobs:
		if other==self or other.fallen:continue
		var away=position-other.position
		away.y=0
		if away.length_squared()<.74:desired+=away.normalized()*(.87-away.length())*3.6
	velocity=velocity.move_toward(desired,dt*10.)
	velocity.y=-.12
	move_and_slide()
	_animate_move()

func hurt(by,value,head,world_hit_point=null,blast=false):
	if fallen:return
	var impulse=-by.cam.global_basis.z if by!=null else Vector3.FORWARD
	var pt=world_hit_point if world_hit_point!=null else (global_position+Vector3.UP*(1.59 if head else 1.18)*scaled)
	var local=to_local(pt)
	entry=0.
	model.position=Vector3.ZERO
	body_hit.position=Vector3.UP*.9
	hp-=value
	_update_bar()
	_blood(pt,10 if not blast else 24,impulse)
	var side="L" if local.x<0 else "R"
	var chopped=false
	if blast:
		_sever("Forearm_"+side+"_mesh",impulse)
		if not boss or hp<=0:
			_sever("Shin_"+side+"_mesh",impulse)
		chopped=true
	elif world_hit_point!=null and not head:
		if local.y<.69:
			limp=true
			if value>=31 and not boss:_sever("Shin_"+side+"_mesh",impulse)
			chopped=true
		elif absf(local.x)>.153 and local.y>.78 and value>=31:
			_sever("Forearm_"+side+"_mesh",impulse)
			chopped=true
	if hp<=0:
		fallen=true
		set_deferred("collision_layer",0)
		if head or blast:_sever("Skull",impulse)
		anim.play("Fall",.065)
		_pool(global_position+global_basis.z*.46,1.33)
		g.audio("hit",randf_range(.84,1.1),-10,position)
		g.award(by,self,head)
	else:
		if hp<hp_max*.32 and not boss:limp=true
		if blind<=0 and (variant!=2 or head or chopped):
			entry=0.
			stagger=.26 if chopped else .18
			swing=-1.
			velocity=impulse*1.05
			velocity.y=0.
			anim.play("Stagger",.046)
