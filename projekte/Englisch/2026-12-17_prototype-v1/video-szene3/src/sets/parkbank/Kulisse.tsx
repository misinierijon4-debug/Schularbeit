// Kulisse, Parkbank, Vorderbaum und Requisiten für Szene 3 (Stil B – Flächengrafik).
// Keine Konturen, keine Verläufe, keine Texturen; Laub als wenige große Formen;
// alle Schatten fallen gemeinsam von der tiefen Sonne links nach rechts-vorn.

import { clamp01, schattenLaenge, type ParkFarben } from "./Farben";

export type RequisitOrt = {
  x: number;
  y: number;
  winkel?: number;
  k?: number;
};

/** Abgegriffenes Taschenbuch „Paradise Lost“ (für Bank, Schoß oder Hand). */
export function Buch({
  x,
  y,
  winkel = 0,
  k = 1,
  liegend = true,
  schattenFarbe,
}: RequisitOrt & { liegend?: boolean; schattenFarbe?: string }) {
  return (
    <g transform={`translate(${x} ${y}) rotate(${winkel}) scale(${k})`}>
      {liegend ? (
        <>
          {schattenFarbe && (
            <path
              d="M-34 8L46 8L74 17H-24Z"
              fill={schattenFarbe}
              opacity="0.34"
            />
          )}
          {/* Seitenblock (Creme) */}
          <path d="M-38 -2L36 -2L44 10H-30Z" fill="#f0e4c8" />
          <path d="M36 -2L44 10H40L32 -2Z" fill="#cbb994" />
          {/* Unterer Deckel */}
          <path d="M-38 8L44 8L46 12H-36Z" fill="#682722" />
          {/* Oberer Buchdeckel (weinrot, leicht angeschrägt) */}
          <path d="M-40 -14L34 -14L42 1H-32Z" fill="#8e3b34" />
          {/* Buchrücken links */}
          <path d="M-40 -14L-32 1L-30 10L-38 -2Z" fill="#6d2a24" />
          {/* Goldene Titelzeilen & abgegriffene Ecke */}
          <path d="M-24 -10H18L20 -7H-22Z" fill="#dfc07b" />
          <path d="M-18 -5H12L13 -3H-17Z" fill="#c9a86a" />
          <path d="M27 -14L34 -14L36 -9L29 -10Z" fill="#d9c39b" />
        </>
      ) : (
        <>
          {/* Hochkant getragenes Buch (z. B. in V-1s Hand in 3.30) */}
          <rect x="-28" y="-36" width="56" height="74" rx="4" fill="#8e3b34" />
          <rect x="-28" y="-36" width="9" height="74" rx="2" fill="#6b2923" />
          <rect x="22" y="-32" width="8" height="66" fill="#f3ead2" />
          <rect x="-13" y="-22" width="28" height="5" fill="#dfc07b" />
          <rect x="-9" y="-12" width="20" height="4" fill="#c9a86a" />
          <path d="M14 -36L28 -36L28 -25L18 -27Z" fill="#d8c096" />
        </>
      )}
    </g>
  );
}

/** Abgestellte Kraftpapier-Einkaufstasche (z. B. nach 3.20 auf dem Rasen/Weg). */
export function Einkaufstasche({
  x,
  y,
  winkel = 0,
  k = 1,
  schattenFarbe,
  sonnenstand = 0.7,
  kuehlAnteil = 0,
}: RequisitOrt & {
  schattenFarbe: string;
  sonnenstand?: number;
  kuehlAnteil?: number;
}) {
  const sl = schattenLaenge(sonnenstand);
  const hell = kuehlAnteil > 0.5 ? "#9e856d" : "#dda874";
  const haupt = kuehlAnteil > 0.5 ? "#87705b" : "#c9915b";
  const seite = kuehlAnteil > 0.5 ? "#6a5848" : "#a46f3f";
  const henkel = kuehlAnteil > 0.5 ? "#57483c" : "#8a5a32";
  const streifen = kuehlAnteil > 0.5 ? "#30444a" : "#3b5249";
  return (
    <g transform={`translate(${x} ${y}) scale(${k})`}>
      {/* Schatten nach rechts-vorn */}
      <path
        d={`M-44 0L46 0L${46 + 110 * sl} ${22 * sl}L${-10 + 95 * sl} ${26 * sl}Z`}
        fill={schattenFarbe}
        opacity="0.34"
      />
      <g transform={`rotate(${winkel})`}>
        <path
          d="M-20 -108Q-18 -144 0 -144Q18 -144 20 -108H12Q10 -134 0 -134Q-10 -134 -12 -108Z"
          fill={henkel}
        />
        <polygon points="-46,-110 46,-110 52,0 -52,0" fill={haupt} />
        <polygon points="24,-110 46,-110 52,0 28,0" fill={seite} />
        <polygon points="-46,-110 46,-110 47,-96 -47,-96" fill={hell} />
        <rect x="-32" y="-66" width="48" height="10" fill={streifen} />
        <rect x="-32" y="-50" width="32" height="6" fill={seite} />
      </g>
    </g>
  );
}

/** Himmel, tiefe Sonne, Parkhorizont, Rasen, Weg rechts und Hintergrundbäume links. */
export function ParkHintergrund({
  p,
  sonnenstand,
}: {
  p: ParkFarben;
  sonnenstand: number;
}) {
  const s = clamp01(sonnenstand);
  const sl = schattenLaenge(s);
  // Tiefe Sonne links im offenen Himmelsfenster, sinkt in der Montage (0 -> 1)
  const sonneX = 605 - s * 42;
  const sonneY = 235 + s * 205;

  return (
    <g>
      {/* Flache Himmelsbänder mit seitlichem Overscan für Kameraschwenks und Wackeln */}
      <rect x="-420" y="-120" width="2760" height="755" fill={p.himmelOben} />
      <rect x="-420" y="148" width="2760" height="170" fill={p.himmelMitte} />
      <rect x="-420" y="295" width="2760" height="185" fill={p.himmelUnten} />
      <rect x="-420" y="455" width="2760" height="185" fill={p.horizont} />

      {/* Tiefe Sonne mit flachen Lichtringen */}
      <circle cx={sonneX} cy={sonneY} r={198} fill={p.sonneHauch} opacity="0.28" />
      <circle cx={sonneX} cy={sonneY} r={134} fill={p.sonneRing} opacity="0.52" />
      <circle cx={sonneX} cy={sonneY} r={76} fill={p.sonne} />

      {/* Ferne Park-Hügel und Baumkronen-Silhouetten */}
      <path
        d="M-420 530Q-120 486 0 530Q180 475 370 515Q560 478 790 520Q1040 468 1280 512Q1560 462 1780 502Q2060 468 2340 510V655H-420Z"
        fill={p.ferneHuegel}
      />
      <path
        d="M-420 582Q-160 544 0 582Q120 538 250 568Q420 518 620 572Q810 528 1020 564Q1230 512 1465 568Q1690 518 1920 554Q2140 522 2340 562V665H-420Z"
        fill={p.ferneBuesche}
      />
      {/* Einzelne große ferne Baumkronen rechts im Park (sauber bis zum Horizont y=640) */}
      <path
        d="M1485 572Q1465 485 1550 456Q1618 424 1694 456Q1764 468 1768 545L1760 640H1488Z"
        fill={p.mittelBuesche}
      />
      <path
        d="M1740 585Q1728 470 1836 436Q1940 416 2060 472Q2180 512 2340 532V640H1740Z"
        fill={p.ferneBuesche}
      />
      {/* Niedrige Parkhecke im Mittelgrund */}
      <path
        d="M-420 618Q210 582 430 610Q670 578 930 606Q1150 584 1375 612L1395 656H-420Z"
        fill={p.mittelBuesche}
      />

      {/* Parkwiese (drei klare Tiefenbänder, links bis zum Weg rechts) */}
      <rect x="-420" y="635" width="2760" height="565" fill={p.rasenFern} />
      <path d="M-420 728Q620 712 1390 732L2340 748V1200H-420Z" fill={p.rasenMitte} />
      {/* Warmer Sonnenstreifen von links über die Wiese zur Bank */}
      <path
        d={`M-420 785L${1360 + s * 60} 752L${1440 + s * 60} 875L-420 948Z`}
        fill={p.rasenLicht}
        opacity="0.32"
      />
      <path d="M-420 956Q720 944 2340 972V1200H-420Z" fill={p.rasenVorn} />

      {/* Parkweg rechts (Felix kommt über diesen Weg von rechts) */}
      {/* Wegkante / Bordstein */}
      <path
        d="M1388 635L1548 635L2340 960V1200H1262Q1365 845 1388 635Z"
        fill={p.wegRand}
      />
      {/* Hauptfläche des Kieswegs */}
      <path
        d="M1406 635L1538 635L2340 976V1200H1296Q1392 848 1406 635Z"
        fill={p.weg}
      />
      {/* Sonnenband auf dem Weg */}
      <path
        d="M1428 635L1486 635L1765 1200H1452Q1450 845 1428 635Z"
        fill={p.wegLicht}
        opacity="0.48"
      />
      {/* Flache Kiesel-/Wegstreifen für Tiefe */}
      <path
        d="M1402 742H1720L1748 758H1395ZM1372 868H2010L2045 888H1360Z"
        fill={p.wegSchatten}
        opacity="0.35"
      />

      {/* Mittlere Bäume links (stehen hinter V-1 und hinter dem Vorderbaum) */}
      {/* Lange Schatten der linken Bäume Richtung rechts-vorn */}
      <path
        d={`M55 776L145 776L${145 + 520 * sl} ${830 + 38 * sl}L${55 + 480 * sl} ${854 + 42 * sl}Z`}
        fill={p.schatten}
        opacity="0.32"
      />
      <path
        d={`M390 742L454 742L${454 + 430 * sl} ${790 + 32 * sl}L${390 + 395 * sl} ${812 + 36 * sl}Z`}
        fill={p.schatten}
        opacity="0.28"
      />

      {/* Baum links außen (Mittelgrund) */}
      <g>
        <path d="M58 784L76 340H138L154 784Z" fill={p.stamm} />
        <path d="M58 784L76 340H99L88 784Z" fill={p.stammLicht} />
        <path d="M132 340H138L154 784H136Z" fill={p.stammTief} />
        {/* Wenige große Laubformen */}
        <path
          d="M-40 412Q-20 265 110 232Q230 218 286 306Q330 375 245 432Q135 462 32 442Z"
          fill={p.laubTief}
        />
        <path
          d="M-30 368Q-10 236 125 204Q238 195 276 286Q224 374 102 388Z"
          fill={p.laubMitte}
        />
        <path
          d="M-24 316Q18 214 136 202Q206 202 246 254Q170 288 72 328Z"
          fill={p.laubHell}
        />
      </g>

      {/* Baum links-Mitte (Mittelgrund, hinter dem Versteck) */}
      <g>
        <path d="M394 748L406 378H452L464 748Z" fill={p.stamm} />
        <path d="M394 748L406 378H422L414 748Z" fill={p.stammLicht} />
        <path
          d="M276 418Q290 284 426 256Q548 242 586 340Q602 412 518 446Q405 466 276 418Z"
          fill={p.laubTief}
        />
        <path
          d="M286 382Q312 268 432 248Q524 246 566 322Q486 386 368 400Z"
          fill={p.laubMitte}
        />
        <path
          d="M312 342Q354 252 448 248Q504 252 536 296Q454 328 362 356Z"
          fill={p.laubHell}
        />
      </g>
    </g>
  );
}

/** Parkbank in der Mitte (Sitzfläche y ≈ 686..726, Lehne y ≈ 538..662, Füße y = 895). */
export function Bank({
  p,
  sonnenstand,
}: {
  p: ParkFarben;
  sonnenstand: number;
}) {
  const sl = schattenLaenge(sonnenstand);
  // Einheitlicher Schatten der Bank Richtung rechts-vorn
  const dx = 188 * sl;
  const dy = 48 * sl;
  return (
    <g>
      {/* Langer Schlagschatten der Bank auf Rasen/Wegkante */}
      <path
        d={`M645 896L1275 896L${1275 + dx} ${896 + dy}L${645 + dx} ${896 + dy}Z`}
        fill={p.schatten}
        opacity="0.34"
      />
      <path
        d={`M665 876L1255 876L${1255 + dx * 0.78} ${876 + dy * 0.78}L${665 + dx * 0.78} ${876 + dy * 0.78}Z`}
        fill={p.schatten}
        opacity="0.22"
      />

      {/* Hintere gusseiserne Stützen */}
      {[672, 950, 1228].map((x) => (
        <rect key={x} x={x} y={534} width={18} height={348} rx={4} fill={p.bankEisen} />
      ))}

      {/* Rückenlehne (3 waagerechte Holzplanken mit Licht- und Schattenkante) */}
      {[542, 586, 630].map((y) => (
        <g key={y}>
          <rect x={642} y={y} width={636} height={34} rx={5} fill={p.bankHolz} />
          <rect x={642} y={y} width={636} height={10} rx={3} fill={p.bankHolzHell} />
          <rect x={642} y={y + 26} width={636} height={8} rx={2} fill={p.bankHolzTief} />
          {/* Schraubenköpfe an den Stützen */}
          {[681, 959, 1237].map((bx) => (
            <circle key={bx} cx={bx} cy={y + 17} r={3.5} fill={p.bankEisen} />
          ))}
        </g>
      ))}

      {/* Vordere Beine und Rahmen unter dem Sitz */}
      {[652, 950, 1246].map((x) => (
        <g key={x}>
          <rect x={x} y={718} width={22} height={178} rx={5} fill={p.bankEisen} />
          <rect x={x} y={718} width={7} height={174} rx={3} fill={p.bankEisenLicht} />
          {/* Standfuß */}
          <rect x={x - 8} y={886} width={38} height={12} rx={4} fill={p.bankEisen} />
        </g>
      ))}
      {/* Querstrebe unter dem Sitz */}
      <rect x={662} y={774} width={596} height={14} rx={4} fill={p.bankEisen} />

      {/* Sitzfläche (leicht perspektivisch nach vorn fallend) */}
      <path d="M642 686H1278L1286 704H634Z" fill={p.bankHolzHell} />
      <path d="M634 704H1286L1292 724H628Z" fill={p.bankHolz} />
      {/* Fuge zwischen den Sitzplanken */}
      <rect x={636} y={703} width={648} height={4} fill={p.bankHolzTief} />
      {/* Vordere Stirnkante der Sitzfläche */}
      <rect x={628} y={722} width={664} height={16} rx={4} fill={p.bankHolzTief} />
      <rect x={628} y={722} width={664} height={5} fill={p.bankHolz} />

      {/* Gusseiserne Armlehnen links und rechts */}
      {[636, 1264].map((x) => (
        <g key={x}>
          <path
            d={`M${x} 636Q${x + 10} 624 ${x + 20} 636V736H${x}Z`}
            fill={p.bankEisen}
          />
          <rect x={x - 6} y={634} width={32} height={16} rx={7} fill={p.bankEisenLicht} />
          <rect x={x - 6} y={644} width={32} height={8} rx={4} fill={p.bankEisen} />
        </g>
      ))}
    </g>
  );
}

/**
 * Vorderer Baum links als eigene Ebene, damit V-1 sich dahinter verstecken kann.
 * Stammkante rechts liegt bei x ≈ 350 (Fuß bei y ≈ 945).
 */
export function VorderBaum({
  p,
  sonnenstand,
}: {
  p: ParkFarben;
  sonnenstand: number;
}) {
  const sl = schattenLaenge(sonnenstand);
  return (
    <g>
      {/* Langer Schatten des Vorderbaums nach rechts-vorn */}
      <path
        d={`M205 942L356 942L${356 + 445 * sl} ${986 + 34 * sl}L${205 + 390 * sl} ${1024 + 38 * sl}Z`}
        fill={p.schatten}
        opacity="0.36"
      />
      {/* Kräftiger Stamm im Vordergrund (links hell von der Sonne, rechts schattig) */}
      <path
        d="M196 956Q216 740 222 440L212 0H344L336 460Q344 742 366 956Q282 972 196 956Z"
        fill={p.stamm}
      />
      {/* Sonnenlicht-Kante links am Stamm */}
      <path
        d="M196 956Q216 740 222 440L212 0H262L264 452Q258 740 246 962Z"
        fill={p.stammLicht}
      />
      {/* Tiefer Kernschatten rechts am Stamm */}
      <path
        d="M312 0H344L336 460Q344 742 366 956L334 960Q318 740 314 456Z"
        fill={p.stammTief}
      />
      <g transform="translate(0 -126)">
      {/* Großer Ast nach rechts oben ins Bild */}
      <path
        d="M326 248Q455 190 618 118L630 144Q465 232 332 308Z"
        fill={p.stamm}
      />
      <path
        d="M326 248Q455 190 618 118L622 128Q460 206 328 266Z"
        fill={p.stammLicht}
      />

      {/* Große flache Laubformen oben links (Stil B: wenige große Formen) */}
      <path
        d="M-30 -20H760Q750 112 642 178Q520 248 378 228Q255 282 118 258Q-10 244 -30 156Z"
        fill={p.laubVornTief}
      />
      <path
        d="M-30 -20H684Q668 88 564 142Q452 198 326 174Q212 224 88 198Q-16 184 -30 112Z"
        fill={p.laubVornMitte}
      />
      <path
        d="M-20 -20H542Q504 68 386 106Q256 144 114 134Q8 128 -20 68Z"
        fill={p.laubVornHell}
      />
      {/* Zweite kleine Krone rechts am Ast */}
      <path
        d="M525 148Q575 72 688 64Q784 62 812 132Q764 196 654 198Q568 198 525 148Z"
        fill={p.laubVornMitte}
      />
      <path
        d="M558 124Q606 72 694 68Q752 68 784 106Q716 138 624 142Z"
        fill={p.laubVornHell}
      />
    </g></g>
  );
}
