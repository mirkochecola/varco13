import bpy, math
from mathutils import Vector
from pathlib import Path
root=Path(__file__).parent.parent
female=dark=False
role="subject"
assets=root/"game"/"assets"
bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)

def mat(name,c,m=0,r=.86):
    a=bpy.data.materials.new(name);a.diffuse_color=(*c,1);a.use_nodes=True;p=a.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*c,1);p.inputs["Metallic"].default_value=m;p.inputs["Roughness"].default_value=r;return a
coat=mat("Suit",(.18,.19,.16));shirt=mat("Weathered linen",(.64,.53,.35));trousers=mat("Indigo trousers",(.052,.061,.061));boot=mat("Leather",(.019,.016,.015));skin=mat("Skin",(.21,.081,.043) if dark else (.21,.17,.14));hair=mat("Dark hair",(.075,.042,.026));iron=mat("Steel",(.46,.51,.49),.8,.29);brass=mat("Brass",(.52,.28,.055),.75,.39)
armdata=bpy.data.armatures.new("Host skeleton");rig=bpy.data.objects.new("SK_Host",armdata);bpy.context.collection.objects.link(rig);bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode="EDIT")
def bone(name,a,b,parent=None):
    eb=armdata.edit_bones.new(name);eb.head=a;eb.tail=b
    if parent:eb.parent=armdata.edit_bones[parent]
bone("Pelvis",(0,0,.82),(0,0,1.02))
bone("Spine",(0,0,1.02),(0,0,1.48),"Pelvis")
bone("Head",(0,0,1.48),(0,0,1.87),"Spine")
bone("Lip",(0,.151,1.604),(0,.151,1.634),"Head")
for s,n in [(-1,"L"),(1,"R")]:
    bone("Arm_"+n,(s*.215,0,1.43),(s*.308,0,1.12),"Spine")
    bone("Forearm_"+n,(s*.308,0,1.12),(s*.315,.03,.87),"Arm_"+n)
    bone("Thigh_"+n,(s*.112,0,.9),(s*.112,0,.50),"Pelvis")
    bone("Shin_"+n,(s*.112,0,.50),(s*.112,0,.1),"Thigh_"+n)
bpy.ops.object.mode_set(mode="OBJECT")

parts=[]
def bind(o,bn,m):
    o.data.materials.append(m)
    bpy.context.view_layer.objects.active=o;bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    group=o.vertex_groups.new(name=bn);group.add(list(range(len(o.data.vertices))),1.0,'REPLACE')
    mod=o.modifiers.new("Host skin","ARMATURE");mod.object=rig;o.parent=rig;parts.append(o);return o
def box(name,p,size,bn,m):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p);o=bpy.context.object;o.name=name;o.scale=size;return bind(o,bn,m)
def orb(name,p,scale,bn,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14,ring_count=9,radius=1,location=p);o=bpy.context.object;o.name=name;o.scale=scale
    for f in o.data.polygons:f.use_smooth=True
    return bind(o,bn,m)
def cylinder(name,a,b,r1,r2,bn,m):
    a,b=Vector(a),Vector(b);d=b-a;bpy.ops.mesh.primitive_cone_add(vertices=12,radius1=r1,radius2=r2,depth=d.length,location=(a+b)*.5)
    o=bpy.context.object;o.name=name;o.rotation_euler=d.to_track_quat("Z","Y").to_euler();
    for f in o.data.polygons:f.use_smooth=len(f.vertices)==4
    return bind(o,bn,m)

# Portions of the CC0 MPFB mesh. Only skin polygons above the collar.
import numpy as np
base=root/'studio'/'volti'
verts=[];uvs=[];faces=[];joints={}
for line in (base/'base.obj').read_text().splitlines():
 if line.startswith('v '):verts.append(list(map(float,line.split()[1:4])))
 elif line.startswith('vt '):uvs.append(list(map(float,line.split()[1:3])))
 elif line.startswith('g '):group=line.split()[1];joints[group]=[]
 elif line.startswith('f '):
  row=[tuple(int(s)-1 for s in n.split('/')[:2]) for n in line.split()[1:]]
  if group=='body':faces.append(row)
  elif group.startswith('joint-'):joints[group].extend(a for a,b in row)
v=np.array(verts)
sex='female' if female else 'male'
tone='african' if dark else 'caucasian'
for label,weight in [(tone+'-'+sex+'-young',.67 if role=='marinaio' else 1.),('caucasian-male-old',.33 if role=='marinaio' else 0)]:
 if not weight:continue
 for line in (base/(label+'.target')).read_text().splitlines():
  idx,*d=map(float,line.split());v[int(idx)]+=np.array(d)*weight
eye=v[joints['joint-l-eye']].mean(axis=0)
factor=.133 if not female else .132
def coord(t):return (t[0]*factor,(t[2]-eye[2])*factor+.088,(t[1]-eye[1])*factor+1.692)
valid=[row for row in faces if all(v[a][1]>eye[1]-1.56 and abs(v[a][0])<1.1 for a,b in row)]
lookup=sorted({a for row in valid for a,b in row})
remap={i:j for j,i in enumerate(lookup)}
mesh=bpy.data.meshes.new("Ritratto")
# Swapping the two vertical axes reverses winding.
mesh.from_pydata([coord(v[i]) for i in lookup],[],[[remap[a] for a,b in row[::-1]] for row in valid])
tex=mesh.uv_layers.new()
for poly,row in zip(mesh.polygons,valid):
 poly.use_smooth=True
 for idx,(a,b) in zip(poly.loop_indices,row[::-1]):tex.data[idx].uv=uvs[b]
obj=bpy.data.objects.new("Ritratto",mesh);bpy.context.collection.objects.link(obj)
skinface=mat('Weathered skin',(.65,.39,.2),0,.62)
node=skinface.node_tree.nodes.new('ShaderNodeTexImage')
name=('young_darkskinned_' if dark else ('middleage_lightskinned_' if True else 'young_lightskinned_'))+sex+'_diffuse.png'
node.image=bpy.data.images.load(str(base/name))
skinface.node_tree.links.new(node.outputs['Color'],skinface.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True);bind(obj,"Head",skinface)
jaw=obj.vertex_groups.new(name="Lip")
for k,idx in enumerate(lookup):
 x,y,z=coord(v[idx])
 if z<1.613 and y>.04 and abs(x)<.078:
  weight=min(1.,(1.613-z)*90.)*min(1.,(y-.04)*20.)
  jaw.add([k],weight,'REPLACE')
  obj.vertex_groups['Head'].add([k],1.-weight,'REPLACE')
sclera=mat('Eye ivory',(.8,.49,.25),0,.15)
iris=mat('Iris',(.8,.28,.05) if not dark else (.067,.026,.008),0,.15)
pupil=mat('Pupil',(.003,.002,.001),0,.1)
for sign in [-1,1]:
 x=eye[0]*factor*sign
 orb("Eye",(x,.088,1.692),(.020,.021,.020),"Head",sclera)
 orb("Iris",(x,.108,1.692),(.008,.0025,.008),"Head",iris)
 orb("Pupil",(x,.1105,1.692),(.0038,.001,.0038),"Head",pupil)
 orb("Catchlight",(x+.003,.111,1.696),(.0015,.001,.0015),"Head",shirt)
 
