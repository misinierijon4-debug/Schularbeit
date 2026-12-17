import {Children, cloneElement, createContext, isValidElement, useContext, type ReactNode} from "react";
import {Raum, Stuhl, Tuer, nacht} from "./sets/labor/Raum";
import {Laptop} from "./sets/labor/Tisch";

/** Handlungsachsen im Koordinatensystem der Feinschliff-Fassung von 1.01. */
export const nightLabMarks = {
  stage: {width: 1920, height: 1080},
  vance: {x: 257, y: 895, k: .86},
  v1: {x: 605, y: 955, k: .96},
  victor: {x: 1279, y: 927, k: .72},
  assistant: {x: 1655, y: 893, k: .66},
  seatedVictor: {x: 960, y: 995, k: .705},
  seat: {x: 960, y: 685},
  book: {x: 1657, y: 622},
  lampPivot: {x: 1838, y: 282},
  led: {x: 1789, y: 612},
  cableSocket: {x: 1691, y: 616},
} as const;

const unit = (value: number | boolean | undefined, defaultValue = 1): number =>
  typeof value === "boolean" ? Number(value)
    : value === undefined || !Number.isFinite(value) ? defaultValue
    : Math.max(0, Math.min(1, value));

/**
 * resvg legt bei Element-opacity eine eigene Bitmap an, selbst für Linien knapp
 * oder weit außerhalb des Bildausschnitts. Bei Nahaufnahmen kann deren Breite 0
 * werden; fillOpacity/strokeOpacity brauchen diese Zwischenfläche nicht. Die
 * kanonische Raumzeichnung bleibt die einzige Quelle, auch für die Schiebetür.
 */
function plateInk(node:ReactNode):ReactNode {
  if(Array.isArray(node)) return Children.map(node,(n)=>plateInk(n));
  if(!isValidElement<Record<string,unknown>>(node)) return node;
  const props=node.props;
  if(node.type===Tuer) return <DoorPlate key={node.key} {...props as Parameters<typeof Tuer>[0]}/>;
  const patch:Record<string,unknown>={};
  if(typeof node.type==="string" && /^(path|rect|circle|ellipse|line|polyline|polygon|text)$/.test(node.type) && props.opacity!==undefined){
    const alpha=Number(props.opacity);
    patch.opacity=undefined;
    patch.fillOpacity=Number(props.fillOpacity??1)*alpha;
    patch.strokeOpacity=Number(props.strokeOpacity??1)*alpha;
  }
  if(props.children!==undefined) patch.children=Children.map(props.children as ReactNode,(n)=>plateInk(n));
  return Object.keys(patch).length ? cloneElement(node,patch) : node;
}
const cameraBounds=createContext({left:0,top:0,right:1920,bottom:1080});
function DoorPlate(props:Parameters<typeof Tuer>[0]) {
  const box=useContext(cameraBounds);
  if(box.left>480 || box.right<75 || box.top>745 || box.bottom<154) return null;
  const leafVisible=box.left<402 && box.right>92 && box.top<742 && box.bottom>172;
  return <DrawingDoor {...props} leafVisible={leafVisible}/>;
}
function DrawingDoor({leafVisible,...props}:Parameters<typeof Tuer>[0] & {leafVisible:boolean}) {
  // Tuer owns a useId; fixed call at this wrapper's top level preserves its scope.
  const source=Tuer(props);
  const clipped=props.offen>.00001 && props.offen<.99999 && leafVisible;
  const showLeaf=leafVisible && props.offen<.99999;
  return <g>{Children.map(source.props.children as ReactNode,(n)=>{
    if(!isValidElement<Record<string,unknown>>(n)) return n;
    if(n.type==="clipPath"&&!clipped) return null;
    if(n.props.clipPath) return !showLeaf ? null : plateInk(clipped ? n : cloneElement(n,{clipPath:undefined}));
    return plateInk(n);
  })}</g>;
}
const roomStill=plateInk(Raum({p:nacht,decke:false,offen:0}));
const chairStill=plateInk(Stuhl({p:nacht}));

export type NightLabProps = {
  /** Kamera-Mittelpunkt in Weltkoordinaten; Zoom 1 entspricht exakt 1.01 / 4.32. */
  x?: number; y?: number; zoom?: number;
  children?: ReactNode;        // Darsteller vor dem Stuhl, hinter dem Tisch
  foreground?: ReactNode;      // Eingreifende Hände, aufliegende Requisiten etc.
  behindChair?: ReactNode;     // Optional, wenn eine entfernte Figur den Stuhl kreuzt
  light?: number | boolean;    // 0–1 Raumbelichtung. Das Laptoplicht bleibt unabhängig.
  blackout?: number | boolean; // 0–1 Abblende über alles einschließlich Figuren
  lamp?: number | boolean;     // warmes praktisches Licht
  wobble?: number;             // Drehung der Lampenhaube um (1838,282), Grad
  led?: number | boolean;      // separater V-2-Kreis, pulsfähig
  kabel?: boolean;
  book?: boolean;
  laptop?: boolean;
  display?: ReactNode;
  desk?: boolean;
  chair?: boolean;
  offen?: number;              // Schiebetür 0 zu, 1 offen
};

type BookProps = {x?: number; y?: number; rotate?: number; angle?: number; scale?: number};
/** Derselbe abgenutzte burgunderrote Milton-Band beim Aufprall und auf dem Tisch. */
export function NightBook({x=1657,y=622,rotate,angle=0,scale=1}: BookProps) {
  return <g transform={`translate(${x} ${y}) rotate(${rotate ?? angle}) scale(${Math.max(.001,scale)}) skewX(-23)`}>
    <path d="M.8 -4.8H48.4L48.9 25.9L47.6 27.1H-.2Z" fill="#45252b"/>
    <path d="M2.3 -.5L48 -.6L48.2 24.9Q32.5 24.4 17.6 25.2L2.2 25.1Z" fill="#d0aa81"/>
    <path d="M2.2 22.7L47.8 22M4 24.1L44 23.9" fill="none" stroke="#906b52" strokeWidth=".56"/>
    <path d="M.7 -5.7Q19 -4.9 29.5 -5.35L46.9 -5.8L48.8 -4.1L48.3 20.2L45.9 21.3L20.7 20.6L.2 21.4Z" fill="#80423f"/>
    <path d="M1 -5.5H5.4L5.1 21.1L.2 21.5Z" fill="#57313a"/>
    <path d="M6.9 -4.1L45.1 -4.6M7.1 19.5L44.9 19.3" stroke="#ad805e" strokeWidth=".52"/>
    <path d="M43.9 -5.4L47.2 -5.65L48.6 -4L45.8 -4.6ZM.3 17.7L2.3 20.8L.2 21.3Z" fill="#ceb089"/>
    <text x="26" y="4.65" textAnchor="middle" fill="#efce99" fontFamily="Georgia,serif" fontSize="5.05" letterSpacing=".35">PARADISE</text>
    <text x="26" y="10.1" textAnchor="middle" fill="#efce99" fontFamily="Georgia,serif" fontSize="5.05" letterSpacing=".6">LOST</text>
    <text x="26" y="16.4" textAnchor="middle" fill="#d3ac80" fontFamily="Georgia,serif" fontSize="2.4" letterSpacing=".32">JOHN MILTON</text>
  </g>;
}

/** Prop spiegelgleich zur Box in Tisch.tsx. Helligkeit kommt von der Shot-Zeit;
 * ohne useCurrentFrame ist die Plate auch außerhalb von Remotion deterministisch. */
function V2Unit({signal, cable, exposure}: {signal: number; cable: boolean; exposure: number}) {
  const edge = exposure < .14 ? "#121e28" : "#294052";
  return <g transform="translate(1696 573)">
    <path d="M-19 62H131L159 76H-44Z" fill="#071328" fillOpacity=".42"/>
    {signal > .001 && <path d="M-7 65Q19 56 93 57Q147 59 145 68Q134 77 79 77Q26 76 -7 67Z"
      fill="#60efd9" fillOpacity={signal * .20}/>}
    <path d="M0 14L18 0H136L119 14Z" fill="#2b3849"/>
    <path d="M119 14L136 0V52L119 66Z" fill="#121727"/>
    <rect y="13" width="120" height="53" rx="5" fill="#050914"/>
    <path d="M8 14H113" stroke="#465b69" strokeWidth="1.2"/>
    <text x="13" y="49" fontSize="26" fontFamily="Arial,sans-serif" fontWeight="bold" fill="#d9e3df">V-2</text>
    {[0,1,2,3].map(i=><path key={i} d={`M${123+i*3} ${25-i*2}v22`} stroke="#050914" strokeWidth="1.6"/>)}
    <circle cx="93" cy="39" r="11" fill={edge}/>
    {signal > .001 && <>
      <circle cx="93" cy="39" r="22.5" fill="#60efd9" fillOpacity={signal*.11}/>
      <circle cx="93" cy="39" r="14" fill="#60efd9" fillOpacity={signal*.30}/>
      <circle cx="93" cy="39" r="8.5" fill="#54e9d8" fillOpacity={signal}/>
      <circle cx="91.6" cy="37.7" r="4.2" fill="#dbfff7" fillOpacity={signal}/>
    </>}
    {cable && <>
      <path d="M-54 44C-16 32 -39 78 -9 45" stroke="#080f21" fill="none" strokeWidth="6"/>
      <path d="M-53 42.6C-18.5 33.6 -37.5 69.5 -14 48" stroke="#435467" fill="none" strokeWidth="1.0"/>
      <rect x="-12" y="36" width="14" height="14" rx="2" fill="#182639"/>
    </>}
  </g>;
}

/** Alle Konturen, Standfüße, Tischkante und Lampengelenke folgen dem Tages-Set. */
function Worktable({light, warmth, wobble, led, kabel, laptop, display, book, visible}: {
  light:number; warmth:number; wobble:number; led:number; kabel:boolean; laptop:boolean;
  display:ReactNode; book:boolean; visible:(a:number,b:number,c:number,d:number)=>boolean;
}) {
  // Fast aus ist nicht schwarz: der Rechner bleibt als einzige Quelle bis zum Schluss lesbar.
  const metal = .06 + .94*light;
  const hasScreen = laptop && Boolean(display);
  return <>
    <g opacity={metal}>
      <path d="M1420 658H1453V922H1485V934H1409V922H1420ZM1860 658H1893V922H1904V934H1828V922H1860Z" fill={nacht.metall}/>
      <path d="M1420 691H1430V916H1420ZM1860 691H1870V916H1860Z" fill={nacht.tief}/>
      {kabel && <path d="M1807 616C1827 733 1744 842 1900 804L1920 795" stroke="#172239" fill="none" strokeWidth="8"/>}
      <path d="M1391 651L1450 585H1857L1917 651V685H1391Z" fill={nacht.metall}/>
      <path d="M1391 651L1450 585H1857L1917 651Z" fill={nacht.kante}/>
      <path d="M1391 651H1917V658H1391Z" fill={nacht.glas}/>
      {warmth>.001 && <path d="M1491 649L1551 634H1888L1904 649Z" fill="#75624b" fillOpacity={.45*warmth}/>}
      <ellipse cx="1845" cy="612" rx="45" ry="11" fill="#0b1628"/>
      <path d="M1845 609L1884 373L1836 285M1856 608L1896 373L1843 278" fill="none" stroke="#14263b" strokeWidth="9" strokeLinejoin="round"/>
      <path d="M1854 600L1891 374L1843 285" fill="none" stroke="#426073" strokeWidth="2"/>
      {[[1848,599],[1890,373],[1838,282]].map(([x,y])=><g key={y}>
        <circle cx={x} cy={y} r="15" fill="#091326"/>
        <circle cx={x} cy={y} r="6" fill="#647b8c"/></g>)}
      <g transform={`translate(1838 282) rotate(${wobble})`}>
        {warmth>.001 && <>
          {/* Zwei flache Tonwerte im einzigen Lampenkegel, wie in den Zeichnungen der ersten Szene. */}
          <path d="M-85 65L13 95L36 330Q-70 382 -348 339Z" fill="#ffac51" fillOpacity={warmth*.23}/>
          <path d="M-56 72L-19 84L-39 329Q-109 359 -248 341Z" fill="#ffb965" fillOpacity={warmth*.065}/>
          <path d="M-342 335Q-289 308 -159 307Q-31 305 16 324Q36 333 16 341Q-47 359 -167 355Q-289 354 -342 339Z"
            fill="#ffc26a" fillOpacity={warmth*.37}/>
        </>}
        <path d="M-21 -10L19 4L11 32L18 99L-92 65L-32 19Z" fill="#132d43"/>
        <path d="M-32 19L-5 28L-41 81L-92 65Z" fill="#23536a"/>
        <path d="M-30 20L-8 26" stroke="#527b83" strokeWidth="2"/>
        <path d="M-91 65L18 99" stroke={warmth>.02 ? "#ffde8d" : "#51636a"} strokeWidth="9"/>
      </g>
    </g>
    {hasScreen && <path d="M1424 620Q1454 602 1535 600Q1626 600 1667 619Q1650 637 1551 641Q1450 641 1424 624Z" fill="#53d2bc" fillOpacity=".23"/>}
    {laptop && visible(1424,490,1661,648) && <Laptop display={visible(1444,501,1641,606) ? display : null}/>}
    {visible(1640,571,1855,650) && <g opacity={metal}><V2Unit signal={led} cable={kabel} exposure={light}/></g>}
    {book && visible(1640,614,1711,651) && <g opacity={metal}><NightBook/></g>}
  </>;
}

export function NightLab({
  x=960, y=540, zoom=1, children, foreground, behindChair,
  light=1, blackout=0, lamp=true, wobble=0, led=1, kabel=true,
  book=false, laptop=true, display="> _", desk=true, chair=true, offen=0,
}: NightLabProps) {
  const cx=Number.isFinite(x)?x:960, cy=Number.isFinite(y)?y:540;
  const z=Number.isFinite(zoom)?Math.max(.06,Math.min(40,zoom)):1;
  const left=cx-960/z, top=cy-540/z, width=1920/z, height=1080/z;
  const visible=(minX:number,minY:number,maxX:number,maxY:number)=>
    left+width>minX && left<maxX && top+height>minY && top<maxY;
  const power=unit(light), fade=unit(blackout,0), warm=unit(lamp)*power;
  const roomOpacity=.055+.945*power;
  const view=`${left} ${top} ${width} ${height}`;
  if(fade>=.9999) return <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080"><path d="M0 0H1920V1080H0Z" fill="#000"/></svg>;
  return <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox={view} fontFamily="Arial,sans-serif">
    <rect x={left} y={top} width={width} height={height} fill="#020510"/>
    <g opacity={roomOpacity}>
      <cameraBounds.Provider value={{left,top,right:left+width,bottom:top+height}}>{offen===0 ? roomStill : plateInk(Raum({p:nacht,decke:false,offen:unit(offen,0)}))}</cameraBounds.Provider>
      {/* Lichtquelle rechts; linke Tür bleibt für den Auftritt glaubwürdig dunkel. */}
      <path d="M0 0H691L507 742L110 942H0Z" fill="#040916" fillOpacity=".29"/>
      {warm>.001 && <>
        <path d="M1128 195L1405 124H1695L1852 274L1862 426H1454L1170 389Z"
          fill="#dc9b64" fillOpacity={warm*.042}/>
        <path d="M1568 749L1844 748L1507 916L1354 943L1173 944Z" fill="#ffc684" fillOpacity={warm*.085}/>
        <path d="M1585 748H1728L1505 853L1427 876H1362Z" fill="#eaba84" fillOpacity={warm*.056}/>
      </>}
      <path d="M1398 936H1920L1828 865H1473Z" fill={nacht.schatten} fillOpacity=".63"/>
    </g>
    {behindChair}
    {chair && visible(672,294,1248,992) && <g opacity={roomOpacity}>
      {chairStill}
      {/* Faint, directional chair edge; preserve the seat/arm/back silhouettes. */}
      {warm>.001 && <>
        <path d="M907 303H1044Q1086 303 1093 344L1093 375H1090L1089 345Q1085 310 1044 308H933Z" fill="#baa57d" fillOpacity={.56*warm}/>
        <path d="M1092 382L1094 548H1091Z" fill="#a28d71" fillOpacity={.46*warm}/>
        <path d="M1022 666H1103Q1119 667 1121 677L1121 684Q1116 672 1101 671H1051Z" fill="#af9071" fillOpacity={.58*warm}/>
      </>}
      <path d="M829 374L830 343Q836 313 862 308Q841 318 835 344L833 394Z" fill="#6796a3" fillOpacity=".44"/>
    </g>}
    {children}
    {desk && visible(1330,259,1925,941) && <Worktable light={power} warmth={warm} visible={visible}
      wobble={Number.isFinite(wobble)?wobble:0} led={unit(led)} kabel={kabel} laptop={laptop} display={display} book={book}/>}
    {foreground}
    {fade>.0001 && <rect x={left} y={top} width={width} height={height} fill="#000" fillOpacity={fade}/>}
  </svg>;
}

export default NightLab;
