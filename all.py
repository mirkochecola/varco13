from pathlib import Path
src=Path(__file__).parent
import sys
a=(src/'host.py').read_text()
for i in [2,9,7,6,8,1,10,11,12]:
 def make(number):
  global num
  num=number
  script=a.replace("exec((src/'rig.py').read_text())","exec((src/'sculpt.py').read_text())\nexec((src/'rig.py').read_text())")
  script=script.replace("src/'host.blend'","src/f'z{number}.blend'").replace("assets/'host.glb'","assets/f'z{number}.glb'")
  if number==12:
   script=script.replace(".29+.085*v",".68+.109*v").replace("1.02+.46*q","1.24+.92*q").replace(".69-.59*q",".93-.91*q").replace("-.23+.085*q","-.56+.12*q")
  elif number in (10,11):
   script=script.replace(".164*v)",".35+.083*v)").replace(".69-.59*q",".33-.31*q")
  exec(script,dict(__file__=__file__,number=number))
 make(i)

