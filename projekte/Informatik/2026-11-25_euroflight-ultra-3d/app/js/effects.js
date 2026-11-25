// EuroFlight Ultra 3D – Partikelsysteme (Kondensstreifen, Reifenqualm, Rauch) und Nachbrenner
import * as THREE from 'three';
import { makeCanvas, canvasTexture } from './util.js';

let puffTex = null;
function getPuffTexture() {
  if (puffTex) return puffTex;
  const c = makeCanvas(128, 128), ctx = c.getContext('2d');
  for (let i = 0; i < 18; i++) {
    const x = 64 + (Math.random() - 0.5) * 40, y = 64 + (Math.random() - 0.5) * 40, r = 20 + Math.random() * 30;
    const g = ctx.createRadialGradient(x, y, 0, x, y, r);
    g.addColorStop(0, 'rgba(255,255,255,0.22)'); g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, r, 0, 6.29); ctx.fill();
  }
  puffTex = canvasTexture(c, { srgb: false, aniso: 1 });
  return puffTex;
}

/** GPU-Partikelsystem mit Ringpuffer: Position, Geschwindigkeit, Lebensdauer, Größe, Farbe */
export class Particles {
  constructor(scene, max, { additive = false, renderOrder = 6, sunLit = true } = {}) {
    this.max = max;
    this.head = 0;
    const geo = new THREE.BufferGeometry();
    this.aPos = new THREE.BufferAttribute(new Float32Array(max * 3), 3);
    this.aVel = new THREE.BufferAttribute(new Float32Array(max * 3), 3);
    this.aTime = new THREE.BufferAttribute(new Float32Array(max * 2).fill(-1000), 2);  // Geburt, Lebensdauer
    this.aSize = new THREE.BufferAttribute(new Float32Array(max * 2), 2);
    this.aCol = new THREE.BufferAttribute(new Float32Array(max * 4), 4);
    for (const a of [this.aPos, this.aVel, this.aTime, this.aSize, this.aCol]) a.setUsage(THREE.DynamicDrawUsage);
    geo.setAttribute('position', this.aPos);
    geo.setAttribute('pvel', this.aVel);
    geo.setAttribute('ptime', this.aTime);
    geo.setAttribute('psize', this.aSize);
    geo.setAttribute('pcol', this.aCol);
    this.uniforms = { uTime: { value: 0 }, uTex: { value: getPuffTexture() }, uScale: { value: 600 }, uLight: { value: new THREE.Color(1, 1, 1) } };
    const mat = new THREE.ShaderMaterial({
      uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
      vertexShader: `
        #include <common>
        #include <fog_pars_vertex>
        #include <logdepthbuf_pars_vertex>
        attribute vec3 pvel; attribute vec2 ptime; attribute vec2 psize; attribute vec4 pcol;
        uniform float uTime, uScale;
        varying vec4 vCol; varying float vRot;
        void main() {
          float age = uTime - ptime.x;
          float t = age / max(ptime.y, 0.001);
          vec3 p = position + pvel * age * (1.0 - 0.35 * min(t, 1.0));
          vec4 mvPosition = modelViewMatrix * vec4(p, 1.0);
          gl_Position = projectionMatrix * mvPosition;
          float sz = mix(psize.x, psize.y, sqrt(clamp(t, 0.0, 1.0)));
          gl_PointSize = (t < 0.0 || t > 1.0) ? 0.0 : clamp(sz * uScale / max(-mvPosition.z, 0.5), 0.0, 1024.0);
          vCol = vec4(pcol.rgb, pcol.a * pow(1.0 - clamp(t, 0.0, 1.0), 1.4) * smoothstep(0.0, 0.04, t));
          vRot = position.x * 0.13 + position.z * 0.07;
          #include <logdepthbuf_vertex>
          #include <fog_vertex>
        }`,
      fragmentShader: `
        #include <common>
        #include <fog_pars_fragment>
        #include <logdepthbuf_pars_fragment>
        uniform sampler2D uTex; uniform vec3 uLight;
        varying vec4 vCol; varying float vRot;
        void main() {
          #include <logdepthbuf_fragment>
          vec2 c = gl_PointCoord - 0.5;
          float cs = cos(vRot), sn = sin(vRot);
          c = vec2(c.x * cs - c.y * sn, c.x * sn + c.y * cs) + 0.5;
          float a = texture2D(uTex, c).a * 2.2 * vCol.a;
          if (a < 0.004) discard;
          gl_FragColor = vec4(vCol.rgb * uLight, min(a, 1.0));
          #include <fog_fragment>
        }`,
      transparent: true, depthWrite: false, fog: true,
      blending: additive ? THREE.AdditiveBlending : THREE.NormalBlending
    });
    Object.assign(mat.uniforms, this.uniforms);
    this.points = new THREE.Points(geo, mat);
    this.points.frustumCulled = false;
    this.points.renderOrder = renderOrder;
    this.sunLit = sunLit;
    scene.add(this.points);
    this.dirtyFrom = max; this.dirtyTo = -1;
  }

  emit(x, y, z, vx, vy, vz, life, s0, s1, r, g, b, a, time) {
    const i = this.head;
    this.head = (this.head + 1) % this.max;
    this.aPos.setXYZ(i, x, y, z);
    this.aVel.setXYZ(i, vx, vy, vz);
    this.aTime.setXY(i, time, life);
    this.aSize.setXY(i, s0, s1);
    this.aCol.setXYZW(i, r, g, b, a);
    if (i < this.dirtyFrom) this.dirtyFrom = i;
    if (i > this.dirtyTo) this.dirtyTo = i;
  }

  update(time, lightColor) {
    this.uniforms.uTime.value = time;
    if (lightColor && this.sunLit) this.uniforms.uLight.value.copy(lightColor);
    if (this.dirtyTo >= this.dirtyFrom) {
      for (const a of [this.aPos, this.aVel, this.aTime, this.aSize, this.aCol]) {
        if (a.addUpdateRange) { a.clearUpdateRanges(); a.addUpdateRange(this.dirtyFrom * a.itemSize, (this.dirtyTo - this.dirtyFrom + 1) * a.itemSize); }
        a.needsUpdate = true;
      }
      this.dirtyFrom = this.max; this.dirtyTo = -1;
    }
  }

  clear() {
    this.aTime.array.fill(-1000);
    this.aTime.needsUpdate = true;
  }
}

// ------------------------------------------------------------------ Nachbrenner-Flamme
let flameMat = null;
export function getFlameMaterial() {
  if (flameMat) return flameMat;
  flameMat = new THREE.ShaderMaterial({
    uniforms: { uTime: { value: 0 }, uPower: { value: 0 } },
    vertexShader: `
      #include <common>
      #include <logdepthbuf_pars_vertex>
      varying vec2 vUv; uniform float uTime; uniform float uPower;
      void main() {
        vUv = uv;
        vec3 p = position;
        float flick = 1.0 + 0.08 * sin(uTime * 53.0 + p.y * 3.0) + 0.06 * sin(uTime * 31.0);
        p.y *= mix(0.2, 1.0, uPower) * flick;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
        #include <logdepthbuf_vertex>
      }`,
    fragmentShader: `
      #include <common>
      #include <logdepthbuf_pars_fragment>
      varying vec2 vUv; uniform float uTime; uniform float uPower;
      void main() {
        #include <logdepthbuf_fragment>
        float t = vUv.y;                 // 1 = Düse, 0 = Spitze
        float diamonds = 0.65 + 0.35 * pow(abs(sin(t * 18.0 - uTime * 2.0)), 6.0);
        vec3 core = vec3(0.75, 0.85, 1.0);
        vec3 mid = vec3(1.0, 0.55, 0.18);
        vec3 col = mix(mid, core, smoothstep(0.55, 0.95, t)) * diamonds;
        float a = smoothstep(0.0, 0.5, t) * uPower * (0.55 + 0.45 * sin(vUv.x * 40.0 + uTime * 70.0) * 0.5 + 0.5);
        gl_FragColor = vec4(col * 2.2 * a, a);
      }`,
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide
  });
  return flameMat;
}
