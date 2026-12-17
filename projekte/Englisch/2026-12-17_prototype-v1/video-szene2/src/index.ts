import {createElement, Fragment} from 'react';
import {Composition, registerRoot} from 'remotion';
import {RemotionRoot} from './Root';
import {FullScene,FULL_FRAMES} from './FullScene';

registerRoot(()=>createElement(Fragment,null,createElement(RemotionRoot),
 createElement(Composition,{id:'TheRejectionFull',component:FullScene,durationInFrames:FULL_FRAMES,width:1920,height:1080,fps:24})));
