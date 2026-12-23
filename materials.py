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
with concurrent.futures.ThreadPoolExecutor(5) as pool:
 list(pool.map(pack,[('floor','concrete_floor_damaged_01','2k'),('wall','concrete_wall_004','2k'),('steel','rusty_painted_metal','1k'),('slab','concrete_slab_wall_02','2k'),('tile','concrete_block_wall_02','1k')]))
for folder,font in [('barlowcondensed','BarlowCondensed-Bold'),('ibmplexmono','IBMPlexMono-Medium')]:
 base='https://raw.githubusercontent.com/google/fonts/main/ofl/'+folder+'/'
 get(base+font+'.ttf',font+'.ttf')
 get(base+'OFL.txt',folder+'.txt')
