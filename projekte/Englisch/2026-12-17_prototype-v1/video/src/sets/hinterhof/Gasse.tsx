// Hinterhof-Architektur für Szene 2 („The Rejection“) in Stil B (Flächengrafik).
// Kalt, ausgeliefert, entsättigtes Graublau, flaches Tageslicht.
// Keine Konturen, keine Verläufe, keine Texturen – nur einfarbige Flächen mit klaren Kanten.

export const gasse = {
  wand: "#6c7989",
  wandHell: "#7a8899",
  wandTief: "#596676",
  wandMitte: "#637080",
  sockel: "#4c5868",
  sockelKante: "#808e9e",
  metall: "#333f4e",
  metallHell: "#4a596b",
  metallKante: "#5c6d80",
  metallTief: "#212a36",
  innen: "#b8d3d8",
  innenWand: "#98bac3",
  innenBoden: "#7496a2",
  innenLicht: "#d8ecee",
  asphalt: "#3f4a59",
  asphaltTief: "#323b49",
  bordstein: "#566374",
  bordsteinHell: "#6d7b8c",
  spiegelung: "#5e7084",
  spiegelungHell: "#798da2",
  spiegelungTuer: "#89aeb7",
  tonneA: "#2d3b46",
  tonneAHell: "#3d4e5b",
  tonneATief: "#1f2932",
  tonneB: "#434f5e",
  tonneBHell: "#556475",
  tonneBTief: "#2d3642",
  schatten: "#222b37",
};

export type GasseFarben = typeof gasse;

// Einzelne angedeutete Ziegelgruppen (Stil B: keine vollflächige Textur)
const ZIEGEL: { x: number; y: number; w: number; h: number; ton: "hell" | "tief" }[] = [
  // Links oben
  { x: 34, y: 158, w: 62, h: 20, ton: "tief" },
  { x: 102, y: 158, w: 58, h: 20, ton: "hell" },
  { x: 64, y: 184, w: 64, h: 20, ton: "tief" },
  // Links mittig
  { x: 208, y: 312, w: 60, h: 20, ton: "tief" },
  { x: 274, y: 312, w: 62, h: 20, ton: "tief" },
  { x: 240, y: 338, w: 62, h: 20, ton: "hell" },
  { x: 308, y: 338, w: 54, h: 20, ton: "tief" },
  // Links unten über dem Sockel
  { x: 48, y: 556, w: 60, h: 20, ton: "tief" },
  { x: 114, y: 556, w: 62, h: 20, ton: "hell" },
  { x: 82, y: 582, w: 58, h: 20, ton: "tief" },
  // Mitte rechts neben der Tür
  { x: 890, y: 214, w: 62, h: 20, ton: "hell" },
  { x: 958, y: 214, w: 58, h: 20, ton: "tief" },
  { x: 922, y: 240, w: 64, h: 20, ton: "tief" },
  // Mitte rechts tiefer
  { x: 1044, y: 454, w: 60, h: 20, ton: "tief" },
  { x: 1110, y: 454, w: 62, h: 20, ton: "hell" },
  { x: 1076, y: 480, w: 62, h: 20, ton: "tief" },
  // Rechts oben über den Tonnen
  { x: 1410, y: 188, w: 62, h: 20, ton: "tief" },
  { x: 1478, y: 188, w: 56, h: 20, ton: "hell" },
  { x: 1442, y: 214, w: 64, h: 20, ton: "tief" },
  { x: 1690, y: 296, w: 60, h: 20, ton: "tief" },
  { x: 1756, y: 296, w: 58, h: 20, ton: "hell" },
  { x: 1724, y: 322, w: 60, h: 20, ton: "tief" },
];

/** Türrahmen-Hintergrund + Innenraum (Labor-Flur), liegt hinter den Figuren in der Tür */
export function TuerOeffnung({
  p,
  offen,
}: {
  p: GasseFarben;
  offen: number;
}) {
  const o = Math.max(0, Math.min(1, offen));
  return (
    <g>
      {/* Schmaler Regenschutz über der Metalltür */}
      <path d="M412 104H840L828 124H424Z" fill={p.metall} />
      <path d="M424 124H828L820 132H432Z" fill={p.metallTief} />
      {/* Ausgeschaltete Außenlampe über dem Rahmen */}
      <rect x="600" y="64" width="54" height="24" rx="6" fill={p.metall} />
      <rect x="608" y="70" width="38" height="12" rx="4" fill={p.wandHell} />
      <rect x="623" y="88" width="8" height="16" fill={p.metallTief} />

      {/* Massiver Stahlrahmen */}
      <rect x="432" y="126" width="388" height="626" fill={p.metall} />
      <path d="M432 126H820V146H452V752H432Z" fill={p.metallTief} />

      {/* Innenraum hinter der Tür (steriler Labor-Flur aus Szene 1, sichtbar ab offen > 0) */}
      {o > 0.01 && (
        <g>
          <rect x="452" y="146" width="348" height="606" fill={p.innen} />
          {/* Linke Innenwand-Perspektive */}
          <path d="M452 146L514 198V698L452 752Z" fill={p.innenWand} />
          {/* Deckenstreifen / Neonleiste im Flur */}
          <path d="M452 146H800L744 198H514Z" fill={p.innenLicht} />
          <rect x="556" y="164" width="142" height="10" fill="#eef8f9" />
          {/* Innenboden */}
          <path d="M452 752L514 698H800V752Z" fill={p.innenBoden} />
          {/* Türsturz-Schatten innen */}
          <rect x="452" y="146" width="348" height="18" fill={p.metallTief} opacity="0.24" />
        </g>
      )}
    </g>
  );
}

/**
 * Beweglicher Metall-Türflügel (Scharnier links bei x = 452).
 * offen = 0: vollständig geschlossen über x = 452..800.
 * offen = 0..0.5: schwingt nach vorne auf den Betrachter zu.
 * offen = 0.5..1: schwingt nach links gegen die Ziegelwand (x < 452), Panikstange sichtbar.
 */
export function TuerFluegel({
  p,
  offen,
}: {
  p: GasseFarben;
  offen: number;
}) {
  const o = Math.max(0, Math.min(1, offen));
  const winkel = o * Math.PI * 0.88; // 0° bis ~158° gegen die Wand
  const cos = Math.cos(winkel);
  const sin = Math.sin(winkel);
  const breite = 348;
  const xScharnier = 452;
  const xAussen = xScharnier + breite * cos;
  // Perspektivische Vergrößerung der freien Türkante beim Ausschwingen nach vorne
  const yObenAussen = 146 - sin * 28;
  const yUntenAussen = 752 + sin * 34;
  const dicke = Math.max(8, Math.abs(sin) * 22);

  if (cos >= 0) {
    // Geschlossen oder halb geöffnet (Außenseite sichtbar)
    const w = Math.max(1, xAussen - xScharnier);
    const kanteX = xAussen;
    return (
      <g>
        {/* Schatten unter/neben der Tür */}
        {o > 0.03 && (
          <path
            d={`M${xScharnier} 752L${xAussen} ${yUntenAussen}L${xAussen} ${yUntenAussen + 18}L${xScharnier} 768Z`}
            fill={p.schatten}
            opacity="0.38"
          />
        )}
        {/* Stirnkante der Metalltür */}
        {o > 0.03 && (
          <path
            d={`M${kanteX} ${yObenAussen}L${kanteX + dicke} ${yObenAussen + 2}V${yUntenAussen - 2}L${kanteX} ${yUntenAussen}Z`}
            fill={p.metallTief}
          />
        )}
        {/* Türblatt-Außenseite */}
        <path
          d={`M${xScharnier} 146L${xAussen} ${yObenAussen}V${yUntenAussen}L${xScharnier} 752Z`}
          fill={p.metallHell}
        />
        {/* Oberes und unteres eingelassenes Stahlfeld */}
        {w > 46 && (
          <>
            <path
              d={`M${xScharnier + w * 0.1} ${146 + (yObenAussen - 146) * 0.1 + 36}
                  L${xScharnier + w * 0.9} ${146 + (yObenAussen - 146) * 0.9 + 36}
                  V${146 + (yObenAussen - 146) * 0.9 + 250}
                  L${xScharnier + w * 0.1} ${146 + (yObenAussen - 146) * 0.1 + 250}Z`}
              fill={p.metall}
            />
            <path
              d={`M${xScharnier + w * 0.1} ${752 + (yUntenAussen - 752) * 0.1 - 244}
                  L${xScharnier + w * 0.9} ${752 + (yUntenAussen - 752) * 0.9 - 244}
                  V${752 + (yUntenAussen - 752) * 0.9 - 78}
                  L${xScharnier + w * 0.1} ${752 + (yUntenAussen - 752) * 0.1 - 78}Z`}
              fill={p.metall}
            />
            {/* Metall-Trittschutz unten */}
            <path
              d={`M${xScharnier} 696L${xAussen} ${yUntenAussen - 56}V${yUntenAussen}L${xScharnier} 752Z`}
              fill={p.metallTief}
              opacity="0.55"
            />
            {/* Türklinke & Schloss rechts */}
            <rect
              x={xScharnier + w * 0.84}
              y={454 + (yObenAussen - 146) * 0.84}
              width={Math.max(8, w * 0.075)}
              height="68"
              rx="3"
              fill={p.metallTief}
            />
            <rect
              x={xScharnier + w * 0.77}
              y={476 + (yObenAussen - 146) * 0.84}
              width={Math.max(12, w * 0.12)}
              height="12"
              rx="4"
              fill={p.sockelKante}
            />
          </>
        )}
        {/* Scharniere links */}
        <rect x="444" y="232" width="12" height="36" rx="2" fill={p.metallTief} />
        <rect x="444" y="616" width="12" height="36" rx="2" fill={p.metallTief} />
      </g>
    );
  }

  // Über 90° geöffnet: Türblatt liegt links neben dem Rahmen gegen die Ziegelwand (Innenseite mit Panikstange)
  const w = Math.max(1, xScharnier - xAussen);
  return (
    <g>
      {/* Schlagschatten des offenen Türblatts auf der linken Ziegelwand */}
      <path
        d={`M${xAussen - 18} ${yObenAussen + 14}L${xScharnier} 152V758L${xAussen - 18} ${yUntenAussen + 12}Z`}
        fill={p.schatten}
        opacity="0.34"
      />
      {/* Innenseite des Türblatts */}
      <path
        d={`M${xScharnier} 146L${xAussen} ${yObenAussen}V${yUntenAussen}L${xScharnier} 752Z`}
        fill={p.metall}
      />
      {/* Stirnkante außen */}
      <path
        d={`M${xAussen - dicke} ${yObenAussen + 2}L${xAussen} ${yObenAussen}V${yUntenAussen}L${xAussen - dicke} ${yUntenAussen - 2}Z`}
        fill={p.metallKante}
      />
      {/* Hellere Innenfläche & Panikstange */}
      {w > 50 && (
        <>
          <path
            d={`M${xScharnier - w * 0.08} ${146 + (yObenAussen - 146) * 0.08 + 24}
                L${xScharnier - w * 0.92} ${146 + (yObenAussen - 146) * 0.92 + 24}
                V${752 + (yUntenAussen - 752) * 0.92 - 24}
                L${xScharnier - w * 0.08} ${752 + (yUntenAussen - 752) * 0.08 - 24}Z`}
            fill={p.metallHell}
          />
          {/* Panik-Druckstange quer über die Innenseite */}
          <path
            d={`M${xScharnier - w * 0.14} ${456 + (yObenAussen - 146) * 0.14}
                L${xScharnier - w * 0.86} ${456 + (yObenAussen - 146) * 0.86}
                V${476 + (yObenAussen - 146) * 0.86}
                L${xScharnier - w * 0.14} ${476 + (yObenAussen - 146) * 0.14}Z`}
            fill={p.sockelKante}
          />
        </>
      )}
      {/* Scharniere links */}
      <rect x="444" y="232" width="12" height="36" rx="2" fill={p.metallTief} />
      <rect x="444" y="616" width="12" height="36" rx="2" fill={p.metallTief} />
    </g>
  );
}

/** Müllcontainer und Mülltonne rechts an der Hinterhofwand */
export function Muelltonnen({ p }: { p: GasseFarben }) {
  return (
    <g>
      {/* Bodenschatten unter beiden Tonnen */}
      <path d="M1262 778H1894L1874 806H1244Z" fill={p.schatten} opacity="0.52" />

      {/* Dunkler Müllsack links neben dem Container */}
      <path
        d="M1274 776Q1262 728 1286 694Q1302 678 1318 686Q1342 696 1354 740L1358 776Z"
        fill={p.metallTief}
      />
      <path
        d="M1288 706Q1304 696 1320 714Q1308 730 1292 724Z"
        fill={p.metall}
      />
      <path d="M1302 674L1318 666L1324 684L1306 688Z" fill={p.metallTief} />

      {/* Großer Müllcontainer (links der beiden Tonnen) */}
      <g>
        {/* Rollen */}
        <circle cx="1394" cy="774" r="16" fill={p.tonneATief} />
        <circle cx="1632" cy="774" r="16" fill={p.tonneATief} />
        {/* Körper */}
        <path d="M1344 508H1684L1668 764H1360Z" fill={p.tonneA} />
        {/* Helle Seitenfläche links */}
        <path d="M1344 508H1392L1402 764H1360Z" fill={p.tonneAHell} />
        {/* Verstärkungsrippen */}
        {[1442, 1510, 1578].map((x) => (
          <rect key={x} x={x} y="538" width="18" height="196" rx="4" fill={p.tonneATief} />
        ))}
        {/* Seitliche Aufnahmegriffe */}
        <rect x="1328" y="564" width="20" height="44" rx="4" fill={p.tonneATief} />
        <rect x="1678" y="564" width="20" height="44" rx="4" fill={p.tonneATief} />
        {/* Schräger geschlossener Deckel */}
        <path d="M1334 484L1356 462H1674L1694 484V514H1334Z" fill={p.tonneAHell} />
        <path d="M1334 500H1694V514H1334Z" fill={p.tonneATief} />
      </g>

      {/* Kleinere Rolltonne rechts */}
      <g>
        <circle cx="1748" cy="778" r="15" fill={p.tonneBTief} />
        <circle cx="1844" cy="778" r="15" fill={p.tonneBTief} />
        <path d="M1720 538H1874L1860 768H1734Z" fill={p.tonneB} />
        <path d="M1720 538H1760L1768 768H1734Z" fill={p.tonneBHell} />
        <rect x="1786" y="568" width="14" height="172" rx="3" fill={p.tonneBTief} />
        <rect x="1826" y="568" width="14" height="172" rx="3" fill={p.tonneBTief} />
        {/* Deckel */}
        <path d="M1710 520L1728 504H1868L1884 520V544H1710Z" fill={p.tonneBHell} />
        <path d="M1710 532H1884V544H1710Z" fill={p.tonneBTief} />
      </g>
    </g>
  );
}

/** Hintergrund-Architektur des Hinterhofs (Wand, Boden, Spiegelungen, Türöffnung, Tonnen) */
export function GasseHintergrund({
  p,
  offen,
}: {
  p: GasseFarben;
  offen: number;
}) {
  const o = Math.max(0, Math.min(1, offen));
  return (
    <>
      {/* Ziegelwand (Grundfläche mit Übermaß für Kameraschwenks & Handkamera) */}
      <rect x="-480" y="-240" width="2880" height="992" fill={p.wand} />

      {/* Oberes schmales Betongesims für architektonischen Abschluss */}
      <rect x="-480" y="-240" width="2880" height="284" fill={p.wandTief} />
      <rect x="-480" y="44" width="2880" height="10" fill={p.sockel} />

      {/* Subtile Gebäude-Wandabschnitte (flache Tiefenabstufung) */}
      <rect x="-480" y="54" width="868" height="698" fill={p.wandMitte} />
      <rect x="1312" y="54" width="1088" height="698" fill={p.wandMitte} />

      {/* Wenige angedeutete Ziegel (Stil B: keine vollflächige Textur) */}
      {ZIEGEL.map((z, i) => (
        <rect
          key={i}
          x={z.x}
          y={z.y}
          width={z.w}
          height={z.h}
          rx="2"
          fill={z.ton === "hell" ? p.wandHell : p.wandTief}
        />
      ))}

      {/* Betonsockel unten an der Wand */}
      <rect x="-480" y="666" width="2880" height="86" fill={p.sockel} />
      <rect x="-480" y="662" width="2880" height="7" fill={p.sockelKante} />

      {/* Regenfallrohr links */}
      <rect x="148" y="-240" width="26" height="992" fill={p.metall} />
      <rect x="148" y="-240" width="9" height="992" fill={p.metallHell} />
      <rect x="174" y="-240" width="8" height="992" fill={p.schatten} opacity="0.28" />
      {[140, 370, 600].map((y) => (
        <rect key={y} x="142" y={y} width="38" height="12" rx="2" fill={p.metallTief} />
      ))}

      {/* Kleiner Verteilerkasten + Leitung rechts neben der Tür */}
      <rect x="1008" y="344" width="82" height="112" rx="4" fill={p.metall} />
      <rect x="1016" y="352" width="66" height="96" rx="2" fill={p.metallHell} />
      <rect x="1066" y="392" width="8" height="18" rx="2" fill={p.metallTief} />
      <rect x="1044" y="456" width="10" height="296" fill={p.metallTief} />

      {/* Hohes schmales Lüftungsgitter rechts oben */}
      <rect x="1464" y="294" width="166" height="78" rx="4" fill={p.metall} />
      {[308, 324, 340, 356].map((y) => (
        <rect key={y} x="1478" y={y} width="138" height="7" rx="2" fill={p.metallTief} />
      ))}

      {/* Metalltür-Rahmen & Labor-Innenraum */}
      <TuerOeffnung p={p} offen={o} />

      {/* Bordstein / schmale Kante vor der Wand */}
      <rect x="-480" y="752" width="2880" height="24" fill={p.bordstein} />
      <rect x="-480" y="752" width="2880" height="5" fill={p.bordsteinHell} />
      {/* Schwelle direkt unter der Metalltür */}
      <path d="M424 752H828L838 776H414Z" fill={p.sockelKante} />
      <rect x="414" y="772" width="424" height="6" fill={p.metallTief} />

      {/* Nasser Asphalt */}
      <rect x="-480" y="776" width="2880" height="544" fill={p.asphalt} />
      {/* Dunklerer Vordergrundstreifen für Tiefe */}
      <rect x="-480" y="972" width="2880" height="348" fill={p.asphaltTief} />
      {/* Flache Regenrinne / Asphaltfuge entlang des Bordsteins */}
      <rect x="-480" y="776" width="2880" height="8" fill={p.schatten} opacity="0.52" />

      {/* Wenige flache Pfützen / Spiegelungen auf dem nassen Asphalt */}
      {/* Große Pfütze vor der Tür */}
      <path
        d="M362 858Q485 832 652 842Q815 850 886 882Q836 916 644 912Q450 908 362 858Z"
        fill={p.spiegelung}
      />
      <path
        d="M446 862Q615 848 790 874Q706 894 532 886Z"
        fill={p.spiegelungHell}
        opacity="0.7"
      />
      {/* Flache Türlicht-Spiegelung auf dem nassen Asphalt bei geöffneter Tür */}
      {o > 0.12 && (
        <path
          d="M460 854Q625 840 788 864Q760 906 620 908Q488 906 460 854Z"
          fill={p.spiegelungTuer}
          opacity={o * 0.58}
        />
      )}

      {/* Zweite flache Pfütze rechts vorne */}
      <path
        d="M1118 906Q1284 888 1476 902Q1606 912 1648 942Q1560 968 1368 962Q1188 958 1118 906Z"
        fill={p.spiegelung}
      />
      <path
        d="M1214 916Q1378 906 1546 930Q1434 944 1266 936Z"
        fill={p.spiegelungHell}
        opacity="0.6"
      />

      {/* Kleine Pfütze links vorne */}
      <path
        d="M52 964Q164 948 286 968Q240 996 132 992Q66 990 52 964Z"
        fill={p.spiegelung}
        opacity="0.82"
      />

      {/* Mülltonnen rechts */}
      <Muelltonnen p={p} />
    </>
  );
}
