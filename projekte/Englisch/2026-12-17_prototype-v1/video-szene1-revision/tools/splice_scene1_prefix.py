#!/usr/bin/env python3
"""Replace an IDR-aligned range, preserving all untouched H.264 picture packets exactly."""
from pathlib import Path
import argparse,hashlib,json,subprocess,tempfile
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('base',type=Path);p.add_argument('prefix',type=Path);p.add_argument('mix',type=Path);p.add_argument('output',type=Path)
p.add_argument('--span',type=int,nargs=2,metavar=('START','END'),default=[0,1242],help='replacement global frames; end exclusive')
o=p.parse_args()
o.output.parent.mkdir(exist_ok=True,parents=True)
base,prefix,mix,output=(x.resolve() for x in (o.base,o.prefix,o.mix,o.output))
assert not output.exists()
def packets(f):
 data=subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_packets','-show_data_hash','SHA256','-show_entries','packet=pts,dts,duration,flags,data_hash','-of','json',str(f)])
 return json.loads(data)['packets']
def ff(*k):subprocess.run(['ffmpeg','-hide_banner','-v','error','-nostdin','-y',*map(str,k)],check=True)
original=packets(base); replacement=packets(prefix); start,end=o.span
assert len(original)==3727 and 0<=start<end<3727 and len(replacement)==end-start
for boundary in (start,end):
 assert original[boundary]['pts']==boundary*1000 and 'K' in original[boundary]['flags'],f'not an IDR at {boundary}'
assert sorted(x['pts'] for x in replacement)==[i*1000 for i in range(end-start)]
source_info=json.loads(prefix.with_suffix('.mp4.render.json').read_text()) if prefix.with_suffix('.mp4.render.json').exists() else {}
with tempfile.TemporaryDirectory(dir=output.parent,prefix='s1-splice-') as name:
 d=Path(name)
 cuttimes=','.join(str(k/24) for k in (start,end) if k)
 ff('-i',base,'-map','0:v:0','-c:v','copy','-f','segment','-segment_format','mp4','-segment_times',cuttimes,'-reset_timestamps','1','-segment_format_options','video_track_timescale=24000',d/'v%02d.mp4')
 rest=d/('v02.mp4' if start else 'v01.mp4')
 assert [x['data_hash'] for x in packets(rest)]==[x['data_hash'] for x in original[end:]],'not a clean end split'
 if start: assert [x['data_hash'] for x in packets(d/'v00.mp4')]==[x['data_hash'] for x in original[:start]],'not a clean start split'
 (d/'new.mp4').symlink_to(prefix)
 master_parts=[('v00.mp4',start)] if start else []
 master_parts += [('new.mp4',end-start),(rest.name,3727-end)]
 (d/'list.txt').write_text(''.join(f"file '{n}'\nduration {c/24:.9f}\n" for n,c in master_parts))
 temp=d/'complete.mp4'
 ff('-f','concat','-safe','0','-auto_convert','0','-i',d/'list.txt','-i',mix,'-map','0:v:0','-map','1:a:0','-c:v','copy','-c:a','aac','-b:a','192k','-video_track_timescale','24000','-movflags','+faststart',temp)
 new=packets(temp)
 assert sorted(x['pts'] for x in new)==[i*1000 for i in range(3727)]
 assert all(x['duration']==1000 for x in new)
 expected=original[:start]+replacement+original[end:]
 assert [x['data_hash'] for x in new]==[x['data_hash'] for x in expected],'original packets not reproduced'
 temp.replace(output)
 info={'engine':'S1 exact CFR stream-copy picture splice','source_frame_range':[0,3726],'source_total_frames':3727,'fps':24,'width':1920,'height':1080,'changed_picture_range':[start,end-1],'picture_source_sha256':source_info.get('picture_source_sha256'),'unchanged_picture_packets':3727-(end-start),'verified_packet_sha256_matching':True}
 for f,k in ((base,'base_sha256'),(prefix,'new_prefix_sha256'),(mix,'audio_mix_sha256'),(output,'output_sha256')):
  with f.open('rb') as stream: info[k]=hashlib.file_digest(stream,'sha256').hexdigest()
 output.with_suffix('.mp4.render.json').write_text(json.dumps(info,indent=2)+'\n')
 print(json.dumps(info))
