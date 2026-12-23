import bpy,math,random
from pathlib import Path
from mathutils import Vector
src=Path(__file__).parent
bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
def mat(name,c,m=.4,r=.43):
 a=bpy.data.materials.new(name);a.diffuse_color=(*c,1);a.use_nodes=True;p=a.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=m;p.inputs['Roughness'].default_value=r;return a
blk=mat("Oxide",(.021,.025,.028),.64);steel=mat("Worn",(.093,.099,.098),.8,.26);g=mat('Housing',(.084,.083,.073),.44)
rub=mat("Seal",(.009,.011,.014),.09,.74);glove=mat("Glove",(.078,.07,.052),.08,.77);cloth=mat("Sleeve",(.034,.047,.044),0,.87)
tan=mat("Sand",(.206,.169,.103),.27);mark=mat("Warning",(.82,.37,.075),.17)
parts=[]
def finish(m,b=0):
 o=bpy.context.object;o.data.materials.append(m);bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
 if b:
  mod=o.modifiers.new('Edges','BEVEL');mod.width=b;mod.segments=3;bpy.ops.object.modifier_apply(modifier=mod.name)
  mod=o.modifiers.new('Normals','WEIGHTED_NORMAL');bpy.ops.object.modifier_apply(modifier=mod.name)
 parts.append(o)
def box(x,y,z,w,h,d,m,b=.001,r=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=(r,0,0));bpy.context.object.scale=(w,h,d);finish(m,b)
def tube(a,b,r,m,r2=None):
 a,b=Vector(a),Vector(b);v=b-a;bpy.ops.mesh.primitive_cone_add(vertices=24,radius1=r,radius2=r2 or r,depth=v.length,location=(a+b)*.5)
 bpy.context.object.rotation_euler=v.to_track_quat("Z","Y").to_euler();finish(m,.00075)
def orb(x,y,z,w,h,d,m):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=1,location=(x,y,z));bpy.context.object.scale=(w,h,d)
 for f in bpy.context.object.data.polygons:f.use_smooth=True
 finish(m)
def merge(name):
 bpy.ops.object.select_all(action='DESELECT')
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.join();parts[0].name=name;parts.clear()
# forward +Y, red dot axis .097 above bore
box(0,0,0,.068,.36,.081,g,.008)
box(0,.026,-.036,.061,.215,.066,blk,.004)
box(0,-.106,-.09,.046,.069,.154,rub,.007,-.28)
tube((0,-.153,0),(0,-.39,0),.031,blk)
box(0,-.29,-.027,.073,.178,.112,blk,.016)
box(0,.255,.002,.062,.202,.066,blk,.009)
for i in range(32):box(0,-.142+i*.0154,.044,.032,.01,.009,steel,.0013)
for j in [-1,1]:
 for i in range(10):
  box(j*.031,.154+i*.02,.004,.004,.014,.013,rub,.002)
  box(j*.032,.154+i*.02,-.018,.004,.014,.008,g)
 for i in [-.136,-.056,.082,.135]:
  tube((j*.032,i,.009),(j*.037,i,.009),.007,steel);tube((j*.037,i,.009),(j*.038,i,.009),.003,rub)
box(-.035,.029,.009,.006,.097,.022,rub)
box(-.04,-.011,.008,.01,.018,.026,steel)
box(0,-.058,.056,.063,.078,.018,blk,.003)
box(0,-.057,.067,.077,.061,.012,tan,.002)
for s in [-1,1]:
 box(.033*s,-.053,.096,.008,.052,.061,blk,.003)
 box(.038*s,-.053,.096,.004,.035,.038,g,.001)
 tube((s*.036,-.052,.096),(s*.047,-.052,.096),.012,steel)
 for h in range(3):box(s*.033,-.079,.077+h*.006,.004,.002,.002,mark)
box(0,-.053,.126,.069,.052,.008,blk,.003)
box(0,-.051,.131,.034,.028,.004,g)
for x in [-.02,.02]:tube((x,-.097,.058),(x,-.09,.058),.005,steel)
tube((0,.348,0),(0,.445,0),.016,steel)
tube((0,.412,0),(0,.516,0),.028,blk)
for i in range(5):tube((0,.42+i*.016,0),(0,.425+i*.016,0),.029,g)
tube((-.044,.211,0),(-.044,.374,0),.018,blk)
tube((-.044,.337,0),(-.044,.392,0),.023,g)
for i in range(8):box(-.035,-.112+i*.004,.02,.0015,.002,.01 if i%2 else .006,tan)
tube((.28,-.35,-.28),(.032,-.122,-.126),.079,cloth,.05)
orb(.02,-.107,-.105,.056,.063,.059,glove)
merge('Receiver')
box(0,.084,-.127,.048,.077,.153,blk,.006,.097)
for i in range(4):box(-.025,.057+i*.017,-.134,.003,.009,.123,steel,.002,.097)
box(0,.091,-.194,.052,.085,.019,tan,.002,.097)
merge("Magazine")
tube((-.41,-.245,-.34),(-.078,.167,-.085),.085,cloth,.049)
for i in range(6):
 t=i*.015
 orb(-.08-t*.83,.156-t,-.087-t*.63,.066,.059,.055,cloth if i!=1 else rub)
orb(-.046,.202,-.054,.059,.068,.052,glove)
orb(-.061,.234,-.025,.025,.051,.021,glove)
for i in range(4):
 y=.192+i*.024
 tube((-.026,y,-.066),(.035,y,-.04),.014,glove)
 tube((.035,y,-.04),(.036,y,-.008),.013,rub)
 orb(-.084,y,-.046,.012,.013,.017,rub)
merge("Support")
bpy.ops.wm.save_as_mainfile(filepath=str(src/'carbine.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(src.parent/'game/assets/carbine.glb'),export_format='GLB',export_animations=False)
