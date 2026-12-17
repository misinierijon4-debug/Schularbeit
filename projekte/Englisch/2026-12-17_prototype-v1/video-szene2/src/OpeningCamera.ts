// 24 fps, world-space camera centres in the 1920 x 1080 alley set.
// One motivated cut on release, one back to the speaker, one out to the verdict.
export type OpeningShot = 'doorway' | 'fall' | 'dismissal' | 'verdict' | 'threshold';
export type OpeningFocus = { v1FaceX?: number; v1FaceY?: number };
const ease = (f: number, a: number, b: number) => {
  const t = Math.max(0, Math.min(1, (f - a) / (b - a)));
  return t * t * (3 - 2 * t);
};
const mix = (a: number, b: number, t: number) => a + (b-a)*t;
// Dimensionless impulse with a distinct quick attack and two small rebounds.
const kick = (f:number, impact:number) => {
  const t=f-impact;
  return t<0||t>9 ? 0 : Math.cos(t*1.09)*Math.exp(-t*.40);
};
export function openingCamera(f: number, focus: OpeningFocus = {}) {
  const shot:OpeningShot = f < 26 ? 'doorway' : f < 65 ? 'fall' : f < 96 ? 'dismissal' : f>=128&&f<159?'threshold':'verdict';
  let x:number, y:number, k:number, drift:number;
  if (shot === 'doorway') {
    // Preserve room in front of V-1, plus both faces AND the shoving forearm.
    const push = ease(f,13,26);
    x=mix(730,780,push); y=mix(392,425,push); k=mix(1.87,1.80,push); drift=1.8;
  } else if (shot === 'fall') {
    // Don't pin the falling face to a fixed screen point: operator follows
    // after the body begins dropping. Slow the camera BEFORE the impact.
    const follow=ease(f,28,48), recover=ease(f,48,64);
    const faceX=focus.v1FaceX ?? mix(950,1170,ease(f,26,43));
    const faceY=focus.v1FaceY ?? mix(420,770,ease(f,26,43));
    // Place gaze in upper half once the movement settles, not at bottom edge.
    // On release we leave Lewis altogether. In v2 the halfway-wide pan
    // left his face shorn off at the crown while the camera moved down.
    // V-1 enters frame left and falls into the centre as the operator yields.
    x=.86*mix(1168,1263,follow)+.14*(faceX+132)+55*(1-ease(f,28,34));
    y=.68*(faceY+73)+.32*mix(500,801,follow);
    k=mix(2.29,2.30,follow); drift=1.35;
    // Match cut on the hand striking the ground. Head and both load-bearing
    // hands share this tighter composition; he must stay in the shot to recover.
    if(f>=43){x=mix(1191,1209,recover);y=mix(803,765,recover);k=mix(2.66,2.77,recover);drift=.62;}
  } else if (shot === 'dismissal') {
    // Low in previous frame, then back to the last words and hand wipe.
    // Keep hands and shoulder in frame; gaze has space on frame-right.
    const breath=ease(f,65,91);
    x=mix(733,723,breath); y=mix(440,430,breath); k=mix(1.89,1.94,breath); drift=1;
  } else if(shot==='threshold'){
    // The pause is Victor's choice. Keep the look alive long enough to read
    // before the steel closes across his face. Hard cut to V-1 at the clunk.
    const gaze=ease(f,129,148);
    x=mix(679,690,gaze);y=mix(401,393,gaze);k=mix(2.10,2.19,gaze);drift=.49;
  } else {
    // The camera stops following V-1: leave him and the door in a shared,
    // increasingly still image. A small recoil belongs to the lock/door.
    const creep=ease(f,110,151);
    x=mix(898,884,creep); y=mix(551,552,creep); k=mix(1.07,1.11,creep);
    drift=1.15*(1-ease(f,139,164));
  }
  const impact = 2.8*kick(f,13)+5.7*kick(f,43)+3.0*kick(f,156)+1.2*kick(f,165);
  x+=drift*(.8*Math.sin(f*.105+.8)+.25*Math.sin(f*.043))+.31*impact;
  y+=drift*(.72*Math.sin(f*.126)+.28*Math.cos(f*.042))+impact;
  return {shot,x,y,k,viewBox:`${x-960/k} ${y-540/k} ${1920/k} ${1080/k}`};
}
