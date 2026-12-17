import React from "react";
import { AbsoluteFill, interpolate, useCurrentFrame } from "remotion";
import {
  Lewis,
  LewisKopf,
  lewisFarbenTag,
  lewisMimik,
  lewisMundformen,
  type LewisMimikName,
  type LewisPose,
} from "../figuren/Lewis";

const SCHRIFT = "Arial, Helvetica, sans-serif";

const Karte: React.FC<{
  titel: string;
  untertitel?: string;
  breite: number;
  hoehe: number;
  hintergrund?: string;
  children: React.ReactNode;
}> = ({
  titel,
  untertitel,
  breite,
  hoehe,
  hintergrund = "#FFFDF5",
  children,
}) => (
  <div
    style={{
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      gap: 6,
    }}
  >
    <div
      style={{
        width: breite,
        height: hoehe,
        background: hintergrund,
        borderRadius: 16,
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        overflow: "hidden",
      }}
    >
      {children}
    </div>
    <div
      style={{
        fontFamily: SCHRIFT,
        fontSize: 18,
        fontWeight: 700,
        color: "#173245",
        textAlign: "center",
        lineHeight: 1.15,
      }}
    >
      {titel}
      {untertitel ? (
        <span style={{ fontWeight: 400, color: "#4D697A" }}> · {untertitel}</span>
      ) : null}
    </div>
  </div>
);

const ausdruecke: { name: LewisMimikName; titel: string; untertitel?: string }[] = [
  { name: "neutral", titel: "neutral" },
  { name: "laecheln", titel: "Lächeln" },
  { name: "wut", titel: "Wut", untertitel: "Szene 3" },
  { name: "angst", titel: "Angst", untertitel: "Szene 3" },
  { name: "traurig", titel: "traurig", untertitel: "Szene 4" },
  { name: "staunen", titel: "Schock", untertitel: "Szene 3" },
];

const lipSyncReihe: { titel: string; pose: LewisPose }[] = [
  { titel: "zu (M/B/P)", pose: lewisMundformen.zu },
  { titel: "„A“", pose: lewisMundformen.A },
  { titel: "„E“", pose: lewisMundformen.E },
  { titel: "„O“", pose: lewisMundformen.O },
  { titel: "„U“", pose: lewisMundformen.U },
  { titel: "Blinzeln", pose: { ...lewisMimik.neutral, augenOffen: 0 } },
];

/**
 * Figurenblatt für Lewis (1920×1080) im verbindlichen Stil B (Flächengrafik).
 * Zeigt beide Outfits (Assistant & Felix), große Kopfansicht, 6 Ausdrücke,
 * Mundformen für Lippensynchronisation und Blinzeln.
 */
export const FigurenblattLewis: React.FC = () => {
  return (
    <AbsoluteFill
      style={{
        background: "#E8F1F2",
        padding: "28px 40px",
        fontFamily: SCHRIFT,
        display: "flex",
        flexDirection: "column",
        justifyContent: "space-between",
      }}
    >
      {/* Kopfzeile */}
      <div
        style={{
          display: "flex",
          alignItems: "baseline",
          justifyContent: "space-between",
        }}
      >
        <div style={{ display: "flex", alignItems: "baseline", gap: 18 }}>
          <div style={{ fontSize: 40, fontWeight: 800, color: "#13293D" }}>
            LEWIS
          </div>
          <div style={{ fontSize: 22, fontWeight: 700, color: "#176580" }}>
            Assistant &amp; Felix · Stil B (Flächengrafik)
          </div>
        </div>
        <div style={{ fontSize: 18, fontWeight: 700, color: "#4D697A" }}>
          PROTOTYPE V-1 · Figurenblatt
        </div>
      </div>

      {/* Hauptbereich */}
      <div style={{ display: "flex", gap: 24, alignItems: "flex-start" }}>
        {/* 1. Ganzkörper: Assistant */}
        <Karte
          titel="Assistant"
          untertitel="Hemd & Ausweis"
          breite={315}
          hoehe={920}
          hintergrund="#F7F6DF"
        >
          <Lewis
            rolle="assistant"
            pose={{
              ...lewisMimik.neutral,
              mundKurve: 0.25,
              armLinksSchulter: 8,
              armLinksEllbogen: -10,
              armRechtsSchulter: 18,
              armRechtsEllbogen: -32,
            }}
            style={{ width: 345, height: 870 }}
          />
        </Karte>

        {/* 2. Ganzkörper: Felix */}
        <Karte
          titel="Felix"
          untertitel="Jacke & Tasche"
          breite={350}
          hoehe={920}
          hintergrund="#F7EFE0"
        >
          <Lewis
            rolle="felix"
            mitTasche
            pose={{
              ...lewisMimik.neutral,
              kopfDrehung: -0.2,
              armLinksSchulter: 10,
              armLinksEllbogen: -12,
              armRechtsSchulter: 9,
              armRechtsEllbogen: -4,
            }}
            style={{ width: 345, height: 870, marginLeft: -16 }}
          />
        </Karte>

        {/* 3. Große Kopfansicht + Ausdrücke + Lippensynchronisation */}
        <div
          style={{
            display: "flex",
            flexDirection: "column",
            gap: 18,
            flex: 1,
          }}
        >
          {/* Obere Reihe: Große Kopfansicht links + 6 Ausdrücke (3×2) rechts */}
          <div style={{ display: "flex", gap: 20, alignItems: "flex-start" }}>
            <Karte
              titel="Große Kopfansicht"
              untertitel="identisches Gesicht"
              breite={420}
              hoehe={672}
              hintergrund="#54D4D1"
            >
              <Lewis
                rolle="assistant"
                ausschnitt="kopf"
                pose={lewisMimik.neutral}
                style={{ width: 430, height: 500, marginTop: 48 }}
              />
            </Karte>

            {/* 3×2 Raster: 6 Gesichtsausdrücke */}
            <div
              style={{
                display: "grid",
                gridTemplateColumns: "repeat(3, 210px)",
                gap: "16px 16px",
              }}
            >
              {ausdruecke.map((e) => (
                <Karte
                  key={e.name}
                  titel={e.titel}
                  untertitel={e.untertitel}
                  breite={210}
                  hoehe={312}
                  hintergrund="#FFFFFF"
                >
                  <Lewis
                    rolle={
                      e.name === "wut" || e.name === "angst" || e.name === "staunen"
                        ? "felix"
                        : "assistant"
                    }
                    ausschnitt="kopf"
                    pose={lewisMimik[e.name]}
                    style={{ width: 220, height: 260, marginTop: 22 }}
                  />
                </Karte>
              ))}
            </div>
          </div>

          {/* Untere Reihe: Mundformen für Lippensynchronisation + Blinzeln */}
          <div style={{ display: "flex", gap: 14 }}>
            {lipSyncReihe.map((item) => (
              <Karte
                key={item.titel}
                titel={item.titel}
                breite={171}
                hoehe={206}
                hintergrund="#FFFFFF"
              >
                <Lewis
                  rolle="assistant"
                  ausschnitt="kopf"
                  pose={item.pose}
                  style={{ width: 174, height: 200, marginTop: 18 }}
                />
              </Karte>
            ))}
          </div>
        </div>
      </div>
    </AbsoluteFill>
  );
};

/**
 * Große Kopfansicht (1920×1080) im direkten Format von Stil-B-Kopf.png
 * zum 1:1-Abgleich mit den Fotos und mit V-1.
 */
export const KopfLewis: React.FC = () => {
  return (
    <svg
      width="1920"
      height="1080"
      viewBox="0 0 1920 1080"
      fontFamily={SCHRIFT}
      fontWeight="bold"
    >
      <rect width="1920" height="1080" fill="#54D4D1" />
      {[
        { x: 490, pose: lewisMimik.neutral, label: "Neutral" },
        { x: 1430, pose: lewisMimik.laecheln, label: "Lächeln" },
      ].map((item) => (
        <g key={item.label} transform={`translate(${item.x} 520) scale(2.85)`}>
          {/* Hals & Hemdkragen in Stil-B-Kopf-Proportion */}
          <path
            fill="#78D2D7"
            d="M -165 214 L -142 152 Q -138 140 -112 134 L -38 114 H 38 L 112 134 Q 138 140 142 152 L 165 214 Z"
          />
          <polygon points="-38,114 38,114 0,152" fill="#C2F0F2" />
          <path
            fill={lewisFarbenTag.haut}
            d="M -31 46 L -39 116 Q 0 146 39 116 L 31 46 Z"
          />
          <polygon
            fill={lewisFarbenTag.hautSchatten}
            points="-32,58 32,58 35,92 -8,118 -35,92"
          />
          <LewisKopf pose={item.pose} />
        </g>
      ))}
    </svg>
  );
};

/**
 * Labortotalen- & Szenen-Check für Lewis (ohne andere Dateien zu verändern):
 * Links: Assistant im Labor (Stil-B-Labor-Farbpalette, Schreibtisch, Laptop, V-2-Box).
 * Rechts: Felix im Park-Kontext (Szene 3, warmes Spätnachmittagslicht).
 */
export const LewisSzenenTest: React.FC = () => {
  return (
    <AbsoluteFill style={{ flexDirection: "row", fontFamily: SCHRIFT }}>
      {/* Linke Hälfte: Labor am Tag (Farben aus stil.md & Stil-B-Labor.png) */}
      <div style={{ position: "relative", width: 960, height: 1080, overflow: "hidden" }}>
        <svg width="960" height="1080" viewBox="0 0 960 1080">
          <rect x="0" y="0" width="960" height="743" fill="#F7F6DF" />
          <rect x="0" y="743" width="960" height="337" fill="#AEEBEA" />
          <path d="M 0 709 H 960 M 0 760 H 960" stroke="#AEEBEA" strokeWidth="7" fill="none" />
          <path d="M 0 868 H 960 M 0 1030 H 960" stroke="#FFFFFF" strokeWidth="3" />
          <path d="M 140 160 H 820" stroke="#00DFED" strokeWidth="9" />
          <ellipse cx="480" cy="942" rx="165" ry="28" fill="#577594" opacity={0.28} />
        </svg>

        {/* Lewis als Assistant hinter dem Schreibtisch */}
        <div style={{ position: "absolute", left: 292, top: 205 }}>
          <Lewis
            rolle="assistant"
            pose={{
              ...lewisMimik.neutral,
              blickX: -0.35,
              armLinksSchulter: -14,
              armLinksEllbogen: -42,
              armRechtsSchulter: -14,
              armRechtsEllbogen: -42,
            }}
            style={{ width: 376, height: 745 }}
          />
        </div>

        {/* Schreibtisch + Laptop + V-2 Box + Lampe (Vordergrund im Stil B) */}
        <svg
          width="960"
          height="1080"
          viewBox="0 0 960 1080"
          style={{ position: "absolute", inset: 0 }}
        >
          <path d="M 240 945 V 620 H 720 V 945 H 690 V 674 H 270 V 945 Z" fill="#176580" />
          <rect x="215" y="613" width="530" height="41" fill="#1296A6" />
          <path d="M 634 604 H 730 M 690 601 L 722 407 L 647 349" fill="none" stroke="#0B1020" strokeWidth="16" />
          <path d="M 562 414 L 616 337 L 666 350 L 670 414 Z" fill="#176580" />
          <rect x="570" y="411" width="93" height="9" fill="#FFF3AC" />
          <path d="M 273 505 H 461 L 483 601 H 507 V 613 H 294 Z" fill="#0B1020" />
          <path d="M 357 553 H 393" stroke="#00DFED" strokeWidth="8" />
          <rect x="528" y="547" width="126" height="65" rx="7" fill="#0B1020" />
          <circle cx="628" cy="577" r="9" fill="#00DFED" />
          <text x="540" y="590" fontSize="33" fontWeight="bold" fill="#FFFFFF">
            V-2
          </text>
          <text x="480" y="74" fontSize="28" fontWeight="bold" fill="#176580" textAnchor="middle">
            Szene 1 · Labor (Assistant)
          </text>
        </svg>
      </div>

      {/* Rechte Hälfte: Park am Spätnachmittag (Szene 3, warmes Goldlicht) */}
      <div style={{ position: "relative", width: 960, height: 1080, overflow: "hidden" }}>
        <svg width="960" height="1080" viewBox="0 0 960 1080">
          <rect x="0" y="0" width="960" height="710" fill="#F8D89B" />
          <circle cx="760" cy="240" r="110" fill="#FFF1C2" />
          <rect x="0" y="650" width="960" height="430" fill="#D49A52" />
          <polygon points="0,780 960,740 960,1080 0,1080" fill="#B87E46" />
          {/* Stil-B Parkbaum im Hintergrund */}
          <rect x="115" y="340" width="46" height="360" fill="#634532" />
          <circle cx="138" cy="290" r="120" fill="#4F6B46" />
          <circle cx="210" cy="340" r="85" fill="#688450" />
          <ellipse cx="480" cy="952" rx="155" ry="26" fill="#6E4728" opacity={0.32} />
          <text x="480" y="74" fontSize="28" fontWeight="bold" fill="#5D3A1F" textAnchor="middle">
            Szene 3 · Park (Felix)
          </text>
        </svg>

        <div style={{ position: "absolute", left: 292, top: 205 }}>
          <Lewis
            rolle="felix"
            mitTasche
            pose={{
              ...lewisMimik.staunen,
              kopfNeigung: -2,
              armLinksSchulter: 24,
              armLinksEllbogen: -38,
              armRechtsSchulter: 14,
              armRechtsEllbogen: -6,
            }}
            style={{ width: 376, height: 745 }}
          />
        </div>
      </div>
    </AbsoluteFill>
  );
};

/**
 * Kurze Animations-Demo (90 Frames / 3 Sek. @ 30fps) für Lewis:
 * Testet Blinzeln, Blick, Lippensynchronisation, Mimikwechsel und Armbewegung
 * für beide Rollen über useCurrentFrame() + interpolate().
 */
export const LewisAnimation: React.FC = () => {
  const frame = useCurrentFrame();

  // Natürliches Blinzeln um Frame 26–32 und 72–78
  const blink1 = interpolate(frame, [24, 27, 30, 33], [1, 0, 0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const blink2 = interpolate(frame, [70, 73, 76, 79], [1, 0, 0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const augenOffen = Math.min(blink1, blink2);

  // Lippensynchronisation (Sprachbewegung)
  const mundOffen = interpolate(
    frame,
    [0, 10, 16, 22, 30, 38, 45, 52, 60, 70, 80, 89],
    [0, 0.72, 0.2, 0.58, 0.1, 0.75, 0.35, 0.05, 0.55, 0.25, 0.08, 0],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );
  const mundBreite = interpolate(
    frame,
    [0, 10, 22, 38, 45, 60, 89],
    [1, 0.96, 0.62, 1.0, 1.24, 0.7, 1],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );

  // Armbewegungen & Atmen
  const armWave = interpolate(frame, [0, 25, 50, 75, 89], [14, 48, 22, 42, 14], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const ellbogen = interpolate(frame, [0, 25, 50, 75, 89], [-20, -68, -32, -62, -20], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const kopfNeigung = interpolate(frame, [0, 30, 60, 89], [0, -4, 3, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const atem = interpolate(frame, [0, 45, 89], [0, 1, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <AbsoluteFill
      style={{
        background: "#F7F6DF",
        display: "flex",
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "space-around",
        padding: "40px 100px",
        fontFamily: SCHRIFT,
      }}
    >
      <Lewis
        rolle="assistant"
        pose={{
          augenOffen,
          mundOffen,
          mundBreite,
          mundKurve: 0.35,
          brauenHoehe: 0.2,
          kopfNeigung,
          atem,
          armLinksSchulter: 8,
          armLinksEllbogen: -10,
          armRechtsSchulter: armWave,
          armRechtsEllbogen: ellbogen,
        }}
        style={{ width: 420, height: 950 }}
      />
      <Lewis
        rolle="felix"
        mitTasche
        pose={{
          augenOffen,
          mundOffen: mundOffen * 0.7,
          mundBreite,
          mundKurve: -0.35,
          brauenHoehe: -0.35,
          brauenWinkel: -0.5,
          kopfNeigung: -kopfNeigung,
          atem,
          armLinksSchulter: armWave * 0.65,
          armLinksEllbogen: ellbogen * 0.5,
          armRechtsSchulter: 10 + armWave * 0.25,
          armRechtsEllbogen: -10,
        }}
        style={{ width: 420, height: 950 }}
      />
    </AbsoluteFill>
  );
};
