import React from "react";
import { AbsoluteFill, Composition, Folder, Still, interpolate, useCurrentFrame } from "remotion";
import {
  Ben,
  BenKopf,
  benFarbenTag,
  benMimik,
  benMundformen,
  blazerReversGesteArme,
  type BenMimikName,
  type BenPose,
} from "../figuren/Ben";
import { blazerFarbenTag } from "../figuren/Blazer";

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

const ausdruecke: {
  name: BenMimikName;
  titel: string;
  untertitel?: string;
  outfit: "blazer" | "hemd";
}[] = [
  { name: "neutral", titel: "neutral", outfit: "blazer" },
  { name: "selbstbewusst", titel: "selbstbewusst", untertitel: "Szene 1", outfit: "blazer" },
  { name: "arrogant", titel: "arrogant", untertitel: "Szene 1/4", outfit: "blazer" },
  { name: "genervt", titel: "genervt", untertitel: "Szene 1", outfit: "blazer" },
  { name: "erschrocken", titel: "erschrocken", untertitel: "Szene 4", outfit: "hemd" },
  { name: "panisch", titel: "panisch", untertitel: "Szene 4", outfit: "hemd" },
];

const lipSyncReihe: { titel: string; pose: BenPose }[] = [
  { titel: "zu (M/B/P)", pose: benMundformen.zu },
  { titel: "„A“", pose: benMundformen.A },
  { titel: "„E“", pose: benMundformen.E },
  { titel: "„O“", pose: benMundformen.O },
  { titel: "„U“", pose: benMundformen.U },
  { titel: "Blinzeln", pose: { ...benMimik.neutral, augenOffen: 0 } },
];

/**
 * Figurenblatt für Ben / Victor (1920×1080) im verbindlichen Stil B (Flächengrafik).
 * Zeigt beide Outfits (mit wiederverwendbarem dunklem Blazer & ohne Blazer für Szene 4),
 * große Kopfansicht, 6 Ausdrücke (neutral, selbstbewusst, arrogant, genervt, erschrocken, panisch),
 * Mundformen für Lippensynchronisation und Blinzeln.
 */
export const FigurenblattBen: React.FC = () => {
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
            BEN
          </div>
          <div style={{ fontSize: 22, fontWeight: 700, color: "#176580" }}>
            Victor (Start-up-Gründer) · Stil B (Flächengrafik)
          </div>
        </div>
        <div style={{ fontSize: 18, fontWeight: 700, color: "#4D697A" }}>
          PROTOTYPE V-1 · Figurenblatt
        </div>
      </div>

      {/* Hauptbereich */}
      <div style={{ display: "flex", gap: 24, alignItems: "flex-start" }}>
        {/* 1. Ganzkörper: Victor mit wiederverwendbarem dunklem Blazer */}
        <Karte
          titel="Victor · Blazer"
          untertitel="Szene 1, 2 & 4"
          breite={335}
          hoehe={920}
          hintergrund="#F7F6DF"
        >
          <Ben
            outfit="blazer"
            pose={{
              ...benMimik.selbstbewusst,
              armLinksSchulter: 10,
              armLinksEllbogen: -12,
              armRechtsSchulter: 24,
              armRechtsEllbogen: -134,
            }}
            style={{ width: 365, height: 870 }}
          />
        </Karte>

        {/* 2. Ganzkörper: Victor ohne Blazer (Szene 4, ab Shot 4.33) */}
        <Karte
          titel="Victor · Hemd"
          untertitel="Szene 4 ohne Blazer"
          breite={330}
          hoehe={920}
          hintergrund="#EEF3F6"
        >
          <Ben
            outfit="hemd"
            pose={{
              ...benMimik.erschrocken,
              kopfDrehung: -0.15,
              armLinksSchulter: 12,
              armLinksEllbogen: -26,
              armRechtsSchulter: 14,
              armRechtsEllbogen: -30,
            }}
            style={{ width: 365, height: 870 }}
          />
        </Karte>

        {/* 3. Große Kopfansicht + 6 Ausdrücke + Lippensynchronisation */}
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
              untertitel="selbstbewusst"
              breite={420}
              hoehe={672}
              hintergrund="#54D4D1"
            >
              <Ben
                outfit="blazer"
                ausschnitt="kopf"
                pose={benMimik.selbstbewusst}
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
                  <Ben
                    outfit={e.outfit}
                    ausschnitt="kopf"
                    pose={benMimik[e.name]}
                    style={{ width: 222, height: 262, marginTop: 22 }}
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
                <Ben
                  outfit="blazer"
                  ausschnitt="kopf"
                  pose={item.pose}
                  style={{ width: 176, height: 202, marginTop: 18 }}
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
 * zum 1:1-Abgleich mit den Fotos von Ben und mit V-1.
 */
export const KopfBen: React.FC = () => {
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
        { x: 490, pose: benMimik.neutral, label: "Neutral" },
        { x: 1430, pose: benMimik.arrogant, label: "Arrogant" },
      ].map((item) => (
        <g key={item.label} transform={`translate(${item.x} 520) scale(2.82)`}>
          {/* Blazer-Schultern, Hemd-V & Revers im Stil-B-Kopf-Format */}
          <path
            fill={blazerFarbenTag.stoff}
            d="M -172 214 L -146 150 Q -142 138 -114 132 L -42 114 H 42 L 114 132 Q 142 138 146 150 L 172 214 Z"
          />
          <polygon points="-44,114 44,114 0,214" fill="#FAF7EE" />
          <polygon points="-42,114 -68,126 -54,174 -2,214" fill={blazerFarbenTag.revers} />
          <polygon points="42,114 68,126 54,174 2,214" fill={blazerFarbenTag.reversSchatten} />
          <polygon points="-42,114 -10,148 -28,162 -52,130" fill="#FFFFFF" />
          <polygon points="42,114 10,148 28,162 52,130" fill="#FFFFFF" />
          {/* Kräftiger Hals */}
          <path
            fill={benFarbenTag.haut}
            d="M -35 46 L -43 116 Q 0 146 43 116 L 35 46 Z"
          />
          <polygon
            fill={benFarbenTag.hautSchatten}
            points="-36,58 36,58 39,92 -8,118 -39,92"
          />
          <BenKopf pose={item.pose} />
        </g>
      ))}
    </svg>
  );
};

/**
 * Labortotalen- & Szenen-Check für Ben / Victor:
 * Links: Szene 1 Labor am Tag (Victor im dunklen Blazer, glättet Revers wie in Shot 1.01).
 * Rechts: Szene 4 Labor bei Nacht (Victor ohne Blazer im Hemd, panisch im Lampen-/Laptop-Licht).
 */
export const BenSzenenTest: React.FC = () => {
  return (
    <AbsoluteFill style={{ flexDirection: "row", fontFamily: SCHRIFT }}>
      {/* Linke Hälfte: Labor am Tag (Stil-B-Labor.png Palette) */}
      <div style={{ position: "relative", width: 960, height: 1080, overflow: "hidden" }}>
        <svg width="960" height="1080" viewBox="0 0 960 1080">
          <rect x="0" y="0" width="960" height="743" fill="#F7F6DF" />
          <rect x="0" y="743" width="960" height="337" fill="#AEEBEA" />
          <path d="M 0 709 H 960 M 0 760 H 960" stroke="#AEEBEA" strokeWidth="7" fill="none" />
          <path d="M 0 868 H 960 M 0 1030 H 960" stroke="#FFFFFF" strokeWidth="3" />
          <path d="M 140 160 H 820" stroke="#00DFED" strokeWidth="9" />
          {/* Stuhl-Silhouette links im Hintergrund */}
          <rect x="75" y="340" width="230" height="380" rx="48" fill="#176580" />
          <rect x="96" y="362" width="188" height="290" rx="30" fill="#0B1020" />
          <rect x="65" y="688" width="250" height="48" rx="14" fill="#0B1020" />
          <path d="M 168 730 H 212 V 892 L 310 914 V 930 H 70 V 914 L 168 892 Z" fill="#176580" />
          <ellipse cx="560" cy="942" rx="165" ry="28" fill="#577594" opacity={0.28} />
          <text x="480" y="74" fontSize="28" fontWeight="bold" fill="#176580" textAnchor="middle">
            Szene 1 · Labor am Tag (Victor mit Blazer)
          </text>
        </svg>

        <div style={{ position: "absolute", left: 372, top: 202 }}>
          <Ben
            outfit="blazer"
            pose={{
              ...benMimik.arrogant,
              ...blazerReversGesteArme,
            }}
            style={{ width: 376, height: 745 }}
          />
        </div>
      </div>

      {/* Rechte Hälfte: Labor bei Nacht (Szene 4, Stil-B-Nacht.png Palette, ohne Blazer) */}
      <div style={{ position: "relative", width: 960, height: 1080, overflow: "hidden" }}>
        <svg width="960" height="1080" viewBox="0 0 960 1080">
          <rect x="0" y="0" width="960" height="1080" fill="#101B38" />
          {/* Schreibtischlampe + Lichtkegel (sauber versetzt, ohne den Kopf zu überlappen) */}
          <path
            d="M 905 960 L 928 450 L 730 140 L 660 202"
            fill="none"
            stroke="#344153"
            strokeWidth="26"
          />
          <path fill="#5C3940" opacity={0.72} d="M 552 248 L 170 1080 H 860 L 745 314 Z" />
          <g transform="translate(645 276) rotate(18)">
            <path fill="#19243A" d="M -112 0 L -60 -92 H 60 L 112 0 Z" />
            <ellipse rx="112" ry="15" fill="#FFDA88" />
          </g>
          <ellipse cx="480" cy="952" rx="165" ry="26" fill="#070F22" opacity={0.65} />
          <text x="480" y="74" fontSize="28" fontWeight="bold" fill="#60EFD9" textAnchor="middle">
            Szene 4 · Labor bei Nacht (ohne Blazer)
          </text>
        </svg>

        <div style={{ position: "absolute", left: 292, top: 202 }}>
          <Ben
            outfit="hemd"
            nacht
            pose={{
              ...benMimik.panisch,
              kopfNeigung: -3,
              armLinksSchulter: 24,
              armLinksEllbogen: -52,
              armRechtsSchulter: 22,
              armRechtsEllbogen: -48,
            }}
            style={{ width: 376, height: 745 }}
          />
        </div>

        {/* Laptop-Kante + V-2 Box im Vordergrund */}
        <svg
          width="960"
          height="1080"
          viewBox="0 0 960 1080"
          style={{ position: "absolute", inset: 0 }}
        >
          <path fill="#0C1B2D" d="M -10 890 L 235 935 L 285 1090 H -10 Z" />
          <path d="M -10 890 L 235 935 L 285 1090" stroke="#59FFEC" strokeWidth="7" fill="none" />
          <rect x="680" y="920" width="235" height="125" rx="8" fill="#080E1E" />
          <circle cx="732" cy="982" r="18" fill="#33FBEA" />
          <circle cx="732" cy="982" r="9" fill="#EDFFF8" />
          <text x="780" y="1002" fill="#96B9C9" fontSize="54" fontWeight="bold">
            V-2
          </text>
        </svg>
      </div>
    </AbsoluteFill>
  );
};

/**
 * Kurze Animations-Demo (90 Frames / 3 Sek. @ 30fps) für Ben / Victor:
 * Testet Blinzeln, Blick, Lippensynchronisation, Mimikwechsel, Atmen und das
 * Revers-Glätten (wiederverwendbare Blazer-Geste) über useCurrentFrame() + interpolate().
 */
export const BenAnimation: React.FC = () => {
  const frame = useCurrentFrame();

  // Natürliches Blinzeln um Frame 24–33 und 68–77
  const blink1 = interpolate(frame, [24, 27, 30, 33], [1, 0, 0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const blink2 = interpolate(frame, [68, 71, 74, 77], [1, 0, 0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  const augenOffen = Math.min(blink1, blink2);

  // Lippensynchronisation
  const mundOffen = interpolate(
    frame,
    [0, 10, 18, 26, 36, 46, 56, 66, 78, 89],
    [0, 0.7, 0.22, 0.55, 0.08, 0.78, 0.34, 0.12, 0.45, 0],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );
  const mundBreite = interpolate(
    frame,
    [0, 10, 26, 46, 56, 78, 89],
    [1, 0.96, 0.62, 1.0, 1.2, 0.74, 1],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );

  // Revers-Glätten-Geste links & nervöse Geste rechts
  const reversEllbogen = interpolate(
    frame,
    [0, 15, 28, 42, 56, 75, 89],
    [-16, -138, -118, -138, -118, -28, -16],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );
  const reversSchulter = interpolate(
    frame,
    [0, 15, 56, 75, 89],
    [10, 28, 28, 12, 10],
    { extrapolateLeft: "clamp", extrapolateRight: "clamp" }
  );
  const kopfNeigung = interpolate(frame, [0, 30, 60, 89], [0, -3.5, 2.5, 0], {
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
      <Ben
        outfit="blazer"
        pose={{
          augenOffen,
          mundOffen,
          mundBreite,
          mundKurve: 0.38,
          braueRechtsHoehe: 0.35,
          braueLinksHoehe: -0.1,
          gruebchen: true,
          kopfNeigung,
          atem,
          armLinksSchulter: reversSchulter,
          armLinksEllbogen: reversEllbogen,
          armRechtsSchulter: reversSchulter,
          armRechtsEllbogen: reversEllbogen,
        }}
        style={{ width: 420, height: 950 }}
      />
      <Ben
        outfit="hemd"
        pose={{
          augenOffen: Math.min(augenOffen * 1.2, 1.24),
          mundOffen: mundOffen * 0.65,
          mundBreite,
          mundKurve: -0.65,
          brauenHoehe: 0.85,
          brauenWinkel: 0.85,
          schweissTropfen: true,
          kopfNeigung: -kopfNeigung,
          atem,
          armLinksSchulter: 18 + atem * 8,
          armLinksEllbogen: -42,
          armRechtsSchulter: 18 + atem * 8,
          armRechtsEllbogen: -42,
        }}
        style={{ width: 420, height: 950 }}
      />
    </AbsoluteFill>
  );
};

/**
 * Fertiges Kompositions-Bündel für Ben (kann ohne Konflikt später in Root.tsx eingebunden werden).
 */
export const BenCompositions: React.FC = () => (
  <Folder name="Ben">
    <Still
      id="Figurenblatt-Ben"
      component={FigurenblattBen}
      width={1920}
      height={1080}
    />
    <Still
      id="Kopf-Ben"
      component={KopfBen}
      width={1920}
      height={1080}
    />
    <Still
      id="SzenenTest-Ben"
      component={BenSzenenTest}
      width={1920}
      height={1080}
    />
    <Composition
      id="Animation-Ben"
      component={BenAnimation}
      width={1920}
      height={1080}
      fps={30}
      durationInFrames={90}
    />
  </Folder>
);
