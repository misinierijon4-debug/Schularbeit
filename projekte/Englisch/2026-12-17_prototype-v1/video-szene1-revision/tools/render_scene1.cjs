#!/usr/bin/env node
/** Offline picture renderer. No Chromium, HTTP server or synthesized sound.
 * Example: node tools/render_scene1.cjs --project out/review/scene1-baseline-src \
 *   --frames 1543:1580 --width 1280 --output out/review/baseline-fall.mp4 --silent
 * --frames uses inclusive 24-fps authored frame numbers; --stills comma-list or all saves selected PNGs.
 * --audio <verified-existing-mix> is only accepted for a full timeline, never generated here.
 */
'use strict';
const fs=require('node:fs');
const path=require('node:path');
const cp=require('node:child_process');
const {once}=require('node:events');
const root=path.resolve(__dirname,'..');
const chmodPath=s=>path.resolve(process.cwd(),s);
const fps=24,normWidth=1920,normHeight=1080;
const pngName=f=>'f'+String(f).padStart(6,'0')+'.png';
const int=(x,label)=>{const n=Number(x);if(!/^\d+$/.test(String(x))||!Number.isSafeInteger(n))throw Error('Invalid '+label);return n;};
function install(requireResvg){
 const resolve=(name)=>require.resolve(name,{paths:[root,path.join(root,'../video-szene2')]});
 let resvg;
 for(const c of [process.env.RESVG_PATH,'@resvg/resvg-js',path.join(root,'../video-szene2/out/renderer-runtime/node_modules/@resvg/resvg-js')].filter(Boolean)){
  try{resvg=resolve(c);break;}catch{}
 }
 if(requireResvg&&!resvg)throw Error('Missing local @resvg/resvg-js; set RESVG_PATH to a previously installed package or choose --backend librsvg');
 return {esbuild:resolve('esbuild'),remotion:resolve('remotion'),react:resolve('react'),dom:resolve('react-dom/server'),resvg};
}
function cli(args){
 const o={project:root,width:1920,jobs:2,backend:'librsvg'};
 for(let i=0;i<args.length;i++){
  const k=args[i].replace(/^--/,'');
  if(k==='silent'){o[k]=true;continue;}
  if(!['project','width','jobs','frames','stills','stills-dir','output','audio','backend'].includes(k)||!args[i+1])throw Error('Unknown or empty flag '+k);
  o[k]=args[++i];
 }
 for(const k of ['project','stills-dir','output','audio'])if(o[k])o[k]=chmodPath(o[k]);
 o.width=int(o.width,'width');o.jobs=int(o.jobs,'jobs');
 if(o.width<320||o.width>3840||o.width%32||o.jobs<1||o.jobs>6)throw Error('Use 320–3840 width divisible by 32 and 1–6 jobs');
 if(!o.output&&!o['stills-dir'])throw Error('Specify --output and/or --stills-dir');
 if(!['librsvg','resvg','auto'].includes(o.backend))throw Error('Use backend librsvg, resvg or auto');
 if(o.output&&(Boolean(o.silent)===Boolean(o.audio)))throw Error('Specify exactly one of --silent and --audio');
 if(o.stills&&!o['stills-dir'])throw Error('--stills needs --stills-dir');
 if(o['stills-dir']&&!o.stills)o.stills='all';
 if(o.output&&path.extname(o.output)!=='.mp4')throw Error('Output must have .mp4 extension');
 if(o.output&&fs.existsSync(o.output))throw Error('Output exists: choose a new immutable filename');
 return o;
}
function capture(cmd,args){
 const r=cp.spawnSync(cmd,args,{encoding:'utf8',maxBuffer:24*1024*1024});
 if(r.status!==0)throw Error(`${cmd} exited ${r.status}: ${r.error||r.stderr?.slice(-2500)}`);
 return r.stdout;
}
function sourceDigest(dir){
 const crypto=require('node:crypto'), h=crypto.createHash('sha256');
 const visit=(d)=>fs.readdirSync(d).sort().forEach(n=>{const p=path.join(d,n);if(fs.lstatSync(p).isDirectory())visit(p);else{
  if(fs.lstatSync(p).isSymbolicLink())throw Error('Refusing to hash indirect source '+p);
  h.update(path.relative(dir,p));h.update('\0');h.update(fs.readFileSync(p));h.update('\0');
 }});
 visit(dir);return h.digest('hex');
}
async function compile(o,out,dep,tmp){
 const esbuild=require(dep.esbuild);
 const inject=path.join(tmp,'jsx-inject.cjs');
 fs.writeFileSync(inject,`const r=require('remotion'); exports.__s1jsx=r.captureElement; exports.__s1Fragment=r.ReactFragment;`);
 const ts=path.join(o.project,'src/SzeneEins.tsx'),cues=path.join(o.project,'src/Schnitt.ts');
 await esbuild.build({
  stdin:{resolveDir:o.project,loader:'tsx',contents:`
   import React from ${JSON.stringify(dep.react)};
   import {renderToStaticMarkup} from ${JSON.stringify(dep.dom)};
   import {SzeneEins} from ${JSON.stringify(ts)};import {start} from ${JSON.stringify(cues)};
   export const cuts=start;
   export function draw(frame){globalThis.__S1Frame=frame;globalThis.__S1Count=start[25];
    return renderToStaticMarkup(React.createElement('svg',{xmlns:'http://www.w3.org/2000/svg',width:1920,height:1080,viewBox:'0 0 1920 1080'},React.createElement(SzeneEins)));}
  `},outfile:out,platform:'node',format:'cjs',bundle:true,jsx:'transform',jsxFactory:'__s1jsx',jsxFragment:'__s1Fragment',inject:[inject],packages:'external',external:['react','react-dom/server',dep.react,dep.dom,dep.remotion],
  plugins:[{name:'verified-offline-svg-context',setup(b){
   b.onResolve({filter:/^remotion$/},()=>({path:'remotion',namespace:'s1shim'}));
   b.onLoad({filter:/.*/,namespace:'s1shim'},()=>({resolveDir:o.project,contents:shimCode(dep)}));
  }}]
 });
}
// Deliberate, small CSS→SVG subset for this composition: centered error console, 8px glitch bands,
// stacked fills and Gaussian blur. Unsupported HTML/CSS fails loudly, never yields a false baseline.
function shimCode(dep){return `
 const r=require(${JSON.stringify(dep.remotion)}),React=require(${JSON.stringify(dep.react)}),E=React.createElement;
 const C=React.createContext(null),W=1920,H=1080;
 const Frame=()=>React.useContext(C)??globalThis.__S1Frame;
 const number=(n,k)=>typeof n==='number'?n:(n==='100%'?(k==='width'?W:H):Number(n??0));
 function guard(s,keys,where){for(const k of Object.keys(s))if(!keys.includes(k))throw Error('Unsupported CSS '+where+' '+k);}
 function checkColor(c){if(c&&!/^(#[0-9a-f]{3,8}|[a-z]+)$/i.test(c))throw Error('Unsupported CSS paint '+c);return c;}
 function Sequence({from=0,durationInFrames=Infinity,children}){const f=Frame()-from;
  return f>=0&&f<durationInFrames?E(C.Provider,{value:f},children):null;}
 function divSvg({style:s={},children}){
  guard(s,['position','left','top','width','height','background','opacity'],'div');
  if(children)throw Error('Unsupported div text outside centered error console');
  if(s.position&&s.position!=='absolute')throw Error('Only absolute colored div is supported');
  return E('rect',{x:number(s.left,'left'),y:number(s.top,'top'),width:number(s.width,'width'),height:number(s.height,'height'),fill:checkColor(s.background),opacity:s.opacity});
 }
 function AbsoluteFill({style:s={},children}){
  guard(s,['background','backgroundColor','opacity','filter','fontFamily','color','paddingLeft','justifyContent','overflow','position','inset'],'AbsoluteFill');
  const id='fill'+React.useId().replace(/[^a-zA-Z0-9]/g,'');const bits=[];const paint=s.background??s.backgroundColor;
  let bg=paint;const raw=String(paint??'');
  if(raw==='repeating-linear-gradient(#20323d 0 3px,#111 3px 8px)'){
   bits.push(E('defs',{key:'bands'},E('pattern',{id:id+'p',width:8,height:8,patternUnits:'userSpaceOnUse'},E('rect',{width:8,height:3,fill:'#20323d'}),E('rect',{y:3,width:8,height:5,fill:'#111'}))));bg='url(#'+id+'p)';
  }else checkColor(paint);
  let flt;
  if(s.filter){const m=s.filter.match(/^blur\\(([\\d.]+)px\\)$/);if(!m)throw Error('Unsupported overlay filter '+s.filter);
   bits.push(E('defs',{key:'blur'},E('filter',{id:id+'b',x:'-20%',y:'-20%',width:'140%',height:'140%'},E('feGaussianBlur',{stdDeviation:Number(m[1])}))));flt='url(#'+id+'b)';}
  const ctx=React.Children.toArray(children);
  let content=ctx.map(e=>React.isValidElement(e)&&e.type==='div'?E(divSvg,{...e.props,key:e.key}):e);
  if(s.justifyContent==='center'){
   const blocks=ctx.map(el=>{
    if(el.type!==divSvg&&el.type!=='div')throw Error('Unsupported flex child');
    const p=el.props, t=p.style??{};
    guard(t,['fontSize','fontWeight','letterSpacing','marginTop','opacity','width','height','background'],'centered flex child');
    const txt=p.children, sz=Number(t.fontSize??16),mg=Number(t.marginTop??0),ln=txt ? sz*1.17 : Number(t.height??0);
    if(txt&&typeof txt!=='string')throw Error('Unsupported non-flat flex text');
    return {t,txt,sz,mg,ln};
   });
   let y=(H-blocks.reduce((sum,b)=>sum+b.mg+b.ln,0))/2;const x=number(s.paddingLeft,'left');
   content=blocks.map(({t,txt,sz,mg,ln},i)=>{y+=mg;const yy=y;y+=ln;
    return txt?E('text',{key:i,x,y:yy+ln*.81,fontFamily:s.fontFamily,fill:s.color,fontSize:sz,fontWeight:t.fontWeight,letterSpacing:t.letterSpacing,opacity:t.opacity},txt):E('rect',{key:i,x,y:yy,width:t.width,height:t.height,fill:checkColor(t.background),opacity:t.opacity});});
  }else if(s.justifyContent)throw Error('Unsupported alignment '+s.justifyContent);
  return E('g',{opacity:s.opacity,filter:flt,fontFamily:s.fontFamily,fill:s.color},...bits,bg?E('rect',{key:'back',width:W,height:H,fill:bg}):null,...content);
 }
 function cap(type,props,...children){if(type==='div')return E(divSvg,props,...children);
  if(['img','span','video','canvas'].includes(type))throw Error('Unsupported non-SVG intrinsic '+type);
  return E(type,props,...children);}
 module.exports={...r,Sequence,Audio:()=>null,Html5Audio:()=>null,AbsoluteFill,useCurrentFrame:Frame,staticFile:x=>x,
  useVideoConfig:()=>({fps:24,width:W,height:H,durationInFrames:globalThis.__S1Count,id:'TheCreation',props:{}}),captureElement:cap,ReactFragment:React.Fragment};
 `;}
function clean(svg,f,optimizeOpacity=false){
 const bad=svg.match(/\b(?:NaN|Infinity)\b|<(?:div|style|video|img)\b/);
 if(!/^<svg\b/.test(svg)||!svg.endsWith('</svg>')||bad)throw Error(`Invalid rendered SVG at f${f}: ${bad?svg.slice(Math.max(0,bad.index-110),bad.index+80):svg.slice(0,100)}`);
 if(!optimizeOpacity)return svg;
 // Replace per-shape opacity with equivalent paint opacity if its sole paint permits this.
 // This avoids nested offscreen bitmaps on the common translucent lighting plane.
 return svg.replace(/<(path|rect|ellipse|circle|line|polygon|polyline)(\s[^<>]*)>/g,(tag,name,attrs)=>{
  if(/\s(?:style|filter|mask|clip-path|class)=/.test(attrs))return tag;
  const o=attrs.match(/\sopacity="([\d.]+)"/);if(!o)return tag;
  const fill=attrs.match(/\sfill="([^"]+)"/)?.[1],stroke=attrs.match(/\sstroke="([^"]+)"/)?.[1],
   hasFill=name!=='line'&&fill!=='none'&&fill!=='transparent',hasStroke=!!stroke&&stroke!=='none'&&stroke!=='transparent';
  if(hasFill===hasStroke)return tag;
  const key=hasFill?'fill-opacity':'stroke-opacity', next=attrs.replace(o[0],''),a=new RegExp('\\s'+key+'="([\\d.]+)"').exec(next);
  const repl=a?next.replace(a[0],' '+key+'="'+Number(a[1])*Number(o[1])+'"'):next.replace(/(\/?\s*)$/,' '+key+'="'+o[1]+'"$1');
  return '<'+name+repl+'>';
 });
}
function ffmpegEncode(temp,w){return ['-hide_banner','-v','error','-nostdin','-f','rawvideo','-pix_fmt','rgba','-video_size',`${w}x${w*9/16}`,'-framerate',String(fps),'-i','pipe:0',
 '-an','-filter_threads','1','-vf','scale=out_color_matrix=bt709,format=yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:v','libx264','-preset','veryfast','-crf','16','-threads','2','-g','48','-video_track_timescale','24000',temp];}
const encoding=['-an','-filter_threads','1','-vf','scale=out_color_matrix=bt709,format=yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:v','libx264','-preset','veryfast','-crf','16','-threads','2','-g','48','-video_track_timescale','24000'];
function svgWorker(cfg){
 const {draw}=require(cfg.bundle),d=fs.mkdtempSync(path.join(path.dirname(cfg.bundle),'svg-'));
 try{
  const all=Array.from({length:cfg.end-cfg.begin},(_,i)=>cfg.begin+i), sel=(cfg.stills==='all'?all:cfg.stills??[]).filter(f=>f>=cfg.begin&&f<cfg.end),
    todo=cfg.temp?all:sel, stem=path.join(d,'%06d.svg');
  if(!todo.length)return;
  for(const [i,f] of todo.entries())fs.writeFileSync(path.join(d,String(i).padStart(6,'0')+'.svg'),clean(draw(f).trim(),f));
  const input=['-threads','1','-c:v','librsvg','-width',String(cfg.width),'-height',String(cfg.width*9/16),'-f','image2','-framerate','24','-start_number','0','-start_number_range','1','-i',stem];
  if(cfg.temp)capture('ffmpeg',['-hide_banner','-v','error','-xerror','-nostdin',...input,'-frames:v',String(all.length),...encoding,cfg.temp]);
  if(sel.length){
    const source=cfg.temp?['-threads','2','-i',cfg.temp,'-filter_threads','1','-vf','select='+sel.map(f=>'eq(n\\,'+(f-cfg.begin)+')').join('+')]:input;
    capture('ffmpeg',['-hide_banner','-v','error','-xerror','-nostdin',...source,'-fps_mode','passthrough','-frames:v',String(sel.length),'-c:v','png','-threads:v','1','-start_number','0',path.join(d,'s%06d.png')]);
    for(const [i,f] of sel.entries())fs.renameSync(path.join(d,'s'+String(i).padStart(6,'0')+'.png'),path.join(cfg.dir,pngName(f)));
  }
 } finally {fs.rmSync(d,{recursive:true,force:true});}
}
async function worker(cfg){
 if(cfg.backend==='librsvg')return svgWorker(cfg);
 const {draw}=require(cfg.bundle),{Resvg}=require(cfg.dep.resvg);let ff,ffdone;
 if(cfg.temp){ff=cp.spawn('ffmpeg',ffmpegEncode(cfg.temp,cfg.width),{stdio:['pipe','ignore','inherit']});ff.stdin.on('error',()=>{});ffdone=once(ff,'close');}
 const srgb={fitTo:{mode:'width',value:cfg.width}};
 const extract=f=>cfg.stills==='all'||cfg.stills?.includes(f);
 const todo=cfg.temp?Array.from({length:cfg.end-cfg.begin},(_,i)=>cfg.begin+i):cfg.stills==='all'?Array.from({length:cfg.end-cfg.begin},(_,i)=>cfg.begin+i):(cfg.stills??[]).filter(f=>f>=cfg.begin&&f<cfg.end);
 try{
  for(const f of todo){
   const buf=clean(draw(f).trim(),f,true),g=new Resvg(buf,srgb).render();
   if(g.width!==cfg.width||g.height!==cfg.width*9/16)throw Error('Wrong resvg dimensions at '+f);
   if(extract(f))fs.writeFileSync(path.join(cfg.dir,pngName(f)),g.asPng());
   if(ff&&!ff.stdin.write(g.pixels))await Promise.race([once(ff.stdin,'drain'),ffdone.then(()=>{throw Error('FFmpeg closed while receiving frames');})]);
  }
  if(ff){ff.stdin.end();const [code]=await ffdone;if(code!==0)throw Error('FFmpeg failed: '+code);}
 }finally{if(ff&&!ff.killed&&ff.exitCode===null)ff.kill('SIGTERM');}
}
function child(cfg){return new Promise((ok,bad)=>{const p=cp.spawn(process.execPath,[__filename,'--worker',JSON.stringify(cfg)],{stdio:'inherit'});p.once('error',bad);p.once('close',status=>status===0?ok():bad(Error('Failed renderer worker for frames '+cfg.begin+'–'+(cfg.end-1)+', status '+status)));});}
async function start(cfg){
 try{return await child(cfg);}catch(e){if(cfg.backend!=='auto')throw e;console.warn('Retrying changed clip with independent librsvg: '+e.message);if(cfg.temp)fs.rmSync(cfg.temp,{force:true});return child({...cfg,backend:'librsvg'});}
}
async function run(){
 if(process.argv[2]==='--worker'){await worker(JSON.parse(process.argv[3]));return;}
 const o=cli(process.argv.slice(2)), dep=install(o.backend!=='librsvg'), dir=o['stills-dir'];
 const d=dir||path.dirname(o.output);fs.mkdirSync(d,{recursive:true});if(o.output)fs.mkdirSync(path.dirname(o.output),{recursive:true});
 const temp=fs.mkdtempSync(path.join(d,'.s1-render-'));
 try{
  const digest=sourceDigest(path.join(o.project,'src')), bundle=path.join(temp,'bundle.cjs');await compile(o,bundle,dep,temp);
  if(digest!==sourceDigest(path.join(o.project,'src')))throw Error('Source changed during compile. Freeze the desired revision and retry.');
  const cuts=require(bundle).cuts;
  if(cuts.length!==26||cuts[0]!==0||cuts[1]!==0||cuts.slice(2).some((n,i)=>!(Number.isInteger(n)&&n>cuts[i+1])))throw Error('Timeline must have 24 indexed shots with strictly advancing cuts');
  let begin=0,end=cuts[25]; if(o.frames){const r=o.frames.split(':');if(r.length!==2)throw Error('Expected --frames START:END inclusive');begin=int(r[0],'first frame');end=int(r[1],'last frame')+1;}
  if(begin>=end||end>cuts[25])throw Error('Clip lies outside original timeline');
  if(o.audio&&(begin!==0||end!==cuts[25]))throw Error('Audio mux only allowed on original complete 24-fps timeline');
  let stills=o.stills==='all'?'all':o.stills?.split(',').map(f=>int(f,'still frame'));
  if(Array.isArray(stills)&&stills.some(f=>f<begin||f>=end))throw Error('Still frame outside clip');
  const all=Array.from({length:Math.min(o.jobs,end-begin)},(_,i)=>i), jobs=all.map(i=>({width:o.width,dep,bundle,dir,stills,backend:o.backend,
    begin:begin+Math.floor((end-begin)*i/all.length),end:begin+Math.floor((end-begin)*(i+1)/all.length),temp:o.output?path.join(temp,'part-'+i+'.mp4'):null}));
  console.log(`Scene 1 offline source sha256 ${digest}; ${begin}–${end-1} inclusive, ${o.width}x${o.width*9/16} at 24 fps, ${o.audio?'supplied audio':'silent or pictures only'}`);
  const set=await Promise.allSettled(jobs.map(start)); const failure=set.find(e=>e.status==='rejected');if(failure)throw failure.reason;
  if(o.output){
   const list=path.join(temp,'parts.txt');fs.writeFileSync(list,jobs.map(x=>"file '"+path.basename(x.temp)+"'\nduration "+((x.end-x.begin)/24).toFixed(8)).join('\n'));
   const target=path.join(temp,'muxed.mp4'), audio=o.audio?['-i',o.audio]:[];
   const a=o.audio?['-map','1:a:0','-c:a','aac','-b:a','192k']:['-an'];
   capture('ffmpeg',['-hide_banner','-v','error','-nostdin','-f','concat','-safe','1','-i',list,...audio,'-map','0:v:0','-c:v','copy',...a,'-video_track_timescale','24000','-movflags','+faststart',target]);
   const info=JSON.parse(capture('ffprobe',['-v','error','-count_frames','-select_streams','v:0','-show_entries','stream=nb_read_frames,avg_frame_rate,width,height','-of','json',target])).streams[0];
   if(Number(info.nb_read_frames)!==end-begin||info.width!==o.width||info.height!==o.width*9/16||info.avg_frame_rate!=='24/1')throw Error(`Validation failed: ${JSON.stringify(info)}`);
   const pkt=JSON.parse(capture('ffprobe',['-v','error','-select_streams','v:0','-show_packets','-show_entries','packet=pts,duration','-of','json',target])).packets;
   const pts=pkt.map(p=>Number(p.pts)).sort((a,b)=>a-b);
   if(pts.length!==end-begin||pts.some((f,i)=>f!==i*1000)||pkt.some(p=>Number(p.duration)!==1000))throw Error('Joined PTS/durations are not a continuous 24-fps timeline');
   fs.renameSync(target,o.output);
   fs.writeFileSync(o.output+'.render.json',JSON.stringify({engine:'offline-svg-comparator-'+o.backend,picture_source_sha256:digest,project:o.project,source_frame_range:[begin,end-1],source_total_frames:cuts[25],fps:24,width:o.width,height:o.width*9/16,audio:o.audio?{source:o.audio,operation:'AAC remux from existing supplied source'}:null,limitations:['Browser-exact CSS/font raster parity is not asserted. Known Scene 1 CSS overlays are translated to SVG.']},null,2)+'\n');
  }
 }finally{fs.rmSync(temp,{recursive:true,force:true});}
}
run().catch(e=>{console.error(e.stack||e);process.exitCode=1;});
