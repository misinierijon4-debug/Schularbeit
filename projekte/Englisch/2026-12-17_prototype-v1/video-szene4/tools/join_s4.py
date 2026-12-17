#!/usr/bin/env python3
"""Stream-copy four frozen picture blocks; preserve every frame for frame QA."""
import argparse,json,subprocess,tempfile,wave
from pathlib import Path
P=Path(__file__).resolve().parents[1]
a=argparse.ArgumentParser()
a.add_argument("blocks",nargs=4,type=Path)
a.add_argument("--audio",type=Path,default=P/"out"/"scene-4-mix.wav")
a.add_argument("--output",type=Path,required=True)
a.add_argument("--verify-decoded",action="store_true",help="verify exact RGB-equivalent decoded frame sequence (takes time)")
o=a.parse_args()
c=json.loads((P/"src"/"s4-cues.json").read_text())
bounds=[0,c['starts'][13],c['starts'][26],c['starts'][39],c['length']]
expected=[b-a for a,b in zip(bounds,bounds[1:])]
def inspect(p):
 return json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=codec_name,profile,width,height,r_frame_rate,avg_frame_rate,time_base,pix_fmt,nb_frames","-of","json",str(p)]))['streams'][0]
def hashes(p):
 text=subprocess.check_output(["ffmpeg","-v","error","-i",str(p),"-map","0:v:0","-f","framemd5","-"],text=True)
 return [l.rpartition(",")[2].strip() for l in text.splitlines() if l and not l.startswith("#")]
baseline=None
for i,f in enumerate(o.blocks):
 assert f.is_file(),f
 p=inspect(f)
 assert int(p.pop('nb_frames'))==expected[i],(f,expected[i])
 assert p['codec_name']=='h264' and p['r_frame_rate']==p['avg_frame_rate']=='24/1' and p['pix_fmt']=='yuv420p' and p['time_base']=='1/24000',(f,p)
 if baseline is not None:assert baseline==p,(f,p,baseline)
 baseline=p
with wave.open(str(o.audio),'rb') as waveFile:
 assert waveFile.getframerate()==48000 and waveFile.getnframes()==c['length']*2000
output=o.output.resolve();output.parent.mkdir(parents=True,exist_ok=True)
tmp=output.parent/(output.stem+'.partial.mp4')
with tempfile.TemporaryDirectory(prefix='s4-concat-',dir=output.parent) as tmpdir:
 p=Path(tmpdir)
 names=[]
 for i,f in enumerate(o.blocks):
  fp=p/f'block{i}.mp4'; fp.symlink_to(f.resolve());names.append(fp.name)
 manifest=p/'concat.txt';manifest.write_text("ffconcat version 1.0\n"+''.join(f"file '{n}'\nduration {size/24:.9f}\n" for n,size in zip(names,expected)))
 subprocess.run(["ffmpeg","-v","error","-y","-f","concat","-safe","0","-i",str(manifest),"-i",str(o.audio),"-map","0:v:0","-map","1:a:0","-c:v","copy","-video_track_timescale","24000","-c:a","aac","-b:a","192k","-movflags","+faststart",str(tmp)],check=True)
 v=inspect(tmp)
 assert int(v['nb_frames'])==c['length'] and v['r_frame_rate']==v['avg_frame_rate']=='24/1' and v['time_base']=='1/24000',v
 if o.verify_decoded:
  original=[h for f in o.blocks for h in hashes(f)]
  final=hashes(tmp);assert final==original
 tmp.replace(output)
print(json.dumps({"path":str(output),"frames":c['length'],"duration":c['length']/24,"parts":expected,"picture_stream_copy":True,"decoded_match":o.verify_decoded}))
