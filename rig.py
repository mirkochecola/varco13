bpy.ops.object.select_all(action="DESELECT")
for o in parts:o.select_set(True)
bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.join();bpy.context.object.name="Host skin"
bpy.context.scene.render.fps=30
rig.animation_data_create()
def clip(name,frames):
    act=bpy.data.actions.new(name);rig.animation_data.action=act
    for frame,pose in frames:
        for pb in rig.pose.bones:
            if pb.name=='Pelvis':
                pb.location.y=pose.get('rise',0);pb.keyframe_insert(data_path='location',frame=frame,group=pb.name)
            pb.rotation_mode='XYZ';pb.rotation_euler=pose.get(pb.name,(0,0,0));pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=pb.name)
    track=rig.animation_data.nla_tracks.new();track.name=name;strip=track.strips.new(name,1,act)
    rig.animation_data.action=None
