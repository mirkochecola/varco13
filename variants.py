from pathlib import Path
src=Path(__file__).parent
import sys
a=(src/'host.py').read_text()
for i in [9,2,7,1,6,8]:
 def make(number):
  global num
  num=number
  script=a.replace("exec((src/'rig.py').read_text())","exec((src/'sculpt.py').read_text())\nexec((src/'rig.py').read_text())")
  script=script.replace("src/'host.blend'","src/f'z{number}.blend'").replace("assets/'host.glb'","assets/f'z{number}.glb'")
  exec(script,dict(__file__=__file__,number=number))
 make(i)

