from math import sin,cos,pi
from mathutils import Matrix
import random
rng=random.Random(number*51)
suit=number in (6,7)
female=number in (1,2,10)
tailored=number in (10,11)
skull=number==12
hairlen={1:.2,2:.342,10:.23,11:.17,9:.094,8:.16}.get(number,0)
def textured(name,index,r=.72):
 m=mat(name,(1,1,1),0,r)
 nt=m.node_tree;t=nt.nodes.new("ShaderNodeTexImage");t.image=photo(index)
 nt.links.new(t.outputs['Color'],nt.nodes.get("Principled BSDF").inputs['Base Color'])
 return m
fabric=textured('Canvas',(3 if number==7 else 4) if suit else (10 if tailored else 5))
flesh=textured('Dry skin',9,.61)
pants=textured('Jeans',10)
leather=mat('Boot hide',(.026,.023,.02),.06,.54)
seam=mat('Seams',(.017,.015,.013))
wound=mat('Cut',(.104,.006,.003),.0,.37)
ivory=mat('Old ivory',(.31,.245,.172),0,.55)
brass=mat('Clasp',(.164,.138,.093),.65,.42)
helmet=mat('Gas mask',(.014,.019,.016),.06,.41)
# A separate small material for cornea, never fully luminous spheres.
eye_mat=mat('Cloudy iris',(.315,.308,.268),0,.33)
e=eye_mat.node_tree.nodes['Principled BSDF']
e.inputs['Emission Color'].default_value=(.51,.46,.294,1)
e.inputs['Emission Strength'].default_value=.20
sunken=mat('Sclera',(.155,.085,.052),0,.51)
pup=mat('Pupil',(.033,.014,.006),0,.23)
for side in [-1,1]:
 x=eye[0]*factor*side
 orb("Eyeball",(x,.087,1.692),(.0188,.0208,.0188),"Head",sunken)
 orb("Degeneration",(x,.1063,1.692),(.0082,.0033,.0075),"Head",eye_mat)
 if number not in (1,2,6):orb("Pupil",(x,.1095,1.692),(.0032,.0007,.0032),"Head",pup)
# Avoid a giant head on a narrow frame. Reverse UV projection near the temples
# so that neither eyes nor a second mouth are painted on the rear of the head.
for ob in parts:
 if ob.name=='Ritratto':
  for idx,loop in enumerate(mesh.loops):
   p=mesh.vertices[loop.vertex_index].co
   if p.y<-.01:tex.data[idx].uv=(.59+.025*p.x,.25+p.z*.1)
   if number==9 and p.z>1.732:tex.data[idx].uv=(tex.data[idx].uv.x,max(.16,min(.95,tex.data[idx].uv.y)))
 for vertex in ob.data.vertices:
  p=vertex.co
  p.x*=.91 if not female else .881
  p.y*=.9
  p.z=1.664+(p.z-1.692)*.911
# Batch hair, garments and hardware as contiguous skinned sections.
def clamp(v):return max(0.,min(1.,v))
def mix(a,b,t):return a+(b-a)*t
def arms_skin(p):
 x,y,z=p
 return (.654+(.277-abs(x))*.8+y*.114,.475+((z-.83)*.57)%(.135))
def cloth_uv(p):
 x,y,z=p; x=max(-.185,min(.185,x))
 if tailored:return ((676 if number==10 else 330)-x*375)/1005,1-(233+(1.51-z)*584)/1280
 if suit:return (.51-x*.65,1-(.295+(1.51-z)*.415)) if number==7 else (.454-x*.585,1-(.29+(1.51-z)*.38))
 cx,cy= ((425,170) if number in (9,1,12) else (219,186))
 return (cx-x*267)/739,1-(cy+(1.51-z)*280)/415
def sleeve_uv(p):
 x,y,z=p
 if tailored:return (.704-(abs(x)-.27)*.37-y*.12,.634+.282*(z-.985))
 if suit:return cloth_uv(((abs(x)-.27)*.51-.033,y,z))
 return (.547-(abs(x)-.27)*.38-y*.18,.36+(z-1.27)*.604)
def pants_uv(p):
 x,y,z=p
 if suit:return cloth_uv((.121+(.112-abs(x))*.36,y,.41+.46*z))
 return (.679+(abs(x)-.11)*.635+y*.116,.28+z*.178)
def torso_skin(p):return (.664-p[0]*.37,.462+(p[2]-1.51)*.65)
def weights(a,b,t):
 t=clamp(t)
 if t<=.002:return {a:1}
 if t>=.998:return {b:1}
 return {a:1.-t,b:t}
def chest(p):
 return weights("Pelvis","Spine",(p[2]-.923)/.21)
def add(p,w,m,uv=None):
 vv.append(tuple(p));ww.append({w:1} if type(w)==str else w(p) if callable(w) else w)
 tt.append(uv(p) if uv else (p[0],p[2]));mm.append(m)
 return len(vv)-1
def face(*arr):ff.append(tuple(arr))
def begin():
 global vv,ff,ww,tt,mm
 vv=[];ff=[];ww=[];tt=[];mm=[]
def flush(name):
 allm=list(dict.fromkeys(mm))
 data=bpy.data.meshes.new(name)
 data.from_pydata(vv,[],ff);data.update()
 ob=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(ob)
 for m in allm:data.materials.append(m)
 layer=data.uv_layers.new()
 for f in data.polygons:
  f.use_smooth=True
  f.material_index=allm.index(mm[f.vertices[0]])
 for i,l in enumerate(data.loops):layer.data[i].uv=tt[l.vertex_index]
 groups={k:ob.vertex_groups.new(name=k) for k in sorted(set(k for d in ww for k in d))}
 for i,weighted in enumerate(ww):
  for key,val in weighted.items():groups[key].add([i],val,'REPLACE')
 ob.parent=rig
 mod=ob.modifiers.new("Anatomy","ARMATURE")
 mod.object=rig
 return ob
def cone(a,b,r,s,bn,m,n=8,uv=None):
 u=Vector(a);v2=Vector(b);d=(v2-u).normalized();rot=d.to_track_quat('Z','Y')
 start=len(vv)
 for k in range(n):
  t=k*math.tau/n
  ray=rot@Vector((cos(t),sin(t),0))
  add(u+ray*r,bn,m,uv);add(v2+ray*s,bn,m,uv)
  x=start+2*k;y=start+2*((k+1)%n)
  face(x,y,y+1,x+1)
 face(*reversed(range(start,start+n*2,2)));face(*range(start+1,start+n*2,2))
def loft(rows,bn,m,uv=None,n=28,wrinkle=.03,hem=0):
 start=len(vv)
 for k,(z,x,y,w,d) in enumerate(rows):
  for j in range(n):
   a=math.tau*j/n
   surface=sin(5*a+11*z)+.77*sin(9*a+18*z)+.59*sin(15*a-21*z)
   fold=1+wrinkle*surface
   rough=hem*max(0.,1-k*.63)*rng.uniform(-1.,1.)
   p=(x+cos(a)*w*fold,y+sin(a)*d*fold,z+rough+wrinkle*.22*sin(4*a+k*.64))
   add(p,bn,m,uv)
   if k:
    i=start+k*n+j;f=start+k*n+((j+1)%n)
    face(i-n,f-n,f,i)
 face(*reversed(range(start,start+n)));face(*range(start+(len(rows)-1)*n,start+len(rows)*n))
def strip(points,r,bn,m):
 for i in range(len(points)-1):
  cone(points[i],points[i+1],r,r,bn,m,6)
begin()
if suit:
 # Lightweight breathable hood with recessed rim, gas filter and fasteners.
 for j,(w,h,y) in enumerate([(.095,.135,.117),(.103,.146,.122),(.127,.177,.10),(.148,.193,.018),(.148,.195,-.046),(.134,.194,-.137),(.081,.146,-.182),(.007,.019,-.206)]):
  for k in range(40):
   a=k*math.tau/40
   hcol=helmet if j<1 else fabric
   add((w*sin(a),y+.008*cos(6*a),1.645+h*cos(a)),"Head",hcol,lambda p:cloth_uv((p[0]+.015,p[1],1.29+(p[2]-1.61)*.57)))
   i=j*40+k;nexti=j*40+(k+1)%40
   if j:face(i-40,i,nexti,nexti-40)
 if number==7:
  loft([(1.515,0,.097,.04,.031),(1.54,0,.117,.072,.054),(1.572,0,.124,.088,.061),(1.621,0,.118,.069,.061),(1.658,0,.121,.023,.026)],'Head',helmet,n=22,wrinkle=.004)
  for s in (-1,1):
   for j in range(6):
    cone((s*(.047+.008*j),.137+j*.007,1.575-j*.004),(s*(.055+.008*j),.144+j*.007,1.571-j*.004),.038,.037,'Head',helmet if j%2==0 else iron,20)
   cone((s*.106,.188,1.545),(s*.112,.195,1.542),.036,.031,'Head',helmet,18)
  cone((0,.169,1.576),(0,.205,1.576),.029,.026,'Head',helmet,22)
  for j in range(5):cone((-.019,.206,1.558+j*.009),(.019,.206,1.558+j*.009),.0015,.0015,'Head',iron)
else:
 # Uneven strands follow the cranial silhouette before falling into loose curls.
 natural=mat('Strands',(.012,.009,.007) if number not in (8,9) else (.049,.033,.021),0,.82)
 highlights=mat('Grey ends',(.051,.042,.032) if number not in (8,9) else (.112,.106,.102))
 if hairlen:
  if hairlen>.15:
   orb('Crown',(0,-.038,1.766),(.093,.121,.043),'Head',natural)
  for k in range(220 if hairlen>.15 else 87):
   a=rng.uniform(.72,5.51)
   length=hairlen*rng.uniform(.69,1.14)
   if hairlen>.15 and k%7==0:a=rng.uniform(-.87,.88);length=rng.uniform(.051,.093)
   u=sin(a);v2=cos(a)
   start=Vector((.021*u,-.017+.026*v2,1.795+rng.uniform(-.012,.013)))
   r0=rng.uniform(.0015,.0067)
   col=highlights if k%11==0 else natural
   for j in range(8):
    h=j/7.
    end=Vector(((.096+.007*h)*u+.008*sin(h*9+a*6),-.018+.134*v2+.008*sin(h*11+a*7),1.749-length*h))
    if j==0:end=start.lerp(end,.76)+Vector((0,0,.019))
    cone(start,end,r0*(1.-h*.77),r0*(.87-h*.84),'Head',col,3)
    start=end
# Preserve the MPFB UV face and its jaw as part of the detachable cranium.
if len(vv):parts.append(flush("Hair"))
bpy.ops.object.select_all(action="DESELECT")
for op in parts:op.select_set(True)
bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.join();bpy.context.object.name='Skull'
begin()
# Tunic, folds and collar, with graded weights above the waist.
waist=.837 if tailored else .927 if not suit else .96
S=.953 if female else 1.046 if suit else .94 if skull else 1.
rows=[(z,0,0,w*S,d*S) for z,w,d in [(waist,.198,.157),(waist+.055,.187,.144),(.986,.183,.137),(1.017,.19,.144),(1.058,.175,.133),(1.078,.187,.149),(1.121,.173,.132),(1.18,.182,.137),(1.216,.196,.146),(1.248,.193,.144),(1.302,.204,.149),(1.366,.215,.154),(1.43,.218,.14),(1.469,.179,.124),(1.508,.081,.088)]]
loft(rows,chest,fabric,cloth_uv,n=40,wrinkle=.035,hem=.008 if suit else (.053 if tailored else .039))
loft([(1.451,0,0,.09,.097),(1.515,0,.003,.075,.075),(1.563,0,.018,.065,.066),(1.612,0,.022,.066,.071)],lambda p:weights('Spine','Head',(p[2]-1.50)/.077),flesh,torso_skin,wrinkle=.023)
loft([(.78,0,0,.142,.118),(.84,0,0,.18,.129),(.91,0,0,.188,.133),(1.01,0,0,.154,.117)],'Pelvis',fabric if suit else pants,pants_uv)
if suit:
 loft([(1.408,0,0,.165,.144),(1.456,0,-.015,.181,.177),(1.501,0,-.03,.152,.147)],"Spine",fabric,cloth_uv,n=34,wrinkle=.044)
 loft([(.961,0,0,.196,.152),(1.002,0,0,.194,.151)],"Pelvis",helmet,n=36,wrinkle=.008)
 cone((0,.155,.96),(0,.155,1.008),.028,.028,'Pelvis',brass,6)
else:
 for s in [-1,1]:
  # Folded lapel panel, stitched edge.
  i=len(vv)
  for x,y,z in [(s*.025,.156,1.233),(s*.136,.114,1.419),(s*.117,.136,1.455),(s*.165,.092,1.48),(s*.072,.061,1.517),(s*.071,.136,1.382)]:
   add((x,y,z),'Spine',fabric,cloth_uv)
  for triangle in [(0,1,5),(1,2,5),(2,3,4),(2,4,5)]:
   face(*(i+t for t in (triangle if s<0 else triangle[::-1])))
  cone((s*.135,.115,1.421),(s*.027,.158,1.233),.0032,.0023,'Spine',seam,4)
 for k in range(4):cone((0,.141,1.047+k*.047),(0,.153,1.047+k*.047),.005,.005,chest,brass,8)
for s,n in [(-1,'L'),(1,'R')]:
 a,b,t,u=['Arm_'+n,'Forearm_'+n,'Thigh_'+n,'Shin_'+n]
 def shoulder(p):return weights("Spine",a,(abs(p[0])-.126)/.11+max(0,1.409-p[2])*4)
 loft([(z,s*x,0,r,r*1.08) for z,x,r in [(1.086,.263,.077),(1.123,.261,.079),(1.15,.258,.081),(1.162,.258,.072),(1.198,.248,.085),(1.234,.243,.082),(1.30,.239,.083),(1.38,.22,.091),(1.43,.211,.087),(1.463,.20,.068),(1.478,.182,.042)]],shoulder,fabric,sleeve_uv,wrinkle=.052,hem=.012)
 cone((s*.263,0,1.107),(s*.263,0,1.089),.054,.063,a,wound,18)
 if suit:
  cone((s*.237,0,1.298),(s*.241,0,1.262),.093,.091,a,helmet,18)
  cone((s*.238,0,1.289),(s*.24,0,1.277),.094,.093,a,brass,18)
 def hip(p):return weights("Pelvis",t,(.917-p[2])/.134)
 loft([(z,s*.109,0,w,w*1.12) for z,w in [(.463,.077),(.507,.088),(.535,.078),(.571,.088),(.607,.084),(.635,.097),(.741,.109),(.78,.108),(.84,.113),(.917,.104)]],hip,fabric if suit else pants,pants_uv,wrinkle=.047,hem=.015)
 cone((s*.109,0,.477),(s*.109,0,.458),.044,.056,t,wound)
flush('Trunk')
for s,n in [(-1,'L'),(1,'R')]:
 a,b,t,u=['Arm_'+n,'Forearm_'+n,'Thigh_'+n,'Shin_'+n];w='Wrist_'+n
 begin()
 cuff=.853 if suit else .906 if number in (10,11,8) else rng.uniform(.946,1.048)
 loft([(z,s*x,h,r,.96*r) for z,x,h,r in [(cuff,.277,.012,.057),(cuff+.024,.276,.01,.062),(max(1.013,cuff+.046),.27,.008,.069),(1.091,.267,.002,.078),(1.116,.264,.001,.076),(1.15,.257,0,.058)]],b,fabric,sleeve_uv,wrinkle=.056,hem=.008 if suit else .026)
 loft([(.836,.279*s,.016,.034,.036),(.875,.279*s,.016,.036,.034),(.965,.271*s,.011,.044,.047),(1.051,.265*s,.005,.056,.055),(1.12,.263*s,0,.053,.055)],b,flesh,arms_skin,wrinkle=.012)
 # Preserve fingers, palm and nail topology from the corresponding MPFB hand.
 wr=np.array([4.88,2.63,2.07]);el=np.array([3.55,3.90,.19])
 ax=(wr-el)/np.linalg.norm(wr-el)
 lat=np.cross(ax,[0,0,1.]);lat/=np.linalg.norm(lat);wid=np.cross(ax,lat)
 dest=(v-wr)@np.column_stack([lat,wid,ax])
 chosen=(v[:,0]>3.7)&(dest[:,2]>-.368)
 handfaces=[row for row in faces if all(chosen[i] for i,j in row)]
 table={}
 for row in handfaces:
  for i,j in row:
   if i in table:continue
   x,y,z=dest[i]
   curve=max(z-1.05,0)**2
   p=(s*(.28-.087*x-.042*curve),.016-y*.092+.008*curve,.855-z*.096+.008*curve)
   table[i]=add(p,weights(b,w,(.876-p[2])/.05),helmet if suit else flesh,arms_skin)
  face(*(table[i] for i,j in (row[::-1] if s==1 else row)))
 flush("Forearm_"+n+"_mesh")
 begin()
 loft([(z,.111*s,0,r,r*1.13) for z,r in [(.147,.055),(.21,.062),(.263,.074),(.284,.067),(.306,.074),(.391,.084),(.442,.078),(.481,.084),(.5,.086),(.536,.076)]],u,fabric if suit else pants,pants_uv,wrinkle=.043)
 foot='Foot_'+n
 def ankle(p):return weights(foot,u,(p[2]-.091)/.084)
 loft([(.021,s*.112,.05,.077,.143),(.054,s*.112,.054,.078,.147),(.079,s*.112,.055,.076,.143),(.107,s*.112,.037,.075,.111),(.136,s*.112,.009,.072,.083),(.185,s*.112,0,.068,.071),(.231,s*.112,0,.082,.084)],ankle,leather,n=24,wrinkle=.014)
 loft([(.009,s*.112,.052,.079,.149),(.032,s*.112,.052,.08,.15),(.039,s*.112,.052,.077,.148)],foot,helmet,n=24,wrinkle=.006)
 for j in range(5):
  cone((s*.077,.147-j*.015,.088+j*.014),(s*.148,.145-j*.015,.092+j*.014),.003,.003,ankle,seam,4)
 flush('Shin_'+n+'_mesh')

