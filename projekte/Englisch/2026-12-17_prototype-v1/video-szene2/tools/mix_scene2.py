#!/usr/bin/env python3
"""Deterministic 24 fps cue sheet and original local Foley for The Rejection."""
import argparse, json, subprocess, wave
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.fft import dct
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--accent",action="store_true",help="mix separately recorded German-accent takes")
parser.add_argument("--opening-only-align",action="store_true",help="prepare Lewis viseme map without changing the mix")
parser.add_argument("--v5",action="store_true",help="new V-1 performance and location Foley")
args=parser.parse_args()
if args.v5:
    args.accent=True
assets=ROOT/"public/foley-v5"
FPS=24
SR=48000
UNIT=SR//FPS
base=[96,96,103,80,223,105,190,100,83,28,75,173,79,219]
ids={0:['S2-01'],2:['S2-02'],4:['S2-03','S2-04'],5:['S2-05'],6:['S2-06','S2-07'],8:['S2-08'],10:['S2-09'],11:['S2-10','S2-X1','S2-X2'],13:['S2-11']}
preroll={0:3,2:19,4:10,5:15,6:8,8:16,10:10,11:6,13:10}
def read(src,tempo=1):
    filters=['-af',f'atempo={tempo:.6f}'] if abs(tempo-1)>.00001 else []
    return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(src),*filters,'-ac','1','-ar',str(SR),'-f','f32le','-']),dtype='<f4').copy()
def envelope(raw):
    frames=(len(raw)+UNIT-1)//UNIT
    z=np.pad(raw,(0,frames*UNIT-len(raw))).reshape(frames,UNIT)
    rms=np.sqrt(np.mean(z*z,axis=1)); norm=max(float(np.percentile(rms,93)),.015)
    return np.clip((rms-norm*.055)/(norm*.88),0,1)**.65
def opening_track(src):
    raw=read(src)
    if len(raw) > 91*UNIT:
        tempo=min(1.28,len(raw)/(90.7*UNIT))
        if tempo>=1.28:raise SystemExit("Lewis take too long for the 4-second opening without sounding rushed.")
        raw=read(src,tempo)
        if len(raw)>91*UNIT:raw=raw[:91*UNIT]
        print('Lewis opening time adjustment:',round(tempo*100-100,1),'percent')
    return raw
def features(raw):
    x=signal.resample_poly(raw,1,3)
    x=signal.lfilter([1,-.94],[1],x)
    f,t,z=signal.stft(x,16000,window='hann',nperseg=400,noverlap=240,nfft=512)
    mel=lambda h:2595*np.log10(1+h/700)
    hz=lambda m:700*(10**(m/2595)-1)
    edges=hz(np.linspace(mel(125),mel(7400),28))
    bank=np.array([np.maximum(0,np.minimum((f-l)/(c-l),(r-f)/(r-c))) for l,c,r in zip(edges,edges[1:],edges[2:])])
    m=dct(np.log(np.maximum(1e-8,bank@(np.abs(z)**2))),type=2,axis=0,norm='ortho')[1:13]
    v=((m-m.mean(axis=1,keepdims=True))/np.maximum(.5,m.std(axis=1,keepdims=True))).T
    return np.column_stack((v,np.gradient(v,axis=0)*.45))
def lewis_sync(raw):
    old=read(ROOT/'public/audio/S2-01-Lewis.mp3')
    a,b=features(raw),features(old)
    n,m=len(a),len(b); costs=np.full((n+1,m+1),np.inf); costs[0,0]=0
    parent=np.zeros((n,m),np.uint8)
    for i,va in enumerate(a):
        center=round(i*m/max(1,n))
        for j in range(max(0,center-52), min(m,center+53)):
            candidates=(costs[i,j],costs[i,j+1]+.5,costs[i+1,j]+.5)
            k=int(np.argmin(candidates));parent[i,j]=k
            costs[i+1,j+1]=candidates[k]+np.mean((va-b[j])**2)
    i,j=n-1,m-1; mapping=[[] for _ in range(n)]
    while i>=0 and j>=0:
        mapping[i].append(j)
        k=parent[i,j]
        if k!=2:i-=1
        if k!=1:j-=1
    x=[i for i,v in enumerate(mapping) if v]
    y=[sum(mapping[i])/len(mapping[i]) for i in x]
    env=envelope(raw)
    old_frames=np.interp(np.arange(len(env))*100/FPS,x,y)*FPS/100
    dtw={'durationInFrames':len(env),'sourceFrames':[round(float(f),3) for f in old_frames],'mouthOpen':[round(float(v),4) for v in env],'method':'Offline 10ms mel-cepstral DTW to v1 Lewis visemes; estimate'}
    (ROOT/'src/lewis-accent-sync.json').write_text(json.dumps(dtw,separators=(',',':'))+'\n')
if args.opening_only_align:
    lewis_sync(opening_track(ROOT/'public/audio-accent/S2-01.mp3'))
    raise SystemExit(0)

if args.v5:
    preroll[2]=12
    base[2]=112

def performance():
    voice=read(assets/'voice0.mp3')
    # Nur Vorlauf und stille Pause schneiden. Die Wörter bleiben in Originalgeschwindigkeit.
    first=voice[int(.39*SR):int(1.55*SR)].copy()
    rest=voice[int(2.03*SR):int(4.60*SR)].copy()
    for part in (first,rest):
        fade=np.sin(np.linspace(0,np.pi/2,720))**2
        part[:720]*=fade
        part[-720:]*=fade[::-1]
    return np.concatenate([first,rest])

tracks={}; cue={}; durations=base.copy()
for k in [k for a in ids.values() for k in a]:
    accented=list((ROOT/'public/audio-accent').glob(k+'*.mp3')) if args.accent else []
    if args.v5 and k=="S2-02": accented=[assets/"voice0.mp3"]
    sources=accented or list((ROOT/'public/audio').glob(k+'*.mp3'))
    if args.accent and not accented and k not in {'S2-X1','S2-X2'}:
        raise SystemExit(f'Expected an accented take for {k}')
    if not sources and k in {'S2-X1','S2-X2'}:
        print('Optional nonverbal take missing:',k); continue
    if len(sources)!=1: raise SystemExit(f'Expected exactly one take for {k}, got {len(sources)}')
    raw=opening_track(sources[0]) if args.accent and k=='S2-01' else read(sources[0])
    if args.v5 and k=="S2-02": raw=performance()
    if args.accent and k=='S2-01':lewis_sync(raw)
    if not len(raw):raise SystemExit(f'Empty take {k}')
    peak=float(np.max(np.abs(raw))); rms=float(np.sqrt(np.mean(raw**2)))
    if peak<.006:raise SystemExit(f'Inaudible take {k}')
    gain=min(.7/peak,.105/max(rms,.01),3)
    if args.v5 and k=="S2-02": gain=min(.68/peak,.085/rms,4.2)
    samples=raw*gain
    if args.accent and k in {'S2-03','S2-04','S2-06','S2-07'}:
        # Soft phone-speaker coloration; keep dialogue legible and avoid hard cuts.
        channel=signal.sosfilt(signal.butter(2,[175,4500],fs=SR,btype='bandpass',output='sos'),samples)
        samples=.67*samples+.33*channel
    f=min(120, len(samples)//8)
    samples[:f]*=np.linspace(0,1,f); samples[-f:]*=np.linspace(1,0,f)
    frames=(len(samples)+UNIT-1)//UNIT
    padded=np.pad(raw,(0,frames*UNIT-len(raw))).reshape(frames,UNIT)
    energy=np.sqrt(np.mean(padded*padded,axis=1))
    norm=max(float(np.percentile(energy,93)),.015)
    mouth=np.clip((energy-norm*.055)/(norm*.88),0,1)**.65
    tracks[k]=(samples,frames,[round(float(x),4) for x in mouth])
for i,words in ids.items():
    cursor=preroll[i]
    for k in words:
        if k not in tracks: continue
        if k=='S2-X1': cursor=max(cursor-14,45)
        if k=='S2-X2': cursor=cue.get('S2-X1',{'local':cursor})['local']+8
        _, length, mouth=tracks[k]
        cue[k]={'shot':i+1,'local':cursor,'length':length,'mouth':mouth}
        tail=96 if i==13 else (2 if i==0 else 10)
        durations[i]=max(durations[i],cursor+length+tail)
        cursor+=length+7
starts=np.cumsum([0]+durations[:-1]).tolist(); n=sum(durations)*UNIT
mix=np.zeros((n,2),np.float32); rng=np.random.default_rng(1417)
def add(fr,buf,pan=0,volume=1):
    k=int(fr*UNIT); end=min(k+len(buf),len(mix))
    if end<=k:return
    mix[k:end]+=buf[:end-k,None]*np.array([np.sqrt(1-pan),np.sqrt(1+pan)])*volume
for k,c in cue.items():
    c['start']=starts[c['shot']-1]+c['local']
    pan=.18 if k in {'S2-03','S2-06','S2-08','S2-10','S2-X1'} else -.14 if k in {'S2-04','S2-07','S2-09','S2-X2'} else 0
    buf=tracks[k][0].copy()
    if 'X' in k:buf*=np.linspace(.85,.15,len(buf))
    add(c['start'],buf,pan, .72 if 'X' in k else 1)
def strike(fr,seconds,freqs,gain,pan=0,hardness=.35):
    t=np.arange(int(seconds*SR))/SR
    noise=rng.uniform(-1,1,len(t)); noise=np.diff(noise,prepend=0)
    ring=sum(np.sin(2*np.pi*t*f)*np.exp(-t*(3.5+i*6)) /(i+1) for i,f in enumerate(freqs))
    raw=(ring*.74+noise*np.exp(-t*48)*hardness)*np.minimum(1,t*460)
    add(fr,gain*raw,pan)
def cloth(fr,sec,gain,pan=0):
    t=np.arange(int(sec*SR))/SR;noise=rng.uniform(-1,1,len(t))
    soft=np.convolve(noise,np.ones(12)/12,mode='same')
    add(fr,soft*np.sin(np.pi*t/sec)**2*gain,pan)
bed_t=np.arange(n)/SR
knots=np.arange(0,n,160)
drift=np.interp(np.arange(n),knots,rng.normal(0,.008,len(knots)))
air=drift+(.006+.003*np.sin(2*np.pi*.09*bed_t))*np.sin(2*np.pi*53*bed_t)+.003*np.sin(2*np.pi*91*bed_t+.4*np.sin(bed_t))
env=np.minimum(1,bed_t*1.3)*np.minimum(1,(bed_t[-1]-bed_t)*.8)
add(0,air*env,0)
def foley(name,frame,anchor,level,pan,lo=55,hi=13000,limit=None):
    # Anchor in Sekunden ab Dateianfang. Direktimpuls auf das Kontaktbild legen.
    buf=read(assets/(name+'.mp3'))
    if limit: buf=buf[:round(limit*SR)]
    buf=signal.sosfilt(signal.butter(2,[lo,hi],fs=SR,btype="bandpass",output="sos"),buf)
    buf*=level/max(float(np.max(np.abs(buf))),1e-6)
    buf[:60]*=np.linspace(0,1,60)
    buf[-720:]*=np.linspace(1,0,720)
    start=frame-anchor*FPS
    add(start,buf,pan)
    # Zwei kurze Reflexionen der gegenüberliegenden Gassenwand.
    add(start+.033*FPS,buf,-pan,.095)
    add(start+.069*FPS,buf,pan,.05)

if args.v5:
    foley("door1",13,.035,.28,-.23)
    foley("body0",43,.014,.29,.12)
    foley("body1",44.6,.053,.19,.15,45,3000)
    foley("door0",156,.415,.48,-.22,43)
    foley("door3",165,.024,.16,-.22,620,9600,.22)
    foley("phone1",starts[7]+79,.013,.46,.27,150)
    foley("phone0",starts[7]+92,.032,.17,.31,250)
    foley("body1",starts[9]+15,.053,.13,-.04,120,3800,.29)
    foley("body2",starts[10]+10,.046,.42,-.11,38,8000)
    foley("body0",starts[10]+11.8,.014,.14,-.16,330,7200)
    cloth(starts[10]+31,.16,.085,.23)
else:
    strike(13,.45,[74,152,308,891],.13,-.2,.6)
cloth(24,.27,.14,-.08)
if not args.v5: strike(43 if args.accent else 45,.33,[58,104,176],.14,.1,.44)
cloth(69,.18,.10,-.17);cloth(79,.15,.079,-.17)
if not args.v5: strike(156,.64,[72,138,281,540,1009],.19,-.21,.58);strike(165,.18,[255,605,1470],.067,-.25,.75)
if args.accent:
    for frame,gain,pan in [(18,.020,.73),(30,.026,.64),(42,.034,.49),(53,.034,.40),(60,.024,.33)]:
        strike(starts[3]+round(frame*(durations[3]-1)/79),.13,[61,111,205],gain,pan,.9)
    for frame,gain,pan in [(17,.013,.78),(30,.018,.70),(43,.025,.57),(55,.032,.47),(65,.020,.40)]:
        strike(starts[3]+round(frame*(durations[3]-1)/79),.12,[69,137,231],gain,pan,.7)
    for frame,gain in [(20,.058),(36,.061),(48,.044)]:
        cloth(starts[2]+round(frame*(durations[2]-1)/107),.13,gain,-.30)
else:
    for f in [10,23,36,49]:strike(starts[3]+f,.14,[62,122,197],.023,.32,.64)
if not args.v5: strike(starts[7]+79,.25,[191,510,1250,2890],.095,.38,.9)
if not args.v5: strike(starts[7]+92,.16,[240,845,1850],.047,.36,.67)
cloth(starts[8]+10,.20,.11,.13)
cloth(starts[9]+15,.25,.14,.20)
if not args.v5: strike(starts[10]+10,.43,[53,83,196],.19,.05,.37)
cloth(starts[10]+15,.28,.13,.22)
if args.accent:
    for begin,finish,track,k,cycle,phase in ((16,.96,1215,.96,252,.035),(9,.89,912,.9,249,.02)):
        prev=int(phase*2)
        for t in range(begin+1,durations[11]):
            u=max(0,min(1,(t-begin)/(durations[11]*finish-begin)))
            travel=.54*u+.46*u*u*(3-2*u)
            step=int(2*(phase+track*travel/(cycle*k)))
            if step>prev and travel<.82:
                strike(starts[11]+t,.16,[63,137,227],.033*(1-.63*travel),.42+.38*travel,.8)
            prev=step
else:
    for i,t in enumerate(range(48,min(128,durations[11]-4),13)):
        strike(starts[11]+t,.22,[65,120,227],.045*(1-i*.1),.4,.85)
last=starts[13]+durations[13]-48
mix[last*UNIT:]*=np.linspace(1,0,n-last*UNIT)[:,None]
peak=max(float(np.max(np.abs(mix))),.01)
if peak>.93:mix*=.93/peak
out=ROOT/'out';out.mkdir(exist_ok=True)
wav=out/'scene-2-v5.wav' if args.v5 else out/('scene-2-accent-mix.wav' if args.accent else 'scene-2-mix.wav')
with wave.open(str(wav),'wb') as w:
    w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes(np.int16(np.clip(mix,-1,1)*32767).tobytes())
data={'fps':FPS,'durations':durations,'starts':starts,'lines':cue,'length':sum(durations)}
(ROOT/('src/scene2-v5-cues.json' if args.v5 else 'src/scene2-accent-cues.json' if args.accent else 'src/scene2-cues.json')).write_text(json.dumps(data,separators=(',',':'))+'\n')
print('duration',sum(durations)/FPS,'s, peak',round(peak,3));print(durations)
print({k:(c['shot'],c['local'],c['length']) for k,c in cue.items()})
