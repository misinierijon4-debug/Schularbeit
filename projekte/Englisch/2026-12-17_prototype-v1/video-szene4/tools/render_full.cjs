#!/usr/bin/env node
/**
 * Deterministic offline export of this SVG film, without a browser or HTTP server.
 * From video-szene2: npm ci; npm i --prefix out/renderer-runtime @resvg/resvg-js
 * node tools/render_full.cjs --audio out/mix.wav --output out/TheReversal.mp4 --width 1920
 * --selector full (default) | part-a | part-b | part-c | part-d ; --frames START:END (exclusive)
 * --jobs N    --stills out/proof   --sample-every 24     --silent (explicit)
 * --backend auto (default) | resvg | librsvg. Auto retries a failed native worker
 * with FFmpeg's independent SVG decoder, retaining already successful ranges.
 * Offline contract: one complete SVG per frame. Sequence handles relative frame contexts;
 * sound nodes are excluded from SVG. Supply one pre-aligned full-timeline audio mix.
 */
'use strict';
const fs = require('node:fs');
const path = require('node:path');
const cp = require('node:child_process');
const {once} = require('node:events');
const root = path.resolve(__dirname, '..');
const fps = 24;
const abs = p=>path.resolve(root,p);
const now = ()=>Number(process.hrtime.bigint())/1e9;

function parseArgs(argv) {
 const o={selector:'full',backend:'auto',width:1920,jobs:3,output:'out/TheReversal.mp4','sample-every':24};
 for(let i=0;i<argv.length;i++){
   const key=argv[i].replace(/^--/,''); if(key==='silent'||key==='help'){o[key]=true;continue;}
   if(!['selector','backend','width','jobs','output','audio','frames','stills','sample-every'].includes(key)||i+1>=argv.length)
      throw Error('Unrecognized or missing option '+argv[i]);
   o[key]=argv[++i];
 }
 for(const k of ['width','jobs','sample-every']){o[k]=Number(o[k]); if(!Number.isInteger(o[k])||o[k]<1)throw Error('Invalid '+k);}
 if(!['full','part-a','part-b','part-c','part-d'].includes(o.selector))throw Error('Unknown selector '+o.selector);
 if(!['auto','resvg','librsvg'].includes(o.backend))throw Error('Unknown backend '+o.backend);
 if(o.width%32!==0||o.width>3840)throw Error('Width must be a multiple of 32 at most 3840 (16:9 YUV420)');
 if(o.jobs>8)throw Error('Use at most 8 jobs');
 return o;
}
function backendPath(){
 const names=[...(process.env.RESVG_PATH?[process.env.RESVG_PATH]:[]),'@resvg/resvg-js',
   abs('out/renderer-runtime/node_modules/@resvg/resvg-js'),'/tmp/prototype-v1-preview/node_modules/@resvg/resvg-js'];
 for(const name of names){try{return require.resolve(name,{paths:[root]});}catch{}}
 throw Error('Missing @resvg/resvg-js; install with npm i --prefix out/renderer-runtime @resvg/resvg-js');
}
async function compile(selector,bundle){
 const esbuild=require(require.resolve('esbuild',{paths:[root]}));
 const rr=require.resolve('remotion',{paths:[root]});
 const part=selector==='full'?null:selector.slice(-1).toUpperCase();
 const exports=part===null?
  "import {FullScene as Scene,FULL_FRAMES as count} from './src/FullScene';":
  `import {Part${part}} from './src/Part${part}'; import cues from './src/s4-cues.json';
 const count=cues.length;
 const marks={A:[1,13],B:[14,26],C:[27,39],D:[40,51]};
 function Scene(){
  const f=globalThis.__renderFullFrame;
  let i=0;while(i<cues.starts.length-1&&f>=cues.starts[i+1])i++;
  if(i+1<marks.${part}[0]||i+1>marks.${part}[1])throw Error('Use global cue range for Part ${part}, got shot '+(i+1));
  const local=f-cues.starts[i],lines=cues.lines as Record<string,{shot:number;local:number;length:number;mouth:number[]}>;
  const mouthOpen=(id:string,v:number)=>lines[id]?.mouth[Math.round(v)-lines[id].local]??0;
  const activeLine=Object.keys(lines).find(id=>lines[id].shot===i+1&&local>=lines[id].local&&local<lines[id].local+lines[id].length);
  return <Part${part} shot={i+1} frame={local} frames={cues.durations[i]} mouthOpen={mouthOpen} activeLine={activeLine}/>;
 }`;
 await esbuild.build({
   stdin:{resolveDir:root,loader:'tsx',contents:exports+
   'import React from "react";import {renderToStaticMarkup} from "react-dom/server";export const frames=count;'+
   'export function draw(f){globalThis.__renderFullFrame=f;globalThis.__renderFullCount=count;return renderToStaticMarkup(React.createElement(Scene));}'},
   outfile:bundle,platform:'node',format:'cjs',bundle:true,jsx:'automatic',packages:'external',external:[rr],
   plugins:[{name:'offline-svg-context',setup(b){
    b.onResolve({filter:/^remotion$/},()=>({path:'remotion',namespace:'render-offline'}));
    b.onLoad({filter:/.*/,namespace:'render-offline'},()=>({resolveDir:root,contents:
     'const r=require('+JSON.stringify(rr)+');const React=require("react");const C=React.createContext(null);'+
     'function frame(){return React.useContext(C)??globalThis.__renderFullFrame;}'+
     'function Sequence({from=0,durationInFrames=Infinity,children}){const local=frame()-from;return local<0||local>=durationInFrames?null:React.createElement(C.Provider,{value:local},children);}'+
     'module.exports={...r,Audio:()=>null,Html5Audio:()=>null,Composition:()=>null,Sequence,staticFile:s=>s,useCurrentFrame:frame,'+
     'useVideoConfig:()=>({fps:24,width:1920,height:1080,durationInFrames:globalThis.__renderFullCount,id:"TheReversal",props:{}})};'}));
   }}]
 });
}
function run(bin,args,env=process.env){
 const p=cp.spawn(bin,args,{stdio:['ignore','pipe','pipe'],env});
 let out='',err='';p.stdout.on('data',d=>out+=d); if(p.stderr)p.stderr.on('data',d=>err=(err+d).slice(-5000));
 return new Promise((res,rej)=>{p.once('error',rej);p.once('close',c=>c===0?res(out):rej(Error(bin+' exit '+c+' '+err)));});
}
const filename=(f,ext)=>String(f).padStart(6,'0')+'.'+ext;
const sample=(s,f)=>s.stills&&(f===s.first||f===s.last-1||f%s.every===0);
const range=(a,b)=>Array.from({length:b-a},(_,i)=>a+i);
function checkedSvg(draw,f) {
 let svg=draw(f).trim();
 if(!svg.startsWith('<svg')||!svg.endsWith('</svg>'))throw Error('Frame '+f+' did not resolve to one root SVG; inspect FullScene');
 if(!/^<svg[^>]*\sxmlns=/.test(svg))svg=svg.replace('<svg','<svg xmlns="http://www.w3.org/2000/svg"');
 if(/\b(NaN|Infinity)\b/.test(svg))throw Error('Invalid nonfinite SVG coordinate in frame '+f);
 // Single-paint shapes have identical compositing using paint opacity rather
 // than a separate opacity surface. This avoids resvg's offscreen bitmap panic.
 svg=svg.replace(/<(path|rect|ellipse|circle|line|polygon|polyline)(\s[^<>]*)>/g,(tag,name,attrs)=>{
   if(/\s(?:style|filter|mask|clip-path|class)=/.test(attrs))return tag;
   const o=attrs.match(/\sopacity="([\d.]+)"/);
   if(!o)return tag;
   const fill=attrs.match(/\sfill="([^"]+)"/)?.[1];
   const stroke=attrs.match(/\sstroke="([^"]+)"/)?.[1];
   const hasFill=name!=='line'&&fill!=='none'&&fill!=='transparent';
   const hasStroke=!!stroke&&stroke!=='none'&&stroke!=='transparent';
   if((hasFill&&hasStroke)||(!hasFill&&!hasStroke))return tag;
   const key=hasFill?'fill-opacity':'stroke-opacity';
   const amount=Number(o[1]);
   let next=attrs.replace(o[0],'');
   const pat=new RegExp('\\s'+key+'="([\\d.]+)"');
   const transparency=next.match(pat);
   if(transparency)next=next.replace(transparency[0],' '+key+'="'+Number(transparency[1])*amount+'"');
   else next=next.replace(/(\s*\/)?$/,' '+key+'="'+amount+'"$1');
   return '<'+name+next+'>';
 });
 return svg;
}
const encode=['-an','-filter_threads','1','-vf','scale=out_color_matrix=bt709,format=yuv420p',
 '-c:v','libx264','-preset','veryfast','-crf','17','-threads','2','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',
 '-g','48','-video_track_timescale','24000'];

async function workerLibrsvg(s,draw){
 const temp=fs.mkdtempSync(path.join(path.dirname(s.target),'svg-part-'+s.i+'-'));
 const cache=path.join(temp,'cache');fs.mkdirSync(cache);
 const env={...process.env,XDG_CACHE_HOME:cache};
 try{
  for(let f=s.a;f<s.b;f++)fs.writeFileSync(path.join(temp,filename(f,'svg')),checkedSvg(draw,f));
  await run('ffmpeg',['-hide_banner','-loglevel','error','-nostdin','-y','-threads','1',
   '-c:v','librsvg','-width',String(s.width),'-height',String(s.width*9/16),'-f','image2',
   '-framerate','24','-start_number',String(s.a),'-start_number_range','1','-i',path.join(temp,'%06d.svg'),
   '-frames:v',String(s.b-s.a),...encode,s.target],env);
  const frames=range(s.a,s.b).filter(f=>sample(s,f));
  if(frames.length){
   // Sample the newly encoded result precisely (avoids stale samples from an aborted fast worker).
   const select=frames.map(f=>'eq(n\\,'+(f-s.a)+')').join('+');
   await run('ffmpeg',['-hide_banner','-loglevel','error','-nostdin','-y','-threads','1','-i',s.target,
    '-filter_threads','1','-vf','select='+select,'-fps_mode','vfr','-threads','1',
    '-start_number','0',path.join(temp,'proof-%06d.png')],env);
   frames.forEach((f,i)=>fs.renameSync(path.join(temp,'proof-'+filename(i,'png')),path.join(s.stills,filename(f,'png'))));
  }
 }finally{fs.rmSync(temp,{recursive:true,force:true});}
}
async function worker(s){
 const {draw}=require(s.bundle);
 if(s.engine==='librsvg')return workerLibrsvg(s,draw);
 const {Resvg}=require(s.backend);
 const h=s.width*9/16;
 const ff=cp.spawn('ffmpeg',['-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgba',
 '-video_size',s.width+'x'+h,'-framerate','24','-i','pipe:0',...encode,s.target],{stdio:['pipe','ignore','pipe']});
 let err='',pipeErr=null;
 ff.stderr.on('data',d=>err=(err+d).slice(-4000));ff.stdin.on('error',e=>{pipeErr=e;});
 const done=new Promise((res,rej)=>{ff.once('error',rej);ff.once('close',code=>code===0?res():rej(Error('ffmpeg exit '+code+': '+err)));});
 done.catch(()=>{});
 const cancel=()=>ff.kill();process.once('SIGTERM',cancel);
 try{
  for(let f=s.a;f<s.b;f++){
   const render=new Resvg(checkedSvg(draw,f),{fitTo:{mode:'width',value:s.width},background:'black'}).render();
   if(render.width!==s.width||render.height!==h)throw Error('Unexpected dimensions for frame '+f);
   if(sample(s,f))fs.writeFileSync(path.join(s.stills,filename(f,'png')),render.asPng());
   if(pipeErr)throw pipeErr;
   if(!ff.stdin.write(render.pixels)) await Promise.race([once(ff.stdin,'drain'),done.then(()=>{throw Error('ffmpeg ended early');})]);
   if((f-s.a+1)%120===0)console.log('part '+s.i+': frame '+(f+1)+' / '+s.b);
  }
  ff.stdin.end();await done;
 }finally{ff.kill();process.off('SIGTERM',cancel);}
}
async function main(){
 const o=parseArgs(process.argv.slice(2));
 if(o.help){console.log('node tools/render_full.cjs --selector full --audio out/mix.wav --output out/TheReversal.mp4 [--width 1920 --jobs 3 --backend auto --frames 0:240 --stills out/proof --sample-every 24]');return;}
 if(!o.audio&&!o.silent)throw Error('Provide the full timeline --audio FILE, or explicitly --silent');
 if(o.audio&&!fs.existsSync(abs(o.audio)))throw Error('Audio file does not exist');
 const out=abs(o.output);if(path.extname(out).toLowerCase()!=='.mp4')throw Error('Expected .mp4 output');
 fs.mkdirSync(path.dirname(out),{recursive:true});fs.mkdirSync(abs('out'),{recursive:true});
 // Keep the bundle under this repository so external React/Remotion resolve to its own node_modules.
 const temp=fs.mkdtempSync(abs('out/.render-'));
 const bundle=path.join(temp,'scene.cjs');
 let backend;
 if(o.backend!=='librsvg'){
   try{backend=backendPath();}catch(e){if(o.backend==='resvg')throw e;console.warn(e.message+'; trying FFmpeg librsvg');}
 }
 await compile(o.selector,bundle);
 const count=require(bundle).frames;
 if(!Number.isSafeInteger(count)||count<1)throw Error('Invalid FULL_FRAMES '+count);
 let a=0,b=count;
 if(o.frames){
   if(!/^\d+(?::\d+)?$/.test(o.frames))throw Error('Use --frames START:END (exclusive), or a frame count');
   [a,b]=o.frames.includes(':')?o.frames.split(':').map(Number):[0,Number(o.frames)];
   if(a<0||a>=b||b>count)throw Error('Range '+a+':'+b+' outside [0,'+count+')');
 }
 const length=b-a,njobs=Math.min(o.jobs,length);
 const audioDuration=(b-a)/fps,stills=o.stills?abs(o.stills):undefined;
 if(stills)fs.mkdirSync(stills,{recursive:true});
 const start=now(),children=new Set(),parts=[],runs=[],fallbackParts=[];
 let stopping=false;
 const launch=(job,engine)=>new Promise((res,rej)=>{
   if(stopping)return rej(Error('Render cancelled'));
   const p=cp.spawn(process.execPath,[__filename,'--worker',JSON.stringify({...job,engine})],
    {stdio:['ignore','inherit','inherit'],env:{...process.env,RAYON_NUM_THREADS:'1'}});
   children.add(p);
   p.once('error',rej);
   p.once('close',(c,sig)=>{children.delete(p);c===0?res():rej(Error('Renderer part '+job.i+' ('+engine+') exited '+(c??sig)));});
 });
 const safeLaunch=async job=>{
   const engine=backend?'resvg':'librsvg';
   try{await launch(job,engine);}
   catch(e){
     if(engine!=='resvg'||o.backend!=='auto'||stopping)throw e;
     console.warn(e.message+'; retrying range '+job.a+':'+job.b+' with FFmpeg librsvg.');
     fallbackParts.push([job.a,job.b]);
     await launch(job,'librsvg');
   }
 };
 try{
  for(let i=0;i<njobs;i++){
    const target=path.join(temp,'part-'+i+'.mp4');
    const job={i,a:a+Math.floor(i*length/njobs),b:a+Math.floor((i+1)*length/njobs),first:a,last:b,
      width:o.width,target,bundle,backend,stills,every:o['sample-every']};
    parts.push(job);
    runs.push(safeLaunch(job));
  }
  await Promise.all(runs);
  const list=path.join(temp,'concat.txt');fs.writeFileSync(list,parts.map(({i,a,b})=>"file 'part-"+i+".mp4'\nduration "+((b-a)/fps).toFixed(9)).join('\n')+'\n');
  const mux=path.join(temp,'mux.mp4');
  const args=['-hide_banner','-loglevel','error','-y','-f','concat','-safe','1','-i',list];
  if(o.audio) args.push('-ss',String(a/fps),'-i',abs(o.audio),'-map','0:v:0','-map','1:a:0','-af','aresample=48000,apad','-c:a','aac','-b:a','192k');
  else args.push('-map','0:v:0','-an');
  args.push('-c:v','copy','-t',String(audioDuration),'-video_track_timescale','24000','-movflags','+faststart',mux);
  await run('ffmpeg',args);
  const probe=JSON.parse(await run('ffprobe',['-v','error','-show_entries','stream=codec_type,nb_frames,width,height,r_frame_rate,avg_frame_rate:format=duration','-of','json',mux]));
  const v=probe.streams.find(s=>s.codec_type==='video');
  if(!v||v.width!==o.width||v.r_frame_rate!=='24/1'||v.avg_frame_rate!=='24/1'||Number(v.nb_frames)!==length||!!o.audio!==probe.streams.some(s=>s.codec_type==='audio'))throw Error('Output validation failed: '+JSON.stringify(probe));
  if(Math.abs(Number(probe.format.duration)-audioDuration)>.055)throw Error('Export duration disagrees with scene');
  fs.renameSync(mux,out); // publish only a validated output
  for(const f of [list,...parts.map(p=>p.target),bundle])fs.unlinkSync(f);fs.rmdirSync(temp);
  console.log(JSON.stringify({output:out,frames:length,startFrame:a,width:v.width,height:v.height,duration:Number(probe.format.duration),audio:!!o.audio,backend:backend?'resvg':'librsvg',fallbackParts,secondsToRender:Math.round((now()-start)*10)/10}));
 }catch(e){stopping=true;children.forEach(p=>p.kill());throw e;}
}
(process.argv[2]==='--worker'?worker(JSON.parse(process.argv[3])):main()).catch(e=>{console.error(e.message);process.exitCode=1;});
