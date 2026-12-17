import {ParkHintergrund,Bank,VorderBaum} from './sets/parkbank/Kulisse';
import {parkPalette} from './sets/parkbank/Farben';
export function Bild({s,f}:{s:number,f:number}){const p=parkPalette(0),props={p,sonnenstand:s/31+f/3000};return <svg width="1920" height="1080"><ParkHintergrund {...props}/><Bank {...props}/><VorderBaum {...props}/></svg>}
