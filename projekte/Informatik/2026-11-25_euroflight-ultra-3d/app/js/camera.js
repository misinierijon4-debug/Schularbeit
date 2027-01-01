// EuroFlight Ultra 3D – Kamerasystem: Cockpit, Verfolger, Kabinenfenster, Tower/Vorbeiflug
import * as THREE from 'three';
import { DEG, clamp, damp, lerp } from './util.js';

export const VIEW_NAMES = { cockpit: '3D-Cockpit', chase: 'Außenansicht', wing: 'Kabinen-/Flügelansicht', tower: 'Tower / Vorbeiflug' };
const ORDER = ['cockpit', 'chase', 'wing', 'tower'];

const _v = new THREE.Vector3(), _v2 = new THREE.Vector3(), _q = new THREE.Quaternion(), _e = new THREE.Euler(0, 0, 0, 'YXZ');
const _m = new THREE.Matrix4();

export class CameraSystem {
  constructor(camera) {
    this.camera = camera;
    this.mode = 'cockpit';
    this.lookYaw = 0; this.lookPitch = 0;     // Cockpit/Kabine
    this.orbitYaw = 0; this.orbitPitch = 0.18; // Außenansicht
    this.zoom = 1;
    this.baseFov = 62;
    this.chaseQ = new THREE.Quaternion();
    this.flyby = null;
    this.towerInfo = '';
    this.shake = new THREE.Vector3();
    this.snap = true;
  }

  next() { this.setMode(ORDER[(ORDER.indexOf(this.mode) + 1) % ORDER.length]); return this.mode; }
  setMode(m) {
    this.mode = m;
    this.lookYaw = 0; this.lookPitch = 0;
    this.orbitYaw = 0; this.orbitPitch = 0.16; this.zoom = 1;
    this.flyby = null; this.snap = true;
  }

  drag(dx, dy) {
    if (this.mode === 'chase') { this.orbitYaw -= dx * 0.006; this.orbitPitch = clamp(this.orbitPitch + dy * 0.004, -0.5, 1.3); }
    else if (this.mode === 'cockpit' || this.mode === 'wing') { this.lookYaw = clamp(this.lookYaw - dx * 0.005, -2.6, 2.6); this.lookPitch = clamp(this.lookPitch - dy * 0.004, -1.1, 1.0); }
  }
  wheel(d) { this.zoom = clamp(this.zoom * (d > 0 ? 1.1 : 0.9), 0.35, 4); }
  resetLook() { this.lookYaw = 0; this.lookPitch = 0; this.orbitYaw = 0; this.orbitPitch = 0.16; this.zoom = 1; }

  update(dt, fm, model, ctx) {
    const cam = this.camera;
    let fov = this.baseFov;
    let near = 0.5;
    if (this.mode === 'cockpit') {
      near = 0.04;
      // Kopf leicht nach unten geneigt, damit Instrumente sichtbar sind
      const shakeAmt = fm.onGround ? clamp(fm.gsKt / 160, 0, 1) * 0.004 : (ctx.turb || 0) * 0.006;
      this.shake.set((Math.random() - 0.5) * shakeAmt, (Math.random() - 0.5) * shakeAmt, 0);
      _v.copy(model.eye).add(this.shake).applyQuaternion(fm.quat).add(fm.pos);
      cam.position.copy(_v);
      _e.set(-0.12 + this.lookPitch, this.lookYaw, 0, 'YXZ');
      _q.setFromEuler(_e);
      cam.quaternion.copy(fm.quat).multiply(_q);
      // leichte G-Bewegung
      fov = this.baseFov / this.zoom;
    } else if (this.mode === 'wing') {
      near = 0.1;
      _v.copy(model.cabin.pos).applyQuaternion(fm.quat).add(fm.pos);
      cam.position.copy(_v);
      _m.lookAt(model.cabin.pos, model.cabin.look, _v2.set(0, 1, 0));
      _q.setFromRotationMatrix(_m);
      _e.set(this.lookPitch, this.lookYaw, 0, 'YXZ');
      cam.quaternion.copy(fm.quat).multiply(_q).multiply(new THREE.Quaternion().setFromEuler(_e));
      fov = 70 / this.zoom;
    } else if (this.mode === 'chase') {
      const att = fm.attitude();
      _e.set(clamp(att.pitch, -60, 60) * DEG * 0.7, -att.heading * DEG, 0, 'YXZ');
      _q.setFromEuler(_e);
      if (this.snap) { this.chaseQ.copy(_q); this.snap = false; }
      else this.chaseQ.slerp(_q, 1 - Math.exp(-3.5 * dt));
      const L = model.length || 30;
      const dist = (L * 1.25 + 14) * this.zoom;
      _e.set(-this.orbitPitch, this.orbitYaw, 0, 'YXZ');
      const oq = new THREE.Quaternion().setFromEuler(_e);
      _v.set(0, 0, dist).applyQuaternion(oq).applyQuaternion(this.chaseQ);
      _v.y += L * 0.06;
      cam.position.copy(fm.pos).add(_v);
      const g = ctx.ground(cam.position.x, cam.position.z);
      if (cam.position.y < g.h + 2) cam.position.y = g.h + 2;
      _v2.copy(fm.pos); _v2.y += L * 0.04;
      cam.up.set(0, 1, 0);
      cam.lookAt(_v2);
    } else {
      // Tower (nächster Flughafen < 25 km) oder kinoreifer Vorbeiflug
      const ap = ctx.nearestAirport;
      let from;
      if (ap && ap.dist < 25000) {
        from = _v.set(ap.ap.tower.x, ap.ap.elev + ap.ap.tower.h + 1.2, ap.ap.tower.z);
        this.towerInfo = `Tower ${ap.ap.icao}`;
        this.flyby = null;
      } else {
        const v = fm.vel.length();
        const ahead = this.flyby ? _v2.copy(fm.pos).sub(this.flyby).dot(fm.vel) : 1;
        if (!this.flyby || ahead > v * 6 || this.flyby.distanceTo(fm.pos) > 3000 + v * 8) {
          const side = new THREE.Vector3(fm.right.x, 0, fm.right.z).normalize();
          const dirH = fm.vel.lengthSq() > 4 ? fm.vel.clone().normalize() : fm.fwd.clone();
          this.flyby = fm.pos.clone().addScaledVector(dirH, Math.max(v, 30) * 5).addScaledVector(side, 25 + (model.length || 30) * 1.2);
          this.flyby.y += 6 + (model.length || 30) * 0.2;
          const gg = ctx.ground(this.flyby.x, this.flyby.z);
          if (this.flyby.y < gg.h + 3) this.flyby.y = gg.h + 3;
        }
        from = this.flyby;
        this.towerInfo = 'Vorbeiflug';
      }
      cam.position.copy(from);
      cam.up.set(0, 1, 0);
      cam.lookAt(fm.pos);
      const d = cam.position.distanceTo(fm.pos);
      const size = (model.length || 30) * 1.6;
      fov = clamp(2 * Math.atan(size / Math.max(d, 1)) / DEG, 1.2, 65) / this.zoom;
    }
    if (Math.abs(cam.fov - fov) > 0.01 || cam.near !== near) {
      cam.fov = this.mode === 'tower' ? lerp(cam.fov, fov, 0.25) : fov;
      cam.near = near;
      cam.updateProjectionMatrix();
    }
  }
}
