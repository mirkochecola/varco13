from faster_whisper import WhisperModel
from pathlib import Path
import json
a=json.loads(Path("studio/input_audio.json").read_text())
m=WhisperModel('base',device='cpu',compute_type='int8',local_files_only=True,cpu_threads=4)
with open("prove/trascrizioni.txt",'w',encoding='utf-8') as f:
 for i in [7,6,8,9,10,52,29,39,33,4,0,1,2]+[k for k in range(len(a)) if k not in [7,6,8,9,10,52,29,39,33,4,0,1,2]]:
  parts,info=m.transcribe(a[i],language="it" if i>4 or i==3 else None,beam_size=2)
  print(i,info.language,''.join(p.text for p in parts),file=f,flush=True)
