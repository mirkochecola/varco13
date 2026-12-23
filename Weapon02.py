"""Blender 5.3. Varco 13. Cosmetic video game meshes, with no working internals."""
import bpy,bmesh,math,random,sys,struct,json
from math import sin,cos,tau,pi,sqrt
from mathutils import Vector as V, Euler, Matrix as M
from pathlib import Path
src=Path(__file__).parent
assets=src.parent/'game'/'assets'
def material(name,col,metal=0.,rough=.58,pic=None,light=0.):
 m=bpy.data.materials.new(name);m.use_nodes=True;m.diffuse_color=(*col,1)
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*col,1)
 p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if light:
  p.inputs['Emission Color'].default_value=(*col,1);p.inputs['Emission Strength'].default_value=light
 if pic:
  t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(src/('Weapon02'+pic+'.jpg')),check_existing=True)
  m.node_tree.links.new(t.outputs['Color'],p.inputs['Base Color'])
 return m
blk=material('Oxide',(.019,.024,.029),.58,.44)
gun=material('Blued',(.046,.054,.061),.65,.42)
steel=material('Scuffed',(.126,.143,.152),.8,.34)
polish=material('Edge',(.396,.409,.426),.78,.26)
brass=material('Bronze',(.38,.206,.063),.72,.35)
rub=material('Soft',(.011,.0135,.015),.03,.82)
grit=material('Burnished',(.095,.076,.064),.64,.52,'metal_plate_02')
sand=material('Sand',(.345,.237,.125),.24,.47)
olive=material('Olive',(.078,.09,.062),.13,.69)
mud=material('Coyote',(.175,.116,.057),.12,.68)
chalk=material('Enamel',(.727,.72,.624),0.,.78)
red=material('Witness',(.709,.076,.028),.02,.58)
yellow=material('Caution',(.822,.454,.047),.03,.55)
green=material('Tritium',(.49,1.,.51),.02,.3,None,1.3)
wood=material('Walnut',(.187,.072,.022),.05,.37,'lacquered_cherry_wood')
leather=material('Leather',(.087,.044,.014),.02,.76,'brown_leather')
glove=material('Knuckles',(.061,.053,.038),.08,.76)
cloth=material('Ripstop',(.041,.058,.065),0,.87,'denim_fabric_03')
thread=material('Hem',(.114,.112,.103),.01,.88)
bead=material('Mesh',(.013,.016,.018),.02,.75)
def begin():
 global vert,face,mats,slots,smooth
 vert=[];face=[];mats=[];slots=[];smooth=[]
def prim(pts,faces,m,b=0,s=False):
 off=len(vert)
 if m not in mats:mats.append(m)
 index=mats.index(m)
 if b:
  bm=bmesh.new()
  vs=[bm.verts.new(p) for p in pts]
  for row in faces:bm.faces.new([vs[i] for i in row])
  bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
  bmesh.ops.bevel(bm,geom=list(bm.edges),affect='EDGES',offset=b,segments=2,profile=.5,clamp_overlap=True)
  bm.verts.index_update()
  for v in bm.verts:vert.append(tuple(v.co*.001))
  for f in bm.faces:
   face.append(tuple(v.index+off for v in f.verts));slots.append(index);smooth.append(False)
  bm.free()
 else:
  vert.extend([tuple(V(p)*.001) for p in pts])
  face.extend([tuple(j+off for j in r) for r in faces]);slots.extend([index]*len(faces))
  smooth.extend([s and len(r)==4 for r in faces])
def end(name):
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(vert,[],face)
 obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
 for m in mats:mesh.materials.append(m)
 bm=bmesh.new()
 bm.from_mesh(mesh)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 bm.to_mesh(mesh);bm.free()
 tex=mesh.uv_layers.new()
 for f,i,s in zip(mesh.polygons,slots,smooth):
  f.material_index=i;f.use_smooth=s
  n=f.normal
  for k in f.loop_indices:
   x,y,z=mesh.vertices[mesh.loops[k].vertex_index].co
   u,vv=(y,z) if abs(n.x)>=max(abs(n.y),abs(n.z)) else ((x,z) if abs(n.y)>abs(n.z) else (y,x))
   tex.data[k].uv=(u*2.7+.3,vv*2.7+.4)
 mesh.update()
 begin()
 return obj
def sections(rows,m,b=0,s=False):
 n=len(rows[0]);f=[tuple(reversed(range(n))),tuple(range((len(rows)-1)*n,len(rows)*n))]
 for i in range(len(rows)-1):
  for j in range(n):
   a=i*n+j;l=i*n+(j+1)%n;f.append((a,l,l+n,a+n))
 prim([p for r in rows for p in r],f,m,b,s)
def slab(yz,width,m,b=0,x=0):
 sections([[(x+i*width*.5,y,z) for y,z in yz] for i in (-1,1)],m,b)
def box(x,y,z,w,h,d,m,b=0,r=(0,0,0)):
 rot=Euler(r).to_matrix()
 sections([[V((x,y,z))+rot@V((w*u*.5,h*v*.5,d*k*.5)) for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]] for k in (-1,1)],m,b)
def span(a,b,r,m,r2=None,n=16,bev=0,flat=False):
 a,b=V(a),V(b);rot=(b-a).to_track_quat('Z','Y').to_matrix()
 sections([[p+rot@V((rad*cos(tau*j/n),rad*sin(tau*j/n),0)) for j in range(n)] for p,rad in ((a,r),(b,r if r2 is None else r2))],m,bev,not flat)
def ball(p,size,m,rot=(0,0,0),n=14):
 mat=Euler(rot).to_matrix()
 sections([[V(p)+mat@V((size[0]*cos(a)*cos(tau*k/n),size[1]*cos(a)*sin(tau*k/n),size[2]*sin(a))) for k in range(n)] for a in [-1.567+i*3.134/9 for i in range(10)]],m,s=True)
def shaft(y1,y2,r,m,z=0,x=0,n=22):
 span((x,y1,z),(x,y2,z),r,m,n=n)
def ring(y1,y2,r,ri,m,z=97,x=0,n=32):
 pts=[];faces=[]
 for y,w in [(y1,r),(y2,r),(y2,ri),(y1,ri)]:
  pts.extend([(x+w*cos(tau*k/n),y,z+w*sin(tau*k/n)) for k in range(n)])
 for j in range(4):
  for k in range(n):
   faces.append((j*n+k,j*n+(k+1)%n,((j+1)%4)*n+(k+1)%n,((j+1)%4)*n+k))
 prim(pts,faces,m,s=False)
def bolt(x,y,z,r=4):
 s=1 if x>0 else -1
 span((x-s*2,y,z),(x+s*1.6,y,z),r,steel,n=12)
 span((x+s*1.5,y,z),(x+s*1.9,y,z),r*.57,blk,n=6)
def scratch(x,y,z,dy,dz,n=26):
 for i in range(n):
  l=random.uniform(.9,6)
  box(x,y+random.uniform(-dy,dy),z+random.uniform(-dz,dz),.14,l,random.uniform(.13,.5),steel,0,(random.uniform(-.45,.45),0,0))
def letter(label,x,y,z,size,m,rot=(pi/2,0,-pi/2)):
 curve=bpy.data.curves.new('Print','FONT');curve.body=label;curve.size=size*.001;curve.resolution_u=3;curve.align_x='CENTER';curve.align_y='CENTER'
 obj=bpy.data.objects.new('Print',curve);bpy.context.collection.objects.link(obj)
 dg=bpy.context.evaluated_depsgraph_get();o=obj.evaluated_get(dg);mesh=o.to_mesh()
 mat=Euler(rot).to_matrix()
 prim([V((x,y,z))+mat@v.co*1000 for v in mesh.vertices],[tuple(f.vertices) for f in mesh.polygons],m)
 o.to_mesh_clear();bpy.data.objects.remove(obj,do_unlink=True)
def seam(a,b,m=thread,n=11):
 a,b=V(a),V(b)
 for i in range(n):span(a.lerp(b,i/n),a.lerp(b,(i+.54)/n),.65,m,n=5)
def rolled(a,b,m,r=70):
 # Irregular textile folds, compressed near the glove, with ribbon seams and a cinched wrist.
 a,b=V(a),V(b);axis=(b-a).normalized()
 rot=axis.to_track_quat('Z','Y').to_matrix()
 def pt(t,angle,h):
  return a.lerp(b,t)+rot@V((h*cos(angle),h*sin(angle),0))
 rows=[]
 for t,rad in [(0,r+7),(.2,r),(.34,r-4),(.45,r-6),(.6,62),(.66,57),(.72,65),(.76,56),(.78,55),(.8,62),(.825,59),(.85,54),(.87,56),(.9,59),(.92,55),(.935,57),(.96,50),(1,47)]:
  row=[]
  for k in range(24):
   q=tau*k/24
   f=2.3*sin(q*5+t*9)+2*sin(t*21+q*7)+1.2*sin(q*11-t*13)+random.uniform(-.8,.8)
   row.append(pt(t,q,rad+f)+axis*(4.4*cos(q*2.+t*6)+2.*cos(t*3+q*3)))
  rows.append(row)
 sections(rows,m,s=True)
 span(a.lerp(b,.953),b+axis*11,51,glove,47,n=30)
 span(a.lerp(b,.957),b-axis*10,52,bead,n=30)
 span(b,b+axis*14,47,bead,44,n=28)
 span(b+axis*2,b+axis*5,47.9,thread,n=32)
 for i in range(30):
  q=tau*i/30
  span(pt(.97,q,51),pt(1.,q,47),.82,thread,n=5)
 for j in (0,1.65,3.8):
  for i in range(1,len(rows)-1):
   k=int(j*24/tau)
   span(rows[i][k],rows[i+1][k],1.7,glove,n=6)
def finger(points,r):
 for k in range(len(points)-1):
  p,q=V(points[k]),V(points[k+1]);v=(q-p).normalized()
  span(p,q,r,glove if k==0 else rub,r*.92,n=13)
  span(q-v*(r*.54),q-v*(r*.42),r*.99,bead,n=13)
  ball(q,(r*.96,r*.98,r*.97),glove if k==0 else rub,n=11)
  r*=.955
def support(y,z,r=32):
 rolled((-415,y-478,z-295),(-79,y-56,z-54),cloth,73)
 ball((-51,y,z-37),(42,66,34),glove,(.21,-.35,0))
 ball((-64,y-7,z-36),(31,51,39),leather,(0,.6,.18))
 finger([(-69,y-29,z-32),(-55,y-7,z-1),(-42,y+34,z+6),(-39,y+63,z+9)],14)
 ball((-75,y+7,z-7),(11,18,14),rub,(.35,.2,.3))
 for i in range(4):
  a=y+37-i*24;r0=12.4-i*.38
  finger([(-38,a,z-43),(-9,a+1,z-r-13),(r-3,a+2,z-r-7),(r+11,a+3,z-16),(r+10,a+4,z+1-i*2.1)],r0)
  ball((-62,a,z-59),(13,11,7),rub)
 # glove dorsal protection visible from shooter
 box(-86,y-28,z-38,10,40,47,glove,4,(.25,.25,-.2))
 for k in range(4):box(-91,y-37+k*7,z-42+k*2,4,3,28,rub,1.2,(.2,.27,-.2))
 seam((-77,y-40,z-13),(-57,y+21,z+14))
def firing(y,z,small=False):
 rolled((302,y-395,z-210),(60,y-63,z-11),cloth)
 ball((35,y-30,z),(42,54,46),glove,(-.13,-.06,.22))
 ball((30,y-50,z+9),(31,34,32),leather)
 finger([(14,y-48,z+3),(-17,y-35,z+23),(-23,y-5,z+28),(-20,y+19,z+32)],13.2)
 for i in range(3):
  h=z+8-i*21
  finger([(39,y-4,h),(36,y+23,h),(17,y+34,h+.5),(-12,y+31,h+3),(-26,y+16,h+4)],11.8-i*.3)
  ball((45,y-8,h),(8,12,10),rub)
 finger([(39,y-8,z+35),(37,y+29,z+39),(23,y+51,z+40),(6,y+54,z+43)],11.3)
def pistol():
 # Broad, dark steel slide with rounded shoulders and shallow rear serrations.
 profile=[(-17,41),(17,41),(17,70),(15,76),(11,80),(7,82),(-7,82),(-11,80),(-15,76),(-17,70)]
 sections([[(x,y,z) for x,z in profile] for y in (-83,163)],gun,1.35)
 for s in (-1,1):
  for i in range(13):
   box(17.08*s,-77+i*3.13,56.9,.78,1.43,28,blk,.22,(-.13,0,0))
   box(17.17*s,-76+i*3.13,56.9,.39,.39,28,steel,.1,(-.13,0,0))
  box(s*16.8,50,43,.56,211,.81,steel)
  scratch(s*17.14,56,59,94,12,17)
 # Rear face, sight notches, paint, witness marks.
 box(0,-83.9,62,20,2,27,blk,1)
 shaft(-86,-83,5.9,steel,62)
 shaft(-86.4,-86,4.,blk,62)
 box(0,-61,82,34,21,5,blk,1)
 for s in (-1,1):
  slab([(-71,84),(-70,95),(-61,95),(-53,84)],11,blk,.82,x=s*11.4)
  shaft(-71.6,-70.3,1.7,green,89,s*10)
  for k in range(6):box(s*11.3,-71.,84+k*1.72,10,.5,.5,gun)
 box(0,149,87,5,17,11,blk,.56)
 shaft(140.3,141,1.4,green,90)
 box(0,36,81.7,11,51,2,steel,.85)
 box(12,36,72.8,12,51,10,steel,3)
 box(17.03,36,66,.31,51,10,steel)
 shaft(162,167,12,steel,66)
 shaft(166.9,168,8.5,rub,66)
 shaft(162,166,7.,blk,50)
 letter("COLT    M1911    /    .45",-17.24,39,58,7.4,chalk)
 end("Slide")
 slab([(-96,41),(130,41),(133,35),(124,25),(68,25),(59,23),(-45,20),(-103,34)],32,blk,1.75)
 slab([(-74,34),(-1,34),(-9,-7),(-34,-116),(-102,-112),(-70,-9),(-76,14),(-101,26)],31,blk,3.8)
 slab([(-78,39),(-104,38),(-119,46),(-121,41),(-112,30),(-84,27)],20,steel,1.)
 slab([(-82,44),(-93,47),(-100,58),(-110,60),(-107,65),(-93,65),(-84,56)],10,gun,1.4)
 for i in range(5):box(0,-107+i*3,65,11,.81,1.1,steel,.2)
 for s in (-1,1):
  slab([(-68,10),(-13,10),(-36,-101),(-93,-101)],7,wood,1.9,x=16*s)
  for i in range(14):box(s*19.56,-46-1.6*i,-8-i*5.8,.46,40,.76,grit,0,(.204,0,0))
  for j in range(2):bolt(s*20,-47-j*18,-3-j*80,3.1)
  bolt(s*16,-4,4,4.7)
  box(s*16.4,-2,31.9,4,49,6,gun,1.8)
  box(s*18,-21,31.8,6,19,7,steel,1)
  bolt(18*s,23,32)
  span((16*s,-68,34),(22*s,-68,34),4,blk)
  box(s*19,-57,29,6,27,4,steel,.95)
  span((16*s,-60,37),(17*s,-60,37),2,red)
 slab([(52,25),(60,25),(58,-1),(54,-8),(46,-11),(-13,-11),(-10,-5),(44,-5),(51,2)],14,blk,1.2)
 slab([(16,24),(26,24),(20,14),(24,1),(14,1),(9,14)],9,steel,.86)
 end("Receiver")
 box(0,-69,-116,34,68,8,blk,2)
 box(0,-69,-119,32,63,4,rub,1)
 slab([(-32,1),(-23,1),(-46,-113),(-94,-113),(-71,1)],22,steel,1.8)
 end("Magazine")
 firing(-55,-39,True)
 end("Grip")
 rolled((-341,-369,-255),(-73,-61,-78),cloth)
 ball((-44,-33,-56),(37,57,38),leather,(.22,-.3,0))
 finger([(-59,-51,-47),(-42,-32,-14),(-33,-4,1),(-30,22,6)],13)
 for i in range(4):
  h=-31-i*20
  finger([(-60,-29,h),(-43,6-i*2.7,h),(-18,10-i*2.9,h),(15,7-i*2.9,h+1),(35,-11-i*2.9,h+1)],11.8-i*.37)
  ball((-57,1-i*2.7,h),(12,11,8),rub)
  box(-69,-6-i*3,h,4,20,9,glove,1.4,(0,0,.24))
 seam((-84,-61,-48),(-62,-9,-18))
 end('Support')

def knife():
 # Stylised combat knife with polished asymmetric facets and reinforced guard.
 a=V((18,-24,-39));v=V((-178,214,180)).normalized();u=v.cross(V((0,-1.,.04))).normalized();w=u.cross(v).normalized()
 def blade(t,b=0,c=0):return a+u*b+w*c+v*t
 for i in range(13):
  k=-69+i*11
  span(blade(k),blade(k+10.9),23 if i not in (0,12) else 26,leather if i%2==0 else glove,n=18,bev=1.)
 span(blade(-76),blade(-70),27,steel,n=16,bev=1.)
 span(blade(70,49),blade(70,-68),7,gun,n=10,bev=.73)
 span(blade(70,49),blade(81,62),7,gun,n=10)
 span(blade(70,-68),blade(45,-77),7,gun,n=10)
 for i in range(4):
  p=blade(52-i*35,-48)
  for j in range(12):
   c=tau*j/12;d=tau*(j+1)/12
   span(p+v*cos(c)*18+u*sin(c)*22,p+v*cos(d)*18+u*sin(d)*22,3.2,gun,n=7)
 for side in (-1,1):
  for left,right,z1,z2,m in [(-1.,-.66,0,.8,steel),(-.66,.25,.8,1,gun),(.25,.91,1,.05,steel),(.91,1,.05,0,polish)]:
   for y0,y1,q0,q1 in [(77,233,22,20),(233,295,20,15),(295,352,15,.1)]:
    pts=[blade(t,x*q,h*q*.177*side) for t,x,h,q in [(y0,left,z1,q0),(y1,left,z1,q1),(y1,right,z2,q1),(y0,right,z2,q0)]]
    prim(pts,[(0,1,2,3) if side==1 else (3,2,1,0)],m)
 for i in range(7):
  p=blade(97+i*7,-22,0);span(p,p+v*2,1.55,blk,n=6)
 end('Receiver')
 rolled((280,-390,-269),(63,-94,-81),cloth)
 ball(a+u*24-w*16,(49,54,46),leather)
 for i in range(4):
  k=36-i*24
  finger([blade(k,28,-6),blade(k,-21,-21),blade(k,-26,4),blade(k,-9,24)],13.)
 finger([blade(-15,33,-7),blade(8,27,22),blade(42,15,24),blade(51,-14,19)],14.)
 end('Grip')
 rolled((-646,-290,-200),(-485,7,-96),cloth)
 ball((-462,52,-77),(43,59,36),glove)
 for i in range(4):
  x=-499+i*22
  finger([(x,71,-62),(x,103,-52),(x,132,-48),(x,148,-54)],11)
 finger([(-438,50,-69),(-410,71,-58),(-397,93,-57)],14)
 end('Support')
def optic(i):
 # clear sight line passes (0, y, 97) in Blender space
 s=-53; casing=gun if i not in (4,5) else sand
 if i==3:
  box(0,81,46,29,69,32,gun,3.8)
  box(0,75,66,21,74,7,steel,1.)
  box(0,54,76,41,20,13,blk,2)
  for sign in (-1,1):
   box(sign*12,52,87,15,12,16,gun,1.3)
   shaft(44.9,46.6,1.45,green,89,sign*11)
  for j in range(7):
   box(0,62+j*6,70,12-j,.91,.4,polish)
  return
 box(0,s,52,50,73,11,blk,2.)
 box(0,s,61,44,64,10,casing,1.3)
 for d in (-1,1):
  box(d*22,s,50,12,70,14,casing,2)
  for k in (-19,19):bolt(d*28,s+k,51,5.1)
 if i in (0,4,5):
  length=[68,0,0,0,89,130][i]
  r=[32,0,0,0,36,35][i]
  ring(s-length/2,s+length/2,r,r-6,blk)
  for sign in (-1,1):
   y=s+sign*length/2
   ring(y-5,y+5,r+1.6,r-5.7,gun)
   ring(y-5.3,y-3.64,r-.7,r-5.61,steel)
   ring(y-5.6,y-5.3,r-1.6,r-4.9,rub)
   ring(y-5.64,y-5.5,r-3.9,r-4.1,olive)
  ring(s-15,s+22,r+2,r-.8,casing)
  for t in range(32):
   a=t*tau/32
   box((r+2)*cos(a),s-length/2+12,97+(r+2)*sin(a),1.75,9,1.75,gun)
  for d in [-1,1]:
   span((d*28,s,97),(d*45,s,97),14,blk,n=26,bev=.74)
   span((d*44,s,97),(d*47,s,97),12,gun,n=24,bev=.3)
   box(d*47,s,97,1,16,2,blk,.25)
  span((0,s,123),(0,s,141),14,gun,n=21,bev=.65)
  span((0,s,139),(0,s,143),16,blk,n=30,bev=.4)
  for t in range(18):
   a=t*tau/18
   span((14*cos(a),s+14*sin(a),129),(14*cos(a),s+14*sin(a),139),1.29,blk,n=6)
  if i==5:
   ring(s+48,s+84,r+4,r-4,olive)
   for sig in (-1,1):box(sig*7,s-70,66,4,3,7,red)
 else:
  width=29 if i==1 else 34
  for d in (-1,1):
   box(d*width,s,92,7,42,60,blk,2.1)
   box(d*(width+4.4),s,87,5,39,40,gun,2.)
   box(d*(width-5),s,120,7,42,16,blk,1.2,(0,-d*.74,0))
   span((d*(width+6),s,88),(d*(width+11),s,88),11,steel,n=20)
   bolt(d*(width+11),s,88,6)
  box(0,s,126,width*2-12,42,8,blk,2.)
  for x in [-12,0,12]:shaft(-77,-74,3.5,red if x==0 else rub,64,x)
def barrel(i,tip):
 x=[0,0,0,0,0,0][i]
 z=0
 span((0,120,0),(0,tip-6,0),17 if i==2 else 13.4,gun,n=28)
 shaft(tip-42,tip-8,20 if i in (2,4,5) else 17.,blk)
 shaft(tip-10,tip-5,20,steel)
 ring(tip-8,tip,18,11,gun,z)
 for k in range(4):shaft(tip-18-6*k,tip-16-6*k,18 if i not in (2,4,5) else 20.5,steel if k==1 else blk)
 if i==2:
  shaft(99,tip-93,14.7,gun,-37)
  shaft(tip-109,tip-89,18,blk,-37)
  box(0,tip-8,19,4,11,8,red,1.6)
  return
 f=[382,298,0,508,389,477][i]
 if i==0:
  slab([(331,9),(345,0),(f,54),(f-12,58)],11,blk,1.7)
 if i!=4:
  slab([(f-9,0),(f+9,0),(f+8,49),(f-7,54)],17,gun,1.3)
  shaft(f-18,f+18,18,blk)
  for side in (-1,1):
   box(side*10,f,56 if i!=3 else 78,4,17,18,blk,.7)
  if i==3:
   box(0,f,56,12,14,55,gun,2.)
   box(0,f,84,3.2,12,18,blk,.5)
   shaft(f-7,f-6,1.4,green,92)
def longgun(i):
 tip=[520,345,617,560,540,645][i]
 cover=[gun,blk,grit,blk,sand,olive][i]
 stock=[blk,rub,wood,wood,sand,olive][i]
 yy=[224,193,278,229,248,283][i]
 if i==1:
  for k in [-1,1]:shaft(-351,-125,7.1,gun,-9,k*24)
  box(0,-342,-53,43,29,139,blk,8,(.094,0,0))
 elif i in (2,3):
  slab([(-380,14),(-146,21),(-100,8),(-71,-6),(-92,-48),(-146,-36),(-221,-41),(-381,-115)],58,stock,10)
  box(0,-379,-51,62,18,131,rub,4)
  for k in (-1,1):bolt(k*29,-324,-13)
 else:
  shaft(-372,-90,26,blk,2)
  slab([(-378,27),(-191,27),(-164,9),(-179,-28),(-225,-33),(-317,-117),(-379,-117)],70,stock,6)
  box(0,-380,-46,71,16,146,rub,6)
  for k in (-1,1):
   box(k*33,-259,-1,6,171,47,gun if not i else stock,2.3)
   bolt(k*36,-212,3,6)
   slab([(-342,-27),(-273,-27),(-335,-83)],3,rub,1.,x=k*35)
 if i==1:
  shaft(-151,152,29.3,gun,1,n=36)
  box(0,-2,-27,54,235,37,blk,6)
  for x in (-26,26):
   box(x,-7,-13,10,242,14,blk,3)
   box(x,19,6,5,119,10,steel,2)
  shaft(-145,-103,33,blk,1)
  box(0,-39,31,34,147,21,gun,4)
 elif i==2:
  slab([(-132,-21),(-123,13),(-103,28),(-69,34),(134,34),(134,-49),(-84,-49)],59,gun,5)
  box(0,4,37,31,172,10,blk,2)
  for k in range(13):box(0,77-k*12,44,32,8,4,steel,.8)
  for s in (-1,1):
   box(s*29.6,62,7,1.8,96,23,rub,.86)
   box(s*30.4,58,8,1.7,79,18,brass if s>0 else gun,.81)
  for j in range(4):
   y=-104+j*33
   span((-36,y,-39),(-36,y,19),11,red,n=18)
   span((-36,y,17),(-36,y,29),11.7,brass,n=18)
   span((-36,y,29),(-36,y,30),7,gun,n=18)
 else:
  box(0,-5,-9,64 if i!=5 else 87,286,72,cover,6)
  if i==3:
   shaft(-151,96,31,gun,4,n=28)
   box(0,-138,15,54,23,13,blk,3)
   box(0,-8,-20,64,285,45,blk,2)
   for j in range(3):shaft(-98,-70,33.2,blk,3)
   for s in [-1,1]:
    box(s*32.,59,-14,3,84,19,gun,1.4)
    for k in range(5):bolt(s*33,-110+49*k,-22 if k%2 else -3,4.7)
   letter("47   —   03811",-32.3,-29,-12,7.5,chalk)
  else:
   box(0,9,24,53 if i!=5 else 81,294,34,cover,5)
   box(0,65,-47,64 if i!=5 else 89,110,44,cover,4,(.075,0,0))
   for j in range(28 if i!=5 else 20):
    box(0,-135+15*j,43,31,10,8,gun,1.)
   for s in (-1,1):
    x=32 if i!=5 else 43.5
    box(s*x,15,9,5,102,20,rub,2)
    box(s*(x+3),35,8,4,57,14,steel,1.8)
    box(s*(x+5),14,9,3,6,15,blk)
    box(s*x,69,-47,5,88,25,cover,2.1)
    for j in range(6):bolt(s*x,-119+j*49,-13,4.6)
    for j in range(3):box(s*(x+2),-77+j*11,-20,1,7,4,red if not j else chalk,.25)
   for j in range(5):box(-34.8,-84+5*j,-29,1,3,9,gun,.41)
   scratch(-32.29,-10,-21,122,15,41)
   letter(["C30","V12","P8","47","AURORA","TITANO"][i],-34.8 if i!=5 else -46.4,66,-43,12,chalk)
   for k in [-1,1]:
    box(k*31,-114,21,32,19,13,blk,3)
    for j in range(4):box(k*(24+j*6),-123,21,2,3,11,steel,.4)
   if i==5:
    for j in range(6):
     x=-52-j*10;z=-1-j*j*1.35
     span((x,-8,z),(x,57,z),6.5,brass)
     span((x,57,z),(x,71,z),5,mud,1.5)
     span((x,13,z),(x,32,z),7.3,blk)
    for s in (-1,1):
     span((s*31,233,-42),(s*49,493,-52),7,olive)
     box(s*49,489,-52,21,13,22,rub,2)
 if i!=2:
  slab([(-110,-28),(-42,-33),(-45,-65),(-79,-180),(-138,-177),(-108,-84),(-117,-55)],45,rub if i!=3 else wood,6)
  for x in [-22,22]:
   box(x,-96,-113,4,49,85,glove if i!=3 else wood,1.8,(-.23,0,0))
   for j in range(9):box(x*1.1,-87-j*2.7,-78-j*9,2,36,2,blk,.45)
 else:slab([(-138,-14),(-73,-37),(-98,-136),(-145,-111)],47,wood,5)
 slab([(-68,-34),(-63,-81),(3,-82),(16,-49),(25,-48),(12,-90),(-71,-92),(-83,-35)],15,blk,1.7)
 slab([(-47,-38),(-34,-38),(-39,-58),(-31,-72),(-42,-73),(-49,-59)],9,steel,.65)
 if i==0:
  shaft(122,320,36,blk)
  for j in range(14):shaft(138+j*12,144+j*12,39,gun,n=12)
  for s in [-1,1]:
   for k in range(8):box(s*38,161+k*18,1,3,11,9,rub,1.)
  box(0,230,-36,38,144,8,steel,2.)
 elif i==1:
  slab([(116,14),(268,14),(273,-33),(125,-42)],58,blk,10)
  shaft(114,270,16,gun,21)
  for k in range(14):box(0,141+k*8,-11,60,4,44,rub,1.3)
  shaft(122,144,11,blk,27,-26)
  box(-44,132,27,42,15,12,blk,3)
 elif i==3:
  shaft(135,376,13,gun,22)
  span((0,361,22),(0,388,3),13,gun,n=16)
  slab([(119,-28),(121,13),(299,12),(301,-22),(256,-32),(159,-40)],68,wood,6)
  shaft(126,280,23,wood,22,n=10)
  for k in (126,279,357):shaft(k,k+10,25,blk,22)
  shaft(297,314,26,gun,-4)
  for j in range(3):box(0,165+j*36,13,60,21,7,blk,2)
 elif i==4:
  box(0,256,2,64,249,74,sand,6)
  for s in (-1,1):
   for j in range(8):box(s*32,160+j*27,18,3,22,10,blk,1.)
   for j in range(9):box(s*32,221+j*16,-12,11,11,25,gun,1.)
  for j in range(7):box(0,295+j*14,43,32,9,8,gun,1.)
 elif i==5:
  box(0,275,-12,75,258,64,blk,3)
  shaft(105,447,14,gun,25)
  for j in range(13):box(0,177+j*16,-7,82,9,46,gun,1.2)
  span((14,223,6),(26,253,59),6,gun)
  span((26,253,59),(26,391,59),12,rub)
 if i in (0,4,5):
  shaft(204,386,16,gun,-4,-57)
  shaft(355,415,22,blk,-4,-57)
  for k in range(4):shaft(329+k*7,333+k*7,18,blk,-4,-57)
  box(-42,285,-4,20,41,16,blk,2.)
  shaft(202,211,12,rub,-4,-57)
  shaft(201,203,6,olive,-4,-57)
 barrel(i,tip);optic(i)
 end("Receiver")
 if i==2:
  shaft(204,381,36,wood,-33,n=24)
  for j in range(16):shaft(222+9*j,225+9*j,36.7,grit,-33,n=20)
  end('Pump')
  shaft(-76,-7,11,red,-51)
  shaft(-77,-65,11.4,brass,-51)
 elif i==5:
  box(-14,62,-134,162,118,156,olive,9)
  box(-14,62,-68,169,122,27,blk,5)
  for j in range(4):box(-14,30+j*22,-131,166,9,120,glove,3)
  box(-14,2,-137,81,6,43,grit,2)
  letter("B3    /    072",-14,-1.2,-138,11,chalk,(pi/2,0,0))
 else:
  arc=[38,60,0,98,15][i]
  width=36 if i==1 else 49
  height=43 if i==1 else 83
  length=223 if i in (1,3) else 176
  def loc(t,x,y):return (x,65+arc*t*t+y,-41-length*t+.17*y*t)
  sections([[loc(j/9,x*width*.5,y*height*.5) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]] for j in range(10)],blk if i!=4 else sand,2.1)
  for side in [-1,1]:
   for j in range(3):
    for k in range(7):
     span(loc(.16+k*.11,width*.5*side,(j-1)*height*.28),loc(.27+k*.11,width*.5*side,(j-1)*height*.28),2.65,gun if i!=4 else mud,n=7)
  box(0,65+arc,-41-length,width+4,height+3,11,blk,2.,(.17,0,0))
 end("Magazine")
 firing(-96,-114)
 end("Grip")
 support(yy,[-6,-8,-33,-2,-10,-11][i],[38,31,36,32,34,41][i])
 end('Support')
def export(i):
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
 random.seed(312+i)
 begin()
 if i==6:pistol()
 elif i==7:knife()
 else:longgun(i)
 print("EXPORT",i,[(o.name,len(o.data.vertices)) for o in bpy.context.scene.objects])
 bpy.ops.export_scene.gltf(filepath=str(assets/f'gun{i}.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
for target in (sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else range(8)):export(int(target))

