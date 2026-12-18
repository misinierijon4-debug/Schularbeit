#!/usr/bin/env python3
"""Locate the exact release inputs under explicitly supplied directories, then rebuild without touching them."""
from pathlib import Path
import argparse,hashlib,json,sys,subprocess
def hashfile(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1<<20),b''):h.update(b)
 return h.hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--assets',nargs='+',type=Path,required=True,help='Only scan these specified asset folders; no network');ap.add_argument('--manifest',type=Path,default=Path(__file__).with_name('r6-inputs.json'));ap.add_argument('--output',type=Path,required=True);ap.add_argument('--cache',type=Path);ap.add_argument('--check-only',action='store_true');args=ap.parse_args();d=json.loads(args.manifest.read_text());entries=d['assets']; by_size={e['size'] for e in entries.values()};candidates={};wanted={r['sha256'] for r in entries.values()}
 for base in args.assets:
  assert base.is_dir(),base
  for root,dirs,files in __import__('os').walk(base):
   dirs[:]=[v for v in dirs if v not in ('.git','node_modules','.cache')]
   for name in files:
    p=Path(root)/name
    if not name.lower().endswith(('.mp4','.wav','.flac')):continue
    try:sz=p.stat().st_size
    except OSError:continue
    if sz not in by_size:continue
    h=hashfile(p)
    if h in wanted:candidates.setdefault(h,p)
 missing=[(k,v['name'],v['sha256']) for k,v in entries.items() if v['sha256'] not in candidates]
 if missing:
  print('Missing exact inputs; no substitutions were made:',file=sys.stderr)
  for m in missing:print(*m,sep=' | ',file=sys.stderr)
  raise SystemExit(2)
 found={k:candidates[v['sha256']] for k,v in entries.items()};print(f'{len(found)} exact movie/audio assets verified.',flush=True)
 if args.check_only:return
 # Passing music by SHA, not loose directory names; same sum order as the internal --score-dir shortcut.
 cmd=[sys.executable,Path(__file__).with_name('assemble_film.py'),'--scenes',*(found[f'scene{i}'] for i in range(1,5)),'--credits',found['credits'],'--audio-override','4='+str(found['s4-bed']),'--s3-dialogue-db','1.8','--mode','30','--threads','3']
 for key,c,off,g in d['stems']:cmd.extend(['--stem',f'{c}:{off}:{g}:{found[key]}'])
 if args.cache:cmd+=['--cache',args.cache]
 cmd+=['--output',args.output];subprocess.run(cmd,check=True)
if __name__=='__main__':main()
