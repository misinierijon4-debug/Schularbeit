#!/usr/bin/env python3
"""Archive the transferable Scene 4 project, not local cache, tokens, or proof dumps."""
import argparse, hashlib, json, subprocess, zipfile
from pathlib import Path
p=Path(__file__).resolve().parents[1]
a=argparse.ArgumentParser(description=__doc__)
a.add_argument("video",type=Path)
a.add_argument("archive",type=Path)
a.add_argument("--review",type=Path)
o=a.parse_args()
video,archive=o.video.resolve(),o.archive.resolve()
if not video.is_file() or video.suffix!='.mp4': a.error("Expected an existing MP4")
streams=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_type,width,height,avg_frame_rate,nb_frames,channels','-of','json',str(video)]))['streams']
v=next((x for x in streams if x['codec_type']=='video'),{})
sound=next((x for x in streams if x['codec_type']=='audio'),{})
if (v.get('width'),v.get('height'),v.get('avg_frame_rate'),int(v.get('nb_frames',0)),sound.get('channels'))!=(1920,1080,'24/1',6399,2): a.error('Expected 6399 Full-HD picture frames at 24 fps and a stereo audio stream')
root_names=('package.json','package-lock.json','tsconfig.json','FORTSETZEN.md','UEBERGABE.md','audio-ledger.jsonl','lines-source.json','shots-source.json')
files={p/name: name for name in root_names}
for folder,extensions in [('src',{'.ts','.tsx','.json','.svg'}),('tools',{'.cjs','.py'}),('public/audio',{'.mp3','.m4a'})]:
 for f in (p/folder).rglob('*'):
  if f.is_file() and not f.is_symlink() and f.suffix in extensions:
   files[f]=f.relative_to(p).as_posix()
for name in ('Audio-QC.json','Mux-Audio-QC.json','Mux-Picture-Packets-QC.json','Shot-und-Tonprotokoll.csv','approved-picture.sha256'):
 f=p/'out'/name
 if f.is_file(): files[f]='Pruefung/'+name
pnote=p/'out'/'review'/'PRUEFSTAND.md'
if pnote.is_file(): files[pnote]='Pruefung/PRUEFSTAND.md'
files[video]='Export/'+video.name
if o.review:
 rv=o.review.resolve()
 with video.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
 if (rv/'combined-review.json').is_file():
  combined=json.loads((rv/'combined-review.json').read_text())
  if combined['master_sha256']!=digest: a.error('Review and exported video do not match')
  if combined['framewise_visual_gate']!='passed': a.error('Combined framewise visual review is not complete')
  for name in ('combined-review.json','same-decoded-pictures.csv'):
   f=rv/name
   if f.is_file(): files[f]='Pruefung/'+name
  for i,q in enumerate(combined['parts']):
   part=(rv/q['ledger']).resolve()
   if json.loads((part/'source.json').read_text())['source_sha256']!=q['source_sha256']: a.error('Part review provenance changed')
   evidence=('status.json','source.json','machine.json','manual.jsonl','manual-exceptions.jsonl','frames.csv','frames.sha256','pictures.framehash','inherited-identical-pictures.jsonl','revision-comparison.json','lab-continuity-rgb-proof.json')
   for name in evidence:
    f=part/name
    if f.is_file(): files[f]='Pruefung/Part-'+str(i+1)+'/'+name
   ancestry=part/'inherited-identical-pictures.jsonl'
   if ancestry.is_file():
    for src in {json.loads(row)['from_ledger'] for row in ancestry.read_text().splitlines() if row.strip()}:
     previous=(part/src).resolve()
     if previous.parent!=part.parent: a.error('Unexpected prior-review path')
     for name in ('source.json','manual.jsonl','pictures.framehash'):
      f=previous/name
      if f.is_file(): files[f]='Pruefung/Part-'+str(i+1)+'-Vorversion/'+name
 else:
  if json.loads((rv/'source.json').read_text())['source_sha256']!=digest: a.error('Review and exported video do not match')
  for name in ('status.json','source.json','machine.json','manual.jsonl','manual-exceptions.jsonl','frames.csv','frames.sha256'):
   f=rv/name
   if f.is_file(): files[f]='Pruefung/'+name
archive.parent.mkdir(parents=True,exist_ok=True)
temp=archive.with_suffix('.partial.zip')
with zipfile.ZipFile(temp,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=5) as z:
 z.writestr('video-szene4/.gitignore','node_modules/\nout/\n')
 for f,name in sorted(files.items(),key=lambda x:x[1]): z.write(f,'video-szene4/'+name)
with zipfile.ZipFile(temp) as z:
 assert z.testzip() is None
 assert len([n for n in z.namelist() if '/public/audio/S4-' in n and n.endswith('.mp3')])==34
temp.replace(archive)
print(json.dumps({'archive':str(archive),'files':len(files)+1,'bytes':archive.stat().st_size}))
