import React from 'react';
import { AbsoluteFill } from 'remotion';
import { Figur } from '../figuren/Figur';
import { erijon, ErijonHaareHinten, ErijonHaareVorne, outfitAlltag, outfitV1 } from '../figuren/erijon';
import { mimik, type MimikName, type Pose } from '../figuren/typen';

const schrift = 'Inter, sans-serif';

const Karte: React.FC<{ titel: string; breite: number; hoehe: number; children: React.ReactNode }> = ({
  titel,
  breite,
  hoehe,
  children,
}) => (
  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
    <div
      style={{
        width: breite,
        height: hoehe,
        background: '#ffffff',
        borderRadius: 18,
        boxShadow: '0 2px 10px rgba(20,30,50,0.08)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        overflow: 'hidden',
      }}
    >
      {children}
    </div>
    <div style={{ fontFamily: schrift, fontSize: 22, color: '#3a4250', fontWeight: 600 }}>{titel}</div>
  </div>
);

const Kopf: React.FC<{ pose: Partial<Pose>; breite: number; hoehe: number }> = ({ pose, breite, hoehe }) => (
  <Figur
    aussehen={erijon}
    outfit={outfitV1}
    HaareHinten={ErijonHaareHinten}
    HaareVorne={ErijonHaareVorne}
    pose={pose}
    ausschnitt="kopf"
    style={{ width: breite, height: hoehe }}
  />
);

const ausdruecke: { name: MimikName; titel: string }[] = [
  { name: 'neutral', titel: 'neutral' },
  { name: 'staunen', titel: 'Staunen (Szene 1)' },
  { name: 'traurig', titel: 'traurig (Szene 2)' },
  { name: 'laecheln', titel: 'Lächeln (Szene 3)' },
  { name: 'kalt', titel: 'kalt (Szene 4)' },
  { name: 'wut', titel: 'Wut' },
];

const muender: { titel: string; pose: Partial<Pose> }[] = [
  { titel: 'Mund zu', pose: {} },
  { titel: '„a“', pose: { mundOffen: 0.75, mundBreite: 1 } },
  { titel: '„e“', pose: { mundOffen: 0.35, mundBreite: 1.2 } },
  { titel: '„o“', pose: { mundOffen: 0.6, mundBreite: 0.6 } },
  { titel: 'blinzeln', pose: { augenOffen: 0 } },
];

export const Figurenblatt: React.FC = () => {
  return (
    <AbsoluteFill style={{ background: '#e9edf2', padding: '40px 56px', fontFamily: schrift }}>
      <div style={{ display: 'flex', alignItems: 'baseline', gap: 24 }}>
        <div style={{ fontSize: 44, fontWeight: 800, color: '#18202c' }}>V-1</div>
        <div style={{ fontSize: 26, color: '#4b5563' }}>gespielt von Erijon · Figurenentwurf v3</div>
      </div>
      <div style={{ display: 'flex', gap: 36, marginTop: 24 }}>
        <Karte titel="als V-1" breite={330} hoehe={890}>
          <Figur
            aussehen={erijon}
            outfit={outfitV1}
            HaareHinten={ErijonHaareHinten}
            HaareVorne={ErijonHaareVorne}
            style={{ width: 300, height: 860 }}
          />
        </Karte>
        <Karte titel="im eigenen Look" breite={330} hoehe={890}>
          <Figur
            aussehen={erijon}
            outfit={outfitAlltag}
            HaareHinten={ErijonHaareHinten}
            HaareVorne={ErijonHaareVorne}
            pose={{ kopfDrehung: 0.4, mundKurve: 0.4, armRechtsSchulter: 14, armRechtsEllbogen: 4 }}
            style={{ width: 300, height: 860 }}
          />
        </Karte>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 22 }}>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 240px)', gap: '14px 22px' }}>
            {ausdruecke.map((e) => (
              <Karte key={e.name} titel={e.titel} breite={240} hoehe={305}>
                <Kopf pose={mimik[e.name]} breite={240} hoehe={300} />
              </Karte>
            ))}
          </div>
          <div style={{ display: 'flex', gap: 14 }}>
            {muender.map((m) => (
              <Karte key={m.titel} titel={m.titel} breite={128} hoehe={150}>
                <Kopf pose={m.pose} breite={128} hoehe={150} />
              </Karte>
            ))}
          </div>
        </div>
      </div>
    </AbsoluteFill>
  );
};
