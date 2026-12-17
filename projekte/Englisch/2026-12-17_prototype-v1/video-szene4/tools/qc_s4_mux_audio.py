#!/usr/bin/env python3
"""Check cue timing again against the actual AAC decoded from the finished MP4."""
import argparse,json,subprocess
from pathlib import Path
import numpy as np
from scipy import signal
p=Path(__file__).resolve().parents[1]
a=argparse.ArgumentParser(description=__doc__);a.add_argument("mp4",type=Path);o=a.parse_args()
c=json.loads((p/'src/s4-cues.json').read_text())
raw=subprocess.check_output(['ffmpeg','-v','error','-i',str(o.mp4),'-map','0:a:0','-ac','1','-ar','24000','-f','f32le','-'])
x=np.frombuffer(raw,'<f4');N=1000
assert c['length']*N<=len(x)<c['length']*N+1024,(len(x),c['length']*N)
tail=x[c['starts'][-1]*N+24000:]; assert np.max(np.abs(tail))<0.00005
report=[]
for name,ln in c['lines'].items():
 z=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(p/'public/audio'/f'{name}.mp3'),'-ac','1','-ar','24000','-f','f32le','-']),'<f4')
 start=ln['start']*N
 # Look for container-level offsets without absorbing speech that belongs to another cue.
 lo=max(0,start-2000); search=x[lo:start+len(z)+2000]
 if len(search)<len(z): raise ValueError(f'Truncated dialogue: {name}')
 k=int(np.argmax(signal.correlate(search,z,mode='valid',method='fft')))
 dev=int(lo+k-start); assert abs(dev)<=80,(name,dev)
 coef=float(np.corrcoef(z,search[k:k+len(z)])[0,1]); assert coef>.65,(name,coef)
 report.append(dict(take=name,startFrame=ln['start'],deviationMs=round(dev/24,3),correlation=round(coef,3)))
out=dict(takesCount=len(report),rate=24000,maxDeviationMs=max(abs(r['deviationMs']) for r in report),lastThreeSecondsBelowDbFS=round(20*np.log10(max(1.e-10,float(np.max(np.abs(tail))))),2),takes=report)
dest=p/'out'/'Mux-Audio-QC.json';dest.write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({k:v for k,v in out.items() if k!='takes'}))
