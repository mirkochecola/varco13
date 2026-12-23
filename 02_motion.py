from mathutils import Euler,Vector
from math import sin,cos,pi
bpy.context.scene.render.fps=30
rig.animation_data_create()
def clip(name,frames):
    act=bpy.data.actions.new(name);rig.animation_data.action=act
    for frame,pose in frames:
        for pb in rig.pose.bones:
            bind=pb.bone.matrix_local.to_3x3()
            if pb.name=='Pelvis':
                pb.location=bind.inverted()@Vector(pose.get('delta',(0,0,0)))
                pb.keyframe_insert(data_path='location',frame=frame,group=pb.name)
            pb.rotation_mode='QUATERNION'
            pb.rotation_quaternion=(bind.inverted()@Euler(pose.get(pb.name,(0,0,0))).to_matrix()@bind).to_quaternion()
            pb.keyframe_insert(data_path='rotation_quaternion',frame=frame,group=pb.name)
    track=rig.animation_data.nla_tracks.new();track.name=name;track.strips.new(name,1,act)
    rig.animation_data.action=None
side=.077 if number%2 else -.054
tilt=.29 if number in (10,11) else -.12 if number in (1,9) else .08
def pose(t,run=False,limp=False,wait=False):
 c=cos(t);q=sin(t);gait=0 if wait else .41 if run else .28
 reach=.92 if number in (2,12,10) else .31 if not suit else .54
 lean=.21+(.13 if run else 0)+(.17 if skull else 0)+(.16 if limp else 0)
 yaw=.146*c
 drop=-.025+gait*.074*sin(2*t)-(.066*max(0,c) if limp else 0)
 p={'delta':(.023*q,0,drop),'Pelvis':(0,-.045*q,.05*c),'Spine':(-lean+.056*c,side+.066*q+(.19*max(0,c) if limp else 0),yaw),'Head':(lean*.73+.038*q,tilt+.046*c,-yaw+.127*c),'Lip':(.082+.07*q,0,0)}
 for j,n in [(1,'R'),(-1,'L')]:
  u=c*j;v=q*j
  drag=limp and n=='R'
  shin=0 if wait else (-.09-((1.14 if run else .64)*max(0,v))) if not drag else -.26-.18*max(0,v)
  thigh=.03+gait*u*(.48 if drag else 1.41)+(.13 if drag else .289*max(0,v))
  wrist=.2*j+.38*sin(t+j)
  p.update({'Thigh_'+n:(thigh,.064*j,0),'Shin_'+n:(shin,0,0),'Foot_'+n:(-.68*(thigh+shin),0,.05*j),'Arm_'+n:(lean+reach*(1 if j>0 else .54)-u*gait*1.24+.11*v,-.065*j,-.124*j),'Forearm_'+n:(.34+.23*v,0,-.047*j),'Wrist_'+n:(.067*v-.21,-wrist*.61,j*.29)})
 return p
for name,n in [('Listen',48),('Rush',22),('Walk',32),('Limp',42)]:
 clip(name,[(k+1,pose(2*pi*k/n,name=='Rush',name=='Limp',name=='Listen')) for k in range(0,n+1,2)])
rest=pose(.62,wait=True)
clip('Claw',[(1,rest),(7,dict(rest,Arm_R=(2.65,-.66,.08),Forearm_R=(.76,0,0),Spine=(-.084,-.1,-.53),Wrist_R=(-.41,.2,-.12))),(14,dict(rest,Arm_R=(2.11,-.075,.23),Forearm_R=(.23,0,.33),Spine=(-.49,.22,.35),Wrist_R=(-.17,.23,.2))),(18,dict(rest,Arm_R=(1.03,-.034,.32),Spine=(-.67,.04,.45))),(26,rest)])
clip('Stagger',[(1,rest),(3,dict(rest,Head=(.57,-.62,.16),Spine=(.17,-.18,.13),Arm_R=(.21,-.51,0))),(10,dict(rest,Spine=(-.31,.1,-.13),delta=(.027,0,-.094))),(16,rest)])
kneel=dict(rest,delta=(0,.053,-.448),Thigh_L=(1.08,0,0),Thigh_R=(.65,0,0),Shin_L=(-1.94,0,0),Shin_R=(-2.17,0,0),Spine=(-.87,0,-.18),Arm_R=(.973,-.34,.23),Arm_L=(1.26,.36,0),Head=(-.32,.1,.11))
clip('Enter',[(1,kneel),(8,dict(kneel,Head=(.88,.15,.22))),(15,dict(kneel,delta=(0,.03,-.223),Spine=(-.58,-.06,.1),Thigh_L=(.84,0,0),Thigh_R=(.63,0,0),Shin_R=(-1.35,0,0),Shin_L=(-1.21,0,0))),(23,rest)])
clip('Stun',[(1,dict(rest,Head=(.36,.1,-.22))),(9,dict(rest,Head=(-.46,.16,-.21),Spine=(-.64,-.22,.075),Arm_L=(1.98,.12,-.36),Forearm_L=(1.67,-.11,-.54))),(19,dict(rest,Head=(-.23,-.16,.11),Spine=(-.49,.28,-.35),Arm_L=(1.59,.23,-.15),Forearm_L=(1.92,-.27,-.88))),(32,dict(rest,Head=(.36,.1,-.22)))])
fall={'delta':(.08,-.28,-.619),'Pelvis':(.92,.17,.19),'Thigh_L':(.72,.1,0),'Thigh_R':(.62,-.13,0),'Spine':(.43,-.23,-.23),'Head':(-.16,.17,.04),'Arm_R':(-.03,-1.03,.22),'Arm_L':(-.63,.93,-.016),'Forearm_R':(.42,.01,0)}
end=dict(fall,delta=(.11,-.46,-.687),Pelvis=(1.54,.038,.12),Spine=(.054,-.057,-.088),Head=(.054,.42,.55),Thigh_R=(.141,-.34,.14),Thigh_L=(.13,.207,.04),Shin_R=(-.118,0,0),Shin_L=(-.192,0,0),Arm_R=(-.052,-1.056,.13),Arm_L=(.057,.528,-.073),Forearm_R=(.21,.11,.08))
clip('Fall',[(1,rest),(5,dict(rest,delta=(0,-.04,-.071),Head=(.57,-.29,.17),Spine=(.44,.08,.28),Arm_L=(.783,.76,0),Arm_R=(.63,-.43,0))),(10,dict(kneel,delta=(0,-.15,-.282),Spine=(.582,-.08,.22),Thigh_R=(.741,0,0),Shin_R=(-1.461,0,0))),(16,fall),(21,end),(25,dict(end,Head=(-.19,.25,.31),Spine=(-.035,.056,-.11))),(31,end)])

