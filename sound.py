import numpy as np,soundfile as sf
from scipy.signal import butter,sosfilt
from pathlib import Path
out=Path('game/assets')
r=np.random.default_rng(42)
rate=24000
def wave(name,duration,func,reverb=False):
 global t
 t=np.arange(int(rate*duration))/rate
 v=func()
 if reverb:
  for i in [1643,2249,3521,4255,6092]:
   v[i:]+=v[:-i]*r.uniform(.12,.32)
 v=v/max(abs(v))*np.clip((duration-t)*16,0,1)*np.clip(t*550,0,1)
 sf.write(out/(name+'.wav'),v*.92,rate,subtype='PCM_16')
def s(f):return np.sin(t*2*np.pi*f)
def e(tau):return np.exp(-t/tau)
def noise(hz,lo=30):
 return sosfilt(butter(3,[lo,hz],fs=rate,output='sos',btype='bandpass'),r.normal(size=len(t)))*np.sqrt(rate/hz)
wave("room",12,lambda:noise(140)*.06+noise(2800)*.009+.19*s(48)+.09*s(98)+.05*s(300)*(1+s(.25))+.06*s(76)+.09*s(51))
wave("shot",1.3,lambda:np.tanh(1.7*noise(6800)*e(.026)+1.2*noise(740)*e(.078)+1.9*s(86+104*e(.018))*e(.107))+.18*noise(380)*e(.29),True)
wave("buck",1.65,lambda:np.tanh(2.6*noise(4800)*e(.062)+1.3*noise(640)*e(.13)+2.2*s(62+133*e(.022))*e(.17))+.2*noise(240)*e(.42),True)
wave("step",.41,lambda:noise(240)*e(.046)+noise(1800)*e(.086)*.24+s(95)*e(.063))
wave("snap",.28,lambda:(s(670)+s(1407)+noise(6800)*2)*e(.016)+noise(995)*e(.047))
wave("hit",.41,lambda:noise(450)*e(.06)+noise(4500)*e(.024)*.33+s(93)*e(.07))
wave("howl",1.6,lambda:(noise(940)*.16+sum(s((92+10*s(1.7)+14*e(.2))*k)/k**.64 for k in range(1,11)))*np.sin(t*1.95)**2,True)
wave("alarm",2.4,lambda:(s(328)+.5*s(655)+s(159)*.7+noise(470)*.25)*(.6+.4*s(3))*e(.8),True)
wave("power",1.3,lambda:(s(48)+.42*s(190+45*t)+noise(810)*.34)*e(.41),True)
wave("tone",.5,lambda:(s(690)+s(920))*e(.085))
