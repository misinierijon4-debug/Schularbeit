#!/usr/bin/env python3
"""Verify completed eleven_v4 records, cue lengths, audio placement and end silence."""
from pathlib import Path
import json,subprocess,wave
import numpy as np
from scipy import signal
P=Path(__file__).resolve().parents[1]
c=json.loads((P/'src/s4-cues.json').read_text())
records=[json.loads(l) for l in (P/'audio-ledger.jsonl').read_text().splitlines() if l.strip()]
manifest={r['id']:r for r in records if r['status']=='downloaded'}
assert len(manifest)==34 and not c['missing']
assert len({r.get('generation') for r in manifest.values()})==34
with wave.open(str(P/'out/scene-4-mix.wav'),'rb') as w:
 sr=w.getframerate()
 assert sr==48000 and w.getnchannels()==2 and w.getsampwidth()==2
 x=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').reshape(-1,2).astype(np.float32)/32767
N=sr//c['fps']
assert len(x)==c['length']*N and np.max(np.abs(x))<.96
assert not np.any(x[c['starts'][-1]*N:])
summary=[]
for id,z in c['lines'].items():
 f=P/manifest[id]['path']
 raw=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(f),'-ac','1','-ar',str(sr),'-f','f32le','-']),dtype='<f4')
 assert (len(raw)+N-1)//N==z['length']
 a=z['start']*N; b=a+len(raw)
 assert b<=(c['starts'][z['shot']-1]+c['durations'][z['shot']-1])*N
 # The mix may include a coincident plant or drone; downsample to verify matching
 # waveform shape without confusing the provider's raw absolute loudness with the mix.
 x0=signal.resample_poly(raw,1,8)
 x1=signal.resample_poly(x[a:b].mean(axis=-1),1,8)
 raw_rms=20*np.log10(max(1.e-7,np.sqrt(np.mean(raw**2))))
 coefficient=float(np.corrcoef(x0,x1)[0,1])
 assert coefficient>.68,(id,coefficient)
 summary.append({'id':id,'source':f.name,'shot':z['shot'],'startFrame':z['start'],'frames':z['length'],'raw_rms_dBFS':round(float(raw_rms),2),'waveformCorrelation':round(coefficient,3)})
out={'passes':True,'audioFrames':len(x),'durationSeconds':len(x)/sr,'peakDbFS':round(20*np.log10(float(np.max(np.abs(x)))),2),'dialogueTakes':len(summary),'silentClosingFrames':c['durations'][-1],'takes':summary}
(P/'out'/'Audio-QC.json').write_text(json.dumps(out,indent=2)+'\n')
print({k:v for k,v in out.items() if k!='takes'})
print('lowest mix/source waveform correlation:',min(v['waveformCorrelation'] for v in summary))
