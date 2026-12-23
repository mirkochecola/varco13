from pathlib import Path
import soundfile as sf,json,numpy as np,scipy.signal as sig
out=Path('game/assets/radio');out.mkdir(exist_ok=True)
rate=24000
rng=np.random.default_rng(35832)
def load(p):
 x,s=sf.read(p)
 if x.ndim==2:x=x.mean(axis=1)
 return sig.resample_poly(x,rate,s)
def norm(x):return x/(np.max(np.abs(x))+1e-8)
def save(tag,x):
 x=np.tanh(norm(x)*1.42)
 sf.write(out/(tag+'.wav'),x,rate)
voices=json.loads(Path('studio/input_audio.json').read_text(encoding="utf-8"))
for i,f in enumerate(voices):
 if i in (1,8,9,10,41,42,43,44):continue
 x=load(f)
 if i==0:x=x[:int(6.08*rate)]
 a=np.where(abs(x)>.018)[0]
 if len(a):x=x[max(0,a[0]-1050):a[-1]+3100]
 x=sig.sosfilt(sig.butter(2,[95,9400],fs=rate,btype='bandpass',output='sos'),x)
 x=np.tanh(x*min(8,.129/(np.std(x)+.0001)))
 sf.write(out/('v%02d.ogg'%i),x,rate,format='OGG',subtype='VORBIS')
def noise(t,f=1300):return norm(sig.sosfilt(sig.butter(2,f,fs=rate,output='sos'),rng.normal(size=len(t))))
def s(t,f):return np.sin(np.pi*2*t*f)
def wave(d):return np.arange(int(rate*d))/rate
def echo(x):
 for j in [1734,2610,3325,6800]:x[j:]+=x[:-j]*.19
 return x
for i in range(5):
 t=wave(24);y=np.zeros_like(t);f=[43.65,46.25,41.2,38.89,36.71][i]
 for j,v in enumerate([1.,1.5,2.,2.997,4.03]):y+=s(t,f*v+.04*np.sin(t*.91+j))*(.5+.45*s(t,.11+j*.023))/(j+2)
 for j in range(12+i*2):
  a=int(rate*24*j/(12+i*2));u=t[:len(y)-a]
  y[a:]+=s(u,f+40*np.exp(-u*16))*np.exp(-u*5)*.8
 y+=noise(t,285)*.46
 save('score'+str(i),y*np.clip(2*t,0,1)*np.clip((24-t)*2,0,1))
t=wave(2.4)
save("blast",echo(np.tanh((4*noise(t,540)+s(t,46+60*np.exp(-28*t)))*np.exp(-t*3.35)+noise(t,8900)*np.exp(-t*19)*8)))
save('ring',echo((.5*s(t,3569)+noise(t,7800)*3*np.exp(-t*18))*np.exp(-t*1.63)))
for i in range(3):
 x=load(voices[[0,31,53][i]])[:rate*5]
 t=wave(1.72)
 start=int(np.argmax(np.abs(sig.fftconvolve(abs(x),np.ones(8000),'same'))))
 z=x[max(0,start-8000):start+18600]
 v=norm(sig.resample(z,len(t)))
 y=norm(noise(t,480)+noise(t,1220)*.4+s(t,64+i*16+6*s(t,1.35))*.32)
 save('snarl'+str(i),echo(np.tanh((y+v*.63)*3)*np.sin(np.pi*t/1.72)**1.56))
for i,(name,f) in enumerate([('loot',760),('perk',420),('swish',3200),('equip',1280),('bandage',1700),('roll',420),('metal',3000),('open',580),('geiger',6200)]):
 t=wave(.79);n=noise(t,f)
 y=n*np.exp(-t*27)
 if name=='perk':y=sum(np.where(t>j*.106,s(t,p)*np.exp(-np.maximum(0,t-j*.106)*8),0.) for j,p in enumerate([391,493,587,784]))
 elif name=='geiger':y=n*np.exp(-t*340)
 elif name=='swish':y=n*np.exp(-((t-.18)*14)**2)
 elif name=='bandage':y=n*np.exp(-t*3)*np.abs(s(t,3.8))
 else:y=echo(y+np.roll(y,2100)*.61+s(t,f*.42)*np.exp(-t*24)*.22)
 save(name,y)
for k in range(7):
 files=list(Path("studio/sfx").glob(str(k)+"_*.wav"))
 if not files:continue
 best=0
 for p in files:
  x=load(p)
  n=np.argmax(abs(x))
  power=np.std(x[n:n+3600])/(np.std(x[max(0,n-6000):n])+.009)
  if power>best:
   best=power
   sample=x[max(0,n-720):n+28000];src=p
 t=wave(1.28)
 x=np.zeros(len(t));x[:len(sample)]=norm(sample)
 x*=np.exp(-np.maximum(t-.153,0)*5)
 y=load('game/assets/buck.wav' if k in [2,3,5] else 'game/assets/shot.wav')
 x+=np.pad(y,(0,max(0,len(x)-len(y))))[:len(x)]*.27
 save("gun"+str(k),echo(x))
 print(k,src,best)

