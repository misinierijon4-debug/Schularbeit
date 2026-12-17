import React from "react";
import {registerRoot,Composition,Sequence,useCurrentFrame,Html5Audio,staticFile} from "remotion";
import shots from "./cues.json";
import {Bild} from "./Bild";
const Shot=({s}:{s:number})=><Bild s={s} f={useCurrentFrame()}/>;
const Film=({a,b}:{a:number,b:number})=><>
{shots.slice(a-1,b).map(({s,start,len})=><Sequence name={'3.'+String(s).padStart(2,'0')} key={s} from={start-shots[a-1].start} durationInFrames={len}><Shot s={s}/></Sequence>)}
<Html5Audio src={staticFile("dialog.wav")} trimBefore={shots[a-1].start}/>
</>;
const Root:React.FC=()=> <>{[[13,18],[1,31]].map(([a,b])=><Composition key={a} id={a===1?"TheLesson":"Probe"} component={Film} width={1920} height={1080} fps={30} durationInFrames={shots[b-1].start+shots[b-1].len-shots[a-1].start} defaultProps={{a,b}}/>)}</>;
registerRoot(Root);
