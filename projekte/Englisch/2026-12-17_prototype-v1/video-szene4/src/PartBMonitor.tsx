
/** Le texte est diégétique: une interface fictive, jamais une console utilisable.
 * Espace local exact du moniteur canonique (170 x 99). */
export type PartBMonitorState="init"|"hello"|"sync"|"lost"|"dead";
const clamp=(v:number)=>Math.max(0,Math.min(1,v));
const sm=(v:number)=>{const a=clamp(v);return a*a*(3-2*a)};
export function PartBMonitor({state,progress,frame=0}:{state:PartBMonitorState;progress:number;frame?:number}) {
  const t=clamp(progress);
  const fail=state==="dead"||(state==="lost"&&t>.49);
  const caret=frame%21<13;
  const init=Math.round(64+23*sm((t-.35)/.48));
  const memory=Math.round(12*sm((t-.13)/.60));
  const c=fail?"#e9ad97":"#a4f5dc", subtle=fail?"#815958":"#48877f";
  const bg=fail?"#2d292e":"#08353a";
  const mono="DejaVu Sans Mono,Consolas,monospace";
  const head=state==="init"?"STARTUP":state==="sync"?"TRANSFER":fail?"LINK":"CHANNEL";
  return <g fontFamily={mono}>
    <rect width="170" height="99" fill={bg}/>
    <path d="M0 0H170V13H0Z" fill={fail?"#453338":"#17494a"}/>
    <g fill="#72aaa4">{[7,12,17].map(x=><circle key={x} cx={x} cy="6.3" r="1.2"/>)}</g>
    <text x="24" y="9" fontSize="5.6" fill={c} letterSpacing=".4">V / 02</text>
    <text x="162" y="9" textAnchor="end" fontSize="5.1" fill={c} letterSpacing=".35">{head}</text>
    <path d="M7 86.8H163" stroke={subtle} strokeWidth=".55"/>
    <text x="8" y="95" fontSize="4.85" fill={subtle} letterSpacing=".25">{fail?"SIGNAL ABSENT":"LOCAL STATION  04"}</text>
    <g fill={fail?"#c48576":"#78c8b3"}>{[0,1,2].map(i=><path key={i} d={`M${151+i*4} 94h2v-${fail?1.2:2.5+i*1.35}h-2Z`}/>)}</g>
    {state==="init"?<>
      <text x="10" y="36" fontSize="10.6" fontWeight="bold" fill={c}>V-2 INITIALIZING...</text>
      <text x="161" y="58" textAnchor="end" fontSize="17" fontWeight="bold" fill={c}>{init}%</text>
      <rect x="10" y="67" width="151" height="4.4" fill="#284f51"/>
      <rect x="10" y="67" width={151*init/100} height="4.4" fill="#63c7b1"/>
    </>:state==="sync"?<>
      <text x="10" y="35" fontSize="8.8" fontWeight="bold" fill={c}>&gt; SYNCING MEMORY</text>
      <text x="10" y="51" fontSize="9.4" fontWeight="bold" fill={c}>FROM V-1...</text>
      <text x="159" y="69" textAnchor="end" fontSize="16" fill={c}>{memory}%</text>
      <rect x="10" y="74" width="151" height="2.4" fill="#285254"/>
      <rect x="10" y="74" width={151*memory/100} height="2.4" fill="#70cfbb"/>
    </>:<>
      <text x="13" y="45.7" fontSize={fail?13:14} fontWeight="bold" fill={c}>
        {fail?"CONNECTION LOST":state==="lost"?"> V-2: wh...":"> V-2: "+"hello?".slice(0,Math.round(6*sm((t-.06)/.32)))}
      </text>
      {fail?<path d="M15 61H31" stroke="#b37c70" strokeWidth="1.7"/>:
        caret&&<rect x="14" y="59" width="6.2" height="2" fill={c}/>}
    </>}
  </g>;
}
