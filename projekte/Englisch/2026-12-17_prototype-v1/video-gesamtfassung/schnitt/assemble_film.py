#!/usr/bin/env python3
"""Build a picture-verified full film while preserving the original native shot clocks.

24/30 native MP4 uses only stream copy for pictures. Optional 30-CFR repeats pictures
(no motion interpolation); continuous 48-kHz stereo is encoded once after joins.
S2 -> S3 has an original 720-ms park pre-lap, hard cuts elsewhere. A JSON receipt
records frame proofs, source and output SHAs, peaks, duration and chapter positions.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess as sp, tempfile
from scipy import signal
from pathlib import Path
from fractions import Fraction as F
import numpy as np
from park_pre_lap import LEAD, make as make_park

SR=48000; TB=120000
NAMES=['The Creation','The Rejection','The Lesson','The Reversal','End Credits']

def sha(p):
 with open(p,'rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def ff(*args,stdout=None):
 return sp.run(['ffmpeg','-hide_banner','-v','error','-nostdin','-y',*map(str,args)],check=True,stdout=stdout)
def probe(f):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',f]))
def vmeta(p):
 q=probe(p);v=next(s for s in q['streams'] if s['codec_type']=='video');fr=F(v['avg_frame_rate']);n=int(v['nb_frames'])
 assert v['codec_name']=='h264' and [v['width'],v['height'],v['pix_fmt']]==[1920,1080,'yuv420p'],(p,v)
 assert int(v.get('start_pts',0))==0
 assert F(v['r_frame_rate'])==fr and fr in (24,30) and F(v['time_base'])*int(v['duration_ts'])==n/fr,(p,fr,n)
 return dict(fr=fr,n=n,dur=n/fr,hash=sha(p),a=next((x for x in q['streams'] if x['codec_type']=='audio'),None))
def vcl(p):
 cmd=['ffmpeg','-nostdin','-v','error','-i',p,'-map','0:v:0','-an','-c','copy','-bsf:v','h264_mp4toannexb,filter_units=pass_types=1-5','-f','framehash','-hash','sha256','-']
 return [l.split(',')[-1].strip() for l in sp.check_output(cmd,text=True).splitlines() if l and not l.startswith('#')]
def roundfrac(x): return int(x+F(1,2))
def audio_to_raw(f,ns,p):
 # AAC encoders pad to a packet; trim or pad only to the independently measured picture clock.
 ff('-i',f,'-map','0:a:0','-vn','-af',f'aresample={SR},apad,atrim=end_sample={ns}','-ar',SR,'-ac',2,'-f','f32le',p)
 assert p.stat().st_size==ns*2*4,(p,ns,p.stat().st_size)
def rd(p,mode='r'):return np.memmap(p,dtype='<f4',mode=mode).reshape(-1,2)
def db(x):return float(20*np.log10(max(1e-12,float(x))))
def peak(x):return float(max(np.max(np.abs(x[k:k+480000])) for k in range(0,len(x),480000)))
def addstem(base,st,offset,gain,tag):
 assert offset>=0 and offset+len(st)<=len(base),(tag,offset,len(st),len(base))
 beforepeak=0; stempeak=0; active=0
 for k in range(0,len(st),480000):
  seg=base[offset+k:offset+min(len(st),k+480000)]; add=st[k:k+len(seg)] * gain
  mask=np.any(add!=0,axis=1)
  if np.any(mask):
   beforepeak=max(beforepeak,float(np.max(np.abs(seg[mask]))))
   seg+=add; stempeak=max(stempeak,float(np.max(np.abs(add)))); active+=int(np.sum(mask))
 return dict(name=tag,gain=gain,offset_sample=offset,samples=len(st),active_samples=active,delta_peak_dBFS=db(stempeak),before_active_peak_dBFS=db(beforepeak))
def timing(p):
 q=probe(p);v=next(x for x in q['streams'] if x['codec_type']=='video');a=next(x for x in q['streams'] if x['codec_type']=='audio')
 pk=json.loads(sp.check_output(['ffprobe','-v','error','-select_streams','v','-show_packets','-show_entries','packet=pts,dts,duration','-of','json',p]))['packets']
 dts=[int(x['dts']) for x in pk];assert all(x<y for x,y in zip(dts,dts[1:])), 'Nonmonotonic DTS'
 return v,a,sorted(F(int(x['pts']))*F(v['time_base']) for x in pk)
def main():
 a=argparse.ArgumentParser(description=__doc__)
 a.add_argument('--scenes',type=Path,nargs=4,required=True,metavar=('S1','S2','S3','S4'))
 a.add_argument('--credits',type=Path)
 a.add_argument('--audio-override',action='append',default=[],metavar='N=FILE',help='Use approved scene mix for any one scene, 1-based')
 a.add_argument('--stem',action='append',default=[],metavar='N:OFFSET_SAMPLES:GAIN:FILE',help='Add a checked stereo 48 kHz scene-relative (non-speech) stem. Gain is linear.')
 a.add_argument('--score-dir',type=Path);a.add_argument('--output',type=Path,required=True);a.add_argument('--mode',choices=('native','30'),default='native')
 a.add_argument('--cache',type=Path,help='Persistent dedicated cache of conformed picture streams, keyed by source hash/frames')
 a.add_argument('--s3-dialogue-db',type=float,default=1.8,help='Scene 3 dialogue-only original bus: small level match before room tone and score');a.add_argument('--no-park',action='store_true');a.add_argument('--threads',type=int,default=3)
 a.add_argument('--score-gain-s3',type=float,default=.72);a.add_argument('--score-gain-s4',type=float,default=.73)
 o=a.parse_args();out=o.output.resolve();out.parent.mkdir(exist_ok=True,parents=True)
 if out.exists():raise ValueError(f'Use a new output name; exists: {out}')
 files=[f.resolve() for f in o.scenes]+([o.credits.resolve()] if o.credits else [])
 # Scene-specific editor overrides do not change clock or remove original shots.
 overrides={int(k):Path(v).resolve() for z in o.audio_override for k,v in [z.split('=',1)]};assert all(k in (1,2,3,4) for k in overrides)
 meta=[vmeta(p) for p in files]
 cuts=[F(0)]
 for m in meta: cuts.append(cuts[-1]+m['dur'])
 srccuts=[roundfrac(t*SR) for t in cuts];assert all(F(n,SR)==t for n,t in zip(srccuts,cuts))
 if o.mode=='native':vcuts=cuts
 else:vcuts=[F(roundfrac(t*30),30) for t in cuts]
 report={'format':'PrototypeV1/assembly-v2','mode':o.mode,'scenes':[],'sound_events':[],'validation':{},'intended':'hard cuts 1→2 and 3→4; no picture overlap. S2 already fades to black. Original organic park half-phrase leads S3 while last rejection/release remains.'}
 with tempfile.TemporaryDirectory(dir=out.parent,prefix='.assemble-') as name:
  d=Path(name);cache=o.cache.resolve() if o.cache else d/'cache';cache.mkdir(parents=True,exist_ok=True)
  pic=[];counts=[];desired_times=[];audio=d/'whole.f32le'
  traces=[]
  with audio.open('wb') as whole:
   for i,(f,m) in enumerate(zip(files,meta)):
    ref=f's{i+1}-{m["hash"][:20]}-r{m["fr"]}'; n=m['n'];rate=m['fr']
    if o.mode=='30': n=int((vcuts[i+1]-vcuts[i])*30);rate=F(30)
    native=o.mode=='native'
    dest=cache/(ref+f'-{rate}-{n}-{o.mode}-v3.mp4')
    if not dest.is_file():
     trial=dest.with_name('.'+dest.stem+f'-{os.getpid()}.mp4')
     if native: ff('-i',f,'-map','0:v:0','-an','-c:v','copy','-video_track_timescale',TB,trial)
     else:
      ff('-threads',2,'-i',f,'-map','0:v:0','-an','-filter_threads',1,'-vf',f'fps=30:round=near,tpad=stop_mode=clone:stop_duration=0.1,trim=end_frame={n},setpts=N/(30*TB),setsar=1','-c:v','libx264','-preset','veryfast','-crf',15,'-threads',o.threads,'-pix_fmt','yuv420p','-colorspace','bt709','-color_range','tv','-video_track_timescale',TB,trial)
     # Certain FFmpeg versions report the penultimate B-frame duration at close.
     # A copy-only second remux rebuilds indexes from actual packet durations.
     if not native:
      scrub=trial.with_suffix('.timed.mp4')
      ff('-i',trial,'-map','0:v:0','-an','-c:v','copy','-video_track_timescale',TB,scrub)
      scrub.replace(trial)
     vout=vmeta(trial);assert vout['n']==n and vout['fr']==rate
     if native: assert vcl(trial)==vcl(f),'Local picture remux changed VCL bytes'
     trial.replace(dest)
    pic.append(dest);counts.append(n);desired_times += [vcuts[i]+F(j,rate) for j in range(n)]
    start=srccuts[i];end=srccuts[i+1];sf=overrides.get(i+1,f)
    af=d/f's{i+1}.f32le'; ns=end-start
    if i+1 in overrides or m['a']: audio_to_raw(sf,ns,af)
    else:
     with af.open('wb') as h:h.truncate(ns*2*4)
    if i<4:
     x=rd(af,'r+')
     if i==2 and o.s3_dialogue_db:
      for h in range(0,len(x),480000): x[h:h+480000]*=10**(o.s3_dialogue_db/20)
      x.flush()
     for j,(lo,hi) in enumerate(((.04,.34),(.38,.66),(.69,.94))):
      first=int(ns*lo); last=int(ns*hi);step=48000//8
      # choose high-energy speech-band proof window away from cut or silent ending
      block=x[first:last:8,0]; blocks=len(block)//(step//8)
      power=np.mean(block[:blocks*(step//8)].reshape(blocks,-1)**2,axis=1)
      k=first+int(np.argmax(power))*step
      if power.max()>1e-8:traces.append((i+1,j+1,start+k,x[k:k+step,0].copy()))
     del x
    with af.open('rb') as part:shutil.copyfileobj(part,whole)
    af.unlink()
    report['scenes'].append(dict(scene=i+1,name=NAMES[i],source=f.name,source_sha256=m['hash'],source_frames=m['n'],source_rate=str(m['fr']),native_duration=float(m['dur']),movie_start_seconds=float(vcuts[i]),audio_start_sample=start,video_frames=n,output_rate=str(rate),original_bus_gain_db=o.s3_dialogue_db if i==2 else 0,copied_picture=native,audio_override_sha=sha(sf) if i+1 in overrides else None))
  base=rd(audio,'r+');rawpeak=peak(base); orig_tail=None
  if len(files)>=4:orig_tail=hashlib.sha256(np.ascontiguousarray(base[srccuts[4]-4*SR:srccuts[4]]).tobytes()).hexdigest()
  if not o.no_park:
   pw=d/'park.wav';make_park(pw); ff('-i',pw,'-c:a','pcm_f32le','-f','f32le',d/'park.f32le')
   report['sound_events'].append(addstem(base,rd(d/'park.f32le'),srccuts[2]-roundfrac(F(str(LEAD))*SR),1.0,'original park J-cut; scene 3 time -0.72s to +3.74s'))
  if o.score_dir:
   for sn,fn,gain in ((3,'03-space-between-words.flac',o.score_gain_s3),(3,'03-last-step.flac',o.score_gain_s3),(4,'04-cold-return.flac',o.score_gain_s4)):
    if gain==0: continue
    pf=o.score_dir/fn;dur=srccuts[sn]-srccuts[sn-1]
    pa=probe(pf)['streams'][0];assert int(pa['sample_rate'])==SR and F(pa['time_base'])*int(pa['duration_ts'])*SR==dur,(pf,pa)
    raw=d/(fn+'.pcm');audio_to_raw(pf,dur,raw)
    ev=addstem(base,rd(raw),srccuts[sn-1],gain,fn);ev['stem_sha256']=sha(pf);report['sound_events'].append(ev);raw.unlink()
  for j,definition in enumerate(o.stem):
   sno,offset,gain,fn=definition.split(':',3);sno=int(sno);offset=int(offset);gain=float(gain);pf=Path(fn)
   assert 1<=sno<=4 and offset>=0 and 0<gain<=2
   pa=next(s for s in probe(pf)['streams'] if s['codec_type']=='audio')
   nfr=F(pa['time_base'])*int(pa['duration_ts'])*SR
   assert int(pa['sample_rate'])==SR and pa['channels']==2 and nfr.denominator==1
   nfr=int(nfr);assert srccuts[sno-1]+offset+nfr<=srccuts[sno]
   raw=d/f'extra{j}.pcm';audio_to_raw(pf,nfr,raw)
   ev=addstem(base,rd(raw),srccuts[sno-1]+offset,gain,pf.name);ev['stem_sha256']=sha(pf);report['sound_events'].append(ev);raw.unlink()
  base.flush();p=peak(base);final_tail=hashlib.sha256(np.ascontiguousarray(base[srccuts[4]-4*SR:srccuts[4]]).tobytes()).hexdigest()
  assert final_tail==orig_tail,'Final four seconds of scene 4 altered';assert p<1.0,f'Clipping mix: {p}'
  report['validation'].update(mix_original_peak_dbfs=db(rawpeak),mix_final_peak_dbfs=db(p),scene4_last4s_unchanged=True,scene4_last4s_peak_dbfs=db(peak(base[srccuts[4]-4*SR:srccuts[4]])),pcm_samples_each_channel=len(base))
  del base
  # The MP4's video track must describe exact source clocks, not rounded AAC packet durations.
  for i,s in enumerate(pic):(d/f'v{i}.mp4').symlink_to(s)
  (d/'join.txt').write_text('ffconcat version 1.0\n'+''.join(f"file 'v{i}.mp4'\nduration {float(vcuts[i+1]-vcuts[i]):.9f}\n" for i in range(len(pic))))
  # Native chapters use original scene times, not arbitrary title slates.
  md=d/'chapters.ffmeta'
  md.write_text(';FFMETADATA1\ntitle=Prototype V-1\n'+''.join(f'[CHAPTER]\nTIMEBASE=1/120000\nSTART={int(vcuts[i]*TB)}\nEND={int(vcuts[i+1]*TB)}\ntitle={NAMES[i]}\n' for i in range(len(pic))))
  tmp=d/'full.mp4'
  ff('-f','concat','-safe',0,'-auto_convert',1,'-i',d/'join.txt','-f','f32le','-ar',SR,'-ac',2,'-i',audio,'-i',md,'-map','0:v:0','-map','1:a:0','-map_metadata',2,'-map_chapters',2,'-c:v','copy','-c:a','aac','-b:a','224k','-movflags','+faststart','-video_track_timescale',TB,tmp)
  v,a,actual=timing(tmp)
  assert len(actual)==len(desired_times) and max(abs(x-y) for x,y in zip(actual,desired_times))<=F(1,TB), 'Wrong frame clock or frame count!'
  assert F(int(a['duration_ts']))*F(a['time_base'])-cuts[-1] in (F(0),) or abs(float(a['duration'])-float(cuts[-1]))<.001,'AAC duration drifted'
  assert sum((vcl(p) for p in pic),[])==vcl(tmp), 'An encoded picture slice changed across the final MP4'
  report['validation'].update(display_clock='Every packet display timestamp matches the authored scene clock within 1/120000 s',vcl_hashes='All conformed H.264 VCL slice payload SHA-256 hashes identical across final mux; no picture re-encode on native paths',picture_frames=len(actual),picture_duration=float(vcuts[-1]),sound_duration=float(a['duration']),fps_reported_average=v['avg_frame_rate'],max_A_V_cut_displacement_s=max(float(abs(f-g)) for f,g in zip(cuts,vcuts)))
  enc=d/'encoded.f32le';audio_to_raw(tmp,srccuts[-1],enc);encoded=rd(enc)
  voice_result=[]
  for sn,idx,k,ref in traces:
   lo=k-96; xx=encoded[lo:k+len(ref)+97,0]
   lag=int(np.argmax(signal.correlate(xx,ref,mode='valid',method='fft')))-96
   corr=float(np.corrcoef(ref,encoded[k+lag:k+lag+len(ref),0])[0,1])
   assert abs(lag)<=3 and corr>.93, (sn,idx,k,lag,corr)
   voice_result.append(dict(scene=sn,trace=idx,film_time_seconds=round(k/SR,4),lag_samples=lag,similarity=round(corr,6)))
  del encoded
  eb=sp.run(['ffmpeg','-hide_banner','-nostats','-threads','2','-i',tmp,'-map','0:a:0','-af','ebur128=peak=true','-f','null','-'],capture_output=True,check=True,text=True).stderr
  summary=eb.split('Summary:')[-1]; tp=re.search(r'Peak:\s*([-\d.]+) dBFS',summary); integrated=re.search(r'I:\s*([-\d.]+) LUFS',summary)
  assert tp and integrated,summary
  report['validation'].update(encoded_true_peak_dbtp=float(tp.group(1)),encoded_integrated_lufs=float(integrated.group(1)),dialogue_timing_traces=voice_result)
  assert float(tp.group(1))<=-.5,'Classroom master too near clipping'
  report['output_sha256']=sha(tmp);tmp.replace(out);out.with_suffix('.qc.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
 print(json.dumps(report['validation']));print(out)
if __name__=='__main__':main()
