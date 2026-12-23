extends RefCounted
const COLORS=[Color("91a883"),Color("769cac"),Color("c49f63"),Color("8891b3")]
const FLAGS=[["e1e6df","184b9b","9b3024"],["af2020","af2020","af2020"],["191919","e0d9b8","16573a"],["143869","eee8cf","ac3221"]]
static func detail(node,pos,size,ink,kind=0,tilt=Vector3.ZERO):
	var piece=MeshInstance3D.new()
	if kind==0:
		piece.mesh=BoxMesh.new()
		piece.mesh.size=size
	elif kind==1:
		piece.mesh=SphereMesh.new()
		piece.mesh.radial_segments=24
		piece.mesh.rings=12
		piece.scale=size
	else:
		piece.mesh=CylinderMesh.new()
		piece.mesh.top_radius=size.x
		piece.mesh.bottom_radius=size.z
		piece.mesh.height=size.y
		piece.mesh.radial_segments=16
	var mat=StandardMaterial3D.new()
	mat.albedo_color=ink
	mat.roughness=.65
	mat.metallic=.23
	piece.material_override=mat
	node.add_child(piece)
	piece.position=pos
	piece.rotation=tilt
	return piece
static func attach(rig,key):
	var socket=BoneAttachment3D.new()
	rig.add_child(socket)
	socket.bone_name=key
	var base=Node3D.new()
	socket.add_child(base)
	base.transform=rig.get_bone_global_rest(rig.find_bone(key)).affine_inverse()
	return base
static func dress(avatar,skin,layer):
	var rig=avatar.find_children("*","Skeleton3D",true,false)[0]
	var uniform=ShaderMaterial.new()
	uniform.shader=preload("res://uniform.gdshader")
	var tone=COLORS[skin]
	uniform.set_shader_parameter("dye",tone.darkened(.29))
	var black=Color("202524")
	var accent=[Color("61724d"),Color("414a52"),Color("977441"),Color("283447")][skin]
	for o in avatar.find_children("*","MeshInstance3D",true,false):
		for k in o.mesh.get_surface_count():
			var m=o.mesh.surface_get_material(k)
			if m.resource_name=="Suit":o.set_surface_override_material(k,uniform)
			elif m.resource_name in ["Insignia","Glass","Harness"]:
				m=m.duplicate()
				if m.resource_name=="Glass":
					m.albedo_color=[Color("9e642c"),Color("135561"),Color("4e3318"),Color("323b55")][skin]
					m.roughness=.095
					m.metallic=.56
				else:m.albedo_color=accent.darkened(.32)
				o.set_surface_override_material(k,m)
	var head=attach(rig,"Head")
	var chest=attach(rig,"Spine")
	for i in 3:
		var pos=Vector3(-.052,1.373-i*.014,-.178)
		var size=Vector3(.073,.014,.006)
		if skin==3:size=Vector3(.024,.043,.005);pos=Vector3(-.075+.024*i,1.358,-.178)
		detail(chest,pos,size,Color(FLAGS[skin][i]))
	if skin==1:detail(chest,Vector3(-.072,1.366,-.182),Vector3(.012,.012,.002),Color("eac556"),0,Vector3(0,0,.8))
	if skin==2:detail(chest,Vector3(-.081,1.359,-.182),Vector3(.02,.02,.002),Color("b02c14"),0,Vector3(0,0,.78))
	for side in [-1,1]:
		var s=float(side)
		for j in 3:detail(head,Vector3(.142*s,1.756,-.046+j*.04),Vector3(.039,.039,.037),black)
		detail(head,Vector3(.133*s,1.694,.015),Vector3(.1,.149,.124),accent.darkened(.28),1)
		detail(head,Vector3(.149*s,1.695,.016),Vector3(.092,.119,.113),black,1)
		detail(head,Vector3(.103*s,1.573,-.18),Vector3(.044,.045,.047),black,2,Vector3(PI/2,-.41*s,0))
		for j in 4:detail(head,Vector3(.115*s,1.586-j*.009,-.205),Vector3(.048,.003,.012),Color("606458"),0,Vector3(0,-.41*s,0))
		if skin==0:
			detail(head,Vector3(.082*s,1.779,-.106),Vector3(.168,.041,.04),black,0,Vector3(.04,-.56*s,.09*s))
			detail(head,Vector3(.146*s,1.603,-.027),Vector3(.035,.099,.149),accent,0,Vector3(.195,0,0))
		elif skin==1:
			detail(head,Vector3(.043*s,1.81,-.164),Vector3(.034,.12,.038),black,2,Vector3(1.11,0,0))
			detail(head,Vector3(.043*s,1.839,-.221),Vector3(.029,.011,.029),Color("377788"),2,Vector3(1.11,0,0))
		elif skin==3:
			detail(head,Vector3(.15*s,1.756,-.058),Vector3(.024,.155,.026),black,2,Vector3(PI/2,0,0))
			for j in 3:detail(head,Vector3(.15*s,1.756,-.082+j*.027),Vector3(.027,.009,.027),Color("68727f"),2,Vector3(PI/2,0,0))
	if skin==2:
		for j in 8:detail(head,Vector3(0,1.48+j*.013,-.009),Vector3(.323-j*.011,.099,.346-j*.011),accent.darkened(.04*(j%3)),1,Vector3(.11,0,.16*sin(j)))
		for j in 5:detail(head,Vector3(.123,1.481+j*.027,.059),Vector3(.067,.321,.121),accent.darkened(j%2*.13),1,Vector3(-.29,0,.07))
	elif skin==3:
		detail(head,Vector3(0,1.837,0),Vector3(.301,.124,.324),accent,1,Vector3(.02,.03,-.176))
	else:
		detail(head,Vector3(0,1.798,-.144),Vector3(.089,.043,.055),black)
		for j in 4:detail(head,Vector3(.027-.018*j,1.786,-.175),Vector3(.004,.045,.007),accent)
	for o in avatar.find_children("*","MeshInstance3D",true,false):o.layers=layer
	return uniform

