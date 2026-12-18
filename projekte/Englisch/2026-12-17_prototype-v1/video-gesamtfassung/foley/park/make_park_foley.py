"""Original, deterministic low-level prop Foley; no generated or third-party takes.
Usage: python make_park_foley.py [OUTPUT DIRECTORY]. Requires numpy/scipy + FFmpeg on PATH.
"""
import json,sys,hashlib
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
import subprocess
D=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent
D.mkdir(parents=True,exist_ok=True)
sr=48000; spf=1600
rng=np.random.default_rng(4137)
def ns(s): return int(round(s*sr))
def norm(x): return x/max(np.max(abs(x)),1e-12)
def wave(t, f, tau, onset=0.005):
    return np.sin(2*np.pi*f*t)*np.exp(-t/tau)*np.minimum(1,t/onset)
def texture(n,lo,hi):
    return norm(sosfilt(butter(3,[lo,hi],fs=sr,btype='bandpass',output='sos'),rng.standard_normal(n)))
def noise(t,lo,hi,atk,dec):
    return texture(len(t),lo,hi)*(1-np.exp(-t/atk))*np.exp(-t/dec)
def bursts(x,t,starts,endlo,endhi):
    for delay,dur,amp in starts:
        i=ns(delay); n=min(len(x)-i,ns(dur*6)); tt=t[:n]
        if n>0: x[i:i+n]+=amp*noise(tt,endlo,endhi,.0018,dur)
def foley(kind):
    t=np.arange(ns(.69))/sr
    if kind=='bag':
        x=0.62*noise(t,100,780,.0013,.043)+.16*wave(t,160,.022)+.145*wave(t,236,.015)
        bursts(x,t,[(.003,.022,.56),(.017,.010,.36),(.046,.016,.37),(.078,.007,.21),(.119,.013,.21),(.158,.008,.12),(.196,.010,.12),(.249,.011,.065)],790,4900)
    elif kind=='sleeve':
        x=.30*noise(t,160,770,.009,.038)+.70*noise(t,460,2250,.008,.037)
        bursts(x,t,[(.021,.028,.37),(.056,.013,.24)],420,3200)
    elif kind=='body':
        x=.66*noise(t,72,489,.004,.064)+.14*wave(t,89,.06,.008)+.085*wave(t,133,.030)+.06*wave(t,202,.044)
        x+=.35*noise(t,510,2600,.004,.079)
        bursts(x,t,[(.009,.070,.37),(.051,.031,.29),(.084,.049,.33),(.149,.027,.22),(.192,.030,.15),(.271,.017,.075)],440,3520)
    else:
        x=.49*noise(t,160,890,.0018,.025)+.13*wave(t,393,.017,.0018)+.065*wave(t,645,.010,.0019)
        x+=.35*noise(t,800,3120,.002,.048)
        bursts(x,t,[(.002,.014,.45),(.031,.024,.33),(.075,.023,.20),(.13,.011,.10)],450,3160)
    x[-ns(.04):]*=np.linspace(1.,0.,ns(.04))
    return norm(x)[:ns(.48)]
events=[('bag',3919,-24.5,.4,'Shopping bag makes bottom contact, then the paper creases settle.'),('sleeve',3964,-31.5,-.05,'Felix reaches the shoulder: jacket/fabric, no punch.'),('body',3980,-22,-.27,'V-1 settles on the grass; a single weighted, damped impact.'),('phone',4665,-23.5,-.1,'Phone drops out of frame; one muted case/grass contact at fall end.')]
out=D/'S3-Objekte-und-Gras.flac'
rows=[]
cmd=['ffmpeg','-hide_banner','-loglevel','error','-y','-f','s16le','-ar',str(sr),'-ac','2','-i','pipe:0','-c:a','flac','-compression_level','8',str(out)]
with subprocess.Popen(cmd, stdin=subprocess.PIPE) as proc:
    fw=proc.stdin
    pos=0
    def silence(n):
        while n:
            k=min(n,48000); fw.write(bytes(4*k)); n-=k
    for kind,frame,db,pan,description in events:
        start=frame*spf; silence(start-pos)
        x=foley(kind); angle=(pan+1)*np.pi/4; gain=np.array([np.cos(angle),np.sin(angle)]); gain/=np.max(gain)
        stereo=np.rint(x[:,None]*gain[None,:]*32767*10**(db/20)).astype(np.int16)
        fw.write(stereo.astype('<i2').tobytes()); pos=start+len(x)
        rows.append(dict(kind=kind,scene_frame=frame,offset_sample=start,scene_time_seconds=frame/30,description=description,peak_dBFS=round(float(20*np.log10(abs(stereo.astype(np.int32)).max()/32768)),2),pan=pan))
    silence(5775*spf-pos)
    fw.close()
    if proc.wait(): raise SystemExit('FFmpeg FLAC write failed')
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
(D/'cues.json').write_text(json.dumps(dict(scene='3',source='Szene-3-Complete-Final.mp4',source_sha256='8e31d03fcf3a64aa9df731b48dcde1970850fc13c0cff72a805a78d077d505c1',track=out.name,sha256=sha(out),fps=30,sample_rate=sr,total_frames=5775,total_stereo_samples=5775*spf,stem_gain=1,scene_start_offset_samples=0,events=rows),indent=2)+'\n')
