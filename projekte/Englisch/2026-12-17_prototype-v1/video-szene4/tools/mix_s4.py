#!/usr/bin/env python3
"""Build a scene-4 cue sheet at frame resolution, mix existing dialogue and local Foley."""
from pathlib import Path
import argparse, json, math, subprocess, wave
import numpy as np
from scipy import signal
P=Path(__file__).resolve().parents[1]
a=argparse.ArgumentParser()
a.add_argument('--planning',action='store_true',help='write silent, estimated scene timing for preview before all voices arrive')
a.add_argument('--allow-missing',action='store_true',help='render received voices with explicit gaps; delivery must disclose missing lines')
opt=a.parse_args()
FPS,SR=24,48000
T=SR//FPS
shots=json.loads((P/'shots-source.json').read_text())
script=json.loads((P/'lines-source.json').read_text())
default=dict.fromkeys(range(1,52),2.6)
# Finite holds and transitions are editorial choices; dialogue-driven durations grow to fit the take.
default.update({1:3.0,2:7.7,3:1.55,4:2.0,5:1.0,6:7,7:2.0,8:3.4,9:5.7,10:1.65,11:3.65,12:5.1,13:2.45,
 14:5.6,15:7.9,16:2.1,17:3.6,18:4,19:2,20:2,21:4.15,22:2,23:18,24:2.6,25:1.0,26:2.15,27:.7,28:.7,
 29:1.5,30:7,31:1,32:3,33:2,34:3.6,35:5.15,36:3,37:3.4,38:3.4,39:4.1,40:3.6,41:4.1,42:3.6,43:7.5,
 44:3,45:1,46:4,47:4.3,48:2.55,49:7.2,50:1,51:4})
frames={i:max(1,math.ceil(default[i]*FPS-1e-6)) for i in default}
lead={2:12,3:10,6:38,7:0,8:12,9:10,10:6,11:8,12:15,13:8,14:10,15:15,16:7,17:12,21:48,23:18,
 24:10,25:5,26:9,30:72,34:8,35:13,37:11,38:13,39:14,40:8,41:12,42:10,43:17,47:14,48:15,49:17}
tails={3:11,6:21,13:12,14:12,15:22,16:10,17:15,21:23,23:16,24:13,25:8,26:10,30:20,34:15,35:18,37:14,
 38:12,39:13,40:13,41:17,42:17,43:17,47:21,48:21,49:28}
def decode(path):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-ac','1','-ar',str(SR),'-f','f32le','-']),dtype='<f4').copy()
def envelope(data,n):
 p=np.pad(data,(0,n*T-len(data))).reshape(n,T)
 rms=np.sqrt(np.mean(p*p,axis=1));norm=max(float(np.percentile(rms,93)),.014)
 return [round(float(x),4) for x in np.clip((rms-norm*.072)/(norm*.79),0,1)**.70]
tracks={}; lines={}; missing=[]
for key, shot in shots.items():
 i=int(key); cursor=lead.get(i,10)
 for id in shot['lines']:
  d=P/'public'/'audio'/f'{id}.mp3'
  x=None
  if d.is_file() and d.stat().st_size>0 and not opt.planning:
   x=decode(d)
   if not len(x) or np.max(np.abs(x))<.006:x=None
  if x is None:
   missing.append(id)
   n=max(19,round(len(script[id]['words'].split())*10.0))
   open_=[0.0]*n
  else:
   n=(len(x)+T-1)//T;open_=envelope(x,n)
   peak=float(np.max(np.abs(x)));avg=float(np.sqrt(np.mean(x*x)))
   gain=min(.63/max(.001,peak),.104/max(.009,avg),3.7)
   x=x*gain
   q=min(180,len(x)//12)
   x[:q]*=np.linspace(0,1,q)
   x[-q:]*=np.linspace(1,0,q)
   tracks[id]=x
  lines[id]={'shot':i,'local':cursor,'length':n,'mouth':open_,'role':script[id]['voice']}
  frames[i]=max(frames[i],cursor+n+tails.get(i,12))
  cursor+=n+6
if missing and not(opt.planning or opt.allow_missing):
 raise SystemExit('Missing audible takes, no master written: '+', '.join(missing))
length=sum(frames.values())
duration=[frames[i] for i in range(1,52)]
starts=np.cumsum([0]+duration[:-1]).tolist()
for line in lines.values():line['start']=starts[line['shot']-1]+line['local']
out=P/'out';out.mkdir(exist_ok=True)
stem='Planning' if opt.planning else 'Master'
payload={'fps':FPS,'length':length,'starts':starts,'durations':duration,'lines':lines,'missing':missing,'mode':stem}
(P/'src'/'s4-cues.json').write_text(json.dumps(payload,separators=(',',':'))+'\n')
if opt.planning:print(f'Planning: {length} frames / {length/FPS:.2f} s');raise SystemExit(0)
s0=length*T; mix=np.zeros((s0,2),np.float32)
rng=np.random.default_rng(44701)
def place(at,x,pan=0.0,gain=1.0):
 at=max(0,round(at));b=min(at+len(x),len(mix))
 if b<=at:return
 mix[at:b]+=x[:b-at,None]*np.array([np.sqrt(1-pan),np.sqrt(1+pan)])*gain
def at(shot,local=0):return (starts[shot-1]+local)*T
for id,x in tracks.items():
 l=lines[id];pan={'VANCE':-.14,'VICTOR':.07,'ASSISTANT':.17,'V-1':-.045}.get(l['role'],0)
 place(l['start']*T,x,pan)
def tone(n,hz,decay=0):
 t=np.arange(n)/SR
 return np.sin(2*np.pi*t*hz)*np.exp(-t*decay)
def transient(shot,local,sec,hz,gain,pan=0):
 n=int(SR*sec);t=np.arange(n)/SR;noise=rng.normal(0,1,n)
 colored=signal.sosfilt(signal.butter(2,[160,5100],btype='bandpass',fs=SR,output='sos'),noise)
 x=.48*colored*np.exp(-t*46)+sum(tone(n,f,9+i*4)/2**i for i,f in enumerate(hz))*.4
 place(at(shot,local),x*np.minimum(1,t*1200),pan,gain)
def fabric(shot,local,sec,gain,pan=0):
 n=int(SR*sec);t=np.arange(n)/SR
 raw=signal.sosfilt(signal.butter(2,[210,1750],btype='bandpass',fs=SR,output='sos'),rng.normal(0,1,n))
 place(at(shot,local),raw*np.sin(np.pi*t/sec)**2,pan,gain)
def pad(shot1,local1,shot2,local2,level):
 begin=at(shot1,local1);end=at(shot2,local2);n=end-begin;t=np.arange(n)/SR
 # Diegetic equipment rumble, never a full-film score.
 raw=level*(.65*np.sin(2*np.pi*51*t+.18*np.sin(2*np.pi*.157*t))+.24*np.sin(2*np.pi*77*t)+.18*np.sin(2*np.pi*104*t))
 fade=np.minimum(1,t/.42)*np.minimum(1,(t[-1]-t)/.23)
 place(begin,raw*fade)
pad(2,0,29,round(frames[29]*.62),.023)
transient(4,21,.48,[67,96,185,531],.22,.19)
# The lab hum rises before V-2 appears, LED beat matches a soft pulse.
for sh,loc in [(19,5),(19,37),(21,6),(21,33)]:
 transient(sh,loc,.30,[54,92,155],.025,.27)
fabric(14,15,.20,.030,-.11)
transient(14,min(173,frames[14]-1),.17,[272,561,1080],.035,.13)
transient(27,8,.27,[211,493,1370,2090],.10,.14)
fabric(32,12,.29,.12,-.09);transient(32,47,.48,[74,124,297,409],.14,-.02)
fabric(33,16,.47,.095,-.08);fabric(34,28,.32,.052,-.08)
# A single human-like breath Foley without words; no model invocation.
for local,sec,gain in [(14,.64,.06),(49,.40,.038)]:fabric(36,local,sec,gain)
transient(45,14,.12,[292,615,1324],.066,.18)
n=int(SR*3.1);t=np.arange(n)/SR
wind=.033*signal.chirp(t,370,t[-1],45,method='logarithmic')*np.sin(np.pi*t/3.1)**1.5
place(at(46,8),wind,.10)
# Distant, abstract siren response with quick attenuation.
t=np.arange(SR*2)/SR;hz=520+55*np.sin(2*np.pi*1.12*t)
ev=.017*np.sin(2*np.pi*np.cumsum(hz)/SR)*np.sin(np.pi*t/2)**2
place(at(46,39),ev,-.65)

transient(47,min(frames[47]-12,max(68,frames[47]-22)),.35,[68,212,443],.08,-.63)
transient(50,13,.22,[160,490,772],.035,.10)
# The title types on at the same individual frame beats as PartA.ProofTitle.
# Keep the tiny physical clicks subordinate to their visual cue, after other RNG draws.
for j,loc in enumerate((5,7,9,13,16,19,21,24,27,29,32,35,38,42,45,48)):
 if j not in (4,10):  # spacebar is represented by its own slightly lower click below
  transient(1,loc,.057,[510+22*(j%3),1150,2110],.035-.004*(j%4),.015)
 else:
  transient(1,loc,.045,[382,815,1370],.021,.015)
# Perspective cue at the real contact frames of the two actors, attenuated into the doorway.
for j,(left,right) in enumerate([(19,19),(30,30),(40,40),(51,51),(59,61),(68,69),(75,76),(82,84)]):
 transient(47,left,.148,[71,127,254],.047-.0041*j,-.36-j*.062)
 transient(47,right,.119,[93,149,280],.030-.0026*j,-.24-j*.045)
mix[at(51):]=0
peak=float(np.max(np.abs(mix)));mix*=min(1,.89/max(.001,peak))
with wave.open(str(out/'scene-4-mix.wav'),'wb') as ww:
 ww.setnchannels(2);ww.setsampwidth(2);ww.setframerate(SR);ww.writeframes(np.int16(np.clip(mix,-1,1)*32767).tobytes())
print(f'{length} frames / {length/FPS:.2f} s, {len(tracks)}/34 voices, peak {peak:.3f}.')
print('missing:',', '.join(missing))
