// EuroFlight Ultra 3D – Himmel, Tageszeiten, Wetter, Wolken, Regen, Blitze
import * as THREE from 'three';
import { DEG, clamp, lerp, smoothstep, makeCanvas, canvasTexture, mulberry32, fbm } from './util.js';

// Gemeinsame Himmelsfarb-Funktion (Himmelskuppel + Wasserreflexion)
export const SKY_GLSL = `
uniform vec3 uSunDir;
uniform vec3 uMoonDir;
uniform vec3 uZenith;
uniform vec3 uHorizon;
uniform vec3 uGround;
uniform vec3 uSunColor;
uniform float uSunVis;
uniform float uNight;
uniform float uFlash;
vec3 skyColor(vec3 d) {
  float y = d.y;
  float hz = pow(1.0 - clamp(y, 0.0, 1.0), 5.0);
  vec3 base = mix(uZenith, uHorizon, hz);
  if (y < 0.0) base = mix(uHorizon, uGround, smoothstep(0.0, -0.3, y));
  float sd = max(dot(d, uSunDir), 0.0);
  float sunUp = smoothstep(-0.12, 0.05, uSunDir.y);
  vec3 sunTint = uSunColor * uSunVis * sunUp;
  base += sunTint * (pow(sd, 6.0) * 0.35 * (0.3 + hz) + pow(sd, 48.0) * 0.6 + pow(sd, 1.5) * 0.05);
  // Rayleigh: horizontales Glühen auf der Sonnenseite bei tiefer Sonne
  float lowSun = 1.0 - smoothstep(0.0, 0.35, uSunDir.y);
  vec2 hd = normalize(vec2(d.x, d.z) + 1e-5);
  vec2 hs = normalize(vec2(uSunDir.x, uSunDir.z) + 1e-5);
  float az = max(dot(hd, hs), 0.0);
  base += uSunColor * lowSun * hz * pow(az, 3.0) * 0.45 * sunUp * uSunVis;
  float md = max(dot(d, uMoonDir), 0.0);
  base += vec3(0.25, 0.32, 0.5) * uNight * pow(md, 24.0) * 0.25;
  base += vec3(0.75, 0.8, 1.0) * uFlash;
  return base;
}
`;

export const MODES = {
  tag: {
    sunElev: 52, sunAz: 165, zenith: '#2c6cc0', horizon: '#b8d2ec', ground: '#8796a0', sunColor: '#fff3df', sunI: 3.4, sunVis: 1,
    hemiSky: '#c2d8ff', hemiGround: '#5d6646', hemiI: 1.05, fog: '#b3cbe2', fogD: 1.5e-5, exposure: 0.85, night: 0,
    clouds: 'cumulus', deep: '#0d3046', wind: 4, turb: 0.0, rain: false, lights: 0, glow: 0
  },
  abend: {
    sunElev: 4.5, sunAz: 252, zenith: '#24386b', horizon: '#f39550', ground: '#4f4040', sunColor: '#ffad66', sunI: 2.6, sunVis: 1,
    hemiSky: '#e0a382', hemiGround: '#3a302c', hemiI: 0.55, fog: '#d99068', fogD: 1.9e-5, exposure: 0.95, night: 0.25,
    clouds: 'cumulus', deep: '#1a2230', wind: 3, turb: 0.0, rain: false, lights: 0.55, glow: 0.3
  },
  nacht: {
    sunElev: -28, sunAz: 330, moonElev: 38, moonAz: 135, zenith: '#01030a', horizon: '#0a1322', ground: '#03050a', sunColor: '#9fb6e6', sunI: 0.5, sunVis: 0,
    hemiSky: '#1d2a4a', hemiGround: '#05060a', hemiI: 0.5, fog: '#08101c', fogD: 1.3e-5, exposure: 1.25, night: 1,
    clouds: 'sparse', deep: '#02070d', wind: 2, turb: 0.0, rain: false, lights: 1, glow: 1
  },
  sturm: {
    sunElev: 30, sunAz: 200, zenith: '#4a525b', horizon: '#727a82', ground: '#3b4045', sunColor: '#c8d0d8', sunI: 0.85, sunVis: 0,
    hemiSky: '#8e97a0', hemiGround: '#3c423c', hemiI: 0.95, fog: '#666e76', fogD: 5.5e-5, exposure: 0.95, night: 0.35,
    clouds: 'storm', deep: '#18232b', wind: 16, turb: 0.55, rain: true, lights: 0.7, glow: 0.08
  }
};

function dirFrom(elev, az) {
  return new THREE.Vector3(Math.sin(az * DEG) * Math.cos(elev * DEG), Math.sin(elev * DEG), -Math.cos(az * DEG) * Math.cos(elev * DEG));
}

export class Sky {
  constructor(scene, renderer, quality) {
    this.scene = scene;
    this.renderer = renderer;
    this.quality = quality;
    this.uniforms = {
      uSunDir: { value: new THREE.Vector3(0, 1, 0) }, uMoonDir: { value: new THREE.Vector3(0, 1, 0) },
      uZenith: { value: new THREE.Color() }, uHorizon: { value: new THREE.Color() }, uGround: { value: new THREE.Color() },
      uSunColor: { value: new THREE.Color() }, uSunVis: { value: 1 }, uNight: { value: 0 }, uFlash: { value: 0 }
    };
    this.group = new THREE.Group();
    this.group.name = 'sky';
    scene.add(this.group);
    this.buildDome();
    this.buildStars();
    this.buildMoon();
    this.buildLights();
    this.buildClouds();
    this.buildRain();
    this.fog = new THREE.FogExp2(0xb3cbe2, 1.5e-5);
    scene.fog = this.fog;
    this.flash = 0; this.nextFlash = 8; this.time = 0;
    this.wind = new THREE.Vector3();
    this.turb = 0;
    this.onThunder = null;
    this.pmrem = new THREE.PMREMGenerator(renderer);
    this.envScene = new THREE.Scene();
    this.envDome = new THREE.Mesh(new THREE.SphereGeometry(100, 32, 16), this.domeMat);
    this.envScene.add(this.envDome);
  }

  buildDome() {
    this.domeMat = new THREE.ShaderMaterial({
      uniforms: this.uniforms,
      vertexShader: `
        varying vec3 vDir;
        void main() {
          vec4 wp = modelMatrix * vec4(position, 1.0);
          vDir = wp.xyz - cameraPosition;
          gl_Position = projectionMatrix * viewMatrix * wp;
        }`,
      fragmentShader: `
        varying vec3 vDir;
        ${SKY_GLSL}
        void main() {
          vec3 d = normalize(vDir);
          vec3 col = skyColor(d);
          float sd = dot(d, uSunDir);
          float disk = smoothstep(0.99985, 0.99993, sd);
          col += uSunColor * disk * 30.0 * uSunVis * smoothstep(-0.02, 0.02, d.y + 0.01);
          gl_FragColor = vec4(col, 1.0);
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
        }`,
      side: THREE.BackSide, depthWrite: false, depthTest: false, fog: false
    });
    this.dome = new THREE.Mesh(new THREE.SphereGeometry(50000, 48, 24), this.domeMat);
    this.dome.renderOrder = -10;
    this.dome.frustumCulled = false;
    this.group.add(this.dome);
  }

  buildStars() {
    const rnd = mulberry32(99);
    const n = 3500, pos = [], col = [], sz = [];
    for (let i = 0; i < n; i++) {
      const u = rnd() * 2 - 1, t = rnd() * Math.PI * 2;
      const r = Math.sqrt(1 - u * u);
      const y = Math.abs(u) * 0.98 + 0.02;
      pos.push(r * Math.cos(t) * 40000, y * 40000, r * Math.sin(t) * 40000);
      const w = 0.7 + rnd() * 0.3, tint = rnd();
      col.push(w * (tint > 0.8 ? 1 : 0.85), w * 0.9, w * (tint < 0.2 ? 0.75 : 1));
      sz.push(Math.pow(rnd(), 6) * 2.5 + 0.8);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    geo.setAttribute('psize', new THREE.Float32BufferAttribute(sz, 1));
    this.starMat = new THREE.ShaderMaterial({
      uniforms: { uAlpha: { value: 0 }, uTime: { value: 0 } },
      vertexShader: `
        attribute vec3 color; attribute float psize; varying vec3 vC; uniform float uTime;
        void main() { vC = color * (0.75 + 0.25 * sin(uTime * 3.0 + position.x)); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); gl_PointSize = psize * 1.6; }`,
      fragmentShader: `
        varying vec3 vC; uniform float uAlpha;
        void main() { float d = length(gl_PointCoord - 0.5) * 2.0; float a = smoothstep(1.0, 0.2, d); gl_FragColor = vec4(vC * a * uAlpha, 1.0); }`,
      blending: THREE.AdditiveBlending, depthTest: false, depthWrite: false, transparent: false
    });
    this.stars = new THREE.Points(geo, this.starMat);
    this.stars.renderOrder = -9;
    this.stars.frustumCulled = false;
    this.group.add(this.stars);
  }

  buildMoon() {
    const c = makeCanvas(256, 256), ctx = c.getContext('2d');
    const g = ctx.createRadialGradient(128, 128, 0, 128, 128, 128);
    g.addColorStop(0, 'rgba(255,255,245,1)'); g.addColorStop(0.42, 'rgba(240,240,225,1)'); g.addColorStop(0.47, 'rgba(200,210,230,0.35)'); g.addColorStop(1, 'rgba(120,140,190,0)');
    ctx.fillStyle = g; ctx.fillRect(0, 0, 256, 256);
    const rnd = mulberry32(5);
    for (let i = 0; i < 26; i++) {
      const a = rnd() * 6.28, r = rnd() * 44, s = 3 + rnd() * 12;
      ctx.fillStyle = `rgba(150,150,140,${0.15 + rnd() * 0.25})`;
      ctx.beginPath(); ctx.arc(128 + Math.cos(a) * r, 128 + Math.sin(a) * r, s, 0, 6.28); ctx.fill();
    }
    const mat = new THREE.MeshBasicMaterial({ map: canvasTexture(c), transparent: false, blending: THREE.AdditiveBlending, depthTest: false, depthWrite: false, fog: false });
    this.moon = new THREE.Mesh(new THREE.PlaneGeometry(2600, 2600), mat);
    this.moon.renderOrder = -8;
    this.moon.frustumCulled = false;
    this.group.add(this.moon);
  }

  buildLights() {
    this.sun = new THREE.DirectionalLight(0xffffff, 3);
    this.sun.castShadow = true;
    const sm = this.quality === 'hoch' ? 2048 : 1024;
    this.sun.shadow.mapSize.set(sm, sm);
    const s = this.sun.shadow.camera;
    s.left = -90; s.right = 90; s.top = 90; s.bottom = -90; s.near = 1; s.far = 4000;
    this.sun.shadow.bias = -0.0004;
    this.sun.shadow.normalBias = 0.04;
    this.scene.add(this.sun);
    this.scene.add(this.sun.target);
    this.hemi = new THREE.HemisphereLight(0xc2d8ff, 0x5d6646, 1);
    this.scene.add(this.hemi);
  }

  setShadowExtent(r) {
    const s = this.sun.shadow.camera;
    s.left = -r; s.right = r; s.top = r; s.bottom = -r; s.updateProjectionMatrix();
    this.shadowR = r;
  }

  // ---------------------------------------------------------------- Wolken (instanzierte Billboards)
  buildClouds() {
    const AS = 512, c = makeCanvas(AS, AS), ctx = c.getContext('2d');
    const id = ctx.createImageData(AS, AS);
    for (let q = 0; q < 4; q++) {
      const ox = (q % 2) * 256, oy = Math.floor(q / 2) * 256;
      for (let y = 0; y < 256; y++) for (let x = 0; x < 256; x++) {
        const u = (x - 128) / 128, v = (y - 140) / 118;
        const r = Math.sqrt(u * u * 0.9 + v * v * (v > 0 ? 1.8 : 1.0));
        const n = fbm(x / 46 + q * 13.7, y / 46 - q * 7.1, 5);
        let a = clamp((n * 1.25 + 0.42) - r * 1.15, 0, 1);
        a = Math.pow(a, 1.15);
        const k = ((oy + y) * AS + ox + x) * 4;
        id.data[k] = 255; id.data[k + 1] = 255; id.data[k + 2] = 255; id.data[k + 3] = a * 255;
      }
    }
    ctx.putImageData(id, 0, 0);
    this.cloudTex = canvasTexture(c, { srgb: false, aniso: 4 });
    const max = this.quality === 'niedrig' ? 1400 : this.quality === 'mittel' ? 2600 : 4000;
    this.cloudMax = max;
    const geo = new THREE.InstancedBufferGeometry();
    const plane = new THREE.PlaneGeometry(1, 1);
    geo.index = plane.index;
    geo.setAttribute('position', plane.getAttribute('position'));
    geo.setAttribute('uv', plane.getAttribute('uv'));
    this.cOff = new THREE.InstancedBufferAttribute(new Float32Array(max * 3), 3);
    this.cPar = new THREE.InstancedBufferAttribute(new Float32Array(max * 4), 4); // Größe, Atlas, Schattierung, Drehung
    this.cOff.setUsage(THREE.DynamicDrawUsage); this.cPar.setUsage(THREE.DynamicDrawUsage);
    geo.setAttribute('iOff', this.cOff);
    geo.setAttribute('iPar', this.cPar);
    geo.instanceCount = 0;
    this.cloudUniforms = {
      uTex: { value: this.cloudTex }, uCam: { value: new THREE.Vector3() }, uTile: { value: 80000 },
      uLit: { value: new THREE.Color(1, 1, 1) }, uDark: { value: new THREE.Color(0.6, 0.65, 0.72) }, uOpacity: { value: 1 }
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
      vertexShader: `
        #include <common>
        #include <fog_pars_vertex>
        #include <logdepthbuf_pars_vertex>
        attribute vec3 iOff; attribute vec4 iPar;
        uniform vec3 uCam; uniform float uTile; uniform vec3 uSunDir;
        varying vec2 vUv; varying float vShade; varying float vFade; varying float vSun;
        void main() {
          vec2 rel = mod(iOff.xz - uCam.xz + uTile * 0.5, uTile) - uTile * 0.5;
          vec3 center = vec3(uCam.x + rel.x, iOff.y, uCam.z + rel.y);
          vec4 mvPosition = viewMatrix * vec4(center, 1.0);
          float cs = cos(iPar.w), sn = sin(iPar.w);
          vec2 p = position.xy * iPar.x;
          p = vec2(p.x * cs - p.y * sn, p.x * sn + p.y * cs);
          mvPosition.xy += p;
          gl_Position = projectionMatrix * mvPosition;
          float a = iPar.y;
          vUv = uv * 0.5 + vec2(mod(a, 2.0), floor(a / 2.0)) * 0.5;
          vShade = iPar.z;
          float dist = length(center - cameraPosition);
          vFade = (1.0 - smoothstep(uTile * 0.3, uTile * 0.48, length(rel))) * smoothstep(iPar.x * 0.25, iPar.x * 0.9, dist);
          vSun = pow(max(dot(normalize(center - cameraPosition), uSunDir), 0.0), 6.0);
          #include <logdepthbuf_vertex>
          #include <fog_vertex>
        }`,
      fragmentShader: `
        #include <common>
        #include <fog_pars_fragment>
        #include <logdepthbuf_pars_fragment>
        uniform sampler2D uTex; uniform vec3 uLit; uniform vec3 uDark; uniform float uOpacity; uniform vec3 uSunColor; uniform float uSunVis;
        varying vec2 vUv; varying float vShade; varying float vFade; varying float vSun;
        void main() {
          #include <logdepthbuf_fragment>
          vec4 t = texture2D(uTex, vUv);
          float a = t.a * vFade * uOpacity;
          if (a < 0.01) discard;
          float lv = fract(vUv.y * 2.0);
          vec3 col = mix(uDark, uLit, clamp(lv * 0.8 + vShade * 0.45, 0.0, 1.0));
          col += uSunColor * vSun * 0.5 * uSunVis;
          gl_FragColor = vec4(col, min(a * 1.15, 1.0));
          #include <fog_fragment>
        }`,
      transparent: true, depthWrite: false, fog: true
    });
    Object.assign(mat.uniforms, this.uniforms, this.cloudUniforms);
    this.cloudMat = mat;
    this.clouds = new THREE.Mesh(geo, mat);
    this.clouds.frustumCulled = false;
    this.clouds.renderOrder = 5;
    this.scene.add(this.clouds);
    this.cloudList = [];
  }

  layoutClouds(kind) {
    const rnd = mulberry32(kind === 'storm' ? 77 : kind === 'sparse' ? 55 : 33);
    const T = this.cloudUniforms.uTile.value;
    const list = [];
    const addCluster = (base, top, spread, puffs, size, dark) => {
      const cx = rnd() * T, cz = rnd() * T;
      for (let k = 0; k < puffs && list.length < this.cloudMax; k++) {
        const a = rnd() * 6.28, r = Math.pow(rnd(), 0.6) * spread;
        const hgt = base + Math.pow(rnd(), 1.4) * (top - base) * (1 - r / spread * 0.6);
        list.push({ x: cx + Math.cos(a) * r, y: hgt, z: cz + Math.sin(a) * r * 0.8, s: size * (0.6 + rnd() * 0.8) * (1 - (hgt - base) / (top - base + 1) * 0.35), atlas: Math.floor(rnd() * 4), shade: (hgt - base) / (top - base + 1) * (1 - dark), rot: rnd() * 6.28 });
      }
    };
    if (kind === 'cumulus') {
      for (let i = 0; i < 150; i++) addCluster(1600, 2300 + rnd() * 1100, 600 + rnd() * 800, 9 + Math.floor(rnd() * 10), 900, 0);
      for (let i = 0; i < 30; i++) addCluster(8800, 9300, 3000, 8, 1800, 0);
    } else if (kind === 'sparse') {
      for (let i = 0; i < 50; i++) addCluster(2200, 2900, 900, 8, 950, 0.2);
    } else if (kind === 'storm') {
      for (let i = 0; i < 260; i++) addCluster(900, 2600 + rnd() * 2600, 1300 + rnd() * 1200, 14, 1200, 0.5);
      for (let i = 0; i < 40; i++) addCluster(5500, 7500, 3500, 10, 2000, 0.6);
    }
    this.cloudList = list;
    for (let i = 0; i < list.length; i++) {
      const c = list[i];
      this.cOff.setXYZ(i, c.x, c.y, c.z);
      this.cPar.setXYZW(i, c.s, c.atlas, c.shade, c.rot);
    }
    this.cOff.needsUpdate = true; this.cPar.needsUpdate = true;
    this.clouds.geometry.instanceCount = list.length;
    this.sortCounter = 0;
  }

  sortClouds(cam) {
    const T = this.cloudUniforms.uTile.value;
    const L = this.cloudList;
    if (!L.length) return;
    const wrap = (v, c) => ((((v - c + T / 2) % T) + T) % T) - T / 2;
    for (const c of L) {
      const dx = wrap(c.x, cam.x), dz = wrap(c.z, cam.z), dy = c.y - cam.y;
      c.d = dx * dx + dy * dy + dz * dz;
    }
    L.sort((a, b) => b.d - a.d);
    for (let i = 0; i < L.length; i++) {
      const c = L[i];
      this.cOff.setXYZ(i, c.x, c.y, c.z);
      this.cPar.setXYZW(i, c.s, c.atlas, c.shade, c.rot);
    }
    this.cOff.needsUpdate = true; this.cPar.needsUpdate = true;
  }

  // ---------------------------------------------------------------- Regen
  buildRain() {
    const n = this.quality === 'niedrig' ? 1500 : 4000;
    const rnd = mulberry32(8);
    const pos = new Float32Array(n * 2 * 3), side = new Float32Array(n * 2);
    for (let i = 0; i < n; i++) {
      const x = rnd() * 160 - 80, y = rnd() * 100, z = rnd() * 160 - 80;
      for (let s = 0; s < 2; s++) { pos.set([x, y, z], (i * 2 + s) * 3); side[i * 2 + s] = s; }
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('side', new THREE.BufferAttribute(side, 1));
    this.rainUniforms = { uCam: { value: new THREE.Vector3() }, uTime: { value: 0 }, uRel: { value: new THREE.Vector3(0, -9, 0) }, uAlpha: { value: 0.35 } };
    this.rain = new THREE.LineSegments(geo, new THREE.ShaderMaterial({
      uniforms: this.rainUniforms,
      vertexShader: `
        #include <common>
        #include <logdepthbuf_pars_vertex>
        attribute float side; uniform vec3 uCam; uniform float uTime; uniform vec3 uRel;
        void main() {
          vec3 p = position;
          p.y = mod(p.y - uTime * 9.0 - uCam.y, 100.0) - 50.0;
          p.x = mod(p.x - uCam.x, 160.0) - 80.0;
          p.z = mod(p.z - uCam.z, 160.0) - 80.0;
          float len = clamp(length(uRel) * 0.025, 0.6, 6.0);
          p -= side * normalize(uRel) * len;
          vec4 mv = viewMatrix * vec4(p + uCam, 1.0);
          gl_Position = projectionMatrix * mv;
          #include <logdepthbuf_vertex>
        }`,
      fragmentShader: `
        #include <common>
        #include <logdepthbuf_pars_fragment>
        uniform float uAlpha;
        void main() {
          #include <logdepthbuf_fragment>
          gl_FragColor = vec4(0.75, 0.8, 0.88, uAlpha);
        }`,
      transparent: true, depthWrite: false
    }));
    this.rain.frustumCulled = false;
    this.rain.visible = false;
    this.scene.add(this.rain);
  }

  // ---------------------------------------------------------------- Modus setzen
  setMode(id, terrain, airportsMgr) {
    const m = MODES[id];
    this.mode = id; this.cfg = m;
    const u = this.uniforms;
    u.uSunDir.value.copy(dirFrom(m.sunElev, m.sunAz));
    u.uMoonDir.value.copy(dirFrom(m.moonElev ?? -30, m.moonAz ?? 0));
    u.uZenith.value.set(m.zenith); u.uHorizon.value.set(m.horizon); u.uGround.value.set(m.ground);
    u.uSunColor.value.set(m.sunColor); u.uSunVis.value = m.sunVis; u.uNight.value = m.night;
    this.lightDir = m.sunElev > 0 ? u.uSunDir.value.clone() : u.uMoonDir.value.clone();
    this.sun.color.set(m.sunColor);
    this.sun.intensity = m.sunI;
    this.hemi.color.set(m.hemiSky); this.hemi.groundColor.set(m.hemiGround); this.hemi.intensity = m.hemiI;
    this.baseHemi = m.hemiI;
    this.fog.color.set(m.fog);
    this.baseFog = m.fogD;
    this.renderer.toneMappingExposure = m.exposure;
    this.starMat.uniforms.uAlpha.value = m.night >= 1 ? 1 : 0;
    this.moon.visible = id === 'nacht';
    this.rain.visible = m.rain;
    this.wind.set(Math.sin(250 * DEG), 0, -Math.cos(250 * DEG)).multiplyScalar(-m.wind); // Wind aus 250°
    this.windFrom = 250; this.windSpeed = m.wind;
    this.turb = m.turb;
    // Wolkenfarben
    const cu = this.cloudUniforms;
    if (id === 'tag') { cu.uLit.value.set('#ffffff'); cu.uDark.value.set('#a3adbb'); }
    else if (id === 'abend') { cu.uLit.value.set('#ffd2a8'); cu.uDark.value.set('#6d5a63'); }
    else if (id === 'nacht') { cu.uLit.value.set('#2a3348'); cu.uDark.value.set('#0c111c'); }
    else { cu.uLit.value.set('#9ba3ab'); cu.uDark.value.set('#3e454d'); }
    this.layoutClouds(m.clouds);
    if (terrain) {
      terrain.setNight(m.lights, m.rain, m.glow);
      terrain.waterUniforms.uDeep.value.set(m.deep);
      terrain.waterUniforms.uChop.value = m.rain ? 1.8 : 1;
      terrain.waterUniforms.uWaterLight.value = id === 'nacht' ? 0.3 : 1;
    }
    if (airportsMgr) airportsMgr.setNight(m.lights);
    // Umgebungsbeleuchtung (PBR-Reflexionen) aus dem Himmel erzeugen
    if (this.envRT) this.envRT.dispose();
    this.envRT = this.pmrem.fromScene(this.envScene, 0.02);
    this.scene.environment = this.envRT.texture;
    this.envIntensity = id === 'nacht' ? 0.15 : id === 'sturm' ? 0.5 : 0.9;
  }

  update(dt, camera, focus, alt) {
    this.time += dt;
    this.group.position.copy(camera.position);
    this.starMat.uniforms.uTime.value = this.time;
    if (this.moon.visible) {
      const md = this.uniforms.uMoonDir.value;
      this.moon.position.copy(md).multiplyScalar(40000);
      this.moon.lookAt(camera.position);
      this.moon.quaternion.copy(camera.quaternion);
    }
    // Schatten-Frustum wandert mit dem Flugzeug (texelgenau eingerastet gegen Flimmern)
    const r = this.shadowR || 90;
    const texel = (2 * r) / this.sun.shadow.mapSize.x;
    const fx = Math.round(focus.x / texel) * texel, fz = Math.round(focus.z / texel) * texel, fy = Math.round(focus.y / texel) * texel;
    this.sun.target.position.set(fx, fy, fz);
    this.sun.position.set(fx, fy, fz).addScaledVector(this.lightDir, 1500);
    this.sun.target.updateMatrixWorld();
    // Nebeldichte abhängig von der Flughöhe
    this.fog.density = this.baseFog * (0.22 + 0.78 * Math.exp(-Math.max(alt, 0) / 3500));
    this.cloudUniforms.uCam.value.copy(camera.position);
    if (++this.sortCounter > 40) { this.sortCounter = 0; this.sortClouds(camera.position); }
    // Blitze im Sturm
    if (this.mode === 'sturm') {
      this.nextFlash -= dt;
      if (this.nextFlash <= 0) {
        this.flash = 1; this.flashT = 0; this.nextFlash = 6 + Math.random() * 14;
        const delay = 0.5 + Math.random() * 3;
        if (this.onThunder) setTimeout(() => this.onThunder(delay), delay * 1000);
      }
    }
    if (this.flash > 0) {
      this.flashT += dt;
      const f = this.flashT < 0.08 ? 1 : this.flashT < 0.16 ? 0.2 : this.flashT < 0.26 ? 0.8 : Math.max(0, 1 - (this.flashT - 0.26) * 4);
      this.uniforms.uFlash.value = f * 0.6;
      this.hemi.intensity = this.baseHemi + f * 2.5;
      if (this.flashT > 0.6) { this.flash = 0; this.uniforms.uFlash.value = 0; this.hemi.intensity = this.baseHemi; }
    }
  }

  updateRain(time, camPos, vel) {
    if (!this.rain.visible) return;
    this.rainUniforms.uTime.value = time;
    this.rainUniforms.uCam.value.copy(camPos);
    this.rainUniforms.uRel.value.set(-vel.x, -9 - vel.y, -vel.z);
  }
}
