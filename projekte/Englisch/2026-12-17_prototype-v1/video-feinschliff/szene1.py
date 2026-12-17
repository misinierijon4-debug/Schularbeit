"""Schnittzeiten, Mundformen und lokaler Mono-Mix. Im video-Ordner nach robot.ps1."""
from pathlib import Path
import json
import wave
import numpy as np

ROOT = Path('public/robot')
RATE, FPS = 24000, 24
SPF = RATE//FPS
rng = np.random.default_rng(42)
takes, levels, words = {}, {}, {}

def read(path):
    with wave.open(str(path)) as w:
        rate = w.getframerate()
        assert w.getnchannels()==1 and w.getsampwidth()==2
        data=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').astype(float)
    return np.interp(np.arange(round(len(data)*RATE/rate))*rate/RATE,np.arange(len(data)),data)

for i in range(1,14):
    path=ROOT/f"S1-{i:02}.wav"
    data=read(path)
    cues=[]
    cuts=[]
    end=0
    for line in path.with_suffix('.txt').read_text().splitlines():
        _,duration,v=map(int,line.split())
        # Kürzere Satzpausen für den Dialog. Die freigegebene Schnittprobe bleibt synchron.
        if i not in (5,6,7) and v==0 and duration>=400:
            keep=420 if duration>=700 else 260
            cuts.append((end+keep,end+duration))
        end+=duration
        cues.append((end,v))
    def trim(ms):
        return ms-sum(max(0,min(ms,b)-a) for a,b in cuts)
    for a,b in reversed(cuts):
        data=np.r_[data[:a*24],data[b*24:]]
    takes[i]=data
    frames=[]
    j=0
    for f in range(int(np.ceil(len(data)/SPF))):
        while j<len(cues) and trim(cues[j][0])<=(f+1)*1000/FPS:
            j+=1
        viseme=cues[j][1] if j<len(cues) else 0
        level=np.abs(data[f*SPF:(f+1)*SPF]).mean()
        frames.append([round(100*min(1,(level/4700)**.7)),viseme])
    levels[i]=frames
    # SAPI liefert die Ereignispositionen in 16-kHz-Einheiten, David spricht mit 22,05 kHz.
    marks=[]
    for line in path.with_suffix('.words').read_text().splitlines():
        pos,word=line.split(' ',1)
        marks.append((word,8+round(trim(int(pos)*16000/22050)*FPS/1000)))
    words[i]=marks
    print(i,len(frames),' '.join(f"{w}:{t}" for w,t in marks))

line_shot={1:2,2:3,3:4,4:5,5:9,6:10,7:11,8:14,9:15,10:17,11:19,12:21,13:23}
lengths={1:120,6:72,7:120,8:72,12:120,13:48,16:132,18:48,20:120,22:72}
for i,s in line_shot.items():
    lengths[s]=len(levels[i])+11
lengths.update({9:120,10:144,11:168})
lengths[21]+=32
lengths[23]=next(t for w,t in words[13] if w=='it')
lengths[24]=8+len(levels[13])+48-lengths[23]
start={1:0}
for shot in range(1,25):
    start[shot+1]=start[shot]+lengths[shot]
print(start)
Path('src/Schnitt.ts').write_text('// Generiert mit szene1.py. Zeitangaben in Bildern ab 0.\n'
    +'export const start: number[] = '+json.dumps([0]+list(start.values()))+';\n'
    +'export const sprechdaten: Record<number,[number,number][]> = '+json.dumps({i:levels[i] for i in levels if i not in (5,6,7)},separators=(',',':'))+';\n')
mix=np.zeros(start[25]*SPF)
def add(s,f,a):
    j=round((start[s]+f)*SPF)
    mix[j:j+len(a)]+=a
for i,s in line_shot.items():
    data=takes[i]
    # Subtile Unterschiede der Klangfarbe beim gleichen Platzhaltersprecher.
    if i in (2,5,8,10,12):
        data=.76*data+.24*np.roll(data,3)
    elif i in (3,6):
        data=1.19*data-.19*np.roll(data,2)
    add(s,8,data)
add(6,0,read(ROOT/'labor.wav'))
# Kurze synthetische Geräusche, mit denselben Bildnummern wie in SzeneEins.
def time(seconds):
    return np.arange(round(seconds*RATE))/RATE

def tone(t,hz):
    return np.sin(2*np.pi*t*hz)

def noise(t,n=1):
    return np.convolve(rng.normal(size=len(t)), np.ones(n)/np.sqrt(n), mode='same')

def hit(shot,frame,hz,level):
    t=time(.34)
    add(shot,frame,level*(.65*tone(t,hz*(1-.98*t))+.24*noise(t,12))*np.exp(-22*t))
    add(shot,frame+1.6,.19*level*noise(t,8)*np.exp(-24*t))

def shuffle(shot,frame,volume):
    t=time(.21)
    add(shot,frame,volume*np.sin(np.pi*t/.21)**2*noise(t,16))
    hit(shot,frame+2,123,volume*4)

def chime(shot,frame):
    t=time(.84)
    add(shot,frame,(tone(t,1480)+.41*tone(t,2963)+.21*tone(t,4400))*3000*np.exp(-6.4*t))

def room(s,until):
    t=time((start[until]-start[s])/FPS)
    fade=np.clip(np.minimum(t,t[-1]-t)*8,0,1)
    add(s,0,fade*(82*tone(t,100)+34*tone(t,203)+48*noise(t,32)))

room(1,6)
room(12,21)
room(21,24)
for frame in [4,7,10,15,20,24,28,33,36,45,49,54,57,63,69,76,80,87,89,92,97,101,108,111,116]:
    t=time(.08)
    add(1,frame,(noise(t,4)*1200+tone(t,rng.uniform(560,850))*1420)*np.exp(-80*t))
for f in [0,47,95]:
    t=time(.066)
    add(1,f,1460*tone(t,2112)*np.exp(-71*t))
for f in (32,54):
    shuffle(1,f,228)
hit(5,71,206,3900)
hit(5,453,420,4200)
for f in (18,32,49,63,91,104):
    shuffle(12,f,790)
chime(12,74)
hit(13,18,173,5900)
chime(13,30)
for f in (15,36,78,87,105,112):
    shuffle(16,f,535)
hit(16,92,105,8200)
oof=read(ROOT/'S1-X2.wav')
add(16,90,oof*.79)
hit(16,118,92,6650)
hit(17,15,126,4700)
shuffle(17,22,670)
for f,hz in ((1,610),(7,439)):
    t=time(.19)
    add(18,f,3650*(tone(t,hz)+.19*tone(t,3*hz))*np.sin(np.pi*t/.19)**.45)
# Atem aus gefiltertem Rauschen mit zwei breiten Resonanzen. Kein gesprochenes Wort.
for frame,seconds,level,center in [(2,.46,650,1350),(23,1.53,2150,592)]:
    t=time(seconds)
    bins=np.fft.rfftfreq(len(t),1/RATE)
    band=np.exp(-((bins-center)/275)**2)+.32*np.exp(-((bins-1610)/640)**2)
    air=np.fft.irfft(np.fft.rfft(noise(t))*band,n=len(t))
    env=np.sin(np.pi*t/seconds)**.9*np.exp(-t/seconds)
    breath=level*air/air.std()*env*(.87+.09*tone(t,4.6))
    add(20,frame,breath)
    add(20,frame+2.6,.23*breath)
    add(20,frame+5.9,.09*breath)
hit(21,26,343,2100)
for f in (227,234,242,249,257):
    shuffle(21,f,725)
hit(21,267,82,13200)
hit(21,268,262,4900)
t=time(.62)
add(21,267,noise(t,29)*2050*np.exp(-8*t))
# Weiche Spitzenbegrenzung und Reserve für die AAC-Kodierung.
mix=np.tanh(mix/28200)*26800
with wave.open(str(ROOT/'Szene1.wav'),'wb') as out:
    out.setparams((1,2,RATE,0,'NONE','NONE'))
    out.writeframes(mix.astype('<i2').tobytes())
