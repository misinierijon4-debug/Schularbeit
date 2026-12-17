"""Feste Bildrate, Originaltempo. Alle Marken relativ zum Bildanfang des Shots."""
import json, csv, re, subprocess as sp, wave
from pathlib import Path
import numpy as np
FPS=30
SR=48000
block=SR//FPS
audio=Path('public/audio')
rows=list(csv.DictReader(open(Path('../zeilen.csv') if Path('../zeilen.csv').exists() else Path('zeilen.csv'),encoding='utf-8-sig'),delimiter=';'))
lines=[r for r in rows if r['szene']=='3']
choice='KQV 3bl tDq iyy AKP iep 15D u3T g1c 2A6 krK Mdv HeA T1t 3uc gCT 64P keA cJx Ezb BAA iEj SCj'.split()
pre={1:120,2:14,3:9,8:32,10:21,11:6,12:58,13:2,14:4,15:7,16:2,17:11,18:7,19:18,20:15,21:11,22:12,23:28}
post={1:20,2:18,3:31,4:26,5:14,6:16,7:21,8:23,9:12,10:22,11:6,12:6,13:6,14:6,15:24,16:5,17:12,18:22,19:0,20:18,21:25,22:0,23:60}
silent={4:100,5:150,6:90,7:180,8:180,23:90,25:120,26:60,27:100,30:148}
def norm(s):return re.sub('[^a-z]','',s.lower())
def take(n,row):
    path=next(audio.glob(f"S3-{n:02}-"+(choice[n-1] if n<=len(choice) else '')+'*.json'))
    data=json.loads(path.read_text(encoding='utf8'))
    assert data['voice']==row['sprecher'].replace('Erijon','Erijon2') and data['model']=='eleven_v4'
    words=[]; tag=False
    for w in data['words']:
        if '[' in w['text']:tag=True
        if not tag:words.append(w)
        if ']' in w['text']:tag=False
    assert norm(' '.join(w['text'] for w in words))==norm(re.sub(r'\(.*?\)','',row['text'])),path
    mp3=path.with_suffix('.mp3')
    duration=float(sp.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',mp3]))
    a=np.frombuffer(sp.check_output(['ffmpeg','-loglevel','error','-i',mp3,'-ar',str(SR),'-ac','1','-f','f32le','-']),dtype='<f4').copy()
    assert abs(duration-len(a)/SR)<.1
    # Hörkontrolle: vorgeschobene Wiederholung von "You do not" bzw. "You".
    cut={2:1.64,4:.405}.get(n,0)
    a=a[round(cut*SR):]
    for w in words:
        w['start']-=cut
        w['end']-=cut
    a=np.pad(a,(0,-len(a)%block))
    rms=np.sqrt(np.mean(a.reshape(-1,block)**2,axis=1))
    voice=np.percentile(rms,90)
    db={2:-3,6:-2,8:-2,10:-4,12:2,14:1,15:3,16:2,18:1,19:-2,20:-3,21:-1,22:-3,23:-5}.get(n,0)
    a*=10**((db-16)/20)/voice
    a=.92*np.tanh(a/.92)
    a[:192]*=np.linspace(0,1,192);a[-192:]*=np.linspace(1,0,192)
    env=np.convolve(np.clip((rms/voice-.045)*1.12,0,1)**.65,[.18,.56,.26],'same')
    mouth=[]
    for f in range(len(rms)):
        t=(f+1.25)/FPS
        w=next((x for x in words if x['start']<=t<x['end']),None)
        o=float(env[min(f+1,len(env)-1)])*.75
        width=1
        if w:
            name=norm(w['text'])
            if name.startswith(('m','b','p')) and t-w['start']<.065:o=0
            elif name.startswith(('f','v')) and t-w['start']<.08:o=min(o,.13)
            if name in ('you','do','who','no','too','to','much','book','would','words','us','good','could','wrong','told','someone','your'):width=.71
            if name in ('me','see','he','please','weak','even','fear','reading'):width=1.14
        mouth.append([round(o,3),width])
    return a,dict(n=n,file=mp3.name,voice=data['voice'],mouth=mouth,words=[[norm(w['text']),round(w['start']*FPS)] for w in words])
shots=[];chunks=[];start=0
for s in range(1,32):
    cues=[];length=silent.get(s,0)
    for n,row in enumerate(lines,1):
        if row['shot']!=f'3.{s:02}':continue
        a,cue=take(n,row)
        cue['at']=length+pre.get(n,10)
        cues.append(cue);chunks.append(((start+cue['at'])*block,a))
        length=cue['at']+len(a)//block+post[n]
    shots.append(dict(s=s,start=start,len=length,cues=cues))
    print(s,start,length,[(c['n'],c['file'][:9]) for c in cues])
    start+=length
mix=np.zeros(start*block)
for i,a in chunks:mix[i:i+len(a)]+=a
with wave.open('public/dialog.wav','wb') as out:
    out.setparams((1,2,SR,0,'NONE',''))
    out.writeframes((mix*32767).astype('<i2').tobytes())
Path('src/cues.json').write_text(json.dumps(shots,separators=(',',':')))
print(start,'Frames',start/FPS,'Sekunden')
