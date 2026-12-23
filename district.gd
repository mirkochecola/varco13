extends RefCounted
# Ground layout, skyline and fixed breach dressing for the quarantine perimeter.
# The static trim uses one MultiMesh per material, primitive and area.
const CYR=preload("res://assets/SourceSans3.ttf")
const MONO=preload("res://assets/IBMPlexMono-Medium.ttf")
const ART=preload("res://props.gd")
const BLUE=Color("78e1ed")
const AMBER=Color("ffb448")
const RUST=Color("fa6431")
const PALE=Color("eae7cc")
const DARK=Color("182123")
const LIME=Color("b8e769")
var d
var rng=RandomNumberGenerator.new()
var batch={}
var chunk="yard"
var slide=[]
var panels=[]
var suit
var status=[]
var light_a
var light_b
var shafts=[]
var motors=[null,null,null]
var alarm
var lamp_mesh
var sky_light
var air
var broken_windows={}

func divider(map,side):
	var intervals=[[-21.45,9.82],[14.18,21.45]] if side>0 else [[-21.45,-2.16],[1.76,9.82],[14.18,21.45]]
	for ends in intervals:
		var middle=(ends[0]+ends[1])*.5
		var deep=ends[1]-ends[0]
		map.block(Vector3(15.15*side,2.7,middle),Vector3(.3,5.4,deep),"tile",true)
		map.block(Vector3(14.98*side,.71,middle),Vector3(.05,1.42,deep),"petrol")
		map.block(Vector3(14.965*side,1.46,middle),Vector3(.063,.075,deep),"yellow")
	for z in ([12.] if side>0 else [-.2,12.]):
		map.block(Vector3(15.15*side,4.52,z),Vector3(.32,1.76,4.46),"slab",true)

func create(map,env):
	d=map
	rng.seed=864523
	# Kilns, ward, shutter and street have independent color temperatures.
	for m in [["ochre","pipe","ad6e32"],["tarnish","steel","546652"],["grit","floor","636457"],["brown","wall","8b7352"],["roof","slab","494940"],["birch","wall","cbc4b1"],["stripe","pale","fff5cd"],["faded","petrol","2a6763"],["sienna","wall","7d331f"],["lead","steel","a19876"],["moss","slab","706832"],["ash","wall","494538"],["wet","floor","615e54"],["coating","wall","a6987b"],["grass","pale","98845a"]]:
		var surf=d.mat[m[1]].duplicate()
		surf.albedo_color=Color(m[2])
		d.mat[m[0]]=surf
	d.mat.grit.roughness=.91
	d.mat.wet.roughness=.11
	d.mat.wet.metallic=.55
	d.surface("void","030606",.99)
	d.surface("pane","182021",.34,.4)
	d.surface("hot","f64615",.3,.1,1.7)
	d.surface("haz","c5fc52",.35,0.,1.78)
	d.surface("frost","91ddf2",.33,.4,1.33)
	d.surface("lightbox","f2da8a",.44,.2,.79)
	skyline(env)
	chunk="store"
	portals()
	chunk="west"
	pumps()
	chunk="yard"
	street()
	chunk="ward"
	ward()
	chunk="reactor"
	reactor()
	chunk="panels"
	for i in 4:panel(i)
	equipment()
	chunk="breach"
	for p in d.RIFTS:rupture(p)
	for points in d.EXTRA_RIFTS:
		for p in points:rupture(p)
	flush()

func insert(part,key,p,dim,basis):
	var id=chunk+"_"+part+"_"+key
	if not batch.has(id):batch[id]=[part,key,[]]
	batch[id][2].append(Transform3D(basis.scaled_local(dim),p))

func cube(p,dim,key,angles=Vector3.ZERO):
	insert("cube",key,p,dim,Basis.from_euler(angles))

func pipe(a,b,r,key):
	var v=b-a
	var y=v.normalized()
	var x=y.cross(Vector3.FORWARD if absf(y.z)<.88 else Vector3.UP).normalized()
	insert("pipe",key,(a+b)*.5,Vector3(r,v.length(),r),Basis(x,y,x.cross(y)))

func flush():
	var box=BoxMesh.new()
	box.size=Vector3.ONE
	var cyl=CylinderMesh.new()
	cyl.top_radius=1.
	cyl.bottom_radius=1.
	cyl.height=1.
	cyl.radial_segments=12
	for item in batch.values():
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=box if item[0]=="cube" else cyl
		mm.instance_count=item[2].size()
		for i in item[2].size():mm.set_instance_transform(i,item[2][i])
		var group=MultiMeshInstance3D.new()
		group.multimesh=mm
		group.material_override=d.mat[item[1]]
		if item[1] in ["void","hot","haz","amber","blue","red","frost","lightbox","tube"]:group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		d.add_child(group)
	batch.clear()

func wall(p,sz,key="wall"):return d.block(p,sz,key,true)
func obstacle(p,sz):
	wall(p,sz,"iron").hide()
func prop(id,p,scale_,angle=0.):
	return ART.make(d,id,p,scale_,angle,typeof(scale_)==TYPE_VECTOR3)
func sign_at(p,s,h,c,yrot=0.,lit=false):
	var l=d.label(p,s,h,c,yrot)
	l.shaded=not lit
	return l
func cyr(p,s,h,c,yrot=0.,lit=false):
	var l=sign_at(p,s,h,c,yrot,lit)
	l.font=CYR if CYR.has_char(0x0416) else MONO
	return l
func markings(start,end,width=.105,key="stripe",dash=1.6):
	var delta=end-start
	var stride=delta.normalized()
	var rot=Vector3(0,atan2(stride.x,stride.z),0)
	var length=delta.length()
	var u=0.
	while u<length:
		var h=minf(dash,length-u)
		cube(start+stride*(u+h*.5),Vector3(width,.009,h),key,rot)
		u+=dash*1.7

func skyline(env):
	var world=Sky.new()
	world.radiance_size=Sky.RADIANCE_SIZE_256
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://district_sky.gdshader")
	world.sky_material=sky
	env.sky=world
	var sun=DirectionalLight3D.new()
	sun.rotation=Vector3(-.84,-.63,.02)
	sun.light_energy=1.34
	sun.light_color=Color("fce0ac")
	sun.light_volumetric_fog_energy=.29
	sun.shadow_enabled=true
	sun.shadow_bias=.047
	sun.shadow_normal_bias=.85
	sun.directional_shadow_max_distance=94
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.32
	d.add_child(sun)
	sky_light=sun
	air=env
	# Cool bounce from the open sky, restricted to the street.
	for z in [-12.,4.,18.]:
		var l=d.bulb(Vector3(26,9,z),Color("cbe4ff"),2.53,17.)
		l.light_volumetric_fog_energy=.13

func portals():
	for i in 3:
		var p=d.CITY_DOORS[i]
		var y=.07 if i==0 else .03
		var base=d.block(p+Vector3(y,1.84,0),Vector3(.31,3.68,4.36),"steel",true)
		d.blockers.pop_back()
		slide.append(base)
		for j in 17:
			d.block(p+Vector3(y,.16+.203*j,0),Vector3(.356,.024,4.28),"black").reparent(base)
		for side in [-1,1]:
			var yaw=side*PI/2
			var txt=["ПРИП’ЯТЬ","ЛІКАРНЯ","БЛОК 04"][i]
			var accent=[AMBER,BLUE,LIME][i]
			var stripe=["amber","frost","haz"][i]
			var face=p+Vector3(.315*side,0,0)
			cube(face+Vector3(0,4.17,0),Vector3(.155,.91,4.64),"black")
			cyr(face+Vector3(.086*side,4.18,0),txt,.55,accent,yaw,true)
			sign_at(face+Vector3(.1*side,4.92,0),d.CITY_NAMES[i],.45,PALE,yaw)
			cube(face+Vector3(0,3.67,0),Vector3(.15,.06,3.83),stripe)
			sign_at(p+Vector3((.228*side)+y,1.89,0),["01","02","04"][i],1.61,PALE,yaw).reparent(base)
			sign_at(p+Vector3((.229*side)+y,.92,0),"%d PT"%d.CITY_PRICES[i],.34,accent,yaw,true).reparent(base)
			d.bulb(p+Vector3(side*1.19,3.09,0),accent,1.95,4.56)
			for k in [-1,1]:
				cube(face+Vector3(0,1.8,2.238*k),Vector3(.24,3.6,.24),"iron")
				for j in 7:cube(face+Vector3(0,.15+j*.39,2.237*k),Vector3(.251,.22,.254),"yellow",Vector3(.22,0,0))
		var led=d.block(p+Vector3(-.53,2.21,2.41),Vector3(.11,.26,.23),"red")
		status.append(led)
		for side in [-1,1]:
			markings(p+Vector3(.56*side,.018,-2.12),p+Vector3(.56*side,.018,2.12),.22,"yellow",.25)
	for z in [-.2,12.]:
		for side in [-1,1]:
			var p=Vector3(-15.15+side*.26,4.04,z)
			cube(p,Vector3(.16,.71,3.99),"black")
			sign_at(p+Vector3(side*.095,0,0),"P–01     SALA POMPE" if side==1 else "B3    DEPOSITO",.383,AMBER,side*PI/2,true)
			cube(p-Vector3.UP*.43,Vector3(.14,.064,3.91),"amber")
		d.bulb(Vector3(-15.,2.85,z),AMBER,2.8,5.8)

func shutter(index,open,instant):
	if motors[index] and motors[index].is_valid():motors[index].kill()
	var target=6.11 if open else 1.84
	status[index].material_override=d.mat.blue if open else d.mat.red
	if instant:slide[index].position.y=target
	else:
		var tw=d.create_tween()
		motors[index]=tw
		tw.tween_property(slide[index],"position:y",target,1.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func panel(i):
	var p=d.WING_TASKS[i]
	wall(p+Vector3.UP*1.11,Vector3(1.42,2.22,.65),"iron")
	prop("utility_box_02",p+Vector3(0,.17,.399),Vector3(1.17,1.14,.28))
	cube(p+Vector3(0,1.71,.332),Vector3(1.28,.65,.062),"black")
	var led=d.block(p+Vector3(0,1.676,.38),Vector3(1.06,.058,.06),"amber")
	var lamp=d.bulb(p+Vector3(0,2.17,.82),AMBER,1.57,3.7)
	var label=sign_at(p+Vector3(0,1.902,.381),"NODO   0"+str(i+1),.18,AMBER,0,true)
	panels.append([led,lamp,label])
	for side in [-1,1]:
		pipe(p+Vector3(.627*side,0,.4),p+Vector3(.627*side,2.08,.4),.034,"lead")
		pipe(p+Vector3(.624*side,2.18,-.21),p+Vector3(.624*side,2.92,-.21),.018,"iron")
		cube(p+Vector3(0,.012,side*.73),Vector3(2,.019,.092),"yellow")
	sign_at(p+Vector3(0,2.35,.04),["POMPE","ANTENNA","OSPEDALE","STABILIZZATORE"][i],.22,PALE,0,true)

func panel_state(i,enabled):
	var panel_=panels[i]
	panel_[0].material_override=d.mat.blue if enabled else d.mat.amber
	panel_[1].light_color=BLUE if enabled else AMBER
	panel_[2].modulate=BLUE if enabled else AMBER

func pulse(t):
	if not light_a:return
	light_a.light_energy=2.2+1.4*cos(t*2.7)
	light_b.light_energy=1.5+1.24*sin(t*4.1)
	alarm.light_energy=4.2 if sin(t*1.77)>.68 else .41

func pumps():
	wall(Vector3(-26.15,-.16,6.6),Vector3(22.,.32,29.),"floor")
	wall(Vector3(-26.15,2.7,-8),Vector3(22.3,5.4,.42),"wall")
	wall(Vector3(-26.15,2.7,21.15),Vector3(22.3,5.4,.3),"wall")
	wall(Vector3(-37.15,2.7,6.6),Vector3(.3,5.4,29.),"tile")
	wall(Vector3(-26.15,5.43,6.6),Vector3(22,.42,29.),"slab")
	light_a=d.bulb(Vector3(-20.,3.,1.),AMBER,2.2,6.)
	pump_decor()

func street():
	wall(Vector3(26.65,-.16,0),Vector3(22.94,.32,42.4),"grit")
	for end in [-1,1]:
		wall(Vector3(26.65,1.35,21.15*end),Vector3(23.,2.7,.3),"slab")
	for ends in [[-21.4,-8.18],[-3.82,9.82],[14.18,21.4]]:
		wall(Vector3(38.,3.6,(ends[0]+ends[1])*.5),Vector3(.4,7.2,ends[1]-ends[0]),"wall")
	for z in [-6.,12.]:
		wall(Vector3(38.,5.42,z),Vector3(.4,3.56,4.36),"slab")
	street_decor()

func ward():
	wall(Vector3(52.55,-.16,12.32),Vector3(29.1,.32,17.64),"floor")
	wall(Vector3(52.55,3.6,3.5),Vector3(29.35,7.2,.39),"wall")
	wall(Vector3(52.55,3.6,21.15),Vector3(29.35,7.2,.3),"tile")
	wall(Vector3(67.15,3.6,12.32),Vector3(.3,7.2,17.64),"tile")
	wall(Vector3(52.55,6.45,12.32),Vector3(29.35,.42,17.64),"slab")
	light_b=d.bulb(Vector3(53,3.87,14.4),BLUE,3.,6.)
	ward_decor()

func reactor():
	wall(Vector3(52.55,-.16,-8.82),Vector3(29.1,.32,24.64),"floor")
	wall(Vector3(52.55,5.6,-21.15),Vector3(29.35,11.2,.3),"wall")
	wall(Vector3(67.15,5.6,-8.82),Vector3(.3,11.2,24.64),"wall")
	wall(Vector3(52.55,11.4,-8.82),Vector3(29.35,.42,24.64),"slab")
	wall(Vector3(38.,9.2,-8.82),Vector3(.4,4.,24.64),"wall")
	wall(Vector3(52.55,9.2,3.5),Vector3(29.35,4.,.39),"wall")
	alarm=d.bulb(Vector3(58,3.,-4.),RUST,4.,8.)
	reactor_decor()

func equipment():
	suit=Node3D.new()
	d.add_child(suit)
	suit.position=d.SUIT
	var p=d.SUIT
	obstacle(p+Vector3.UP*1.164,Vector3(2.,2.34,.87))
	cube(p+Vector3(0,1.19,-.373),Vector3(2.03,2.38,.114),"tarnish")
	for j in [-1,1]:
		cube(p+Vector3(j*.985,1.19,0),Vector3(.098,2.38,.85),"steel")
		cube(p+Vector3(j*.907,1.27,.39),Vector3(.033,2.12,.047),"frost")
		var mannequin=preload("res://assets/operative.glb").instantiate()
		suit.add_child(mannequin)
		mannequin.rotation.y=PI
		mannequin.position=Vector3(j*.435,.167,0)
		var mesh=mannequin.find_children("*","MeshInstance3D",true,false)[0]
		for k in mesh.mesh.get_surface_count():
			var m=mesh.mesh.surface_get_material(k)
			if m.resource_name=="Suit":
				var coated=m.duplicate()
				coated.albedo_color=Color("df933c")
				mesh.set_surface_override_material(k,coated)
	cube(p+Vector3.UP*.076,Vector3(2.,.152,.824),"iron")
	cube(p+Vector3.UP*2.35,Vector3(2.,.334,.854),"iron")
	cube(p+Vector3(0,2.168,.33),Vector3(1.63,.045,.095),"frost")
	sign_at(p+Vector3(0,2.35,.44),"NBC    /    PROTEZIONE",.2,BLUE,0,true)
	d.bulb(p+Vector3(0,1.99,.84),BLUE,2.1,3.8)

func pump_decor():
	for x in [-33.5,-25.,-18.]:
		for z in [-6.,7.,19.]:
			cube(Vector3(x,4.87,z),Vector3(7.84,.58,.41),"wall")
		for z in [-2.,14.]:
			d.fixture(x,z,true)
	for z in [-2.,14.]:
		for x in [-31.,-22.]:
			var p=Vector3(x,0,z)
			obstacle(p+Vector3.UP*2.15,Vector3(3.47,4.3,3.47))
			pipe(p,p+Vector3.UP*4.75,1.77,"tarnish")
			for h in [.1,1.12,3.58,4.22]:
				pipe(p+Vector3.UP*h,p+Vector3.UP*(h+.12),1.864,"lead")
			for s in [-1,1]:
				sign_at(p+Vector3(0,2.52,1.79*s),"P-"+("01" if x< -23 else "02"),.744,PALE,0 if s==1 else PI)
				for k in 6:
					cube(p+Vector3(s*1.12,.62+k*.29,s*1.442),Vector3(.51,.069,.113),"iron",Vector3(0,s*.61,0))
				pipe(p+Vector3(s*.82,3.92,s*1.44),p+Vector3(s*.82,4.73,s*1.44),.24,"ochre")
			pipe(p+Vector3(0,4.42,-.19),Vector3(-36.94,4.42,z-.19),.253,"pipe")
	for z in [2.,10.]:
		barricade(Vector3(-26.5,0,z))
		for s in [-1,1]:
			var p=Vector3(-26.5+s*2.07,0,z)
			prop("barrel_03",p,1.06,0.)
			obstacle(p+Vector3.UP*.54,Vector3(.85,1.1,.85))
	for j in 5:
		var x=-29.3+j*.58
		pipe(Vector3(x,4.24,-7.77),Vector3(x,4.24,20.97),.194,"ochre" if j<2 else "pipe")
		for k in range(7):
			pipe(Vector3(x,4.24,-7+k*4),Vector3(x,4.24,-6.8+k*4),.242,"iron")
	for z in [-4.,4.,11.,18.]:
		cube(Vector3(-36.94,1.04,z),Vector3(.11,2.1,5.88),"tarnish")
		prop("power_box_01",Vector3(-36.76,.75,z),1.67,PI/2)
		cube(Vector3(-36.88,3.85,z),Vector3(.16,.073,3.71),"amber")
		d.bulb(Vector3(-35.6,3.25,z),AMBER,2.98,5.4)
	cyr(Vector3(-36.74,2.98,6.45),"НАСОСНА    /    01",.56,PALE,PI/2)
	cube(Vector3(-26.3,.018,6.07),Vector3(9.71,.012,1.84),"wet")
	for x in [-19.26,-34.06]:
		markings(Vector3(x,.02,-7.),Vector3(x,.02,20.),.1,"yellow")
	for z in [3.4,8.43]:
		markings(Vector3(-36,.02,z),Vector3(-15.51,.02,z),.1,"yellow",2.3)
	for j in 18:
		cube(Vector3(-23.6+j*.109,.029,6.07),Vector3(.057,.03,1.74),"black")
	for z in [-6.51,20.1]:
		for j in 3:
			pipe(Vector3(-36.,.78+.48*j,z),Vector3(-15.64,.78+.48*j,z),.178,"pipe" if j else "tarnish")
			for x in [-34,-30,-24,-20,-17]:
				pipe(Vector3(x,.78+.48*j,z),Vector3(x+.14,.78+.48*j,z),.224,"iron")
		obstacle(Vector3(-26.,1.02,z),Vector3(20.24,1.92,.36))
	for x in [-35.5,-18.34]:
		prop("portable_searchlight",Vector3(x,0,9.),1.15,.85)
		prop("metal_toolbox",Vector3(x+.6,0,8.7),.67,-.29)
	for j in 2:
		var p=Vector3(-18.21,0,4.5+1.41*j)
		prop("small_lpg_tank",p,1.18,0.)
		obstacle(p+Vector3.UP*.58,Vector3(.71,1.17,.71))
	cube(Vector3(-26,2.66,-7.71),Vector3(7.54,.99,.14),"sienna")
	sign_at(Vector3(-26,2.67,-7.62),"RISCHIO     /     VAPORE",.56,PALE)

func street_decor():
	# Cracked road with a patched zebra crossing, service kerbs and cordon.
	for x in [20.4,32.6]:
		cube(Vector3(x,.007,0),Vector3(.14,.013,41.72),"stripe")
	for x in [26.41,26.67]:
		markings(Vector3(x,.009,-20),Vector3(x,.009,20),.083,"yellow",2.84)
	for k in 13:
		var x=20.85+k*.94
		if k!=4:
			cube(Vector3(x,.012,12.),Vector3(.47,.018,rng.randf_range(2.35,3.55)),"pale",Vector3(0,.011,0))
	for x in [15.76,33.]:
		for z in [-9.,5.,17.8]:
			for j in 17:
				cube(Vector3(x+.054*j,.015,z),Vector3(.024,.024,1.08),"black")
	for s in [-1,1]:
		var x=26.5+6.85*s
		for i in 28:
			var z=-20.42+1.5*i
			if absf(z-12.)<2.2 or absf(z+6.)<2.1:continue
			cube(Vector3(x,.068,z),Vector3(.26,.136,1.48),"slab",Vector3(0,.013*sin(i),0))
		for z in [-17.,-3.,8.,18.]:
			var p=Vector3(x+.53*s,0,z)
			pipe(p,p+Vector3.UP*7.42,.101,"iron")
			pipe(p,p+Vector3.UP*.71,.155,"black")
			pipe(p+Vector3.UP*6.37,p+Vector3(-1.15*s,7.23,0),.043,"iron")
			pipe(p+Vector3.UP*7.21,p+Vector3(-2.87*s,7.21,0),.065,"iron")
			cube(p+Vector3(-2.73*s,7.05,0),Vector3(.99,.23,.47),"iron")
			cube(p+Vector3(-2.73*s,6.93,0),Vector3(.81,.028,.37),"lightbox" if z==8 or s<0 else "void")
			if z==-3 or z==8:
				cube(p+Vector3(0.,2.83,.16),Vector3(1.11,1.32,.08),"sienna")
				cyr(p+Vector3(0,3.11,.22),"СТОП",.349,PALE)
				sign_at(p+Vector3(0,2.65,.22),"КПП  04",.27,PALE)
			if z<18:
				var end={-17.: -3.,-3.:8.,8.:18.}[z]
				wire(p+Vector3(0,7.37,0),Vector3(p.x,7.37,end),.81,.021)
		for z in [-19.,-10.5,2.,5.,16.]:
			var pt=Vector3(26.5+8.87*s+rng.randf_range(-.55,.55),0,z)
			tree(pt,rng.randf_range(5.1,10.43))
			weed(pt,1.12)
		for k in 25:
			var pt=Vector3(26.5+s*rng.randf_range(7.7,10.8),0,rng.randf_range(-20.,20.))
			if absf(pt.z+6.)<2.6 or absf(pt.z-12.)<2.7:continue
			weed(pt,rng.randf_range(.41,.9))
	for z in [-17.,-3.,8.,18.]:
		wire(Vector3(19.12,6.94,z),Vector3(33.88,6.94,z),1.01,.018)
		wire(Vector3(19.12,6.89,z+.25),Vector3(33.88,6.89,z+.25),1.15,.016)
	for pos in [Vector3(21.3,0,15.49),Vector3(28.,0,4.23),Vector3(24.,0,-2.61),Vector3(26.5,0,-15.6)]:
		barricade(pos)
	for pt in [Vector3(20.3,0,-9.),Vector3(32.,0,16.3),Vector3(32.,0,-11.)]:
		prop("old_military_crate",pt,Vector3(2.43,.93,1.13),.04)
		obstacle(pt+Vector3.UP*.47,Vector3(2.5,.94,1.23))
		for k in [-1,1]:prop("metal_jerrycan_green" if k<0 else "cardboard_box_01",pt+Vector3(k*.44,.94,0),.54,.12*k)
	for pt in [Vector3(31.87,0,-3.15),Vector3(17.3,0,1.5),Vector3(27.5,0,17.42)]:
		prop("old_tyre",pt,.86,.54)
		prop("trashbag",pt+Vector3(.62,0,.35),.78,.52)
		prop("industrial_pastic_container",pt+Vector3(.39,0,-.63),.64,.52)
		weed(pt,.59)
	for k in 211:
		var p=Vector3(rng.randf_range(16.,37.),.022,rng.randf_range(-21,21))
		cube(p,Vector3(rng.randf_range(.035,.22),.036,rng.randf_range(.042,.23)),["ash","brown","roof","black","yellow"].pick_random(),Vector3(0,rng.randf_range(-PI,PI),0))
	for k in 22:
		var a=Vector3(rng.randf_range(19.,33.),.016,rng.randf_range(-19.,19.))
		var dir=Vector3(rng.randf_range(-.62,.62),0,rng.randf_range(-.52,.52))
		for i in 4:
			var b=a+dir.rotated(Vector3.UP,rng.randf_range(-.74,.65))
			pipe(a,b,.016,"black")
			a=b
	chunk="prypiat"
	facade(Vector3(15.27,5.22,0),PI/2,13,5,false)
	facade(Vector3(37.88,7.2,12.5),-PI/2,5,4,false)
	facade(Vector3(25.,0,34.),PI,21,6,true)
	facade(Vector3(0.,0,-41.),0,12,8,true)
	facade(Vector3(51.,0,-38.),0,13,6,true)
	facade(Vector3(26.,0,-49.),0,9,3,true)
	# Rooftop name and trefoils are readable from the approaching road.
	for p in [Vector3(22.84,2.99,-21.21),Vector3(30.17,2.99,-21.21)]:
		pipe(p-Vector3.UP*.66,p+Vector3.UP*1.76,.083,"iron")
	cube(Vector3(26.5,3.65,-21.18),Vector3(9.92,1.64,.14),"faded")
	cyr(Vector3(26.5,3.82,-21.09),"П Р И П ’ Я Т Ь",.94,PALE)
	sign_at(Vector3(26.5,3.12,-21.08),"1970     /     PRYPIAT",.345,PALE)
	cube(Vector3(37.76,5.92,-6),Vector3(.148,1.78,10.1),"sienna")
	cyr(Vector3(37.665,5.89,-6),"ЧОРНОБИЛЬ  •  АЕС",.88,PALE,-PI/2)
	cube(Vector3(37.62,5.92,12),Vector3(.15,1.33,9),"faded")
	cyr(Vector3(37.51,5.89,12),"ЛІКАРНЯ   № 126",.79,PALE,-PI/2)
	for x in [19.9,32.85,36.73,15.8]:
		tree(Vector3(x,0,-24.4),rng.randf_range(7.,11.))
	for k in 8:
		tree(Vector3(14.5+3*k,0,24),rng.randf_range(7.,12.))
	wheel()
	sarcophagus()

func barricade(pt):
	prop("concrete_road_barrier_02",pt,Vector3(3.21,1.04,.68),0.)
	obstacle(pt+Vector3.UP*.515,Vector3(3.21,1.03,.68))
	for side in [-1,1]:
		cube(pt+Vector3(side*1.3,1.097,0),Vector3(.23,.14,.21),"hot")
		for i in range(-4,5):
			cube(pt+Vector3(.334*i,.862,.201*side),Vector3(.111,.244,.034),"sienna",Vector3(0,0,.54))

func wire(a,b,sag,r):
	var p=a
	for k in range(1,9):
		var t=k/8.
		var q=a.lerp(b,t)-Vector3.UP*(sag*4.*t*(1.-t))
		pipe(p,q,r,"black")
		p=q

func tree(p,h):
	var seed_=rng.randf_range(-PI,PI)
	var last=p
	for j in 5:
		var q=p+Vector3(.19*sin(seed_+j*.711),(.2+j*.2)*h,.31*cos(seed_+.95*j))
		pipe(last,q,(.0185-j*.0036)*h,"ash" if j<2 else "brown")
		for arm in 4:
			if j==0 and arm<3:continue
			var dir=Vector3.FORWARD.rotated(Vector3.UP,seed_+arm*2.013+j)
			var base=last.lerp(q,rng.randf_range(.21,.89))
			var tip=base+dir*(h*(.23-.031*j))+Vector3.UP*h*rng.randf_range(.083,.175)
			pipe(base,tip,(.006-j*.00091)*h,"brown")
			for s in [-1,1]:
				var twig=tip+dir.rotated(Vector3.UP,s*.65)*h*.093+Vector3.UP*.081*h
				pipe(tip,twig,.00197*h,"ash")
				pipe(twig,twig+dir.rotated(Vector3.UP,s*1.175)*h*.041+Vector3.UP*h*.066,.00104*h,"ash")
				if rng.randf()<.47:
					cube(twig,Vector3(.058*h,.006*h,.101*h),"moss",Vector3(.23,arm,.31*j))
		last=q

func weed(a,s):
	for j in 27:
		var theta=rng.randf_range(0,TAU)
		var base=a+Vector3(rng.randf_range(-s,s),0,rng.randf_range(-s,s))
		var len=s*rng.randf_range(.14,.74)
		cube(base+Vector3.UP*len*.47,Vector3(.023,len,.075),"moss" if j%3 else "grass",Vector3(rng.randf_range(-.51,.51),theta,rng.randf_range(-.77,.77)))

func facade(base,yaw,columns,levels,distant):
	var rot=Vector3(0,yaw,0)
	var basis=Basis.from_euler(rot)
	var width=columns*3.13
	cube(base+basis*Vector3(0,levels*1.48,-4.12),Vector3(width,levels*2.96,8.24),"coating" if distant else "slab",rot)
	for j in levels:
		var y=j*2.96
		cube(base+basis*Vector3(0,y,-.021),Vector3(width+.18,.135,.32),"roof",rot)
		for k in columns:
			var x=(k-(columns-1)*.5)*3.13
			var p=base+basis*Vector3(x,y+1.51,.035)
			var roll=rng.randi_range(0,30)
			cube(p,Vector3(1.96,1.81,.115),"ash",rot)
			cube(p+basis*Vector3(0,0,.075),Vector3(1.81,1.67,.04),"pane" if roll<19 else ("void" if roll<30 else "lightbox"),rot)
			cube(p+basis*Vector3(.22,.0,.13),Vector3(.068,1.73,.1),"lead",rot)
			cube(p+basis*Vector3(0,.485,.13),Vector3(1.83,.068,.094),"lead",rot)
			if k%3==1:
				cube(p+basis*Vector3(0,-1.49,.62),Vector3(3.,.13,1.33),"wall",rot)
				cube(p+basis*Vector3(0,-1.07,1.21),Vector3(2.76,.82,.16),"sienna" if j%3==0 else "brown",rot)
				cube(p+basis*Vector3(0,-.48,1.21),Vector3(2.94,.085,.085),"iron",rot)
				for m in [-1,1]:
					cube(p+basis*Vector3(m*1.39,-.99,.59),Vector3(.08,.99,1.28),"iron",rot)
			elif roll%4==0:
				cube(p+basis*Vector3(0,0,.186),Vector3(2.2,.23,.058),"brown",Vector3(0,yaw,.48))
	cube(base+basis*Vector3(0,levels*2.96,-2.35),Vector3(width+.46,.41,5.6),"roof",rot)
	for k in range(0,columns,3):
		var p=base+basis*Vector3((k-(columns-1)*.5)*3.13,levels*2.96,-.41)
		pipe(p,p+Vector3.UP*2.2,.035,"black")
		for step in 3:
			var center=p+Vector3.UP*(1.9-.18*step)
			var v=basis*Vector3(.54+step*.16,0,0)
			pipe(center-v,center+v,.026,"black")

func wheel():
	var p=Vector3(26.5,11.38,-28.15)
	for z in [-1.,1.]:
		var pivot=p+Vector3(0,0,z*.94)
		for side in [-1.,1.]:
			pipe(pivot,Vector3(p.x+side*5.,0,p.z+z*2.7),.185,"sienna")
			pipe(pivot,Vector3(p.x+side*5.45,0,p.z+z*2.81),.074,"ochre")
		for i in 32:
			var a=i*TAU/32.
			var b=(i+1)*TAU/32.
			var ra=Vector3(cos(a),sin(a),0)
			var rb=Vector3(cos(b),sin(b),0)
			pipe(pivot+ra*9.52,pivot+rb*9.52,.082,"sienna")
			pipe(pivot+ra*8.46,pivot+rb*8.46,.047,"ochre")
			pipe(pivot+ra*8.46,pivot+rb*9.52,.035,"iron")
			pipe(pivot,pivot+ra*9.52,.044,"ochre")
			if z>0:continue
			pipe(p+ra*9.52+Vector3.FORWARD*.94,p+ra*9.52-Vector3.FORWARD*.94,.067,"sienna")
			if i%2==0:
				var chair=p+ra*9.52
				for s in [-1,1]:
					pipe(chair,chair+Vector3(.63*s,-1.22,0),.043,"iron")
				cube(chair-Vector3.UP*1.36,Vector3(1.32,.52,1.17),"yellow")
				cube(chair-Vector3.UP*1.59,Vector3(1.19,.15,1.05),"ochre")
	pipe(p+Vector3.BACK*1.17,p-Vector3.BACK*1.17,.77,"sienna")

func sarcophagus():
	var center=Vector3(49.,10.,-9.)
	cube(center+Vector3.UP*.62,Vector3(19.86,3.15,21.),"roof")
	for i in 7:
		cube(center+Vector3(i*.99-3.,2.31+i*.68,0),Vector3(1.61,1.26,19.5),"slab")
	var ledge=Vector3(50.,13.91,-8.4)
	for k in 4:
		var side=Vector3.RIGHT.rotated(Vector3.UP,k*PI*.5)
		var p=ledge+side*2.31
		pipe(p-Vector3.UP*2.2,p+Vector3.UP*17.6,.083,"sienna")
		for j in 6:
			var q=p+Vector3.UP*2.85*j
			var e=ledge+side.rotated(Vector3.UP,PI*.5)*2.31+Vector3.UP*2.85*j
			pipe(q,e,.057,"ochre")
			pipe(q,e+Vector3.UP*2.86,.043,"iron")
	for j in 7:
		var a=ledge+Vector3.UP*(j*2.64-.48)
		pipe(a,a+Vector3.UP*2.65,1.492,"sienna" if j%2==0 else "birch")
		pipe(a,a+Vector3.UP*.17,1.76,"iron")
	for i in 6:
		cube(Vector3(37.75,8.,-18.+3.3*i),Vector3(.21,6.,.4),"roof")
		for j in 9:
			cube(Vector3(37.83,6.91+j*.4,-16.3+3.3*i),Vector3(.124,.29,2.85),"lead" if j%2 else "iron")
	cube(ledge+Vector3.UP*18.124,Vector3(.26,.54,.26),"red")

func ward_decor():
	for z in [3.72,20.98]:
		var dir=1 if z<10 else -1
		cube(Vector3(52.62,1.08,z),Vector3(28.97,2.14,.083),"faded")
		cube(Vector3(52.62,2.18,z),Vector3(28.97,.071,.091),"stripe")
		for x in [41.,47.,53.,59.,65.]:
			var p=Vector3(x,3.8,z+.082*dir)
			cube(p,Vector3(3.41,2.46,.074),"iron")
			cube(p+Vector3.BACK*dir*.047,Vector3(3.25,2.24,.037),"frost" if (int(x)%5)<=1 else "pane")
			for i in [-1,0,1]:
				cube(p+Vector3(i*.842,.0,.12*dir),Vector3(.06,2.4,.08),"lead")
			cube(p+Vector3(0,.41,.13*dir),Vector3(3.26,.072,.054),"lead")
			if x<60 and int(x)%5<=1:d.bulb(p+Vector3.BACK*dir*1.12,BLUE,2.37,7.1)
	for x in [41.,50.,59.,65.]:
		for z in [8.,17.]:
			d.fixture(x,z)
			for k in [-1,1]:
				pipe(Vector3(x+k*1.38,4.62,z),Vector3(x+k*1.38,6.25,z),.018,"iron")
		cube(Vector3(x,5.97,12.5),Vector3(.38,.57,17.1),"wall")
	for x in [43.,57.,62.]:
		for z in [7.71,17.3]:
			bed(Vector3(x,0,z),-1 if z>10 else 1)
			if int(x)==57:
				for k in [-1,1]:
					var col=Vector3(x+k*1.64,0,z-1.11)
					wall(col+Vector3.UP*2.99,Vector3(.68,5.98,.68),"tile")
					cube(col+Vector3.UP*1.84,Vector3(.721,.14,.721),"faded")
	# Torn isolation curtains between beds leave two exits per aisle.
	for x in [45.,59.,64.]:
		for z in [7.71,17.3]:
			if x==45 and z<10:continue
			pipe(Vector3(x,2.82,z-1.82),Vector3(x,2.82,z+1.82),.033,"lead")
			for s in [-1,1]:
				pipe(Vector3(x,0,z+1.79*s),Vector3(x,2.84,z+1.79*s),.029,"iron")
			obstacle(Vector3(x,1.24,z),Vector3(.16,2.48,3.67))
			for j in 17:
				var h=rng.randf_range(1.95,2.43)
				cube(Vector3(x+.034*sin(j*3.),2.79-.5*h,z-1.66+j*.207),Vector3(.08,h,.273),"faded",Vector3(0,.38 if j%2 else -.38,0))
	# Counter and specimen cabinet on the far wall.
	for z in [8.7,12.1,15.5]:
		prop("worn_metal_rack",Vector3(66.2,0,z),Vector3(3.2,2.92,1.35),-PI/2)
		obstacle(Vector3(66.2,1.47,z),Vector3(1.34,2.94,3.26))
		for k in 3:
			prop("medical_box" if k==1 else "utility_box_02",Vector3(66.03,.14+k*.657,z+rng.randf_range(-.71,.71)),.47,0.)
	for z in [10.22,14.31]:
		markings(Vector3(38.08,.015,z),Vector3(65.48,.015,z),.13,"stripe",32.)
	sign_at(Vector3(66.91,4.33,12.),"TRIAGE    /    126",.76,PALE,-PI/2)
	for x in [39.51,53.42]:
		prop("wheelchair_01",Vector3(x,0,6.63),1.25,-.64)
		prop("trashbag",Vector3(x+.83,0,6.26),.65,.53)
		obstacle(Vector3(x,.53,6.63),Vector3(.98,1.07,1.15))
	for k in 55:
		var p=Vector3(rng.randf_range(40.,61.),.014,rng.randf_range(5.1,19.1))
		cube(p,Vector3(.2,.003,.276),"pale" if k%4 else "stain",Vector3(0,rng.randf()*3.,0))
	for k in 20:
		var p=Vector3(54.+.24*k,.024,12.52+sin(k*.6)*.18)
		pipe(p,p+Vector3.UP*.008,rng.randf_range(.046,.179),"stain")

func bed(p,k):
	obstacle(p+Vector3.UP*.435,Vector3(1.33,.87,2.67))
	cube(p+Vector3.UP*.77,Vector3(1.32,.21,2.56),"lead")
	cube(p+Vector3.UP*.94,Vector3(1.22,.19,2.35),"birch")
	cube(p+Vector3(0,1.125,.78*k),Vector3(.89,.183,.47),"pale",Vector3(.17*k,.03,0))
	cube(p+Vector3(0,1.068,-.36*k),Vector3(1.25,.126,1.71),"faded")
	for j in [-1,1]:
		for s in [-1,1]:
			var q=p+Vector3(.56*j,0,1.27*s)
			pipe(q+Vector3.UP*.13,q+Vector3.UP*1.34,.033,"lead")
			pipe(q+Vector3(-.052,.124,0),q+Vector3(.052,.124,0),.122,"black")
		for h in [1.32,.53,.21]:pipe(p+Vector3(-.56,h,1.27*j),p+Vector3(.56,h,1.27*j),.032,"lead")
	var rail=p+Vector3(.55,0,-1.03*k)
	pipe(rail,rail+Vector3.UP*2.27,.018,"iron")
	pipe(rail+Vector3.UP*2.25,rail+Vector3(-.44,2.25,0),.017,"iron")
	cube(rail+Vector3(-.35,2.066,0),Vector3(.16,.33,.06),"stain")
	pipe(rail+Vector3(-.35,1.906,0),rail+Vector3(-.29,1.05,.17*k),.007,"black")

func reactor_decor():
	for x in [41.,47.,54.,61.,65.]:
		cube(Vector3(x,10.38,-8.84),Vector3(.51,1.51,24.21),"steel")
		for z in [-17.,-3.]:
			var p=Vector3(x,6.11,z)
			for k in [-1,1]:pipe(p+Vector3(k*1.14,0,0),p+Vector3(k*1.14,4.9,0),.035,"lead")
			cube(p,Vector3(2.84,.22,.52),"iron")
			cube(p-Vector3.UP*.15,Vector3(2.72,.064,.39),"amber" if z<-4 else "frost")
			d.bulb(p-Vector3.UP*.76,AMBER if z<-4 else BLUE,3.8,10.)
	for x in [43.2,63.4]:
		for z in [-14.,-1.6]:
			var q=Vector3(x,0,z)
			wall(q+Vector3.UP*5.6,Vector3(1.37,11.2,1.42),"wall")
			cube(q+Vector3.UP*1.14,Vector3(1.42,2.28,1.47),"sienna")
			for s in [-1,1]:
				sign_at(q+Vector3(0,3.12,.728*s),"04",.84,PALE,0. if s==1 else PI)
				prop("korean_fire_extinguisher_01",q+Vector3(s*.87,.64,0),.96,s*PI/2)
	for j in 5:
		for z in [-19.96,2.28]:
			var p=Vector3(38.33,.75+j*.58,z)
			pipe(p,p+Vector3.RIGHT*28.5,.255,"pipe" if j%2 else "iron")
			for i in 12:pipe(p+Vector3.RIGHT*(i*2.52),p+Vector3.RIGHT*(i*2.52+.148),.302,"lead")
	for z in [-19.96,2.28]:
		obstacle(Vector3(52.62,1.63,z),Vector3(28.55,3.26,.59))
		cube(Vector3(52.62,4.25,z),Vector3(28.61,.3,2.11),"steel")
		for i in 16:
			var p=Vector3(38.41+i*1.85,4.36,z-signf(z)*1.02)
			pipe(p,p+Vector3.UP*1.14,.033,"yellow")
			for h in [.56,1.14]:pipe(p+Vector3.UP*h,p+Vector3(1.85,h,0),.028,"yellow")
		cyr(Vector3(52.51,7.23,z), "РЕАКТОР     04" if z<0 else "АВАРІЙНА  ЗОНА",1.82,PALE,0 if z<0 else PI)
	# Decommissioned pressure vessel with pipe manifold and a grated safety rail.
	var center=Vector3(51.3,0,-8.6)
	obstacle(center+Vector3.UP*1.38,Vector3(6.6,2.76,6.6))
	pipe(center,center+Vector3.UP*2.27,3.284,"lead")
	pipe(center+Vector3.UP*2.26,center+Vector3.UP*2.45,3.36,"iron")
	pipe(center+Vector3.UP*2.45,center+Vector3.UP*2.67,3.16,"faded")
	pipe(center+Vector3.UP*2.67,center+Vector3.UP*2.716,3.,"haz")
	for i in 24:
		var az=i*PI/12.
		var v=Vector3.RIGHT.rotated(Vector3.UP,az)
		var u=Vector3.RIGHT.rotated(Vector3.UP,az+PI/12.)
		var p=center+v*3.23
		var q=center+u*3.23
		pipe(p+Vector3.UP*2.34,p+Vector3.UP*3.77,.029,"yellow")
		for h in [3.27,3.77]:pipe(p+Vector3.UP*h,q+Vector3.UP*h,.029,"yellow")
		pipe(p+Vector3.UP*.35,q+Vector3.UP*.35,.063,"haz")
		var loc=center+v*2.1
		pipe(loc+Vector3.UP*2.62,loc+Vector3.UP*4.68,.161,"steel")
		pipe(loc+Vector3.UP*4.64,loc+Vector3.UP*4.83,.191,"lead")
		if i%2==0:
			pipe(loc+Vector3.UP*4.8,center+v*.74+Vector3.UP*8.01,.108,"iron")
	for i in 4:
		var v=Vector3.RIGHT.rotated(Vector3.UP,PI*.5*i)
		d.bulb(center+v*3.88+Vector3.UP*.78,LIME,1.51,3.96)
	for k in 6:
		var p=Vector3(66.38,0,-13.7+1.83*k)
		prop("power_box_01",p,Vector3(1.73,2.19,.84),-PI/2)
		cube(p+Vector3(-.41,2.24,0),Vector3(.18,.11,1.55),"haz" if k%2 else "hot")
	obstacle(Vector3(66.38,1.09,-9.12),Vector3(.93,2.18,11.02))
	for x in [44.,58.41]:
		markings(Vector3(x,.015,-19.),Vector3(x,.015,1.54),.137,"yellow",1.76)
	for i in 24:
		cube(Vector3(38.4+i*.44,.02,-4.26),Vector3(.18,.022,.49),"yellow",Vector3(0,.52,0))
	barricade(Vector3(56.73,0,-16.2))
	barricade(Vector3(60.82,0,-6.61))
	for x in [55.6,57.4,59.22]:
		var p=Vector3(x,0,-.8)
		prop("barrel_03",p,1.219,.17)
		cube(p+Vector3.UP*1.245,Vector3(.39,.052,.39),"haz")
		obstacle(p+Vector3.UP*.59,Vector3(.91,1.18,.91))
	var vapour=FogVolume.new()
	vapour.size=Vector3(24.,1.21,18.)
	vapour.material=FogMaterial.new()
	vapour.material.albedo=Color("cadc77")
	vapour.material.density=.19
	vapour.material.edge_fade=1.86
	vapour.material.height_falloff=1.52
	vapour.position=center+Vector3.UP*.25
	d.add_child(vapour)
	for x in [37.53,39.12]:
		for z in [-9.2,-2.8]:
			var p=Vector3(x,2.41,z)
			cube(p,Vector3(.117,1.78,1.48),"yellow")
			var facing=-1 if x<38.0 else 1
			var axis=Vector3.RIGHT*facing
			pipe(p+axis*.067,p+axis*.086,.109,"black")
			for j in range(3):
				var az=PI*2.*j/3.
				for m in 8:
					var v=Vector3.UP.rotated(axis,az-.43+.119*m)
					pipe(p+axis*.079+v*.23,p+axis*.079+v*.524,.06,"black")
			sign_at(p+axis*.086-Vector3.UP*.67,"RADIAZIONI",.193,DARK,facing*PI*.5)

func fallout(t,round_no):
	var dust=smoothstep(.22,.96,.5-.5*cos(t*.036))
	air.fog_density=.009+.0056*dust+.00042*minf(10.,round_no)
	air.volumetric_fog_density=.009+dust*.005
	sky_light.light_energy=1.42-.57*dust-.16*sin(t*.022)
	sky_light.rotation.y=-.63+.32*sin(t*.012)
	sky_light.light_color=Color("fce0ac").lerp(Color("b9cadc"),dust)
func rupture(p):
	# A broken boarded window at exterior walls. Interior breaches are torn maintenance hatches.
	var z=p.z
	var x=p.x
	var wall_x=0.
	if absf(x)>=11 and absf(x)<=12:
		wall_x=sign(x)*14.9
		if z in [17.,18.,-5.,6.]:wall_x=sign(x)*12.95
		if z in [-12.,4.]:wall_x=sign(x)*13.72
	elif x==-34:wall_x=-36.8
	elif x==64:wall_x=66.77
	if wall_x!=0.:
		var frame=Vector3(wall_x,0,z)
		var side=sign(x)
		var inside=Vector3.LEFT*side
		broken_windows[p]=inside*(absf(wall_x-x)-.25)
		cube(frame+Vector3.UP*1.35,Vector3(.09,2.52,1.87),"void")
		for j in [-1,1]:
			cube(frame+Vector3(0,1.37,j*.985),Vector3(.25,2.66,.141),"grit")
			for k in 6:
				cube(frame+Vector3(-side*.076,.27+.38*k,j*.88),Vector3(.2,.33,.23+rng.randf_range(-.12,.28)),"wall",Vector3(.13*j,.03,.02))
		cube(frame+Vector3.UP*2.7,Vector3(.23,.18,2.14),"roof")
		for k in 3:
			cube(frame+Vector3(-side*.18,2.24-.24*k,(-1 if k==1 else 1)*.52),Vector3(.072,.129,1.21),"brown",Vector3(.41-.53*k,0,0))
		for k in 4:
			cube(frame+Vector3(-side*.11,.26,k*.37-.54),Vector3(.08,.47,.026),"sienna",Vector3(.52*k,0,0))
		cube(frame+Vector3(-side*.14,2.76,0),Vector3(.075,.067,.39),"hot")
		for k in 12:
			cube(frame+Vector3(-side*rng.randf_range(.15,1.3),.043,rng.randf_range(-.91,.91)),Vector3(.17,.12,.15),"grit",Vector3(.2,k,.13))
	else:
		cube(p+Vector3.UP*.021,Vector3(1.48,.017,1.27),"void")
		for j in [-1,1]:
			cube(p+Vector3(.76*j,.044,0),Vector3(.062,.092,1.41),"iron")
			cube(p+Vector3(0,.044,.66*j),Vector3(1.56,.092,.057),"roof")
			for k in 7:cube(p+Vector3(k*.205-.61,.092,.66*j),Vector3(.103,.015,.062),"yellow",Vector3(0,.28,0))
			for k in 5:
				var a=p+Vector3(k*.283-.53,.07,j*.66)
				pipe(a,a+Vector3(rng.randf_range(-.14,.14),rng.randf_range(.02,.17),-j*rng.randf_range(.08,.29)),.018,"tarnish")
			cube(p+Vector3(j*.67,.061,0),Vector3(.035,.035,.94),"hot")
			var line=p+Vector3(j*.783,.022,.21*j)
			for k in 5:
				var next=line+Vector3(j*rng.randf_range(.09,.28),0.,rng.randf_range(-.19,.25))
				pipe(line,next,.022-k*.003,"void")
				line=next


