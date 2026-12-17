#!/usr/bin/env python3
"""Original acoustic/electronic score for Prototype V-1. No soundfont, model or sample files."""
from pathlib import Path
import numpy as np
from scipy import signal
import json, hashlib, subprocess, sys
P=Path(__file__).parent
CFG=json.loads((P/'timing.json').read_text())
SR=48000
TWO=np.pi*2
db=lambda d:10**(d/20)
def at(s,shot): return CFG[s]['shots'][shot-1]/CFG[s]['fps']
def field(s): return np.zeros((round(CFG[s]['frames']*SR/CFG[s]['fps']),2),'f4')
def phase(hz):return 440*2**((hz-69)/12)
def note(m,v,duration,seed):
    """Two stretched strings and a shorter hammer edge, with sympathy and release damper."""
    f=phase(m)
    rng=np.random.default_rng(seed)
    tim=np.arange(round(SR*(duration+1.65)))/SR
    vel=v/100
    L=np.zeros(len(tim)); R=np.zeros_like(L)
    attack=.0065+.006*(1-vel)
    for k in range(1,13):
        # strike position nulls and faster loss of high partials
        a=np.sin(k*np.pi*.136)/(k**1.25)
        b=.000105*(max(f,150)/294)**.43
        freq=f*k*np.sqrt((1+b*k*k)/(1+b))
        env=(1-np.exp(-tim/(attack*(1+.033*k))))*(.61*np.exp(-tim*(.67+.116*k))+.39*np.exp(-tim*(.42+.029*k)))
        env*=np.exp(-np.maximum(tim-duration,0)*(.8+1.8*k**.35))
        starts=rng.uniform(-.25,.25,2)
        slow=np.sin(TWO*freq*tim+starts[0]);fast=np.sin(TWO*freq*(1+.00065*(1+.17*vel))*tim+starts[1])
        modal=a*env/(1+.049*k*(1-vel))
        L+=modal*(slow*.61+fast*.39);R+=modal*(slow*.50+fast*.50)
    # light damped wooden action, no key-click sample
    burst=signal.sosfilt(signal.butter(2,[280,2900],btype='bandpass',fs=SR,output='sos'),rng.normal(size=len(tim)))
    tap=burst*.022*np.exp(-tim/.010)*(1-np.exp(-tim/.0015))
    stereo_position=np.clip((m-58)/55,-.38,.38)
    return (np.stack([(L+tap)*np.sqrt((1-stereo_position)/2),(R+tap)*np.sqrt((1+stereo_position)/2)],axis=1)*vel**1.65).astype('f4')
def instrument_room(x):
    # No commercial impulse. Discrete early reflections, then a short damped tail.
    rng=np.random.default_rng(413)
    for ch in range(2):
        N=int(.60*SR);t=np.arange(N)/SR
        ir=rng.normal(size=N)*np.exp(-t/.084)*(1-np.exp(-t/.018))
        ir=signal.sosfilt(signal.butter(2,3400,fs=SR,output='sos'),ir)
        ir=.062*ir/max(np.sqrt(np.sum(ir*ir)),1e-10)
        ir[0]+=1.
        for delay,g in [(0.019,.063),(.034,.035),(.059,.026)]:
            ir[round((delay+.0015*ch)*SR)]+=g
        # only the first 114 seconds contain any notes
        n=round(114.1*SR)
        x[:n,ch]=signal.oaconvolve(x[:n,ch],ir.astype('f4'),mode='full')[:n]
def duck(x,s,quiet,strict=(),before=.18,after=.24):
    fps=CFG[s]['fps']
    for v in CFG[s]['voices']:
        i=max(0,round(v['start']*SR/fps));j=min(len(x),round(v['end']*SR/fps))
        g=0. if v['id'] in strict else db(quiet)
        if i>=j:continue
        n=min(i,round(before*SR));m=min(len(x)-j,round(after*SR))
        if n:x[i-n:i]*=(g+(1-g)*(.5+.5*np.cos(np.linspace(0,np.pi,n))))[:,None]
        x[i:j]*=g
        if m:x[j:j+m]*=(g+(1-g)*(.5-.5*np.cos(np.linspace(0,np.pi,m))))[:,None]
def shape(x,points):
    sec=np.array([i for i,v in points]); vals=np.array([v for i,v in points])
    stride=1<<18
    for i in range(0,len(x),stride):
        z=x[i:i+stride]
        z*=np.interp(np.arange(i,i+len(z))/SR,sec,vals)[:,None]
def piano():
    x=field('S3');events=[]
    def E(shot,notes):
        for delay,m,v,duration in notes:
            onset=at('S3',shot)+delay
            events.append((onset,m,v,duration))
    E(1,[(.62,62,41,.75),(1.54,64,35,.95),(2.58,69,39,1.05)])
    # Edge of bench: a fifth held apart until V‑1 takes the book.
    E(4,[(.32,50,45,2.1),(1.08,57,38,1.4),(2.29,62,49,1.2)])
    E(5,[(.07,54,49,2.31),(.13,62,63,1.53),(.98,64,51,.76),(1.61,69,74,1.61),
         (3.02,66,61,1.08),(3.86,64,51,.65),(4.50,62,46,1.50)])
    # Cover: same notes, new bass; a long opening around the book title.
    E(6,[(.09,47,51,2.3),(.15,54,38,1.5),(.82,66,56,1.2),(2.16,61,46,1.1)])
    # Reader traces the line: rising inner voice, then a real rest.
    E(7,[(.13,55,47,2.0),(.21,62,59,1.7),(.98,64,50,.9),(1.72,69,68,1.35),
         (3.45,57,41,1.46),(3.53,66,54,1.14),(4.36,67,48,.85)])
    # Smile: last note opens down into the voice rather than resolving into a cadence.
    E(8,[(.12,50,54,2.4),(.17,57,44,2.2),(.27,66,65,1.6),(1.61,69,66,1.4),
         (2.79,71,55,1.2),(3.86,69,55,1.27),(4.95,64,45,1.65)])
    E(9,[(.03,54,38,1.8)])
    E(10,[(.0,57,37,1.34)])
    E(13,[(.14,62,47,1.45),(.95,64,38,1.05)])
    E(14,[(.04,69,46,1.56)])
    E(15,[(.06,50,46,1.3),(.28,61,39,1.7)])
    # Muted answer on "Never" to leave only the editorial scratch at the whip cut.
    E(16,[(1.36,50,35,.94),(1.68,57,32,.65)])
    for k,(t,m,v,d) in enumerate(events):
        n=note(m,v,d,k+103);i=round(SR*t);x[i:i+len(n)]+=n
    instrument_room(x)
    x*=db(-14.0)/abs(x).max()
    # Absolutely no piano under first Milton/central moral statements; other line spans -18 dB.
    duck(x,'S3',-18,{'S3-01','S3-02','S3-03','S3-06','S3-07','S3-08','S3-10'})
    cut=at('S3',17);shape(x,[(0,1),(cut-.022,1),(cut,0)])
    return x
def synth_drone(x,start,end,kind,knots):
    n=round((end-start)*SR);stride=262144
    for j in range(0,n,stride):
        t=np.arange(j,min(n,j+stride))/SR
        e=np.interp(t,[p[0] for p in knots],[p[1] for p in knots])
        # D2 and a distant altered second/unstable fifth, related to the park D–E–A figure.
        # Octave-rich upper partials keep the cue perceptible on ordinary monitors.
        a=phase(38);b=phase(45)
        for ch in range(2):
            bend=.026*np.sin(TWO*.109*t+.65*ch)+.011*np.sin(TWO*.17*t+.3)
            F=lambda h,offset=0: np.sin(TWO*h*t+bend+.12*ch+offset)
            low=.32*F(a)+.43*F(2*a)+.17*F(3*a,.4)
            fifth=.25*F(b,.5)+.19*F(2*b,.2)
            if kind=='return':
                new=.12*F(2*phase(40))*(.5+.5*np.sin(TWO*.047*t))
                low+=new+(.025*np.sin(TWO*.31*t))*F(3*a)
            sig=(low+fifth)*e
            i=round(start*SR)+j;x[i:i+len(t),ch]+=sig.astype('f4')
def human_ghost():
    x=field('S3');start=at('S3',25)+.85;end=at('S3',26)
    d=end-start;synth_drone(x,start,end,'hint',[(0,0),(.45,.09),(1.42,.77),(2.1,.85),(d,0)])
    x*=db(-31)/abs(x).max()
    return x
def return_drone():
    x=field('S4')
    start=at('S4',2); end=at('S4',29)
    pts=[(0,0),(.7,.19),(3,.56),(13,.57),(16,.21),(20,.52),(29,.66),
         (47,.42),(71,.52),(85,.86),(102,.61),(107,.2),(112,.08),(116,.12),
         (123,.53),(137,.58),(147,.68),(152,.31),(end-start-.05,.14),(end-start,0)]
    synth_drone(x,start,end,'return',pts)
    x*=db(-28.5)/abs(x).max()
    # Room tone is already mixed; do not score Victor's long confession, "please", V‑2's death or last scene.
    duck(x,'S4',-9,{'S4-16','S4-19'},before=.50,after=.65)
    return x
def export(name,x,fps):
    target=P/(name+'.flac'); toint=lambda a:np.rint(np.clip(a,-1,1)*32767).astype('<i2')
    raw=toint(x);p=subprocess.run(['ffmpeg','-hide_banner','-v','error','-y','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-map_metadata','-1','-c:a','flac','-compression_level','8',str(target)],input=raw.tobytes());p.check_returncode()
    decoded=subprocess.check_output(['ffmpeg','-v','error','-i',str(target),'-f','s16le','-acodec','pcm_s16le','-'])
    assert hashlib.sha256(decoded).digest()==hashlib.sha256(raw.tobytes()).digest()
    audible=np.flatnonzero(np.max(np.abs(raw),axis=1));peak=max(np.abs(raw).max()/32768,1e-12)
    return dict(file=target.name,sample_rate=SR,channels=2,frames=len(x)*fps//SR,samples_per_channel=len(x),first_nonzero_sample=int(audible[0]),last_nonzero_sample=int(audible[-1]),sample_peak_dbfs=round(20*np.log10(peak),3),flac_sha256=hashlib.sha256(target.read_bytes()).hexdigest(),pcm_sha256=hashlib.sha256(decoded).hexdigest())
if __name__=='__main__':
    manifest=[]
    for name,fun,s in [('03-space-between-words',piano,'S3'),('03-last-step',human_ghost,'S3'),('04-cold-return',return_drone,'S4')]:
        x=fun();rec=export(name,x,CFG[s]['fps']);manifest.append(rec);print(rec,flush=True)
        del x
    (P/'stems.json').write_text(json.dumps(manifest,indent=2)+'\n')
