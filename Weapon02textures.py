import requests,hashlib
from pathlib import Path
src=Path(__file__).parent
def get(u):
 r=requests.get(u,timeout=25,headers={'User-Agent':'LocalVarco13/1.0'})
 r.raise_for_status()
 return r
for id in ['lacquered_cherry_wood','denim_fabric_03','metal_plate_02','brown_leather']:
 a=get('https://api.polyhaven.com/files/'+id).json()['Diffuse']['1k']['jpg']
 b=get(a['url']).content
 assert hashlib.md5(b).hexdigest()==a['md5']
 (src/('Weapon02'+id+'.jpg')).write_bytes(b)
 print(id,len(b))
