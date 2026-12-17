import {Audio, Sequence, staticFile, useCurrentFrame} from 'remotion';
import {Opening} from './Root';
import {NextShots} from './NextShots';
import {MiddleShots} from './MiddleShots';
import {EndingShots} from './EndingShots';
import cues from './scene2-accent-cues.json';

export const FULL_FRAMES=cues.length;
const starts=cues.starts;
const DURATIONS=cues.durations;
const lines=cues.lines as Record<string,{local:number;mouth:number[]}>;
const mouthOpen=(id:string,localFrame:number)=> {
 const row=lines[id];
 if(!row)return 0;
 const i=Math.round(localFrame)-row.local;
 const amp=(k:number)=>row.mouth[i+k]??0;
 // Kurzer Kiefervorlauf. Die Pausen und die Verschlüsse bleiben still.
 const jaw=.24*amp(1)+.59*amp(0)+.17*amp(-1);
 const closed=(id==='S2-02'&&i>=30&&i<=32)||(id==='S2-05'&&i>=62&&i<=66);
 return closed||jaw<.065?0:Math.min(1,jaw);
};

export function FullScene() {
 const f=useCurrentFrame();
 let child,from,end;
 if(f<starts[2]) {
   child=<Opening withAudio={false} accent/>; from=0;end=starts[2];
 } else if(f<starts[4]){
   child=<NextShots durations={DURATIONS.slice(2,4)} mouthOpen={mouthOpen}/>;from=starts[2];end=starts[4];
 } else if(f<starts[10]){
   child=<MiddleShots durations={DURATIONS.slice(4,10)} mouthOpen={mouthOpen}/>;from=starts[4];end=starts[10];
 } else {
   child=<EndingShots durations={DURATIONS.slice(10,14)} mouthOpen={mouthOpen}/>;from=starts[10];end=FULL_FRAMES;
 }
 return <><Audio src={staticFile('audio-accent/scene-2-accent-mix.m4a')}/><Sequence from={from} durationInFrames={end-from} layout="none">{child}</Sequence></>;
}
