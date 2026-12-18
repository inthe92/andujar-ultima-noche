"""Hierro de abril. Música original y mezcla. numpy scipy soundfile"""
from pathlib import Path
import numpy as np, soundfile as sf
from scipy import signal
from functools import lru_cache
src=Path(__file__).parent/'muestras'
dest=src.parents[1]/'noche'
R=32000
rng=np.random.default_rng(9987)
def t(d):return np.arange(int(d*R))/R
def noise(u):return rng.standard_normal(len(u))
def filt(x,band,typ='bandpass',n=2):
 return signal.sosfilt(signal.butter(n,band,btype=typ,fs=R,output='sos'),x,axis=0)
def load(f):
 x,sr=sf.read(src/f)
 return signal.resample_poly(x.mean(1),R,sr)
def normalize(x):return x/max(abs(x).max(),1e-6)
def tail(x,d):
 x[-int(R*d):]*=np.linspace(1,0,int(R*d))
 return x
def wav(name,x):sf.write(dest/(name+'.wav'),normalize(tail(x,.04))*.92,R)
def add(a,x,sec,vol=1):
 i=int(sec*R); n=min(len(a)-i,len(x))
 a[i:i+n]+=x[:n]*vol
for sg,f,start in [(False,'cz.wav',.229),(True,'shotty.wav',.133)]:
 x=load(f)[int(R*start):int(R*(start+.86))]
 x=filt(x,65,'highpass')
 u=t(1.05);a=u*0
 add(a,tail(x,.18),0,1.35)
 add(a,signal.resample_poly(x,137 if sg else 91,100),.003,.82)
 a+=filt(noise(u),[70,790 if sg else 2300])*np.exp(-u*(20 if sg else 37))*2.5
 a+=np.sin(2*np.pi*((56 if sg else 91)*u-2.1*np.exp(-55*u)))*np.exp(-u*21)*.71
 a+=noise(u)*np.exp(-u*128)*.64
 for dt,g in [(.067,.17),(.112,.13),(.201,.09),(.315,.06)]:add(a,a.copy(),dt,g)
 if sg:
  for k in [.318,.424]:
   v=t(.14)
   for j in range(3):add(a,(filt(noise(v),[420,6200])+.28*np.sin(v*9200))*np.exp(-55*v),k+j*.012,.39)
 wav('bomba' if sg else 'pistola',np.tanh(a*1.72)*np.exp(-u*.94))
u=t(.61); x=filt(noise(u),[60,1150])*np.exp(-u*13)
for i in range(19):
 v=t(.11)
 add(x,(np.sin(v*(rng.uniform(1300,5200))*np.exp(-v*8))+.62*noise(v))*np.exp(-v*45),rng.random()**2*.42,.23)
wav('impacto',x)
# 3/4, four coplas. Real handclaps are sliced at transients to retain their accents.
beat=60/200
bars=80
n=round(bars*3*beat*R)
mix=np.zeros((n+R*3,2))
def put(x,b,g,pan=0):
 i=round(b*beat*R)
 if i<0:i+=n
 mix[i:i+len(x),:]+=x[:,None]*g*np.sqrt([1-pan,1+pan])
palmas=load('palmas.ogg')
peaks=signal.find_peaks(abs(palmas),height=.12,distance=.21*R)[0]
claps=[tail(palmas[i-260:i+5200].copy(),.026) for i in peaks[:14]]
def freq(m):return 440*2**((m-69)/12)
def wave(u,f):return np.sin(u*2*np.pi*f)
@lru_cache(None)
def guitar(note,d,mode,detune=0):
 u=t(d*beat)
 f=freq(note)*(1+.003*detune)
 def pluck(f,decay):
  phase=2*np.pi*f*(u+.00024*(1-np.exp(-43*u))+.00024*np.sin(32*u)*np.minimum(.75,u))
  x=0
  for k in range(1,min(28,int(12000/f))):
   x+=np.sin(phase*k*(1+.000018*k*k)+.1*k)*np.sin(.68*k)*np.sin(.25*k)*k**(-.81)*np.exp(-(decay+.29*k)*u)
  return x
 if mode=='bass':
  x=np.tanh(2.6*pluck(f,1.9))+wave(u,f)*.45
  x=filt(x,1450,'lowpass')
 elif mode=='nylon':
  x=pluck(f,2.4)
  x+=filt(x,[165,350])*.73+filt(x,[1300,2800])*.25
  x+=noise(u)*np.exp(-u*145)*.045
 else:
  muted=mode=='chug'
  x=pluck(f,13 if muted else 1.4)
  if mode!='lead':x+=.71*pluck(f*1.499,13 if muted else 1.6)+.52*pluck(f*2,11 if muted else 1.5)
  x+=filt(noise(u),[1700,6900])*np.exp(-135*u)*.16
  x=filt(x,95,'highpass')
  x=np.tanh(11*x+.055)
  x=np.tanh(1.75*filt(x,85,'highpass')+.35*x)
  x=filt(x,[82,4250],n=4)
  x+=filt(x,[115,201])*.83+filt(x,[1300,3300])*.70
  if muted:x*=np.exp(-u*7)
 x*=np.minimum(1,u*950)
 return normalize(tail(x,.015))
def riff(m,b,d,mute=False,g=1.):
 for s in [-1,1]:
  put(guitar(m,d,'chug' if mute else 'drive',s),b+.012*s,.49*g,s*.79)
 put(guitar(m-12,d,'bass'),b,.32*g)
def solo(m,b,d,g=.8,metal=False):
 x=guitar(m,d,'lead' if metal else 'nylon')
 put(x,b,g*(.49 if metal else .8),.05)
 put(x,b+.756,g*.12,-.55)
 put(x,b+1.51,g*.072,.59)
u=t(.66)
kick=normalize(wave(u,54)*0+np.sin(2*np.pi*(51*u-2.67*np.exp(-53*u)))*np.exp(-u*13)+noise(u)*np.exp(-u*180)*.22)
snare=normalize(.74*filt(noise(u),[480,10300])*np.exp(-u*12)+.52*wave(u,181)*np.exp(-u*24)+.27*wave(u,344)*np.exp(-u*20))
u=t(1.8)
cym=filt(noise(u),[6200,14100])
crash=normalize(cym*np.exp(-3.3*u))
hat=normalize(cym[:5000]*np.exp(-43*u[:5000]))
chords={45:[52,57,60,64,69],43:[50,55,59,62,67],41:[48,53,57,60,65],40:[47,52,56,59,64]}
phrases=[[76,77,76,74,72,71],[72,71,69,67,71,74],[72,71,69,68,69,72],[71,69,68,65,64,68],
 [69,72,76,81,79,76],[74,79,77,76,74,71],[72,74,72,69,65,69],[68,71,76,77,76,74]]
for i in range(bars):
 b=i*3; part=i//20; j=i%20
 idx=(j//2 if j<16 else j-16)%4
 m=[45,43,41,40][idx]
 heavy=not ((part==0 and j<4) or (part==2 and j<8))
 for k in range(3):
  put(claps[(i%4)*3+k],b+k-.019,.72 if heavy else .92,(-1)**k*.32)
  if heavy:
   put(hat,b+k,.16,.28)
   put(hat,b+k+.5,.105,.32)
 if heavy:
  put(kick,b,.86)
  put(snare,b+1,.75,-.08)
  put(kick,b+2,.65)
  if i%2:put(kick,b+2.5,.57)
  if i%4==0 or j in (4,8,16):put(crash,b,.36,-.18)
  if j%4==3:
   for k in range(3):put(snare,b+2.25+k*.25,.25+.1*k,k*.19)
  if j%4==0 or j>=16:riff(m,b,2.96)
  elif j%2==1:
   riff(m,b,.47,True);riff(m,b+.5,.46,True);riff(m,b+1,1.36);riff(m,b+2.5,.46,True)
  else:
   riff(m,b,1.43);riff(m,b+1.5,.43,True);riff(m,b+2,.44,True);riff(m,b+2.5,.44,True)
 else:
  put(kick,b,.55)
  put(guitar(m-12,2.93,'bass'),b,.21)
 for r in ([0,1,1.5,2.47] if not heavy else [0,1.5]):
  for q,midi in enumerate(chords[m][::1 if r in [0,1] else -1]):
   put(guitar(midi,1.5,'nylon'),b+r+.019*q,(.17 if not heavy else .085),-.43)
 row=phrases[idx+(4 if (j//8+part)%2 else 0)]
 if j>=16:row=phrases[idx]
 lead=part in [1,3] and j>=4
 for ix,(r,d) in enumerate([(0,.96),(1.,.5),(1.5,.48),(2.,.98)] if j%2==0 else [(0,1.45),(1.5,.47),(2,.47),(2.5,.47)]):
  a=row[([0,1,2,3] if j%2==0 else [4,5,4,3])[ix]]
  if j==19:a=[68,65,64,64][ix]
  solo(a,b+r,d,1 if ix==0 else .8,lead)
 if j in [3,11,15]:
  for k,z in enumerate([68,69,71,72]):solo(z,b+2+k*.25,.24,.63)
mix[:len(mix)-n]+=mix[n:]
x=mix[:n]
x=filt(x,[38,13900])
x=np.tanh(x*1.04)*.84
sf.write(dest/'metal.ogg',x,R,format='OGG',subtype='VORBIS')
print('Hierro de abril',len(x)/R,'s',np.mean(x*x)**.5)
