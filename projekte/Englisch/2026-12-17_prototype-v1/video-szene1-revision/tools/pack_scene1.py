#!/usr/bin/env python3
"""Package Scene 1 alone after the independent visual review. Never includes staging receipts."""
from pathlib import Path
import argparse, hashlib, json, subprocess, zipfile
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('video',type=Path);p.add_argument('archive',type=Path)
p.add_argument('--review',type=Path,required=True);p.add_argument('--mix',type=Path,required=True)
p.add_argument('--takes',type=Path,default=ROOT/'out'/'s1-audio-private'/'quelle'/'stimmen')
a=p.parse_args()
v,z=a.video.resolve(),a.archive.resolve()
probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_type,width,height,avg_frame_rate,nb_frames,duration,sample_rate,channels','-of','json',str(v)]))['streams']
pic=next(x for x in probe if x['codec_type']=='video')
aud=next(x for x in probe if x['codec_type']=='audio')
assert [pic['width'],pic['height'],pic['avg_frame_rate'],int(pic['nb_frames'])]==[1920,1080,'24/1',3727],pic
assert abs(float(pic['duration'])-float(aud['duration']))<.043,(pic,aud)
with v.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
rv=a.review.resolve()
jf=rv/'status.json'
if not jf.is_file(): jf=rv/'combined-review.json'
r=json.loads(jf.read_text())
assert (r.get('source_sha256') or r.get('master_sha256'))==digest, 'review points to different export'
if 'release_picture_gate' in r:
 assert r['release_picture_gate']=='PASS' and r['story_pictures_visually_checked']+r['placeholders_visually_checked']==3727 and r['covers_whole_scene'], 'unfinished visual gate'
else:
 assert r.get('manual_visual_frames')==3727 and r.get('framewise_visual_gate')=='passed', 'unfinished visual gate'
files={v:'Export/'+v.name,a.mix.resolve():'public/ton/Szene1.wav'}
render_receipt=v.with_suffix('.mp4.render.json')
if render_receipt.is_file(): files[render_receipt]='Pruefung/render.json'
for name in ('package.json','package-lock.json','tsconfig.json','remotion.config.ts','eslint.config.mjs','.prettierrc','README.md','ELEVENLABS.md','UEBERGABE.md','ton.py','zeiten.json'):
 f=ROOT/name
 if f.is_file(): files[f]=name
for sub,suff in [('src',{'.ts','.tsx','.json','.svg'}),('tools',{'.py','.cjs','.md','.json'}),('public/geraeusche',{'.wav','.mp3','.flac'})]:
 for f in (ROOT/sub).rglob('*'):
  if f.is_file() and not f.is_symlink() and f.suffix in suff: files[f]=str(f.relative_to(ROOT))
takes=[f for f in a.takes.glob('S1-*.mp3') if f.is_file() and not f.is_symlink()]
assert len(takes)==15,'missing original cast takes'
for f in takes: files[f.resolve()]='public/stimmen/'+f.name
for name in ('source.json','status.json','combined-review.json','machine.json','manual.jsonl','visual-entries.jsonl','machine-events.json','events.json','manual-exceptions.jsonl','frames.csv','frames.sha256','pictures.framehash','picture-rgb-sha256.tsv','prior-identical-pictures.jsonl','carry.json','carry-summary.json','carry-manifest.json','PRUEFSTAND.md','audio-qc.json'):
 f=rv/name
 if f.is_file(): files[f]='Pruefung/'+name
for f in (ROOT/'out').glob('S1-*-QC.json'):
 if f.is_file(): files[f]='Pruefung/'+f.name
initial=ROOT/'out'/'review'/'S1-AUSGANGSPRUEFUNG.md'
if initial.is_file(): files[initial]='Pruefung/'+initial.name
z.parent.mkdir(parents=True,exist_ok=True)
tmp=z.with_suffix('.partial.zip')
with zipfile.ZipFile(tmp,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=5) as o:
 o.writestr('video-szene1-revision/.gitignore','node_modules/\nout/\npublic/stimmen/\npublic/ton/\n')
 for f,dst in sorted(files.items(),key=lambda x:x[1]): o.write(f,'video-szene1-revision/'+dst)
with zipfile.ZipFile(tmp) as o: assert o.testzip() is None
tmp.replace(z)
print(json.dumps(dict(files=len(files)+1,archive=z.name,bytes=z.stat().st_size,mp4sha256=digest)))
