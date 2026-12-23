from pathlib import Path
src=Path(__file__).parent
import random, math
from math import sin,cos,pi
rng=random.Random(631)
exec((src/'base.py').read_text())
fabric=mat("Harness",(.026,.034,.033))
tape=mat("Insignia",(.35,.38,.16))
optic=mat("Glass",(.02,.034,.039),.41,.2)
old=(src/'host.py').read_text()
exec(old[old.index('def textile'):old.index('for i in range(20):')])
trousers=coat
blood=boot
skin=boot
exec(old[old.index("for j,n in [(-1,'L')"):old.index("exec((src/'rig")].replace('a,tape','a,coat'))
# Ballistic helmet, respirator, communications and vest
orb('Cover',(0,-.015,1.764),(.151,.169,.124),'Head',coat)
cylinder('Rim',(0,0,1.721),(0,0,1.748),.159,.156,'Head',boot)
orb('Respirator',(0,.084,1.606),(.105,.103,.08),'Head',fabric)
box('Mount',(0,.155,1.783),(.086,.042,.062),'Head',boot)
for s in (-1,1):
 orb('Ear',(s*.133,-.006,1.676),(.036,.054,.072),'Head',boot)
 orb('Gasket',(s*.057,.11,1.696),(.076,.056,.053),'Head',boot)
 orb('Lens',(s*.056,.139,1.7),(.067,.034,.041),'Head',optic)
 cylinder('Canister',(s*.071,.136,1.595),(s*.111,.194,1.574),.042,.045,'Head',boot)
 for j in range(3):box('Vent',(s*.107,.208,1.56+j*.011),(.048,.011,.004),'Head',iron)
box('Pack',(0,-.159,1.235),(.326,.157,.394),'Spine',fabric)
box('Flap',(0,-.25,1.352),(.309,.041,.092),'Spine',coat)
for i in range(5):
 box('Webbing',(0,-.242,1.268-i*.043),(.296,.014,.025),'Spine',boot)
 box('Molle',(0,.149,1.38-i*.044),(.29,.034,.021),'Spine',boot)
for i in (-1,0,1):
 box('Pocket',(i*.105,.165,1.103),(.096,.079,.161),'Spine',coat)
 box('Strap',(i*.105,.202,1.11),(.025,.013,.157),'Spine',boot)
box('Patch',(0,.166,1.362),(.138,.013,.071),'Spine',tape)
cylinder('Whip',(-.131,-.19,1.338),(-.172,-.189,1.796),.004,.003,'Spine',boot)
bpy.ops.object.select_all(action="DESELECT")
for part in parts:part.select_set(True)
bpy.context.view_layer.objects.active=obj
bpy.ops.object.join()
exec((src/'02_motion.py').read_text().split('side=.077')[0])
def posture(t,action):
 q=sin(t); c=cos(t);run=action=='Rush'; crouch=action=='Crouch'; crawl=action=='Prone'
 stride=.623 if run else .35 if action=='Walk' else .22 if crouch else .04 if crawl else 0
 lean=-.31 if run else -.48 if crouch else -.12
 if crawl:lean=.01
 duck=.49 if crouch else .655 if crawl else .054 if run else .04
 p={'delta':(.018*q,0,-duck+.021*sin(t*2)*stride/.4+.003*q),'Pelvis':(-1.54 if crawl else 0.,.015*q,.033*c),'Spine':(lean,.022*q,.028*c),'Head':(1.05 if crawl else -lean*.73,0,.054*q)}
 for j,n in [(1,'R'),(-1,'L')]:
  u=c*j;v=q*j
  thigh=1.21 if crouch else .046
  shin=-1.24 if crouch else -.1
  if action=='Jump':thigh=.53+.31*j;shin=-.72
  p['Thigh_'+n]=(thigh+stride*u+stride*.52*max(0.,v),0.,0.)
  p['Shin_'+n]=(shin-stride*1.72*max(0.,v),0.,0.)
  rw=.68*(1.-c) if n=='L' and action=='Reload' else 0.
  p['Arm_'+n]=((2.44 if crawl else .86 if run else 1.06 if crouch else .69)+.085*u-rw,.25*j,.071*j)
  p['Forearm_'+n]=(.62 if crawl else 1.13+rw*.45,.0,.63*j)
 return p
for name,step in [('Listen',6),('Walk',3),('Rush',2),('Crouch',4),('Prone',5),('Reload',4),('Jump',2)]:
 clip(name,[(k*step+1,posture(k*pi/6,name)) for k in range(13)])
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(src/'operative.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(assets/'operative.glb'),export_format='GLB',export_animations=True,export_animation_mode='NLA_TRACKS')

