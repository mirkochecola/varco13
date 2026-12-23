from pathlib import Path
src=Path(__file__).parent
exec((src/'base.py').read_text())
import random
rng=random.Random(631)
tape=mat("HiVis",(.73,.59,.22),.2,.36)
blood=mat("Infection",(.086,.004,.002),.03,.22)
fabric=mat("Harness",(.026,.034,.033))
ocular=bpy.data.materials['Iris'].node_tree.nodes.get('Principled BSDF')
ocular.inputs['Emission Color'].default_value=(1,.15,.02,1);ocular.inputs['Emission Strength'].default_value=5
for i in range(22):
 x=rng.uniform(-.041,.041);z=rng.uniform(1.551,1.635)
 orb('Scab',(x,.113-abs(x)*.34-(1.592-z)*.26,z),(.009,.007,rng.uniform(.004,.023)),'Head',blood)
orb('Mouth',(0,.115,1.604),(.034,.009,.021),'Head',boot)
for i in range(6):box("Tooth",((i-2.5)*.0085,.122,1.617),(.007,.005,.009+rng.random()*.006),"Head",shirt)
def textile(name,rows,bn,m):
 verts=[];faces=[];q=22
 for i,(z,x,y,u,v) in enumerate(rows):
  for j in range(q):
   a=math.tau*j/q; t=1+.026*math.cos(7*a+i*.6)+rng.uniform(-.016,.016)
   verts.append((x+math.cos(a)*u*t,y+math.sin(a)*v*t,z))
   k=i*q+j;l=i*q+(j+1)%q
   if i:faces.append((k-q,l-q,l,k))
 faces.extend([tuple(reversed(range(q))),tuple(range(len(verts)-q,len(verts)))])
 data=bpy.data.meshes.new(name);data.from_pydata(verts,[],faces)
 for f in data.polygons:f.use_smooth=True
 o=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(o)
 bpy.ops.object.select_all(action="DESELECT");o.select_set(True);bind(o,bn,m)
textile("Jacket",[(z,0,0,x,y) for z,x,y in [(.89,.18,.135),(.97,.19,.143),(1.01,.176,.125),(1.04,.201,.147),(1.095,.185,.134),(1.12,.191,.132),(1.32,.217,.151),(1.405,.22,.141),(1.46,.198,.136),(1.508,.094,.097)]],"Spine",coat)
cylinder("Neck",(0,0,1.45),(0,.014,1.62),.095,.074,"Spine",skin)
cylinder("Hood",(0,0,1.43),(0,-.015,1.54),.156,.116,"Spine",fabric)
orb("Pelvis",(0,0,.91),(.206,.146,.119),"Pelvis",trousers)
box("Belt",(0,0,.966),(.399,.275,.066),"Pelvis",boot)
box("Lock",(0,.144,.966),(.066,.019,.052),"Pelvis",iron)
box("Zip",(0,.146,1.264),(.012,.01,.417),"Spine",fabric)
for i in range(20):
 x=rng.uniform(-.145,.01);z=rng.uniform(1.2,1.485)
 orb("Stain",(x,.147*(1-(x/.217)**2)**.5,z),(.008+rng.random()*.029,.008,.01+rng.random()*.046),"Spine",blood)
for j,n in [(-1,'L'),(1,'R')]:
 a,b,t,u=[name+n for name in ['Arm_','Forearm_','Thigh_','Shin_']]
 box('Strap',(j*.131,.112,1.263),(.043,.029,.407),'Spine',fabric)
 box('Stripe',(j*.132,.129,1.313),(.029,.006,.11),'Spine',tape)
 box('Radio',(j*.127,.15,1.156),(.091,.054,.117),'Spine',boot)
 for k in range(5):box('Grid',(j*.127,.18,1.183-k*.008),(.06,.003,.003),'Spine',iron)
 orb('Shoulder',(j*.212,0,1.408),(.105,.114,.102),a,coat)
 textile('Sleeve',[(1.086,j*.31,0,.077,.081),(1.134,j*.302,0,.097,.086),(1.154,j*.296,0,.083,.086),(1.21,j*.28,0,.091,.092),(1.32,j*.246,0,.092,.096),(1.424,j*.22,0,.092,.1)],a,coat)
 cylinder('Band',(j*.27,0,1.253),(j*.263,0,1.288),.096,.098,a,tape)
 orb('Elbow',(j*.307,0,1.113),(.081,.081,.084),b,coat)
 cylinder('Sleeve',(j*.306,0,1.12),(j*.317,.018,.961),.084,.063,b,coat)
 cylinder('Arm',(j*.31,0,1.1),(j*.318,.03,.881),.067,.039,b,skin)
 orb('Hand',(j*.319,.036,.852),(.046,.055,.061),b,skin)
 for k in range(4):
  y=.004+k*.023
  cylinder("Finger",(j*.32,y,.84),(j*(.304+.004*k),y,.75+.019*abs(k-1)),.013,.009,b,skin)
  orb("Nail",(j*.31,y,.75+.019*abs(k-1)),(.011,.009,.016),b,blood)
 orb('Thumb',(j*.29,.084,.846),(.019,.03,.043),b,skin)
 textile('Pants',[(z,j*.112,0,h,h*1.1) for z,h in [(.465,.078),(.54,.094),(.565,.08),(.608,.091),(.795,.105),(.89,.113),(.953,.096)]],t,trousers)
 box('Cargo',(j*.206,0,.725),(.048,.146,.164),t,fabric)
 orb('Knee',(j*.112,.063,.507),(.086,.052,.095),u,boot)
 cylinder('Shin',(j*.112,0,.52),(j*.112,0,.152),.09,.064,u,trousers)
 cylinder('Boot',(j*.112,0,.263),(j*.112,0,.091),.081,.067,u,boot)
 box('Sole',(j*.112,.05,.038),(.143,.275,.044),u,boot)
 orb('Foot',(j*.112,.065,.09),(.076,.146,.062),u,boot)
exec((src/'rig.py').read_text())
def pose(t):
 q=math.sin(t);v=math.cos(t)
 return {'rise':-.04+.031*math.sin(2*t+.45),'Spine':(.29+.085*v,.164*q,.097*v),'Head':(-.23+.085*q,-.122*v,.164*v),'Arm_R':(1.02+.46*q,0,-.09),'Arm_L':(.69-.59*q,0,.15),'Forearm_R':(.33-.24*v,0,.2),'Forearm_L':(.52+.28*v,0,-.11),'Thigh_R':(-.56*q+.08,0,.034),'Thigh_L':(.56*q+.08,0,-.034),'Shin_R':(-.14-.74*max(0,-v),0,0),'Shin_L':(-.14-.74*max(0,v),0,0)}
clip("Rush",[(k*2+1,pose(k*math.pi/6)) for k in range(13)])
clip("Listen",[(1,pose(0)),(23,{'Spine':(.21,-.19,0),'Head':(.12,.25,.18),'Arm_L':(.09,0,0),'Arm_R':(.5,0,0)}),(56,pose(0))])
clip("Claw",[(1,pose(0)),(8,{'Arm_R':(2.28,0,.45),'Forearm_R':(.47,0,0),'Spine':(.15,-.35,0)}),(15,{'Arm_R':(1.12,0,-.54),'Arm_L':(.9,0,0),'Spine':(.59,.28,0),'Head':(-.47,0,0)}),(26,pose(0))])
clip("Stagger",[(1,pose(0)),(4,{'Head':(-.62,.24,.1),'Spine':(-.28,.19,.13),'Arm_R':(.19,0,.29)}),(13,pose(0))])
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(src/'host.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(assets/'host.glb'),export_format='GLB',export_animations=True,export_animation_mode='NLA_TRACKS')
print("HOST",len(armdata.bones))
