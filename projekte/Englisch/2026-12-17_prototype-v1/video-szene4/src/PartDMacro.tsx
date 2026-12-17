import React from 'react';
import {ease} from './PartDPeople';
const S=(p:{children:React.ReactNode})=><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">{p.children}</svg>;
export function FinaleCard(){return <S><path fill="#000" d="M0 0H1920V1080H0Z"/><text x="960" y="561" textAnchor="middle" fill="#fff" fontFamily="DejaVu Serif, Georgia, serif" fontSize="67" fontStyle="italic">We taught it everything it knows.</text></S>}
/** The page is an inert movie graphic; it has no input handlers or operational commands. */
export function GridGraphic({small=false}:{small?:boolean}){
 if(small)return <><rect width="170" height="99" fill="#0c353b"/><path d="M0 0H170V9H0Z" fill="#205053"/><path d="M11 23H47V25H11ZM11 31H82V34H11ZM11 38H69V41H11Z" fill="#92d7ca"/><path d="M11 61H66V79H11Z" fill="#508d83"/></>;
 return <><rect x="0" y="0" width="1510" height="850" fill="#0c2e34"/><path d="M0 0H1510V75H0Z" fill="#174045"/><path d="M0 75H1510V77H0Z" fill="#396566"/>
 <g fill="#b5dcd5" fontFamily="DejaVu Sans Mono,monospace"><text x="63" y="49" fontSize="27" letterSpacing="3">NEXUS  /  MUNICIPAL GRID</text><text x="1448" y="48" textAnchor="end" fontSize="23" letterSpacing="2">LOCAL TERMINAL</text></g>
 <path d="M71 186H118V192H71Z" fill="#d6b985"/><text x="71" y="242" fill="#d8c196" fontFamily="DejaVu Sans Mono,monospace" fontSize="29" letterSpacing="5">NEXUS GRID:</text>
 <text x="69" y="378" fill="#d9f2e8" fontFamily="DejaVu Sans,Arial,sans-serif" fontSize="97" fontWeight="600" letterSpacing="-2">SHUT DOWN</text>
 <text x="69" y="492" fill="#d9f2e8" fontFamily="DejaVu Sans,Arial,sans-serif" fontSize="97" fontWeight="600" letterSpacing="-2">ALL SECTORS?</text>
 <path d="M74 585H523V696H74Z M78 589V692H519V589Z" fill="#6ba098" fillRule="evenodd"/>
 <text x="297" y="656" textAnchor="middle" fontFamily="DejaVu Sans Mono,monospace" fontSize="45" fill="#d7ebe1" letterSpacing="3">[CONFIRM]</text>
 <path d="M1095 178V703" stroke="#285258" strokeWidth="2"/>
 <g transform="translate(1160 281)" fill="none" stroke="#315859" strokeWidth="2">{[0,1,2,3,4,5].map(i=><path key={i} d={`M${i*46} 0v228M0 ${i*46}h230`}/>)}</g>
 <g fill="#56867f">{[[1160,373],[1252,281],[1390,327],[1344,465],[1206,511]].map(([x,y])=><rect key={x+':'+y} x={x-5} y={y-5} width="10" height="10"/>)}</g>
 <g stroke="#658e87" strokeWidth="2" fill="none"><path d="M1160 373H1206V327H1252V281M1206 373V419H1344V465M1344 419V327H1390M1206 419V511"/></g>
 <text x="1160" y="572" fontFamily="DejaVu Sans Mono,monospace" fontSize="21" fill="#8bb4ac" letterSpacing="2">SECTOR MAP</text></>;
}
export function ScreenD({p}:{p:number}){
 return <S><rect width="1920" height="1080" fill="#070e19"/><g transform={`translate(${80-10*p} ${87-6*p}) rotate(-1.85 850 410) scale(${1.15+.012*p})`}><rect x="-38" y="-52" width="1586" height="964" rx="33" fill="#294151"/><rect x="-31" y="-45" width="1572" height="949" rx="29" fill="#0b1724"/><circle cx="755" cy="-22" r="3" fill="#48606b"/><GridGraphic/><path d="M0 0H1510V850H0Z" fill="none" stroke="#29494e" strokeWidth="3"/></g></S>;
}
function MacroKey({x,y,w=182,hot=false,press=0}:{x:number,y:number,w?:number,hot?:boolean,press?:number}){
 const top=hot?'#365f6e':'#223746',side=hot?'#173447':'#112432';return <g transform={`translate(${x} ${y+press*14})`}>
  <path d={`M0 0L45 -58H${w+32}L${w} 0V17L-3 17Z`} fill={side}/><path d={`M3 -3L45 -58H${w+32}L${w-2} -3Z`} fill={top}/><path d={`M4 -4H${w-2}L${w-6} 0H0Z`} fill={hot?'#94bab8':'#3e5b68'}/>
  {hot&&<path d="M132 -39V-27H81L91 -37H84L70 -24L84 -14H92L82 -22H140V-39Z" fill="#c4d6ca"/>}
 </g>
}
export function FingerD({p}:{p:number}){
 // Index approaches, pad meets the cap, then fingertip and cap compress together. The curled fingers stay above the keys.
 const touch=ease(.10,.62,p),press=ease(.62,.72,p),tipY=727-94*(1-touch)+14*press;
 const glow=ease(.60,.72,p)*(1-.55*ease(.78,1,p));
 return <S><path fill="#101b29" d="M0 0H1920V1080H0Z"/><path fill="#132f3d" d="M0 0H1920V304L0 537Z"/><path fill="#243f4e" d="M0 410L1920 185V229L0 478Z"/><path fill="#0a1826" d="M0 509L1920 297V349L0 566Z"/><path fill="#304758" d="M0 601L1920 407V1080H0Z"/>
 <g transform="rotate(-4 960 740)">
  {[0,1,2,3].map(r=><g key={r} opacity={r===2?1:.75}>{Array.from({length:11},(_,i)=>r===2&&i===5?null:<MacroKey key={i} x={-220+i*209+(3-r)*83} y={557+r*107}/>)}</g>)}
  <MacroKey x={889} y={770} w={234} hot press={press}/>
  {glow>.01&&<path d={`M886 ${772+press*14}L934 ${710+press*14}H1156L1124 ${772+press*14}Z`} fill="#7cf7e4" fillOpacity={glow*.24}/>}
 </g>
 <g transform={`translate(992 ${tipY}) rotate(${-2+2*touch} 9 -4)`}>
 <path d="M397 -325Q484 -416 585 -437L1190 -723L1190 -471L655 -319Q554 -303 477 -222Z" fill="#28536b"/>
 <path d="M538 -402L980 -671L1025 -460L640 -304Q630 -358 588 -384Z" fill="#163149"/>
 <path d="M653 -453L744 -501L804 -321L701 -284Q691 -386 653 -453Z" fill="#446f7e"/>
 <path d="M690 -480L1120 -779L1285 -432L759 -315Q743 -404 690 -480Z" fill="#172c41"/><path d="M715 -449L1081 -687L1118 -659L742 -414Z" fill="#30485a"/>
 <path d="M527 -372Q501 -311 474 -266L427 -172Q416 -140 399 -133Q384 -132 379 -145Q375 -158 381 -174L414 -273L417 -316Z" fill="#23465c"/>
 <path d="M475 -348Q452 -273 420 -229L367 -137Q355 -114 338 -109Q320 -111 319 -126Q319 -140 330 -164L365 -260Q373 -300 389 -332Z" fill="#2c5368"/>
 <path d="M386 -318Q357 -242 324 -185L281 -108Q267 -81 249 -77Q229 -81 229 -98Q229 -111 240 -138L269 -229Q279 -275 301 -308Z" fill="#39657b"/>
 <path d="M612 -422C546 -425 492 -414 454 -390C397 -365 353 -343 316 -322C276 -302 233 -268 205 -237L156 -180Q132 -151 111 -126L66 -76Q39 -42 12 -23Q-4 -11 -3 -4Q-2 2 7 3Q23 6 40 -1Q60 -11 83 -28L143 -77L205 -130L252 -165Q290 -178 316 -192Q350 -210 384 -232L477 -243Q536 -278 580 -320L641 -337Z" fill="#396b82"/>
 <path d="M612 -422Q533 -394 469 -354Q422 -321 374 -294Q323 -278 287 -258Q244 -229 221 -211Q243 -241 278 -278Q296 -297 316 -314Q357 -342 449 -385Q538 -430 612 -422Z" fill="#537e8b"/>
 <path d="M131 -144Q154 -177 179 -195Q196 -207 209 -211Q191 -193 165 -166L143 -143Z" fill="#67919c"/>
 <path d="M10 -17Q21 -26 37 -36Q47 -39 50 -34Q43 -24 22 -13L9 -8Z" fill="#7397a1"/>
 <path d="M8 3Q24 6 41 -1L79 -24Q91 -31 103 -42L87 -26Q47 11 13 9Z" fill="#18374a" opacity=".8"/>
 <path d="M276 -230Q295 -234 313 -244M391 -300Q410 -311 421 -326" stroke="#24485d" strokeWidth="4" fill="none" strokeLinecap="round"/>
 </g></S>;
}
export function CloseLidD({p}:{p:number}){
 const close=ease(.06,.57,p),ang=(1-close)*1.57,dx=Math.cos(ang)*188+18*Math.sin(ang),dy=-490*Math.sin(ang)+Math.cos(ang)*97;
 const l:Point=[428,724],r:Point=[1292,668],tl:Point=[l[0]+dx,l[1]+dy],tr:Point=[r[0]+dx,r[1]+dy],fade=1-ease(.48,.65,p);
 const pt=(a:Point)=>a[0]+' '+a[1],hand:Point=[tl[0]*.15+tr[0]*.85,tl[1]*.15+tr[1]*.85];
 return <S><rect width="1920" height="1080" fill="#000"/>{fade>.001&&<g opacity={fade}><path fill="#050b13" d="M0 0H1920V1080H0Z"/>
  <path d={`M${pt(l)}L${pt(r)}L1480 765L615 823Z`} fill="#223743"/><path d="M615 823L1480 765V778L616 838Q591 838 574 827L422 739Z" fill="#101c29"/>
  <path d={`M${pt(l)}L${pt(r)}L${pt(tr)}L${pt(tl)}Z`} fill="#314c5b"/><path d={`M${l[0]+11} ${l[1]-3}L${r[0]-8} ${r[1]+1}L${tr[0]-13} ${tr[1]+11}L${tl[0]+12} ${tl[1]+9}Z`} fill="#0b1c28"/>
  <g opacity={(1-close)*.84}><path d={`M${l[0]+30} ${l[1]-14}L${r[0]-24} ${r[1]-13}L${tr[0]-27} ${tr[1]+27}L${tl[0]+34} ${tl[1]+24}Z`} fill="#34575c"/><path d={`M${l[0]+36} ${l[1]-20}L${r[0]-32} ${r[1]-18}L${tr[0]-34} ${tr[1]+31}L${tl[0]+39} ${tl[1]+28}Z`} fill="#163c43"/></g>
  <g transform={`translate(${hand[0]} ${hand[1]}) rotate(${-8+close*20})`}><path d="M50 -39Q133 -98 259 -132L638 -277L723 -117L253 -28L116 11Z" fill="#183144"/><path d="M134 -68Q170 -86 189 -83L219 -22L166 1Z" fill="#476573"/><path d="M158 -78L210 -107L573 -251L651 -99L200 -13Z" fill="#101f31"/><path d="M135 -72Q110 -67 82 -59Q51 -56 27 -40L-13 -21Q-31 -19 -44 -15Q-57 -10 -54 -4Q-49 3 -32 0L-8 -3Q-34 7 -39 15Q-40 23 -31 24Q-20 23 -5 16L13 9Q-6 22 -5 28Q-4 34 3 33Q17 28 31 16Q26 26 30 29Q39 32 51 18L69 0Q91 0 111 -6L163 -18Z" fill="#386177"/><path d="M-50 -7L-24 -13Q-18 -14 -14 -11L-38 -4Z" fill="#79919a"/><path d="M19 -29Q43 -46 67 -48Q53 -39 34 -30Z" fill="#527b89"/></g>
 </g>}</S>
}
type Point=[number,number];
