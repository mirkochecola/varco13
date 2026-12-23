from pathlib import Path
import requests,hashlib,time,concurrent.futures as cf
names="portable_generator hanging_industrial_lamp industrial_wall_lamp metal_office_desk desk_lamp_arm_01 ladder_sectioned_01".split()
def fetch(url,md=None):
 for t in range(3):
  try:
   r=requests.get(url,timeout=22,headers={'User-Agent':'LocalVarco13/1.0'})
   r.raise_for_status()
   if md:assert hashlib.md5(r.content).hexdigest()==md
   return r
  except Exception as e:
   if t==2:raise
   time.sleep(1)
def pack(name):
 try:
  dest=Path("game/assets/props",name)
  stuff=fetch("https://api.polyhaven.com/files/"+name).json()["gltf"]["1k"]["gltf"]
  files=dict(stuff['include']);files[name+'.gltf']=stuff
  for fname,data in files.items():
   f=dest/fname
   assert f.resolve().is_relative_to(dest.resolve())
   f.parent.mkdir(parents=True,exist_ok=True)
   if not f.exists():f.write_bytes(fetch(data['url'],data['md5']).content)
  print('READY',name,flush=True)
 except Exception as e:print('FAILED',name,e,flush=True)
with cf.ThreadPoolExecutor(5) as pool:list(pool.map(pack,names))

from pathlib import Path
import requests,concurrent.futures,hashlib,time
d=Path('game/assets')
def get(url,name,md=None):
 p=d/name
 for i in range(3):
  try:
   if not p.exists():
    r=requests.get(url,timeout=30,headers={'User-Agent':'LocalVarco13/1.0'})
    r.raise_for_status()
    if md:assert hashlib.md5(r.content).hexdigest()==md
    p.write_bytes(r.content)
   print(name,p.stat().st_size)
   return
  except Exception as e:print(e);time.sleep(1)
def pack(args):
 name,src,res=args
 a=requests.get('https://api.polyhaven.com/files/'+src,headers={'User-Agent':'LocalVarco13/1.0'},timeout=15).json()
 for stream,tag in [('Diffuse','color'),('nor_gl','normal'),('Rough','rough')]:
  s=a[stream][res]['jpg']
  get(s['url'],name+'_'+tag+'.jpg',s['md5'])

with concurrent.futures.ThreadPoolExecutor(4) as pool:
 list(pool.map(pack,[('asphalt','worn_asphalt','2k'),('enamel','blue_metal_plate','1k'),('hangar','hangar_concrete_floor','2k'),('peeling','peeling_painted_wall','2k'),('foundry','factory_wall','2k'),('grate','metal_grate_rusty','1k'),('mortar','factory_brick','1k')]))
