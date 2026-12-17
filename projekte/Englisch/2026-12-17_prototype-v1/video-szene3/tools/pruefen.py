"""MP4 komplett dekodieren, beide Seiten jedes Schnitts und die Tonspur prüfen."""
import json, sys, wave, hashlib, subprocess as sp
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

video=Path(sys.argv[1])
shots=json.loads(Path('src/cues.json').read_text())
ledger=[json.loads(line) for line in Path('audio-ledger.jsonl').read_text(encoding='utf8').splitlines()]
ordered={x for row in ledger for x in row.get('ids',[])}
saved={row['generation']:row for row in ledger if row['status']=='saved'}
assert len(ordered)==46 and ordered==set(saved)
for r in saved.values():
    assert hashlib.sha256(Path(r['file']).read_bytes()).hexdigest().upper()==r['sha256']
probe=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',video]))
v,a=probe['streams'][:2]
assert (v['width'],v['height'],v['avg_frame_rate'],v['pix_fmt'],v['codec_name'])==(1920,1080,'30/1','yuv420p','h264')
assert a['codec_name']=='aac'
frames=sum(s['len'] for s in shots)
assert abs(float(a['duration'])-frames/30)<.04
# Schnittpaare, je ein Bild pro Einstellung und zusätzliche Bilder der Actionschnitte
cuts=[n for shot in shots[1:] for n in (shot['start']-1,shot['start'])]
mids=[shot['start']+shot['len']//2 for shot in shots]
details=[shots[s-1]['start']+f for s,fs in {
    1:[28,62,99],3:[105,113],4:range(10,98,17),5:[50,70,88,102,128],7:[56,84],
    13:[34,55,56],17:[7,15,28,44,58],18:[21,37],20:[8,27,42,55,62,65,67,68,76,86],
    22:[19,45],23:[14,65],25:[13,47,105],26:[6,19,30,42],27:[16,21,29,53,78],
    29:[12,19,24,29,158,190],30:[17,25,48,70,95,118],31:[88,165,221]
}.items() for f in fs]
wanted=set(cuts+mids+details)
imgs={};black=[];border=[]
w,h=352,198
p=sp.Popen(['ffmpeg','-loglevel','error','-xerror','-i',video,'-an','-vf',f'scale={w}:{h}:flags=area','-pix_fmt','rgb24','-f','rawvideo','-'],stdout=sp.PIPE)
n=0
while True:
    data=p.stdout.read(w*h*3)
    if not data:break
    arr=np.frombuffer(data,dtype='uint8').reshape(h,w,3)
    if arr.max()<36:black.append(n)
    if min(arr[:,0].mean(),arr[:,-1].mean(),arr[0].mean(),arr[-1].mean())<6:border.append(n)
    if n in wanted:imgs[n]=Image.frombytes('RGB',(w,h),data)
    n+=1
assert p.wait()==0 and n==frames
def sheet(name,nums,cols):
    out=Image.new('RGB',(cols*w,((len(nums)+cols-1)//cols)*(h+18)),'#192435')
    draw=ImageDraw.Draw(out)
    for i,f in enumerate(nums):
        x=i%cols*w;y=i//cols*(h+18)
        out.paste(imgs[f],(x,y))
        s=next(s for s in shots if s['start']<=f<s['start']+s['len'])
        draw.text((x+4,y+h+1),f"3.{s['s']:02}   +{f-s['start']}    |    {f}",fill='white')
    out.save('out/'+name+'.jpg',quality=92)
sheet('Uebersicht',mids,5)
for name,nums in [('Schnitt',cuts),('Aktion',details)]:
    for j in range(0,len(nums),24):sheet(name+str(j//24),nums[j:j+24],4)
with wave.open('public/dialog.wav','rb') as src:
    ref=np.frombuffer(src.readframes(src.getnframes()),dtype='<i2').astype('float32')/32768
aout=np.frombuffer(sp.check_output(['ffmpeg','-loglevel','error','-xerror','-i',video,'-vn','-ar','48000','-ac','1','-f','f32le','-']),dtype='<f4')
assert abs(len(ref)-len(aout))<1920
def env(x):
    return np.sqrt(np.mean(x[:(len(x)//480)*480].reshape(-1,480)**2,axis=1))
r=env(ref);m=env(aout)
sync={}
for sh in shots:
    for c in sh['cues']:
        st=int((sh['start']+c['at'])*100/30)
        stop=st+int(len(c['mouth'])*100/30)
        sync[c['file'][:5]]=round(float(np.corrcoef(r[st:stop],m[st:stop])[0,1]),5)
assert len(sync)==23
report={'frames':n,'seconds':n/30,'black':black,'border':border,'audio_Hz':a['sample_rate'],'audio_s':a['duration'],'peak_dBFS':round(float(20*np.log10(abs(aout).max())),2),'correlation_10ms':sync,'credits':sum(x['price']['credits'] for x in saved.values()),'sha256':hashlib.sha256(video.read_bytes()).hexdigest()}
Path('out/QC.json').write_text(json.dumps(report,indent=2))
print(report)
assert not black and not border and min(sync.values())>.96 and abs(aout).max()<1
