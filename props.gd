extends RefCounted
const ITEMS=["medical_box","medical_box","long_life_food","ammo_box","small_lpg_tank","metal_toolbox","utility_box_02","circuit_board","medical_box"]
static func make(parent,id,p,dim,angle=0.,exact=false):
	var path="res://assets/props/"+id+"/"+id+".gltf"
	if not ResourceLoader.exists(path):
		push_error("Missing mesh "+id)
		return null
	var pivot=Node3D.new()
	parent.add_child(pivot)
	var obj=load(path).instantiate()
	pivot.add_child(obj)
	var bounds=AABB()
	var first=true
	for n in obj.find_children("*","MeshInstance3D",true,false):
		var b=pivot.global_transform.affine_inverse()*n.global_transform*n.get_aabb()
		bounds=b if first else bounds.merge(b)
		first=false
	if first:return pivot
	var sz=bounds.size
	obj.position-=bounds.get_center()-Vector3.UP*sz.y*.5
	if exact:
		if sz.z>sz.x:
			obj.rotate_y(PI/2)
			obj.position=obj.position.rotated(Vector3.UP,PI/2)
			sz=Vector3(sz.z,sz.y,sz.x)
		pivot.scale=dim/sz
	else:pivot.scale=Vector3.ONE*dim/maxf(sz.x,maxf(sz.y,sz.z))
	pivot.rotation.y=angle
	pivot.position=p
	return pivot
