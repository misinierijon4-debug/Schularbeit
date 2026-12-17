import {Audio,staticFile,useCurrentFrame} from 'remotion';
import {PartA} from './PartA';
import {PartB} from './PartB';
import {PartC} from './PartC';
import {PartD} from './PartD';
import type {ShotProps} from './ShotProps';
import cues from './s4-cues.json';

export const FULL_FRAMES=cues.length;
type Line={shot:number;local:number;length:number;start:number;mouth:number[]};
const lines=cues.lines as Record<string,Line>;
const lineEntries=Object.entries(lines);
const mouthOpen=(id:string,f:number)=> {
 const c=lines[id];
 return c?.mouth[Math.round(f)-c.local]??0;
};
export function shotNumber(globalFrame:number){
 let i=0;
 while(i<cues.starts.length-1 && globalFrame>=cues.starts[i+1])i++;
 return i+1;
}
export function Picture({globalFrame}:{globalFrame:number}){
 const shot=shotNumber(globalFrame);
 const i=shot-1,f=globalFrame-cues.starts[i];
 const activeLine=lineEntries.find(([,c])=>c.shot===shot&&f>=c.local&&f<c.local+c.length)?.[0];
 const props:ShotProps={shot,frame:f,frames:cues.durations[i],mouthOpen,activeLine};
 if(shot<=13)return <PartA {...props}/>;
 if(shot<=26)return <PartB {...props}/>;
 if(shot<=39)return <PartC {...props}/>;
 return <PartD {...props}/>;
}
export function FullScene(){
 const f=useCurrentFrame();
 return <>{cues.mode==='Master'&&<Audio src={staticFile('audio/scene-4-mix.m4a')}/>}<Picture globalFrame={f}/></>;
}
