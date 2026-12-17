#!/usr/bin/env python3
"""Add the editable stems to a stereo scene master without changing a video packet.
Only accepts a matching native scene timeline, writes to a new file, and rejects clipping.
When combining other Foley buses, take the three aligned FLAC files directly instead.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess as sp
import tempfile
import numpy as np
from scipy import signal
home=Path(__file__).parent
T=json.loads((home/'timing.json').read_text())
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('scene',choices=['S3','S4']);p.add_argument('source',type=Path);p.add_argument('target',type=Path);p.add_argument('--qc',type=Path)
o=p.parse_args()
if o.source.resolve()==o.target.resolve() or o.target.exists():p.error('Choose a new target path.')
f=T[o.scene];rate=48000;count=f['frames']*rate//f['fps']
stems=['03-space-between-words.flac','03-last-step.flac'] if o.scene=='S3' else ['04-cold-return.flac']
def probe(path):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_entries','stream=codec_type,channels,nb_frames,r_frame_rate,duration,sample_rate','-of','json',str(path)]))['streams']
def pcm(path):
 b=sp.check_output(['ffmpeg','-hide_banner','-v','error','-threads','2','-i',str(path),'-map','0:a:0','-ar',str(rate),'-ac','2','-f','f32le','-'])
 return np.frombuffer(b,dtype='<f4').reshape(-1,2)
def gitid(path):
 h=hashlib.sha256()
 with path.open('rb') as s:
  for b in iter(lambda:s.read(1<<20),b''):h.update(b)
 return h.hexdigest()
def db(x):return round(float(20*np.log10(max(x,1e-10))),3)
def rms(x):return float(np.sqrt(np.mean(np.square(x,dtype='float64'))))
v,a=probe(o.source);assert v['codec_type']=='video' and a['codec_type']=='audio' and a['channels']==2 and v['r_frame_rate']==f"{f['fps']}/1" and int(v['nb_frames'])==f['frames'],(v,a)
base=pcm(o.source);assert count<=len(base)<count+3072,(count,len(base));base=base[:count]
music=np.zeros_like(base)
for name in stems:
 x=pcm(home/name)
 assert x.shape==base.shape
 music+=x
mix=base+music
peak=np.max(np.abs(mix));clip=int(np.sum(np.abs(mix)>=1.0));assert clip==0,clip
baseline_packet=sp.check_output(['ffmpeg','-v','error','-i',str(o.source),'-map','0:v:0','-c:v','copy','-f','hash','-hash','sha256','-'])
with tempfile.TemporaryDirectory(dir=o.target.resolve().parent) as tmp:
 tmp=Path(tmp);audio=tmp/'temp.f32';mix.astype('<f4').tofile(audio)
 candidate=tmp/'candidate.mp4'
 sp.run(['ffmpeg','-hide_banner','-v','error','-i',str(o.source),'-f','f32le','-ar','48000','-ac','2','-i',str(audio),'-map','0:v:0','-map','1:a:0','-c:v','copy','-c:a','aac','-b:a','256k','-movflags','+faststart',str(candidate)],check=True)
 outv,outa=probe(candidate)
 newpackets=sp.check_output(['ffmpeg','-v','error','-i',str(candidate),'-map','0:v:0','-c:v','copy','-f','hash','-hash','sha256','-'])
 assert newpackets==baseline_packet and outv['nb_frames']==v['nb_frames']
 assert abs(float(outa['duration'])-count/rate)<=1/rate
 encoded=pcm(candidate);assert len(encoded)>=count
 lines=[]
 for l in f['voices']:
  be=l['start']*rate//f['fps'];en=l['end']*rate//f['fps']
  # Every added score sample is additive; on strict dialogue lines no music sample is present.
  q=rms(music[be:en]);speech=rms(base[be:en])
  # Decoded AAC waveform near cue midpoint: detect accidental AV shifts, not just container duration.
  peak_t=int(np.argmax(np.mean(abs(mix[be:en]),axis=1)))
  n=min(8000,en-be);start=be+max(0,min(max(0,peak_t-n//2),en-be-n))
  ref=np.ascontiguousarray(mix[start:start+n,0]);lo=max(0,start-48);cut=encoded[lo:start+n+48,0]
  best=lo-start+int(np.argmax(signal.correlate(cut,ref,mode='valid',method='fft')))
  corr=float(np.corrcoef(ref,encoded[start+best:start+best+n,0])[0,1])
  assert abs(best)<=2 and corr>.95,(l['id'],best,corr)
  lines.append({'id':l['id'],'music_peak_dbfs':db(np.max(abs(music[be:en]))),'unscored':not bool(np.any(music[be:en])),'rms_voice_minus_music_dB':None if q<1e-10 else db(speech/q),'encoded_lag_samples':best,'encoded_similarity':round(corr,6)})
 late=0 if o.scene=='S3' else f['shots'][28]*rate//f['fps']
 if o.scene=='S4': assert not np.any(music[late:])
 energy=pct=0
 if o.scene=='S3':
  b=f['shots'][4]*rate//f['fps'];e=f['shots'][8]*rate//f['fps']
  energy={'prior_rms_dbfs':db(rms(base[b:e])),'music_rms_dbfs':db(rms(music[b:e])),'mixed_rms_dbfs':db(rms(mix[b:e]))}
 report=dict(scene=o.scene,source_sha256=gitid(o.source),audio_samples_per_channel=count,video_hash_identical=True,picture_payload_sha256=newpackets.decode().strip(),frames=f['frames'],source_pcm_peak_dbfs=db(np.max(abs(base))),summed_peak_dbfs=db(peak),aac_peak_dbfs=db(np.max(abs(encoded))),pre_encode_clipped_samples=clip,added_music_exactly_zero_on_frames_from=(f['shots'][28] if o.scene=='S4' else 4614),hard_protected=[l['id'] for l in lines if l['unscored']],montage_window=energy,dialogue=lines)
 o.target.parent.mkdir(parents=True,exist_ok=True)
 candidate.replace(o.target)
 if o.qc:
  o.qc.write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps({k:v for k,v in report.items() if k!='dialogue'}))
