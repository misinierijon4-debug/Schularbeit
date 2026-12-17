import {createElement} from 'react';
import {Composition,registerRoot} from 'remotion';
import {FullScene,FULL_FRAMES} from './FullScene';
registerRoot(()=>createElement(Composition,{id:'TheReversal',component:FullScene,durationInFrames:FULL_FRAMES,width:1920,height:1080,fps:24}));
