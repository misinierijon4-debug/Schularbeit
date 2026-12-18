#!/usr/bin/env python3
"""Replace the two revised, IDR-aligned shots; copy all other frames and audio verbatim."""
import argparse,hashlib,json,math,subprocess,tempfile
from pathlib import Path
FPS=24; BASE_SHA="ce4d40d6bdd8f14df25b5e302da816b9d42ac3bc468b74e64fc1645aa8924243"
CUT=[0,1996,2385,2472,2605,6399]
def ff(*k):
 subprocess.run(['ffmpeg','-hide_banner','-v','error','-y','-nostdin',*map(str,k)],check=True)
def pk(file,stream):
 fields='pts,dts,duration,flags,data_hash'
 return json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams',stream,'-show_packets','-show_data_hash','SHA256','-show_entries','packet='+fields,'-of','json',str(file)]))['packets']
def sha(p):
 with open(p,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def main():
 a=argparse.ArgumentParser(description=__doc__);a.add_argument('original',type=Path);a.add_argument('shot15',type=Path);a.add_argument('shot17',type=Path);a.add_argument('result',type=Path);a.add_argument('--receipt',type=Path)
 o=a.parse_args(); orig=o.original.absolute(); frames=pk(orig,'v:0'); assert sha(orig)==BASE_SHA and len(frames)==6399,'wrong input master'
 assert not o.result.exists(),'choose an unused output filename'
 for f in CUT[:-1]:assert frames[f]['pts']==1000*f and 'K' in frames[f]['flags'],f
 inputs=[None,o.shot15,None,o.shot17,None];expected=[]; originals={p['pts']:p for p in frames}
 with tempfile.TemporaryDirectory(dir=o.result.parent) as temp:
  d=Path(temp).absolute();ff('-i',orig,'-map','0:v:0','-c:v','copy','-f','segment','-segment_format','mp4','-segment_times',','.join(str(x/FPS) for x in CUT[1:-1]),'-reset_timestamps','1','-segment_format_options','video_track_timescale=24000',d/'v%02d.mp4')
  manifest="ffconcat version 1.0\n"
  for i,(l,h) in enumerate(zip(CUT,CUT[1:])):
   p=(d/f'v{i:02}.mp4') if inputs[i] is None else inputs[i].absolute()
   assert (h-l)==len(pk(p,'v:0')),str(p)
   seq=pk(p,'v:0')
   if inputs[i] is None: assert [e['data_hash'] for e in seq]==[e['data_hash'] for e in frames[l:h]]
   for e in seq: expected.append(e['data_hash'])
   target=d/f'j{i}.mp4';target.symlink_to(p)
   manifest+=f"file '{target.name}'\nduration {(h-l)/FPS:.9f}\n"
  file=d/'manifest.ffconcat';file.write_text(manifest)
  output=d/'revised.mp4';ff('-f','concat','-safe','0','-auto_convert','0','-i',file,'-i',orig,'-map','0:v:0','-map','1:a:0','-c','copy','-video_track_timescale','24000','-movflags','+faststart',output)
  vp=pk(output,'v:0'); ap=pk(output,'a:0'); oldap=pk(orig,'a:0')
  assert [p['pts'] for p in sorted(vp,key=lambda p:p['pts'])]==[i*1000 for i in range(6399)]
  assert all(p['duration']==1000 for p in vp)
  assert [e['data_hash'] for e in vp]==expected
  assert [(p['pts'],p['dts'],p['duration'],p['data_hash']) for p in oldap]==[(p['pts'],p['dts'],p['duration'],p['data_hash']) for p in ap], 'audio payload and timing are not bit-identical'
  ff('-threads','2','-i',output,'-map','0:v:0','-threads','1','-f','null','-')
  o.result.parent.mkdir(parents=True,exist_ok=True);output.replace(o.result)
 receipt={'original_sha256':BASE_SHA,'new_sha256':sha(o.result),'original_audio_packets_identical':len(ap),'timeline_frames':6399,'fps':24,'changed_shots_exclusive':[[1996,2385],[2472,2605]],'revised_frames':522,'unchanged_video_packets_identical':5877,'complete_decode':True}
 if o.receipt:o.receipt.write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps(receipt))
if __name__=='__main__':main()
