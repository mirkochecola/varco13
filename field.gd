extends Node3D
var g
var guns=[]
var displays=[]
var lid
var obscene
var preview
var throws=[]
var marks=[]
var cases=[]
var drops=[]
var gamble_timer=0.
const PERKS=["CORAZZA","RAPIDITÀ","IMPULSO","RIGENERAZIONE"]
const INK=[Color("ff6552"),Color("f7c04e"),Color("73d6ff"),Color("8ee690")]
const EXTRA=[Vector3(61,0,4.35),Vector3(-7.3,0,-7.42),Vector3(-7.3,0,-7.42),Vector3(22,0,-7),Vector3(54,0,18),Vector3(62,0,-3)]
const EXTRA_NAMES=["RIGENERAZIONE","GRANATA","STORDENTE","M4A1","AUG","M249"]
const PRICES=[950,160,130,1100,1450,1900]
var materials={}
func mat(c,glow=false):
	var k=str(c)+str(glow)
	if materials.has(k):return materials[k]
	var m=StandardMaterial3D.new()
	m.albedo_color=c
	m.metallic=.48
	m.roughness=.38
	if glow:
		m.emission_enabled=true
		m.emission=c
		m.emission_energy_multiplier=1.48
	materials[k]=m
	return m
func shape(parent,pos,dim,c,kind=0,glow=false):
	var mesh=MeshInstance3D.new()
	if kind==0:
		mesh.mesh=BoxMesh.new()
		mesh.mesh.size=dim
	elif kind==1:
		mesh.mesh=CylinderMesh.new()
		mesh.mesh.height=dim.y
		mesh.mesh.top_radius=dim.x
		mesh.mesh.bottom_radius=dim.z
	else:
		mesh.mesh=SphereMesh.new()
		mesh.scale=dim
	mesh.material_override=mat(c,glow)
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	mesh.position=pos
	return mesh
func led(a,b,c):
	var node=shape(self,(a+b)*.5,Vector3(.048,a.distance_to(b),.036),c,0,true)
	node.rotation.z=atan2(a.x-b.x,b.y-a.y)
func init(game):
	g=game
	var m=g.map
	var dark=Color("222626")
	for pair in 2:
		var pos=m.STOCK[11+pair*2]
		m.block(pos+Vector3.UP*1.18,Vector3(1.63,2.36,.71),"enamel" if pair else "steel",true)
		shape(self,pos+Vector3(0,1.41,.379),Vector3(1.53,1.7,.117),dark)
		shape(self,pos+Vector3(0,2.39,0),Vector3(1.72,.078,.83),dark)
		shape(self,pos+Vector3(0,.307,.36),Vector3(1.2,.22,.059),Color("10191a"))
		for slot in 2:
			var i=pair*2+slot
			var col=INK[i]
			var face=pos+Vector3(-.368+.736*slot,0,.458)
			shape(self,face+Vector3(0,.89,0),Vector3(.644,.54,.046),col.darkened(.78))
			shape(self,face+Vector3(0,2.153,0),Vector3(.68,.038,.058),col,0,true)
			var center=face+Vector3(0,1.796,.047)
			shape(self,center,Vector3(.269,.062,.269),col,1,true).rotation.x=PI/2
			shape(self,center+Vector3(0,0,.021),Vector3(.25,.054,.25),dark,1).rotation.x=PI/2
			center.z+=.065
			var paths=[[[ -8,-7,8,-7,7,3,0,10,-7,3,-8,-7],[0,-3,0,5]], [[-8,-7,-2,0,-8,7],[1,-7,7,0,1,7]],[[4,-10,-6,1,1,1,-4,10,7,-2,0,-2,4,-10]],[[-9,0,9,0],[0,-9,0,9]]][i]
			for line in paths:
				for k in range(0,line.size()-2,2):
					led(center+Vector3(line[k],-line[k+1],0)*.018,center+Vector3(line[k+2],-line[k+3],0)*.018,col)
			for j in 2:
				var txt=PERKS[i] if j==0 else str(g.price([11,12,13,17][i]))+" PT"
				var sign=m.label(face+Vector3(0,1.422-j*.15,.021),txt,.102 if i==3 else .129,col)
				sign.shaded=false
				displays.append(sign)
				var start=face+Vector3((j-.5)*.216,.89,.075)
				shape(self,start,Vector3(.067,.277,.067),col,1,true)
				shape(self,start+Vector3.UP*.147,Vector3(.071,.061,.071),dark,1)
			m.bulb(face+Vector3(0,1.56,.54),col,.29,2.1)
	for i in [0,2,3,4]:
		var p=EXTRA[i+1]
		m.block(p+Vector3.UP*1.5,Vector3(2.07,1.22,.21),"iron",true)
		var txt="FRAG    160        /        STUN    130" if i==0 else EXTRA_NAMES[i+1]+"   /   "+str(PRICES[i+1])
		var l=m.label(p+Vector3(0,1.92,.133),txt,.155,Color("ffdc91"))
		displays.append(l)
		l.shaded=false
		if i<2:
			for j in 4:
				var n=grenade_mesh(0 if j<2 else 1)
				n.position=p+Vector3((j-1.5)*.323,1.41,.2)
				n.scale=Vector3.ONE*2.15
		else:
			var item=g.display_gun(self,[0,4,5][i-2])
			item.position=p+Vector3(0,1.4,.21)
			item.rotation.y=1.57
			item.scale=Vector3.ONE*1.56
		m.bulb(p+Vector3(0,1.26,.75),Color("ffecb9"),1.4,2.75)
	for i in 6:
		var p=m.STOCK[14+i] if i<3 else EXTRA[i]
		var side=-1 if i<3 else 1
		for s in [-1,1]:
			shape(self,p+Vector3(0,1.51+.586*s,.137*side),Vector3(2.12,.023,.018),Color("eae1a7"),0,true)
			for k in 3:shape(self,p+Vector3(s*.94,1.26+.2*k,.141*side),Vector3(.044,.109,.032),Color("d8a644"),0,true).rotation.z=.44
	lid=Node3D.new()
	m.case_model.add_child(lid)
	lid.position=Vector3(0,1,-.44)
	shape(lid,Vector3(0,.065,.445),Vector3(1.934,.138,.965),dark)
	shape(lid,Vector3(0,.059,.931),Vector3(1.81,.036,.022),Color("ffab48"),0,true)
	obscene=Node3D.new()
	m.case_model.add_child(obscene)
	obscene.position=Vector3(0,1.4,0)
	var amber=Color("ff762b")
	shape(obscene,Vector3.ZERO,Vector3(.5,.4,.18),amber,0,true)
	for j in 4:shape(obscene,Vector3(-.18+j*.12,.21+(.237 if j==2 else 0.),0),Vector3(.057,.69 if j==2 else .173,.058),amber,1,true)
	shape(obscene,Vector3(.242,.02,.08),Vector3(.066,.28,.066),amber,1,true).rotation.z=-.49
	obscene.hide()
	for i in 6:
		var n=g.display_gun(m.case_model,i)
		n.position.y=1.52
		n.hide()
		guns.append(n)
func grenade_mesh(id):
	var n=Node3D.new()
	add_child(n)
	shape(n,Vector3.ZERO,Vector3(.048,.132,.048),Color("656744") if id==0 else Color("31373f"),1)
	shape(n,Vector3.UP*.08,Vector3(.023,.037,.021),Color("222223"),1)
	shape(n,Vector3.UP*.032,Vector3(.049,.021,.049),Color("ce4134") if id==0 else Color("87d9ed"),1)
	shape(n,Vector3(.044,.053,0),Vector3(.02,.132,.022),Color("898985")).rotation.z=.29
	return n
func toss(p,id):
	var n=grenade_mesh(id)
	n.position=p.cam.position-p.cam.global_basis.z*.21
	throws.append({"source":p,"node":n,"kind":id,"vel":-p.cam.global_basis.z*14.+Vector3.UP*2.65+p.velocity*.54,"ttl":1.95 if id==0 else 1.26})
func boom(b):
	var at=b.node.position
	var flash=b.kind==1
	g.audio("ring" if flash else "blast",1.,-4,at)
	g.voices.tell(b.source,"blast")
	g.spray(at,Color("efab4a"),38)
	var l=g.map.bulb(at,Color.WHITE if flash else Color("ff953a"),28.,9.2)
	create_tween().tween_property(l,"light_energy",0.,.26).finished.connect(l.queue_free)
	for e in g.mobs:
		if e.fallen:continue
		var d=e.position.distance_to(at)
		if d>(10 if flash else 7) or not g.trace(at,e.position+Vector3.UP,1).is_empty():continue
		if flash:e.stun(4.)
		else:e.hurt(b.source,roundi(440.*(1.-d/8.)),false,e.position+Vector3.UP*.5,true)
	for p in g.players:
		var d=p.cam.position.distance_to(at)
		if d>10 or not g.trace(at,p.cam.position,1).is_empty():continue
		if flash:p.stunned=maxf(p.stunned,3.8-.28*d)
		elif p==b.source and d<4.:p.wound(roundi(50.*(1.-d/4.)))
	b.node.queue_free()
func reset():
	for b in throws:b.node.queue_free()
	throws.clear()
	for k in marks:
		if is_instance_valid(k):k.queue_free()
	marks.clear()
	for obj in guns:obj.hide()
	lid.rotation.x=0.
	obscene.hide()
	g.map.case_model.scale=Vector3.ONE
func update_box():
	var u=1.-clampf(g.box_lock/3.35,0,1)
	var fail=g.roulette.id<0
	lid.rotation.x=1.38*smoothstep(0,.135,u)*(1.-smoothstep(.77,.90,u))
	for i in guns.size():
		guns[i].visible=u>.084 and u<.819 and i==(int(u*24.)%6 if u<.546 else g.roulette.id)
		guns[i].rotation.y=PI/2+.63*sin(u*13.)
		guns[i].position.y=1.37+.36*sin(u*PI)
	obscene.visible=fail and u>.55 and u<.79
	obscene.rotation.y=sin(u*22.)*.61
	if g.roulette.turns!=int(u*20.) and u<.57:
		g.roulette.turns=int(u*20.)
		g.audio("roll",.71+u*.88,-13,g.map.case_model.position)
	if fail and u>.85:g.map.case_model.scale=Vector3.ONE*maxf(.013,1.-smoothstep(.86,1.,u))
	if u>=1.:
		if fail:
			g.case_pos=(g.case_pos+1)%g.map.CASES.size()
			g.map.move_case(g.case_pos)
			g.map.case_model.scale=Vector3.ONE
			g.broadcast("MALUS   /   −350 PT   /   CASSA SPOSTATA")
			g.voices.tell(g.roulette.actor,"bad")
			g.audio("alarm",1.3,-11)
		else:
			g.roulette.actor.equip(g.roulette.id)
			g.audio("power",1.24,-7)
		g.roulette={}
func update(dt):
	if not g.roulette.is_empty():update_box()
	for b in throws.duplicate():
		var n=b.node
		b.vel+=Vector3.DOWN*9.81*dt
		var dest=n.position+b.vel*dt
		var hit=g.trace(n.position,dest,1)
		if hit.is_empty():n.position=dest
		else:
			n.position=hit.position+hit.normal*.035
			if b.vel.length()>1.6:g.audio("metal",1.34,-13,n.position)
			b.vel=b.vel.bounce(hit.normal)*.48
		n.rotate_x(dt*b.vel.length())
		b.ttl-=dt
		if b.ttl<=0:
			boom(b)
			throws.erase(b)
func impact(shot):
	if marks.size()>52:marks.pop_front().queue_free()
	var n=shape(self,shot.position+shot.normal*.005,Vector3(.032,.009,.032),Color("120f0e"),1)
	n.quaternion=Quaternion(Vector3.UP,shot.normal)
	marks.append(n)
	g.spray(shot.position,Color("ffc86a"),4)
func casing(p):
	if p.gun==2:return
	var n=shape(self,p.cam.global_position+p.cam.global_basis*Vector3(.104,-.12,-.37),Vector3(.006,.033,.006),Color("c6974f"),1)
	var dir=p.cam.global_basis.x
	var target=n.position+dir*randf_range(.62,1.32)
	var ray=g.trace(target,target+Vector3.DOWN*3,1)
	var h=ray.position.y if not ray.is_empty() else 0.
	var tween=n.create_tween()
	tween.tween_property(n,"position",n.position+dir*.36+Vector3.UP*.12,.098)
	tween.tween_property(n,"position",Vector3(target.x,h+.019,target.z),.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(2.2)
	tween.tween_callback(n.queue_free)
	n.create_tween().tween_property(n,"rotation:z",PI*4.5,.51)

