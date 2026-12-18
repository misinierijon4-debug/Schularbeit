#!/usr/bin/env python3
"""Overlay the verified S4.36 breath correction on an exact canonical 48 kHz scene-4 stereo source. Python stdlib + ffmpeg."""
import argparse,array,hashlib,json,pathlib,subprocess,sys,wave,shutil,tempfile
p=argparse.ArgumentParser(description=__doc__);p.add_argument('source',type=pathlib.Path);p.add_argument('output',type=pathlib.Path);args=p.parse_args()
here=pathlib.Path(__file__).resolve().parent
info=json.loads((here/'cue.json').read_text())
def file_sha(f):
 with f.open('rb') as h: return hashlib.file_digest(h,'sha256').hexdigest()
if args.source.resolve()==args.output.resolve(): raise SystemExit('Choose a separate output; the source stays intact.')
if args.output.exists(): raise SystemExit('Output exists; choose a fresh name.')
if file_sha(args.source) not in info['allowed_sources']:raise SystemExit('Source is not the verified Szene 4 v2 export or its tested WAV rebuild. Apply this cue before picture edits/music; never apply to a different cut.')
stem=here/info['delta_file']
if file_sha(stem)!=info['delta_sha256']:raise SystemExit('Damaged delta')
def decode(f,cap=None):
 cmd=['ffmpeg','-nostdin','-v','error','-i',str(f),'-map','0:a:0','-ac','2','-ar','48000']
 if cap: cmd+=['-af',f'atrim=end_sample={cap}']
 return subprocess.check_output(cmd+['-f','s16le','-'])
with tempfile.TemporaryDirectory() as td:
 wav_source=args.source
 if args.source.suffix.lower()!='.wav':
  wav_source=pathlib.Path(td)/'source.wav'
  subprocess.run(['ffmpeg','-nostdin','-v','error','-i',str(args.source),'-map','0:a:0','-ac','2','-ar','48000','-af',f'atrim=end_sample={info["source_sample_frames"]}','-c:a','pcm_s16le',str(wav_source)],check=True)
 delta=array.array('h');delta.frombytes(decode(stem))
 if sys.byteorder!='little':delta.byteswap()
 with wave.open(str(wav_source),'rb') as r:
  if (r.getframerate(),r.getnchannels(),r.getsampwidth(),r.getnframes())!=(48000,2,2,info['source_sample_frames']):raise SystemExit('Unexpected source PCM format/length')
  with wave.open(str(args.output),'wb') as w:
   w.setparams(r.getparams())
   left=info['start_sample_frame']
   while left:
    n=min(left,48000);w.writeframesraw(r.readframes(n));left-=n
   b=array.array('h');b.frombytes(r.readframes(len(delta)//2))
   if sys.byteorder!='little':b.byteswap()
   for i,x in enumerate(delta):
    v=b[i]+x
    if not -32768<=v<=32767:raise SystemExit('Unexpected overflow. Check source.')
    b[i]=v
   if sys.byteorder!='little':b.byteswap()
   w.writeframesraw(b.tobytes())
   while True:
    c=r.readframes(48000)
    if not c:break
    w.writeframesraw(c)
print(f'{args.output.name}: {file_sha(args.output)}')
