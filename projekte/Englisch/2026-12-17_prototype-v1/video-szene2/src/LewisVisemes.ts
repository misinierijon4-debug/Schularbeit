// S2-01 only, 24 fps. Input is the *audio-local* frame, not scene time.
// Based on the archived 3.760-s Lewis master, SHA-256 a1e3782a6b64cae67d47bca7661d35b061754d6608ed23fdadb50dc571f8f047.
// Offline phone landmarks: explicit transcript + local Flite RMS, AWB and SLT
// pronunciation templates, each time-warped to Lewis' 10-ms log-mel cepstra.
// Consensus landmarks are approximate (not hand-verified phonetic boundaries).
// The reference voices provided timings only; no synthesized audio is played.
import take from './s2-01-timing.json';
import accentTake from './lewis-accent-sync.json';

export type LewisMouthPose = {
  mundOffen: number;
  mundBreite: number;
  mundKurve: number;
  zaehne: boolean;
};

// Actor-specific jaw, width, corner curve. Preserve a faintly dismissive
// resting corner rather than replacing Lewis' performance with a wide smile.
const poses = {
  rest: [0, .97, .20],
  seal: [0, .91, .03],       // P/B contact in pal and broken
  dental: [.13, 1.02, .04],  // F/V
  alveolar: [.16, 1.01, .12],
  mid: [.36, 1.10, .15],     // EH
  spread: [.21, 1.14, .18],  // IH, end of AY
  schwa: [.26, .96, .08],
  open: [.59, .98, .05],     // AH or AE: less wide than figure-sheet shout
  rounded: [.45, .73, .01],
  purse: [.21, .62, .01],
} as const;
type Shape=keyof typeof poses;
type Key=readonly [number,Shape];

// Keys mark shape targets rather than uniformly distributing the sentence.
// Briefly anticipate rounded vowels; pairs inside closures hold a genuine seal.
const keys: readonly Key[] = [
  [0,'rest'], [2,'rest'],
  [3.5,'mid'], [5,'mid'], [6.8,'alveolar'],                      // end
  [8,'schwa'], [9.3,'dental'], [10,'alveolar'], [10.8,'schwa'], // of the
  [12.4,'alveolar'], [14.3,'open'], [17.1,'spread'], [19,'alveolar'], // line
  [20.65,'seal'], [21.72,'seal'], [23.1,'open'], [25.4,'open'],
  [27.1,'alveolar'], [30,'schwa'], [33,'rest'], [38.5,'rest'], // pal + pause
  [39.8,'alveolar'], [42,'rounded'], [44.5,'purse'],            // no
  [46.4,'schwa'], [47.5,'spread'], [49,'dental'], [51.7,'dental'],
  [53.3,'open'], [55.2,'alveolar'], [57.4,'spread'],            // refunds
  [59,'open'], [60.1,'alveolar'],                              // on
  [60.85,'seal'], [61.65,'seal'], [62.7,'purse'], [64.1,'rounded'],
  [65.55,'alveolar'], [67,'schwa'], [68.7,'alveolar'],          // broken
  [70.6,'open'], [72.5,'schwa'], [73.6,'alveolar'], [74.8,'purse'],
  [76.6,'mid'], [78.4,'schwa'], [80.4,'alveolar'], [82.5,'rest'], // hardware
  [91,'rest'],
];

const clamp01=(v:number)=>Math.max(0,Math.min(1,v));
export function getLewisViseme(audioFrame:number,accent=false):LewisMouthPose {
  const energy=accent?accentTake:take;
  if (!Number.isFinite(audioFrame) || audioFrame < 0 || audioFrame >= energy.durationInFrames)
    return {mundOffen:0,mundBreite:.97,mundKurve:.20,zaehne:false};
  const frame=Math.floor(audioFrame);
  const poseFrame=accent?Math.min(90.999,(accentTake.sourceFrames[frame]??frame)+(audioFrame-frame)*((accentTake.sourceFrames[frame+1]??accentTake.sourceFrames[frame]??frame+1)-(accentTake.sourceFrames[frame]??frame))):audioFrame;
  const next=keys.findIndex(([f])=>f>poseFrame);
  const [fa,a]=keys[Math.max(0,next-1)], [fb,b]=keys[next];
  const phase=clamp01((poseFrame-fa)/(fb-fa));
  const t=phase*phase*(3-2*phase);
  const A=poses[a],B=poses[b];
  const mix=(i:0|1|2)=>A[i]+(B[i]-A[i])*t;
  const gain=(energy.mouthOpen[frame]??0)*(1-(audioFrame-frame))+
    (energy.mouthOpen[frame+1]??0)*(audioFrame-frame);
  // Energy controls vowel strength, never the absolute frame of a P/B seal.
  // F/V remains visible in the low-energy fricative in 'refunds'.
  const dental=(a==='dental'?(1-t):0)+(b==='dental'?t:0);
  const open=mix(0)*Math.max(.94*dental,.36+.64*Math.sqrt(gain));
  return {mundOffen:open,mundBreite:mix(1),mundKurve:mix(2),zaehne:dental>.30 || open>.19};
}
