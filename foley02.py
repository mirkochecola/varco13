import soundfile as sf, numpy as np, requests,json,io
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
base="https://raw.githubusercontent.com/buddingmonkey/FreeFirearmsSFXLibrary/beb2f4041f3d6740fa0aeaf0e71159bd65a78c1b/"
root=Path('studio/sfx');root.mkdir(exist_ok=True)
paths=json.load(open('studio/shots.json'))
def fetch(job):
 k,i,url=job
 f=root/(str(k)+'_'+str(i)+'.wav')
 try:
  if not f.exists():
   r=requests.get(base+url,timeout=22);r.raise_for_status()
   f.write_bytes(r.content)
  a,s=sf.read(f)
  b=np.abs(a)
  print(f.name,url,round(len(a)/s,2),round(float(b.max()),3),round(float(b.mean()),4),flush=True)
 except Exception as e:print(e)
r=requests.get(base+'LICENSE',timeout=18)
r.raise_for_status()
(root/'LICENSE').write_text(r.text)
jobs=[]
for k,cat in enumerate(['AR-15','PPSh','Mossberg','AK-47','SKS','Carl Gustav M45','1911']):
 subset=[p for p in paths if p.split('/')[1]==cat]
 for i,e in enumerate(subset[:7]+subset[-3:]):jobs.append((k,i,e))
with ThreadPoolExecutor(7) as pool:list(pool.map(fetch,jobs))
