# Landmark projection in rest space, followed by deformations. Photos stay unchanged.
refs={10:(642,74,693,82,656,138),11:(240,106,275,79,294,134),12:(218,113,282,105,252,196),1:(174,215,275,204,238,322),2:(220,123,263,123,244,175),6:(548,253,676,198,666,347),7:(218,113,282,105,252,196),8:(167,130,243,103,216,213),9:(938,347,1254,438,984,790)}
lx,ly,rx,ry,mx,my=refs[number]
def photo(n):return bpy.data.images.load(str(next((src/'fonti').glob(str(n)+'.*'))),check_existing=True)
face=photo(10 if number==11 else (7 if number==12 else number))
node.image=face
fw,fh=face.size
def project(co):
 x,y,z=co
 bend=min(1.,max(0.,(1.692-z)/.092))
 u=-x/.078
 if abs(u)>.49:u=math.copysign(.49+(abs(u)-.49)*.646,u)
 u=max(-.97,min(.97,u))
 cx=(lx+rx)*.5
 cy=(ly+ry)*.5
 xx=cx+u*(rx-lx)+(mx-cx)*bend
 yy=cy+u*(ry-ly)+(1.692-z)/.092*(my-cy)
 return max(.05,min(.95,xx/fw)),1.-max(.035,min(.963,yy/fh))
for poly in mesh.polygons:
 for idx in poly.loop_indices:
  co=mesh.vertices[mesh.loops[idx].vertex_index].co
  tex.data[idx].uv=project(co)
# Slacken jaw, hollow cheeks, asymmetrical brows.
for pt in mesh.vertices:
 co=pt.co;x,y,z=co
 if y>.045:
  co.y-=.016*math.exp(-((abs(x)-.061)/.026)**2-((z-1.64)/.034)**2)
  co.z-=.013*max(0,min(1,(1.611-z)/.02))
  if number in (2,1):co.x*=.94
  if number==7:co.y-=.024*math.exp(-(x/.019)**2-((z-1.643)/.03)**2)
sclera.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.51,.49,.42,1)
ocular.inputs['Emission Color'].default_value=(.48,.53,.42,1)
ocular.inputs['Emission Strength'].default_value=.86
ocular.inputs['Base Color'].default_value=(.46,.51,.5,1)
suit=number in [6,7]
civil=not suit
def textured(name,index):
 m=mat(name,(1,1,1))
 nt=m.node_tree;t=nt.nodes.new("ShaderNodeTexImage");t.image=photo(index)
 nt.links.new(t.outputs['Color'],nt.nodes.get("Principled BSDF").inputs['Base Color'])
 return m
fabricpic=textured('Boiler' if suit else 'Shirt', (3 if number==7 else 4) if suit else (10 if number in (10,11) else 5))
def suit_uv(p):
 x,y,z=p
 if number in (10,11):
  return ((693 if number==10 else 330)-x*388)/1000,1-(226+(1.51-z)*664)/1280
 if not suit:
  cx,cy= ((428,145) if number in [9,1] else (229,175))
  return (cx-x*254)/739,1-(cy+(1.51-z)*315)/415
 if number==7:return (.514-max(-.19,min(.19,x))*.65,1-(.281+(.0+1.51-z)*.422))
 return (.454-max(-.16,min(.16,x))*.57,1-(.27+(1.51-z)*.45))
for o in list(parts):
 tag=o.name.split('.')[0]
 if tag in ['Nail','Collar','Stain','Scab','Mouth','Tooth'] or civil and tag in ['Band','Radio','Harness','Hood','Strap','Grid','Stripe','Knee','Cargo','Belt','Lock','Zip']:
  parts.remove(o);bpy.data.objects.remove(o,do_unlink=True);continue
 if tag in ['Jacket','Shoulder','Sleeve','Elbow']:
  o.data.materials[0]=fabricpic
  layer=o.data.uv_layers.active or o.data.uv_layers.new()
  for f in o.data.polygons:
   for idx in f.loop_indices:
    p=o.data.vertices[o.data.loops[idx].vertex_index].co
    layer.data[idx].uv=suit_uv(p)
 if tag in ['Hand','Finger','Thumb','Arm']:
  if suit:o.data.materials[0]=boot
 if suit and tag in ['Shin','Pants','Pelvis','Cargo']:
  o.data.materials[0]=coat
 if tag in ['Hand','Finger','Nail','Thumb']:
  for pt in o.data.vertices:
   pt.co.y+=.019*math.sin(42*pt.co.z)
 if tag=='Iris':
  for pt in o.data.vertices:pt.co.y+=.001
if suit:
 ochre=mat("Hood canvas",(.32,.147,.025),.0,.88)
 # A cowl with an open face aperture.
 vv=[];ff=[];N=36
 for j,(w,h,y) in enumerate([(.102,.156,.121),(.121,.168,.132),(.15,.202,.094),(.166,.213,.04),(.169,.219,-.049),(.14,.203,-.137),(.087,.156,-.19),(.018,.096,-.215)]):
  for k in range(N):
   t=k*math.tau/N
   vv.append((math.sin(t)*w,y+.006*math.cos(7*t),1.655+math.cos(t)*h))
   if j:ff.append(((j-1)*N+k,j*N+k,j*N+(k+1)%N,(j-1)*N+(k+1)%N))
 data=bpy.data.meshes.new("Cowl");data.from_pydata(vv,[],ff)
 ho=bpy.data.objects.new('Cowl',data);bpy.context.collection.objects.link(ho)
 bpy.ops.object.select_all(action="DESELECT");ho.select_set(True);bind(ho,"Head",ochre)
 ho.data.materials.append(boot)
 for k,f in enumerate(data.polygons):f.material_index=int(k<N);f.use_smooth=True
 if number==7:
  orb("Respirator",(0,.129,1.614),(.09,.073,.065),"Head",boot)
  for s in (-1,1):
   cylinder('Filter',(s*.048,.154,1.61),(s*.098,.196,1.59),.041,.046,"Head",iron)
   cylinder('Mouthpiece',(s*.092,.192,1.592),(s*.105,.202,1.588),.043,.036,"Head",boot)
  cylinder('Valve',(0,.19,1.614),(0,.22,1.614),.038,.036,"Head",boot)
else:
 hairtone=mat("Hair",(.018,.013,.012) if number in (1,2,10,11) else (.084,.07,.058))
 strand=mat("Hair lit",(.052,.036,.022) if number in (1,2,10,11) else (.173,.154,.118))
 rng.seed(number)
 # Clumps built around the temporal ridge; taper individual strands.
 for k in range(83 if number in (1,2,10,11) else 38):
  a=rng.uniform(.85,5.46)
  u=math.sin(a);v=math.cos(a)
  tail=rng.uniform(.22,.38) if number in (2,10) else rng.uniform(.11,.20) if number==1 else rng.uniform(.03,.113)
  if number in (8,9) and abs(a-3)>2:continue
  t=Vector((.052*u,-.02+.039*v,1.82+rng.uniform(-.01,.028)))
  r0=rng.uniform(.002,.009);wmat=strand if k%4==0 else hairtone
  for j in range(4):
   h=j/3
   b=Vector(((.103+.016*h)*u+rng.uniform(-.008,.008),-.02+.144*v+rng.uniform(-.007,.007),1.776-h*tail))
   cylinder('Fibre',t,b,r0*(1.-h*.73),r0*(.78-h*.74),'Head',wmat)
   t=b
 if number in (1,2,10,11):
  orb('Cap',(0,-.038,1.788),(.099,.137,.072),'Head',hairtone)
 if False:
  for s in (-1,1):
   cylinder('Collar',(s*.101,.076,1.483),(s*.075,.154,1.193),.026,.018,'Spine',fabric)


if number in (10,11,12):
 ash=mat('Jacket trim',(.028,.028,.03))
 for k in (-1,1):
  cylinder('Lapels',(k*.158,.115,1.482),(k*.039,.153,1.124),.033,.013,'Spine',ash)
  for t in range(6):
   z=1.363-t*.052
   if number==12:
    cylinder('Rib',(k*.042,.156,z-.04),(k*.151,.093,z),.009,.005,'Spine',mat('Bone',(.15,.093,.055)))
   if number==11:
    cylinder('Torn edge',(k*(.19-t*.026),.079+t*.009,.953),(k*(.19-t*.026),.079+t*.009,.8-rng.random()*.076),.03,.004,'Pelvis',ash)
 for pt in mesh.vertices:
  pt.co.x*=.86

skinpic=textured('Marbled',9)
for ob in list(parts):
 tag=ob.name.split('.')[0]
 if tag not in ('Hand','Finger','Thumb','Neck','Arm','Pants','Shin','Pelvis'):continue
 dermal=tag in ('Hand','Finger','Thumb','Neck','Arm')
 if suit and not dermal:continue
 if dermal:ob.data.materials[0]=skinpic
 else:ob.data.materials[0]=fabricpic
 layer=ob.data.uv_layers.active or ob.data.uv_layers.new()
 for f in ob.data.polygons:
  for idx in f.loop_indices:
   p=ob.data.vertices[ob.data.loops[idx].vertex_index].co
   if dermal:
    uv=(.65+max(-.071,min(.055,(abs(p.x)-.315)*.74+p.y*.26)),.512+max(-.129,min(.091,(p.z-.832)*.98)))
   elif number in [10,11]:uv=(.708+(abs(p.x)-.12)*.41,.379+p.z*.163)
   else:uv=(.596+(abs(p.x)-.12)*.321,.174+p.z*.278)
   layer.data[idx].uv=uv
for sign,part in [(-1,'L'),(1,'R')]:
 for k in range(4):
  y=.004+k*.023
  z=.75+.019*abs(k-1)
  orb("Fingertip",(sign*(.304+.004*k),y+.019*math.sin(42*z),z),(.0095,.0095,.012),'Forearm_'+part,mat('Nail',(.063,.036,.023),0,.87))
