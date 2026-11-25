// EuroFlight Ultra 3D – synthetische Sound-Engine (Web Audio API, keine Audiodateien)
import { clamp, lerp } from './util.js';

export class AudioEngine {
  constructor() {
    this.ctx = null;
    this.enabled = true;
    this.inside = true;
    this.callouts = new Set();
    this.lastStallBeep = 0;
    this.speechOk = 'speechSynthesis' in window;
  }

  init() {
    if (this.ctx) { if (this.ctx.state === 'suspended') this.ctx.resume(); return; }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    const ctx = this.ctx = new AC();
    this.master = ctx.createGain(); this.master.gain.value = 0.8;
    this.muffle = ctx.createBiquadFilter(); this.muffle.type = 'lowpass'; this.muffle.frequency.value = 2400;
    const comp = ctx.createDynamicsCompressor(); comp.threshold.value = -14; comp.ratio.value = 4;
    this.muffle.connect(this.master); this.master.connect(comp); comp.connect(ctx.destination);
    this.warnBus = ctx.createGain(); this.warnBus.gain.value = 0.9; this.warnBus.connect(comp); // Warnungen ungedämpft
    // Rauschquellen
    const len = ctx.sampleRate * 2;
    const white = ctx.createBuffer(1, len, ctx.sampleRate), brown = ctx.createBuffer(1, len, ctx.sampleRate);
    const w = white.getChannelData(0), b = brown.getChannelData(0);
    let last = 0;
    for (let i = 0; i < len; i++) { w[i] = Math.random() * 2 - 1; last = (last + 0.02 * w[i]) / 1.02; b[i] = last * 3.5; }
    this.white = white; this.brown = brown;
    const src = (buf) => { const s = ctx.createBufferSource(); s.buffer = buf; s.loop = true; s.start(0, Math.random() * 1.5); return s; };
    const chain = (source, type, f, q, gain = 0) => { const fl = ctx.createBiquadFilter(); fl.type = type; fl.frequency.value = f; fl.Q.value = q; const g = ctx.createGain(); g.gain.value = gain; source.connect(fl); fl.connect(g); g.connect(this.muffle); return { f: fl, g }; };
    // Triebwerk: Fauchen, Grollen, Turbinenpfeifen
    this.roar = chain(src(white), 'bandpass', 600, 0.7);
    this.rumble = chain(src(brown), 'lowpass', 180, 0.8);
    this.whineOsc = ctx.createOscillator(); this.whineOsc.type = 'sawtooth'; this.whineOsc.frequency.value = 400; this.whineOsc.start();
    this.whine = chain(this.whineOsc, 'bandpass', 2000, 4);
    this.whine2Osc = ctx.createOscillator(); this.whine2Osc.type = 'triangle'; this.whine2Osc.frequency.value = 900; this.whine2Osc.start();
    this.whine2 = chain(this.whine2Osc, 'bandpass', 3000, 6);
    // Propeller (Blattfrequenz)
    this.propOsc = ctx.createOscillator(); this.propOsc.type = 'sawtooth'; this.propOsc.frequency.value = 60; this.propOsc.start();
    this.prop = chain(this.propOsc, 'lowpass', 500, 1);
    // Nachbrenner
    this.ab = chain(src(brown), 'lowpass', 320, 0.6);
    this.abCrackle = chain(src(white), 'bandpass', 120, 2);
    // Wind, Rollgeräusch, Regen
    this.wind = chain(src(white), 'bandpass', 800, 0.5);
    this.roll = chain(src(brown), 'lowpass', 140, 1);
    this.rain = chain(src(white), 'highpass', 3000, 0.3);
    this.gearNoise = chain(src(brown), 'bandpass', 220, 1.2);
    this.voices = [];
    if (this.speechOk) {
      const load = () => { this.voices = speechSynthesis.getVoices().filter(v => /en(-|_)/i.test(v.lang)); };
      load(); speechSynthesis.onvoiceschanged = load;
      try { speechSynthesis.speak(new SpeechSynthesisUtterance(' ')); } catch (e) { /* ohne Sprachausgabe weiter */ }
    }
  }

  setInside(inside) {
    this.inside = inside;
    if (!this.ctx) return;
    this.muffle.frequency.setTargetAtTime(inside ? 2200 : 16000, this.ctx.currentTime, 0.2);
  }

  setEnabled(on) {
    this.enabled = on;
    if (this.ctx) this.master.gain.setTargetAtTime(on ? 0.8 : 0, this.ctx.currentTime, 0.1);
    if (!on && this.speechOk) speechSynthesis.cancel();
  }

  /** s: { fm, spec, rain, paused } */
  update(dt, s) {
    if (!this.ctx || !this.enabled) return;
    const t = this.ctx.currentTime, fm = s.fm, spec = fm.spec;
    const set = (p, v, tc = 0.08) => p.setTargetAtTime(v, t, tc);
    const e = s.paused || fm.crashed ? 0 : fm.engine;
    const size = clamp(spec.T0 / 400e3, 0.2, 1.5);
    const vin = this.inside ? 0.6 : 1;
    if (spec.engType === 'prop') {
      const rpm = 600 + e * 1900;
      const blades = spec.id === 'c172' ? 2 : 8;
      set(this.propOsc.frequency, rpm / 60 * blades * (spec.id === 'c172' ? 1 : 0.18));
      set(this.prop.g.gain, (0.05 + e * 0.22) * vin);
      set(this.prop.f.frequency, 300 + e * 900);
      set(this.rumble.g.gain, (0.08 + e * 0.25) * vin);
      set(this.roar.g.gain, e * 0.06 * vin);
      set(this.whine.g.gain, spec.id === 'a400m' ? e * 0.03 : 0);
      set(this.whine2.g.gain, 0);
    } else {
      const n1 = fm.n1;
      set(this.whineOsc.frequency, 180 + n1 * 14);
      set(this.whine.f.frequency, 900 + n1 * 30);
      set(this.whine.g.gain, (0.015 + e * 0.05) * (this.inside ? 0.6 : 1));
      set(this.whine2Osc.frequency, 600 + n1 * 38);
      set(this.whine2.g.gain, 0.008 + e * 0.02);
      set(this.roar.f.frequency, 300 + e * 900 * (spec.engines > 2 ? 0.8 : 1));
      set(this.roar.g.gain, (0.02 + e * e * 0.28) * size * vin);
      set(this.rumble.g.gain, (0.04 + e * 0.32) * size * vin);
      set(this.prop.g.gain, 0);
    }
    const ab = s.paused ? 0 : fm.abLevel;
    set(this.ab.g.gain, ab * 0.9 * vin);
    set(this.abCrackle.g.gain, ab * 0.35 * (0.7 + Math.random() * 0.6) * vin, 0.03);
    // Wind ~ Staudruck
    const q = fm.q || 0;
    set(this.wind.g.gain, clamp(q / 25000, 0, 1) * (this.inside ? 0.12 : 0.28) + (s.rain ? 0.04 : 0));
    set(this.wind.f.frequency, 400 + clamp(fm.tas, 0, 400) * 6);
    set(this.roll.g.gain, fm.onGround ? clamp(fm.gsKt / 80, 0, 1) * 0.35 : 0);
    set(this.rain.g.gain, s.rain ? (this.inside ? 0.06 : 0.1) + clamp(fm.tas / 200, 0, 1) * 0.06 : 0, 0.5);
    set(this.gearNoise.g.gain, !fm.onGround && fm.gearPos > 0.5 && !spec.fixedGear ? clamp(q / 15000, 0, 1) * 0.12 : 0);
    // Stall-Warnung
    if (fm.stallWarn && !s.paused) {
      if (t - this.lastStallBeep > 0.35) { this.beep(spec.cockpit === 'airbus' ? 2600 : 800, 0.18, 'square', 0.15); this.lastStallBeep = t; }
    }
    if (fm.overspeed && !s.paused && t - (this.lastClack || 0) > 0.12) { this.beep(1800, 0.05, 'square', 0.08); this.lastClack = t; }
  }

  beep(freq, dur, type = 'sine', vol = 0.2, when = 0) {
    if (!this.ctx || !this.enabled) return;
    const t = this.ctx.currentTime + when;
    const o = this.ctx.createOscillator(), g = this.ctx.createGain();
    o.type = type; o.frequency.value = freq;
    g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(vol, t + 0.01); g.gain.setValueAtTime(vol, t + dur - 0.02); g.gain.linearRampToValueAtTime(0, t + dur);
    o.connect(g); g.connect(this.warnBus); o.start(t); o.stop(t + dur + 0.05);
  }

  noiseBurst(dur, f, q, vol, type = 'bandpass', sweep = null) {
    if (!this.ctx || !this.enabled) return;
    const t = this.ctx.currentTime;
    const s = this.ctx.createBufferSource(); s.buffer = this.white;
    const fl = this.ctx.createBiquadFilter(); fl.type = type; fl.frequency.value = f; fl.Q.value = q;
    if (sweep) fl.frequency.exponentialRampToValueAtTime(sweep, t + dur);
    const g = this.ctx.createGain();
    g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur);
    s.connect(fl); fl.connect(g); g.connect(this.muffle);
    s.start(t); s.stop(t + dur + 0.1);
  }

  touchdown(strength) {
    // Reifenquietschen + Aufsetzschlag
    this.noiseBurst(0.45 + strength * 0.4, 2600, 3, 0.35 + strength * 0.3, 'bandpass', 1700);
    this.noiseBurst(0.3, 90, 1, 0.6 + strength * 0.4, 'lowpass');
    if (this.ctx) {
      const t = this.ctx.currentTime, o = this.ctx.createOscillator(), g = this.ctx.createGain();
      o.type = 'sawtooth'; o.frequency.setValueAtTime(1300, t); o.frequency.exponentialRampToValueAtTime(700, t + 0.35);
      g.gain.setValueAtTime(0.06, t); g.gain.exponentialRampToValueAtTime(0.001, t + 0.4);
      o.connect(g); g.connect(this.muffle); o.start(t); o.stop(t + 0.45);
    }
  }
  gearMotor() { this.noiseBurst(3.0, 350, 2, 0.12, 'bandpass', 250); setTimeout(() => this.noiseBurst(0.25, 120, 1, 0.4, 'lowpass'), 2800); }
  click() { this.noiseBurst(0.05, 2500, 1, 0.25, 'bandpass'); }
  chime() { this.beep(1046, 0.18, 'sine', 0.15); this.beep(784, 0.3, 'sine', 0.15, 0.2); }
  apDisconnect() { [880, 1175, 1568, 880, 1175, 1568].forEach((f, i) => this.beep(f, 0.12, 'triangle', 0.12, i * 0.13)); }
  thunder(dist) { this.noiseBurst(2.5 + dist, 80, 0.8, 0.9 / (1 + dist * 0.4), 'lowpass', 40); this.noiseBurst(0.6, 300, 0.7, 0.3 / (1 + dist), 'lowpass'); }
  crash() { this.noiseBurst(2.5, 140, 0.6, 1.0, 'lowpass', 30); this.noiseBurst(1.2, 900, 0.5, 0.6, 'bandpass', 200); }

  say(text, key, minGap = 0) {
    if (!this.enabled) return;
    if (key) {
      const now = performance.now();
      const last = this.lastSaid?.[key] || 0;
      if (now - last < minGap) return;
      (this.lastSaid ||= {})[key] = now;
    }
    if (this.speechOk) {
      try {
        const u = new SpeechSynthesisUtterance(text);
        u.lang = 'en-US'; u.rate = 1.15; u.pitch = 0.9; u.volume = 0.9;
        if (this.voices.length) u.voice = this.voices.find(v => /en-US/i.test(v.lang)) || this.voices[0];
        speechSynthesis.speak(u);
        return;
      } catch (e) { /* Fallback unten */ }
    }
    this.beep(1200, 0.15, 'square', 0.15); this.beep(1200, 0.15, 'square', 0.15, 0.25);
  }
}
