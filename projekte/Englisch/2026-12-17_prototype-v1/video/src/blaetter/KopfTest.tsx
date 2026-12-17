import React from 'react';
import { AbsoluteFill } from 'remotion';
import { Figur } from '../figuren/Figur';
import { erijon, ErijonHaareHinten, ErijonHaareVorne, outfitAlltag } from '../figuren/erijon';

// Großer Kopf zum Abgleichen mit den Fotos.
export const KopfTest: React.FC = () => (
  <AbsoluteFill style={{ background: '#ffffff', alignItems: 'center', justifyContent: 'center', flexDirection: 'row', gap: 40 }}>
    <Figur aussehen={erijon} outfit={outfitAlltag} HaareHinten={ErijonHaareHinten} HaareVorne={ErijonHaareVorne} ausschnitt="kopf" style={{ width: 560, height: 712 }} />
    <Figur aussehen={erijon} outfit={outfitAlltag} HaareHinten={ErijonHaareHinten} HaareVorne={ErijonHaareVorne} ausschnitt="kopf" pose={{ kopfDrehung: 0.5, kopfNeigung: -4, mundKurve: 0.5 }} style={{ width: 560, height: 712 }} />
  </AbsoluteFill>
);
