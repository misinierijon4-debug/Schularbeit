#!/usr/bin/env python3
"""Verify the assembled film against the four scene clocks and original voice anchors.

No inference about dialogue delivery/listening, animation quality, or visual review.
Requires NumPy and SciPy for audio comparison.
"""
from pathlib import Path
import argparse, fractions, hashlib, json, statistics, subprocess
import numpy as np
from scipy import signal

F=fractions.Fraction
RATE=48000
BASE=Path(__file__).resolve().parents[1]
def cmd(argv): return subprocess.check_output(argv)
def probe(file):
    return json.loads(cmd(['ffprobe','-v','error','-show_streams','-of','json',str(file)]))['streams']
def streams(file):
    s=probe(file)
    return next(x for x in s if x['codec_type']=='video'),next(x for x in s if x['codec_type']=='audio')
def duration(v): return int(v['duration_ts'])*F(v['time_base'])
def wave(file):
    b=cmd(['ffmpeg','-hide_banner','-v','error','-i',str(file),'-map','0:a:0','-ar',str(RATE),'-ac','1','-f','f32le','pipe:1'])
    return np.frombuffer(b,dtype='float32')
def fingerprint(file):
    with open(file,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def compare(base,export,offset,requested,probes=8):
    # Choose one strong reference window per successive slice, not just loud moments early in the scene.
    # Waves are band-limited to emphasize the preserved speech over lows added for music.
    filt=signal.butter(2,(155,2600),fs=RATE,btype='bandpass',output='sos')
    base=signal.sosfilt(filt,base[:requested])
    export=signal.sosfilt(filt,export)
    size=round(.67*RATE)
    d=round(.038*RATE)
    res=[]
    limits=np.linspace(round(.55*RATE), min(len(base), requested)-round(1.3*RATE),probes+1).astype(int)
    for l,r in zip(limits[:-1],limits[1:]):
        if r-l<size:continue
        stride=RATE//4
        candidates=list(range(l,r-size+1,stride))
        strongest=max(candidates,key=lambda k:float(np.mean(base[k:k+size]**2)))
        q=base[strongest:strongest+size]
        if np.max(np.abs(q))<.003:continue
        left=offset+strongest-d
        match=export[left:left+size+2*d]
        if len(match)<size+2*d:continue
        xc=signal.correlate(match,q,mode='valid',method='fft')
        energy=np.r_[0,np.cumsum(match**2)]
        xc/=np.maximum(1e-20,np.sqrt(np.sum(q**2)*(energy[size:]-energy[:-size])))
        pos=int(np.argmax(xc))
        res.append({'original_second':round(strongest/RATE,4),'offset_ms':round(1000*(pos-d)/RATE,4),'similarity':round(float(xc[pos]),5)})
    return res

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('export',type=Path)
    p.add_argument('--baseline',type=Path,nargs=4,default=[BASE/'baseline'/x for x in ('scene1-r2.mp4','scene2-v5.mp4','scene3.mp4','scene4-v2.mp4')])
    p.add_argument('--credits',type=float,default=20)
    p.add_argument('--clock',choices=('source','cfr30'),default='source',help='Use rounded 30fps cumulative picture starts for CFR conform.')
    p.add_argument('--output',type=Path)
    a=p.parse_args()
    clocks=[duration(streams(f)[0]) for f in a.baseline]
    v,aud=streams(a.export)
    assert (v['width'],v['height'])==(1920,1080) and aud['sample_rate']==str(RATE) and aud['channels']==2,(v['width'],v['height'],aud['sample_rate'],aud['channels'])
    expected=sum(clocks)+F(str(a.credits))
    assert abs(duration(v)-expected)<=F(1,30),(duration(v),expected)
    original_clock=F(0); scores=[]
    export=wave(a.export)
    for i,(f,length) in enumerate(zip(a.baseline,clocks),1):
        m=original_clock if a.clock=='source' else F(round(original_clock*30),30)
        windows=compare(wave(f),export,round(m*RATE),round(length*RATE))
        assert len(windows)>=5,(i,windows)
        scores.append({'scene':i,'original_seconds':float(length),'expected_start':float(m),'max_absolute_offset_ms':max(abs(w['offset_ms']) for w in windows),'minimum_similarity':min(w['similarity'] for w in windows),'windows':windows})
        original_clock+=length
    tail=export[round((expected-F(str(a.credits))-F(39,10))*RATE):round((expected-F(1,100))*RATE)]
    max_abs=float(np.max(np.abs(tail)))
    assert max_abs<=.00011, f'silent end-card/credits failed, peak {max_abs}'
    result={'sha256':fingerprint(a.export),'duration':float(duration(v)),'total_expected_duration':float(expected),'average_picture_rate':v['avg_frame_rate'],'export_frames':v.get('nb_frames'),'maximum_absolute_last_card_and_credits_audio_sample':max_abs,'speech_references':scores,'note':'Technical matched waveform samples, not a listening pass.'}
    if a.output:a.output.parent.mkdir(exist_ok=True,parents=True);a.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='speech_references'}))
    for s in scores:print(s['scene'],s['max_absolute_offset_ms'],s['minimum_similarity'])
    bad=[s for s in scores if s['max_absolute_offset_ms']>2 or s['minimum_similarity']<.7]
    if bad: raise SystemExit('Voice anchor mismatch in scenes '+','.join(str(s['scene']) for s in bad))
if __name__=='__main__':main()
