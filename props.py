from pathlib import Path
import requests,hashlib,time,concurrent.futures as cf
names="old_military_crate ammo_box medical_box long_life_food plastic_bottle_gallon power_box_01 utility_box_02 korean_fire_extinguisher_01 industrial_caged_sconce trashbag concrete_road_barrier_02 metal_jerrycan_green cardboard_box_01 industrial_storage_cart freight_container wheelchair_01 metal_toolbox old_tyre worn_metal_rack portable_searchlight circuit_board industrial_pastic_container boombox barrel_03 small_lpg_tank".split()
names.remove('freight_container')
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
