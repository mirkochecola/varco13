extends Node3D
const PROP=preload("res://props.gd")
const CITY_DOORS=[Vector3(15,0,12), Vector3(38,0,12), Vector3(38,0,-6)]
const CITY_PRICES=[1750,2500,5000]
const CITY_NAMES=["PRYPIAT","OSPEDALE","REATTORE 4"]
const WING_TASKS=[Vector3(-33,0,6), Vector3(29,0,-13), Vector3(46,0,7), Vector3(58,0,-11)]
const SUIT=Vector3(50,0,13)
const RIFTS=[Vector3(-11,0,17),Vector3(11,0,18),Vector3(-12,0,-5),Vector3(12,0,-5),Vector3(0,0,-5),Vector3(11,0,4),Vector3(-11,0,6),Vector3(0,0,19),Vector3(-12,0,-12),Vector3(12,0,-13),Vector3(0,0,-18.7)]
const EXTRA_RIFTS=[[Vector3(-34,0,18),Vector3(-34,0,-5),Vector3(-19,0,-5)], [Vector3(18,0,18),Vector3(33,0,1),Vector3(19,0,-15),Vector3(35,0,-17)],[Vector3(64,0,20),Vector3(50,0,6),Vector3(40.5,0,18)], [Vector3(64,0,-17),Vector3(47,0,-16),Vector3(56,0,1)]]
var city_open=[false,false,false]
var district=preload("res://district.gd").new()
var mat={}
var caches=[]
var case_body
var case_model
const CASES=[Vector3(2.5,0,16.9),Vector3(-10.2,0,1.3),Vector3(10.3,0,5.1),Vector3(-7.3,0,11.8)]
var grid=AStarGrid2D.new()
var blockers=[]
var gate
var warning=[]
var lamps=[]
var signs=[]
var gate_up=false
var lift_tween
var sas_tween
var airlock
var exit_open=false
var dice=RandomNumberGenerator.new()
const FONT=preload("res://assets/BarlowCondensed-Bold.ttf")
const MONO=preload("res://assets/IBMPlexMono-Medium.ttf")
const STOCK=[Vector3(-5.4,0,10.65),Vector3(5.4,0,2.65),Vector3(-3.85,0,-7.2),Vector3(5.4,0,-13.35),Vector3(0,0,-19.9),Vector3(-3.7,0,-15.08),Vector3(5.4,0,10.65),Vector3(-5.4,0,2.65),Vector3(5.4,0,-5.34),Vector3(-5.4,0,-13.35),Vector3(3.77,0,-15.1),Vector3(-28,0,18),Vector3(-28,0,18),Vector3(61,0,4.35),Vector3(-8.1,0,20.44),Vector3(8.1,0,20.44),Vector3(9.4,0,-8.6)]
const PLACES=["MUNIZIONI","MEDICO","QUADRO 13","ARMAIOLO","EVACUAZIONE","SAS 02","RADIO","DELTA","ECO","LIMA","NUCLEO","CORAZZA","RAPIDITÀ","IMPULSO","MP5","M870","AK-47"]
const PRICES=[120,100,750,520,0,1250,0,0,0,0,0,650,500,800,400,650,900]
const CYAN=Color("82ebec")
const RED=Color("ff5733")
func surface(n,c,rough=.72,metal=0.,light=0.):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	m.roughness=rough
	m.metallic=metal
	if light>0:
		m.emission_enabled=true
		m.emission=Color(c)
		m.emission_energy_multiplier=light
	mat[n]=m
	return m

func pbr(n,u,color,r=.85):
	var m=surface(n,color,r)
	m.albedo_texture=load("res://assets/"+n+"_color.jpg")
	m.normal_enabled=true
	m.normal_texture=load("res://assets/"+n+"_normal.jpg")
	m.normal_scale=.82
	m.roughness_texture=load("res://assets/"+n+"_rough.jpg")
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE/u
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

func block(p,sz,key,solid=false,rot=Vector3.ZERO):
	var obj=MeshInstance3D.new()
	var b=BoxMesh.new()
	b.size=sz
	obj.mesh=b
	obj.material_override=mat[key]
	add_child(obj)
	obj.position=p
	obj.rotation=rot
	if not solid:obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if solid:
		var body=StaticBody3D.new()
		obj.add_child(body)
		var col=CollisionShape3D.new()
		var shape=BoxShape3D.new()
		shape.size=sz
		col.shape=shape
		body.add_child(col)
		if p.y+sz.y*.5>.4 and p.y-sz.y*.5<1.6:
			blockers.append(Rect2(Vector2(p.x-sz.x*.5,p.z-sz.z*.5),Vector2(sz.x,sz.z)).grow(.42))
	return obj

func tube(a,b,r,key):
	var o=MeshInstance3D.new()
	var mesh_=CylinderMesh.new()
	mesh_.top_radius=r
	mesh_.bottom_radius=r
	mesh_.radial_segments=12
	mesh_.height=a.distance_to(b)
	o.mesh=mesh_
	o.material_override=mat[key]
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
	o.position=a.lerp(b,.5)
	if abs((a-b).normalized().y)<.99:
		o.look_at(b)
		o.rotate_object_local(Vector3.RIGHT,PI/2)
	return o

func label(p,s,h,c,yrot=0.,mono=false):
	var l=Label3D.new()
	l.font=MONO if mono else FONT
	l.text=s
	l.modulate=c
	l.font_size=100
	l.pixel_size=h/100.
	l.outline_size=0
	l.shaded=true
	l.double_sided=false
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(l)
	l.position=p
	l.rotation.y=yrot
	return l

func bulb(p,c,e,r,shadow=false):
	var l=OmniLight3D.new()
	add_child(l)
	l.position=p
	l.light_color=c
	l.omni_range=r
	l.light_energy=e
	l.omni_attenuation=1.28
	l.shadow_enabled=shadow
	l.shadow_bias=.075
	l.light_volumetric_fog_energy=.56
	return l

func fixture(x,z,warm=false):
	var p=Vector3(x,4.14,z)
	block(p,Vector3(3.21,.16,.34),"iron")
	for j in [-1,1]:
		block(p+Vector3(0,-.093,j*.084),Vector3(3.,.05,.069),"amber" if warm else "tube")
		tube(p+Vector3(j*1.38,0,0),p+Vector3(j*1.38,1.08,0),.017,"iron")
	var l=bulb(p-Vector3.UP*.43,Color("ffd69c") if warm else Color("deefd9"),4.3,9.3,x==0 and z in [7,-4])
	lamps.append(l)

func crate(x,z,s=1.):
	var p=Vector3(x,.66*s,z)
	caches.append(p)
	block(p,Vector3(2.21,1.32,1.55)*s,"steel",true).hide()
	var base=Vector3(x,0,z)
	for j in 2:
		PROP.make(self,"old_military_crate",base+Vector3.UP*.66*j*s,Vector3(2.21,.66,1.55)*s,.032*j,true)

func move_case(index):
	var old=Vector2(case_body.position.x,case_body.position.z)
	for x in range(roundi(old.x*2)-3,roundi(old.x*2)+4):
		for z in range(roundi(old.y*2)-2,roundi(old.y*2)+3):grid.set_point_solid(Vector2i(x,z),false)
	rebuild_obstacles()
	case_model.position=CASES[index]
	case_body.position=CASES[index]+Vector3.UP*.51
	var center=Vector2i(roundi(case_body.position.x*2.),roundi(case_body.position.z*2.))
	grid.fill_solid_region(Rect2i(center-Vector2i(3,2),Vector2i(7,5)))
func rack(side,z):
	var x=side*13.85
	block(Vector3(x,1.51,z),Vector3(1.43,3.02,4.4),"iron",true)
	for j in range(5):
		block(Vector3(x-side*.738,1.51,z-1.72+j*.86),Vector3(.087,2.89,.8),"steel")
		for i in 4:
			block(Vector3(x-side*.796,2.31+i*.08,z-1.72+j*.86),Vector3(.04,.04,.57),"black")
		block(Vector3(x-side*.834,1.28,z-1.51+j*.86),Vector3(.073,.25,.053),"black")
		label(Vector3(x-side*.8,1.91,z-1.69+j*.86),str(j+41),.22,Color("d9d4b8"),-side*PI/2)

func station(i):
	if i in [11,12,13]:signs.append(null);return
	var p=STOCK[i]
	var c=RED if i in [2,5] else CYAN
	if i>=14:
		var dir=-1
		block(p+Vector3(0,1.49,0),Vector3(2.59,1.38,.22),"iron",true)
		var gun_path="res://assets/gun"+str(i-13)+".glb"
		var gun=load(gun_path if ResourceLoader.exists(gun_path) else "res://assets/carbine.glb").instantiate()
		add_child(gun)
		gun.position=p+Vector3.UP*1.41+Vector3(0,0,dir*.182)
		gun.rotation.y=PI/2
		gun.scale=Vector3.ONE*(1.55+(i-14)*.29)
		for part in ["Support","Grip"]:
			var handle=gun.find_child(part,true,false)
			if handle:handle.hide()
		var tag=label(p+Vector3(0,1.95,dir*.137),PLACES[i]+"   /   "+str(PRICES[i])+" PT",.19,Color("ffcf78"),0. if dir==1 else PI)
		tag.shaded=false
		signs.append(tag)
		bulb(p+Vector3(0,1.86,dir*.67),Color("ffab49"),1.33,3.54)
		return
	block(p+Vector3.UP*1.13,Vector3(1.05,1.89,.47),"iron",true)
	PROP.make(self,"utility_box_02" if i%2 else "power_box_01",p+Vector3(0,.15,.25),Vector3(.88,1.23,.235),0.,true)
	if i in [0,1,6]:
		PROP.make(self,["ammo_box","medical_box","boombox"][mini(i,2)],p+Vector3.UP*2.08,.82,.16)
	block(p+Vector3(0,1.3,.248),Vector3(.93,1.33,.034),"black")
	block(p+Vector3(0,1.92,.309),Vector3(.92,.044,.12),"red" if i in [2,5] else "blue")
	for j in 4:block(p+Vector3(-.29+j*.19,1.16,.308),Vector3(.104,.19,.09),"steel")
	block(p+Vector3(0,.83,.31),Vector3(.65,.063,.12),"yellow")
	var l=label(p+Vector3(0,1.61,.286),PLACES[i],.159,c)
	l.shaded=false
	signs.append(l)
	bulb(p+Vector3(0,1.52,.68),c,.87,2.62)
func build():
	dice.seed=1338
	surface("iron","394346",.42,.51)
	surface("black","11181a",.56,.38)
	surface("pipe","813328",.42,.6)
	surface("yellow","b99244",.54)
	surface("pale","beb9a2")
	surface("petrol","334342")
	surface("red","ff3516",.3,.2,6.)
	surface("tube","e2f8ff",.45,0.,4.7)
	surface("blue","5cf5ff",.32,0.,3.8)
	surface("amber","ffc475",.32,0.,4.)
	surface("stain","3c1210",.28)
	pbr("wall",3.2,"c5bfb6")
	pbr("floor",3.55,"a3a099",.54)
	pbr("slab",5.2,"c0c6c8")
	pbr("steel",2.4,"979d9b",.73)
	mat.steel.metallic=.61
	pbr("tile",4.,"afb4b1")
	pbr("enamel",2.4,"81a8a4",.67)
	mat.enamel.metallic=.46
	pbr("asphalt",6.4,"b8b5ae")
	pbr("foundry",6.2,"c0bdb4")
	pbr("mortar",3.9,"a8967f")
	pbr("peeling",4.1,"abc4bf")
	pbr("grate",1.21,"b2aca5",.65)
	mat.grate.metallic=.51
	pbr("hangar",5.2,"9eabae",.67)
	for key in ["iron","pipe","petrol","yellow","black","pale"]:
		var m=mat[key]
		m.albedo_texture=mat.slab.albedo_texture if key in ["petrol","yellow","pale"] else mat.steel.albedo_texture
		m.uv1_world_triplanar=true
		m.uv1_triplanar=true
		m.uv1_scale=Vector3.ONE*.56
		m.normal_enabled=true
		m.normal_texture=mat.wall.normal_texture
		m.normal_scale=.36
	var env=Environment.new()
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	env.background_mode=Environment.BG_SKY
	env.background_color=Color("17222c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a5c1d9")
	env.ambient_light_energy=.215
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.14
	env.glow_enabled=true
	env.glow_intensity=.56
	env.glow_bloom=.035
	env.ssao_enabled=true
	env.ssao_intensity=1.65
	env.ssao_radius=.94
	env.ssr_enabled=true
	env.ssr_max_steps=36
	env.fog_enabled=true
	env.fog_density=.011
	env.fog_light_color=Color("8a999d")
	env.fog_light_energy=.32
	env.volumetric_fog_enabled=true
	env.volumetric_fog_density=.010
	env.volumetric_fog_albedo=Color("8497a4")
	env.volumetric_fog_length=55.
	env.volumetric_fog_ambient_inject=.23
	block(Vector3(0,-.16,0),Vector3(30.3,.32,43),"floor",true)
	block(Vector3(0,5.46,0),Vector3(31,.48,43),"slab",true)
	for j in [-1,1]:
		district.divider(self,j)
		block(Vector3(0,2.7,j*21.15),Vector3(31,5.4,.3),"wall",true)


		block(Vector3(3.25*j,.006,0),Vector3(.095,.012,41.8),"yellow")
		for z in [-17,-10,-3,4,11,18]:
			block(Vector3(9.*j,.003,z),Vector3(10.,.006,.076),"pale")
		for k in range(4):
			var x=(3.9+k*.41)*j
			tube(Vector3(x,4.38,-21),Vector3(x,4.38,21),.09+k*.023,"pipe" if k<2 else "iron")
			for u in range(-19,22,4):
				tube(Vector3(x,4.38,u),Vector3(x,4.38,u+.118),.112+k*.023,"black")
		for z in [-17,-4.75,7.35,18.86]:rack(j,z)
		for z in [-14,-6,2,10,18]:
			var x=j*5.4
			block(Vector3(x,2.61,z),Vector3(.98,5.22,.84),"wall",true)
			block(Vector3(x,.76,z),Vector3(1,1.52,.87),"petrol")
			block(Vector3(x,1.54,z),Vector3(1.01,.087,.88),"yellow")
			for s in [-1,1]:
				label(Vector3(x,2.46,z+.425*s),"B"+str((18-z)/8+1),.612,Color("222c30"),0 if s==1 else PI)
				block(Vector3(x+s*.479,.68,z),Vector3(.099,1.36,.911),"black")
				for k in 5:block(Vector3(x+s*.48,.18+k*.23,z),Vector3(.103,.111,.914),"yellow")
			block(Vector3(x,4.1,z),Vector3(4.5,.1,.42),"iron")
		block(Vector3(9.25*j,2.57,-8),Vector3(11.5,5.14,.42),"slab",true)
		block(Vector3(3.51*j,2.22,-8),Vector3(.32,4.44,.63),"iron")
		block(Vector3(3.26*j,2.04,-7.68),Vector3(.081,3.71,.063),"red")
		warning.append(bulb(Vector3(j*3.,2.46,-6.8),Color("ff3618"),3.2,6.6))
		for z in [-15,0,14]:
			fixture(10*j,z,j==1)
			block(Vector3(14.93*j,2.95,z+4),Vector3(.17,.18,2.),"red")
			bulb(Vector3(14*j,2.85,z+4),Color("ff4219"),2.6,6.)
		for z in [-16,5,17]:
			label(Vector3(14.94*j,3.42,z+1.5),"−02     /     TRANSITO",.53,Color("19262a"),-j*PI/2)
	for z in [-18,-10,-2,6,14]:
		block(Vector3(0,4.95,z),Vector3(30,.53,.73),"slab")
		for x in [-1.4,1.4]:tube(Vector3(x,4.54,-21),Vector3(x,4.54,21),.065,"iron")
	for z in [-15,-4,7,16]:fixture(0,z,z==-4)
	for z in range(-18,20,3):block(Vector3(0,.006,z),Vector3(.074,.01,1.28),"pale")
	block(Vector3(0,4.45,-8),Vector3(7,1.65,.43),"iron",true)
	label(Vector3(0,4.013,-7.76),"VARCO    13",.73,Color.WHITE)
	gate=block(Vector3(0,1.81,-8),Vector3(7,3.63,.32),"steel",true)
	blockers.pop_back()
	for k in range(17):
		var rib=block(Vector3(0,.11+.21*k,-7.805),Vector3(6.7,.023,.043),"iron")
		rib.reparent(gate)
	var id=label(Vector3(0,1.86,-7.76),"13",2.36,Color("ecd6ad"))
	id.reparent(gate)
	for x in [-9,9]:
		block(Vector3(x,1.9,-20.87),Vector3(4.85,3.8,.29),"steel")
		block(Vector3(x,3.8,-20.6),Vector3(4.82,.095,.16),"red")
		bulb(Vector3(x,3.45,-19.4),Color("ff3d13"),3.,6.)
	block(Vector3(0,2.,-20.94),Vector3(5,4,.21),"petrol")
	label(Vector3(0,3,-20.76),"USCITA   ↑",.7,CYAN).shaded=false
	for b in [[-8,5,1.25],[-10,14,.91],[10,-12,1.24]]:
		crate(b[0],b[1],b[2])
	for side in [-1,1]:
		block(Vector3(9.*side,2.56,-16.),Vector3(12,5.12,.39),"wall",true)
		block(Vector3(3.12*side,2.16,-15.73),Vector3(.22,4.32,.11),"yellow")
	block(Vector3(0,4.42,-16),Vector3(6,1.66,.47),"iron",true)
	airlock=block(Vector3(0,1.84,-16),Vector3(6,3.68,.37),"petrol",true)
	blockers.pop_back()
	for v in range(9):block(Vector3(0,.15+v*.39,-15.78),Vector3(5.96,.053,.08),"iron").reparent(airlock)
	label(Vector3(0,1.85,-15.71),"02",1.77,Color("f6ead2")).reparent(airlock)
	label(Vector3(0,4.19,-15.74),"EVACUAZIONE",.53,CYAN).shaded=false
	for i in STOCK.size():station(i)
	case_model=Node3D.new()
	add_child(case_model)
	PROP.make(case_model,"old_military_crate",Vector3.ZERO,Vector3(1.86,1.,.89),0.,true)
	for side in [-1,1]:
		block(Vector3(side*.71,.54,0),Vector3(.1,1.02,.92),"iron").reparent(case_model)
		block(Vector3(0,.84,side*.463),Vector3(1.8,.046,.023),"amber").reparent(case_model)
		label(Vector3(0,.51,side*.48),"  ?    /    350 PT  ",.21,Color("ffd471"),0 if side==1 else PI).reparent(case_model)
	bulb(Vector3(0,1.3,0),Color("ffab27"),2.8,3.).reparent(case_model)
	case_model.position=CASES[0]
	case_body=block(CASES[0]+Vector3.UP*.51,Vector3(1.86,1.02,.92),"iron",true)
	blockers.pop_back()
	case_body.hide()
	dress()
	for k in 32:
		var a=dice.randf_range(-15,15)
		var b=dice.randf_range(-20,21)
		var o=block(Vector3(a,.014,b),Vector3(dice.randf_range(.046,.21),.005,dice.randf_range(.06,.27)),"pale" if k%4==0 else "black")
		o.rotation.y=dice.randf()*6.
	for k in 4:
		var pos=Vector3(dice.randf_range(-8,8),.013,dice.randf_range(-19,16))
		for q in 12:
			var r=.21/(q+1.)+.017
			var blot=tube(pos,pos+Vector3.UP*.003,r,"stain")
			blot.scale.z=1.67
			pos+=Vector3(dice.randf_range(-.23,.23),.0004,dice.randf_range(-.05,.33))
	district.create(self,env)
	grid.region=Rect2i(-73,-41,207,83)
	grid.cell_size=Vector2(.5,.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	rebuild_obstacles()
	for i in 3:open_city(i,false,true)
	door(false,true)
	second(false,true)

func door(open,instant=false):
	gate_up=open
	for x in range(-7,8):
		for z in range(-17,-14):grid.set_point_solid(Vector2i(x,z),not open)
	if lift_tween and lift_tween.is_valid():lift_tween.kill()
	if instant:gate.position.y=6.1 if open else 1.81
	else:
		lift_tween=create_tween()
		lift_tween.tween_property(gate,"position:y",6.1 if open else 1.81,1.45).set_trans(Tween.TRANS_SINE)
	for light in warning:light.light_color=CYAN if open else RED

func nearest_cell(pos):
	var a=Vector2i((Vector2(pos.x,pos.z)*2.).round())
	if grid.is_in_boundsv(a) and not grid.is_point_solid(a):return a
	for r in range(1,5):
		for i in range(-r,r+1):
			for j in range(-r,r+1):
				var t=a+Vector2i(i,j)
				if grid.is_in_boundsv(t) and not grid.is_point_solid(t):return t
	return Vector2i.ZERO

func update(t):
	district.pulse(t)
	warning[0].light_energy=3.1+1.5*sin(t*3.)
	warning[1].light_energy=3.1+1.5*cos(t*3.)
	lamps[3].light_energy=.16 if sin(t*1.14)>.91 and cos(t*44)>.2 else 4.12


func second(open,instant=false):
	exit_open=open
	for x in range(-6,7):
		for z in range(-33,-30):grid.set_point_solid(Vector2i(x,z),not open)
	if sas_tween and sas_tween.is_valid():sas_tween.kill()
	if instant:airlock.position.y=6.1 if open else 1.84
	else:
		sas_tween=create_tween()
		sas_tween.tween_property(airlock,"position:y",6.1 if open else 1.84,1.45).set_trans(Tween.TRANS_SINE)

func dress():
	# Keep the evacuation path clear. Solid collision envelopes share the AI grid.
	for s in [-1,1]:
		for z in [-10.2,15.46]:
			var anchor=Vector3(s*14.37,0,z)
			PROP.make(self,"worn_metal_rack",anchor,Vector3(2.48,2.52,1.16),-s*PI/2,true)
			block(anchor+Vector3.UP*1.22,Vector3(1.17,2.45,2.56),"iron",true).hide()
			for i in 3:
				PROP.make(self,"industrial_pastic_container" if i else "ammo_box",anchor+Vector3(-s*.104,.14+i*.584,(-1 if i%2 else 1)*.49),.72,-PI/2)
		for z in [-14,10]:
			PROP.make(self,"korean_fire_extinguisher_01",Vector3(5.4*s-.64*s,.41,z),.89,-s*PI/2)
			PROP.make(self,"industrial_caged_sconce",Vector3(s*5.4,3.2,z+.5),.44,0)
		for z in [-18.,-3.]:
			var a=Vector3(s*11.83,0,z)
			PROP.make(self,"barrel_03",a,1.13,dice.randf()*3.)
			PROP.make(self,"trashbag",a+Vector3(-.63*s,0,.22),.69,dice.randf()*4.)
			block(a+Vector3.UP*.54,Vector3(.8,1.09,.77),"iron",true).hide()
		for z in [-10,9]:
			var a=Vector3(s*7.58,0,z+2.6 if z>0 else z-.36)
			PROP.make(self,"concrete_road_barrier_02",a,Vector3(2.77,.97,.65),0.,true)
			block(a+Vector3.UP*.46,Vector3(2.8,.93,.64),"wall",true).hide()
		for z in [-20.3]:
			var a=Vector3(s*4.74,0,z)
			PROP.make(self,"industrial_storage_cart",a,1.36,-s*.44)
			PROP.make(self,"old_tyre",a+Vector3(-s*.9,0,0),.63,0.)
		for z in [15.2]:
			var a=Vector3(s*10.08,0,z)
			PROP.make(self,"cardboard_box_01",a,.72,.24)
			PROP.make(self,"metal_jerrycan_green",a+Vector3(.71,0,.2),.55,0.)
		# Service conduits attached to ceiling girders.
		for i in 3:
			var start=Vector3(s*(1.9+i*.19),4.63,20.9)
			for k in 24:
				var end=Vector3(s*(1.88+i*.19)+.052*sin(i+k*.4),4.36-(.22+i*.056)*sin(.9*k+i),20.9-(k+1)*1.74)
				tube(start,end,.022+i*.007,"black")
				start=end
func open_city(index:int,open=true,instant=false):
	city_open[index]=open
	district.shutter(index,open,instant)
	var p=CITY_DOORS[index]
	var x=int(p.x*2.)
	var z=int(p.z*2.)
	# A second grid column ensures even the largest infected cannot cut corners.
	grid.fill_solid_region(Rect2i(x-1,z-3,3,7),not open)

func wing_active(index:int,enabled:bool):
	district.panel_state(index,enabled)

func suit_taken(taken:bool):
	district.suit.visible=not taken

func city_spawns()->Array:
	var pts=EXTRA_RIFTS[0].duplicate()
	for index in 3:
		if city_open[index]:pts.append_array(EXTRA_RIFTS[index+1])
	return pts

func hazard(pos:Vector3)->bool:
	return pos.x>38. and pos.z<3.5

func region_name(pos:Vector3)->String:
	if pos.x>38.:return CITY_NAMES[2] if hazard(pos) else CITY_NAMES[1]
	if pos.x>15.:return CITY_NAMES[0]
	if pos.x< -15.:return "SALA POMPE"
	if pos.z< -16.:return "EVACUAZIONE"
	if pos.z< -8.:return "SAS 02"
	return "DEPOSITO B3"

func rebuild_obstacles():
	# Rasterize each obstacle on the 50 cm grid. Keep the missing NW corner solid.
	grid.fill_solid_region(Rect2i(-73,-41,44,26))
	for rect in blockers:
		var low=Vector2i((rect.position*2.).ceil())
		var high=Vector2i((rect.end*2.).ceil())
		var r=Rect2i(low,high-low).intersection(grid.region)
		if r.has_area():grid.fill_solid_region(r)
