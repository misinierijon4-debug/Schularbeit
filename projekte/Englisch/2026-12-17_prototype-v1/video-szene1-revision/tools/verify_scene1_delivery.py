#!/usr/bin/env python3
"""Verify the actual full-scene export's timing and decoded audio against the approved mix."""
from pathlib import Path
import argparse,hashlib,json,math,subprocess
import numpy as np
from scipy import signal
here=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser(description=__doc__);p.add_argument('mp4',type=Path);p.add_argument('--mix',type=Path,default=here/'out'/'Szene-1-Revision-Ton.wav');a=p.parse_args()
def sha(p):
 with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def pcm(f):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(f),'-map','0:a:0','-ac','2','-ar','24000','-f','f32le','-']),'<f4').reshape(-1,2)
audio_report=json.loads((here/'out'/'S1-Audio-QC.json').read_text())
assert sha(a.mix)==audio_report['sha256']
spec=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_type,codec_name,width,height,avg_frame_rate,nb_frames,duration,sample_rate,channels,time_base','-of','json',str(a.mp4)]))['streams']
video=next(z for z in spec if z['codec_type']=='video');audio=next(z for z in spec if z['codec_type']=='audio')
assert [video[k] for k in ('width','height','avg_frame_rate','nb_frames','time_base')]==[1920,1080,'24/1','3727','1/24000'],video
assert [audio[k] for k in ('codec_name','sample_rate','channels')]==['aac','48000',2],audio
x=pcm(a.mix);y=pcm(a.mp4)
assert len(x)==3727000 and len(x)<=len(y)<len(x)+512,(len(x),len(y))
rows=[]
for cue in audio_report['voices']:
 start=cue['first_word_sec'] if cue.get('first_word_sec') is not None else cue['take_start_sample']/48000
 start=max(0,round(float(start)*24000))
 stop=min(start+30000,len(x)); assert stop>start
 lo=max(0,start-400);upper=min(len(y),stop+400);raw=x[start:stop].mean(axis=-1);win=y[lo:upper].mean(axis=-1)
 at=int(np.argmax(signal.correlate(win,raw,mode='valid',method='fft')))
 lag=lo+at-start;coef=float(np.corrcoef(raw,win[at:at+len(raw)])[0,1])
 assert abs(lag)<=24 and coef>.97,(cue['id'],lag,coef)
 rows.append(dict(cue=cue['id'],exact_video_frame_onset=f'{start/1000:.3f}',lag_ms=round(lag/24,4),waveform_correlation=round(coef,7)))
pq=float(np.max(np.abs(y[:len(x)])))
r=dict(file=a.mp4.name,sha256=sha(a.mp4),mix_sha256=sha(a.mix),frames=3727,duration=3727/24,fps=24,checked_voice_entries=len(rows),max_segment_lag_ms=max(abs(z['lag_ms']) for z in rows),lowest_mix_waveform_similarity=min(z['waveform_correlation'] for z in rows),reencoded_sample_peak_dBFS=round(20*math.log10(pq),3),original_voices_reused=audio_report['voice_assets_reused'],notes='Technical comparison of original cue timings and the revised mix as encoded in the actual final export. No subjective listening claimed.',entries=rows)
(here/'out'/'S1-Mux-Audio-QC.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps({k:v for k,v in r.items() if k!='entries'}))
