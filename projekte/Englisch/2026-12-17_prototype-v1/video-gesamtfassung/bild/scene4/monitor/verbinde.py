#!/usr/bin/env python3
"""Replace the eight shots whose graphical monitors include the ghost cursor; copy all other frames and audio verbatim."""
import argparse,hashlib,json,math,subprocess,tempfile
from pathlib import Path
FPS=24; BASE_SHA="58a2d76eb0c26def8cc78d67713993519f37f730a9c85dbc878fed30a610f224"
REPLACEMENTS={2605:[(18,96)],2749:[(20,48)],2936:[(22,48)],3564:[(24,95)],3812:[(29,36)],4033:[(31,24),(32,72)],4697:[(38,93)]}
CUT=sorted({0,6399,*REPLACEMENTS,*(lo+sum(n for _,n in parts) for lo,parts in REPLACEMENTS.items())})
def ff(*k):
 subprocess.run(['ffmpeg','-hide_banner','-v','error','-y','-nostdin',*map(str,k)],check=True)
def pk(file,stream):
 fields='pts,dts,duration,flags,data_hash'
 return json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams',stream,'-show_packets','-show_data_hash','SHA256','-show_entries','packet='+fields,'-of','json',str(file)]))['packets']
def sha(p):
 with open(p,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def main():
 a=argparse.ArgumentParser(description=__doc__);a.add_argument("original",type=Path);a.add_argument("shots",type=Path);a.add_argument("result",type=Path);a.add_argument("--receipt",type=Path)
 o=a.parse_args();orig=o.original.resolve(strict=True);assert sha(orig)==BASE_SHA,"wrong scene master";assert not o.result.exists(),"choose a fresh output filename"
 frames=pk(orig,"v:0");assert len(frames)==6399
 for f in CUT[:-1]:assert frames[f]["pts"]==1000*f and "K" in frames[f]["flags"],f
 expected=[];same=0;o.result.parent.mkdir(parents=True,exist_ok=True)
 with tempfile.TemporaryDirectory(dir=o.result.parent) as temp:
  d=Path(temp).absolute();ff("-i",orig,"-map","0:v:0","-c:v","copy","-f","segment","-segment_format","mp4","-segment_times",",".join(str(x/FPS) for x in CUT[1:-1]),"-reset_timestamps","1","-segment_format_options","video_track_timescale=24000",d/"v%02d.mp4")
  manifest="ffconcat version 1.0\n";parseq=[]
  for i,(l,h) in enumerate(zip(CUT,CUT[1:])):
   entries=[((o.shots/f"4.{n}.mp4").resolve(strict=True),k) for n,k in REPLACEMENTS[l]] if l in REPLACEMENTS else [(d/f"v{i:02}.mp4",h-l)]
   assert sum(k for p,k in entries)==h-l
   for p,k in entries:
    seq=pk(p,"v:0");assert len(seq)==k
    if l not in REPLACEMENTS:assert [e["data_hash"] for e in seq]==[e["data_hash"] for e in frames[l:h]];same+=k
    else: assert "K" in seq[0]["flags"] and sorted(e["pts"] for e in seq)==[j*1000 for j in range(k)]
    expected+=[e["data_hash"] for e in seq];tar=d/("j%02d.mp4"%len(parseq));tar.symlink_to(p);parseq.append(tar)
    manifest+=f"file '{tar.name}'\nduration {k/FPS:.9f}\n"
  file=d/"manifest.ffconcat";file.write_text(manifest);output=d/"revised.mp4"
  ff("-f","concat","-safe","0","-auto_convert","0","-i",file,"-i",orig,"-map","0:v:0","-map","1:a:0","-c","copy","-video_track_timescale","24000","-movflags","+faststart",output)
  vp=pk(output,"v:0");ap=pk(output,"a:0");oldap=pk(orig,"a:0")
  assert sorted(p["pts"] for p in vp)==[j*1000 for j in range(6399)] and all(p["duration"]==1000 for p in vp)
  assert [e["data_hash"] for e in vp]==expected
  assert [(p["pts"],p["dts"],p["duration"],p["data_hash"]) for p in ap]==[(p["pts"],p["dts"],p["duration"],p["data_hash"]) for p in oldap]
  ff("-threads","2","-i",output,"-map","0:v:0","-threads","1","-f","null","-");output.replace(o.result)
 r={"original_sha256":BASE_SHA,"new_sha256":sha(o.result),"identical_audio_packets":len(ap),"total_frames":6399,"replacement_frames":6399-same,"unaffected_video_packets_identical":same,"fps":24,"affected_shots":[n for es in REPLACEMENTS.values() for n,k in es],"complete_decode":True}
 if o.receipt:o.receipt.write_text(json.dumps(r,indent=2)+"\n")
 print(json.dumps(r))
if __name__=="__main__":main()
