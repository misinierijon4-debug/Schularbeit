import type React from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";

export type HandyrahmenProps = {
  /** Gefilmter Inhalt im 9:16-Fenster (typischerweise eine 1920×1080-Szene) */
  children: React.ReactNode;
  /** Optionaler Hintergrund außerhalb des Handys (Standard: children unscharf & abgedunkelt) */
  hintergrund?: React.ReactNode;
  /** Szene 2: Livestream-Oberfläche (LIVE-Badge, steigende Zuschauerzahl, Reaktionen). Szene 3: false */
  live?: boolean;
  /** Startzeit des REC-Timers in Sekunden (Standard 14) */
  startSekunden?: number;
  /** Start-Zuschauerzahl im Livestream (Standard 148) */
  zuschauerStart?: number;
  /** Leichte Neigung des gefilmten Bildes im Handy in Grad (z. B. -5 für schiefes Filmen) */
  inhaltNeigung?: number;
  /** Handkamera-Wackeln (0..1) auf den Handy-Inhalt, deterministisch über useCurrentFrame */
  wackeln?: number;
  /** Kanalname unten im Livestream */
  konto?: string;
};

const SCHIRM_B = 522;
const SCHIRM_H = 928; // exakt 9:16 (522 / 928 = 0.5625)
const RAHMEN_B = 562;
const RAHMEN_H = 1004;

function formatTimer(gesamtSekunden: number): string {
  const s = Math.max(0, Math.floor(gesamtSekunden));
  const min = Math.floor(s / 60);
  const sek = s % 60;
  return `${String(min).padStart(2, "0")}:${String(sek).padStart(2, "0")}`;
}

const REAKTIONEN: {
  x: number;
  basisY: number;
  geschwindigkeit: number;
  phase: number;
  typ: "herz" | "stern" | "ruf";
  farbe: string;
  groesse: number;
}[] = [
  { x: 468, basisY: 820, geschwindigkeit: 1.8, phase: 0.2, typ: "herz", farbe: "#e63946", groesse: 1.05 },
  { x: 444, basisY: 755, geschwindigkeit: 1.4, phase: 1.4, typ: "stern", farbe: "#eef4fb", groesse: 0.92 },
  { x: 482, basisY: 695, geschwindigkeit: 2.1, phase: 2.3, typ: "herz", farbe: "#ff6b78", groesse: 0.85 },
  { x: 454, basisY: 632, geschwindigkeit: 1.6, phase: 3.1, typ: "ruf", farbe: "#a8c7e0", groesse: 0.82 },
  { x: 476, basisY: 576, geschwindigkeit: 1.9, phase: 4.5, typ: "herz", farbe: "#e63946", groesse: 0.72 },
];

const KOMMENTARE = [
  { name: "mira_k", text: "is it actually buffering??" },
  { name: "jay.09", text: "bro clip this rn" },
  { name: "leo_v", text: "no way thats real" },
];

/**
 * Wiederverwendbarer 9:16-Handyrahmen mitten im 16:9-Bild (für Szene 2 und Szene 3).
 * Hintergrund ist unscharf und abgedunkelt; im Display laufen REC-Punkt und Timer.
 * Mit `live={true}` kommen LIVE-Badge, steigende Zuschauerzahl und Reaktionen dazu.
 */
export const Handyrahmen: React.FC<HandyrahmenProps> = ({
  children,
  hintergrund,
  live = false,
  startSekunden = 14,
  zuschauerStart = 148,
  inhaltNeigung = 0,
  wackeln = 0,
  konto = "@alleycat.live",
}) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const sekunden = startSekunden + frame / fps;
  const timerText = formatTimer(sekunden);
  // REC-Punkt blinkt sanft; bei Frame 0 voll sichtbar
  const recSichtbar = Math.cos((frame / fps) * Math.PI * 2) > -0.35 ? 1 : 0.25;
  // Steigende Zuschauerzahl (deterministisch, ohne Math.random)
  const zuschauer =
    zuschauerStart +
    Math.floor(frame * 0.42) +
    Math.floor(Math.sin(frame * 0.17) * 2 + 2);

  // Deterministisches Wackeln innerhalb des Handydisplays
  const w = Math.max(0, Math.min(1, wackeln));
  const t = frame / fps;
  const dx = w > 0 ? (Math.sin(t * 2.8 + 0.5) * 8 + Math.cos(t * 6.1) * 3) * w : 0;
  const dy = w > 0 ? (Math.cos(t * 2.2 + 0.9) * 6 + Math.sin(t * 5.3) * 3) * w : 0;
  const rotWackeln = w > 0 ? Math.sin(t * 2.1 + 0.3) * 0.9 * w : 0;
  const gesamtNeigung = inhaltNeigung + rotWackeln;

  // Skalierung der 1920×1080-Szene auf die 928px-Höhe des 9:16-Schirms (+ Übermaß gegen schräge Ränder)
  const basisSkala = SCHIRM_H / 1080;
  const extraZoom =
    (Math.abs(gesamtNeigung) > 0.1 ? 1.15 : 1) * (w > 0 ? 1 + 0.05 * w : 1);
  const inhaltSkala = basisSkala * extraZoom;

  return (
    <AbsoluteFill style={{ backgroundColor: "#141b25", overflow: "hidden" }}>
      {/* 1. Unscharfer, abgedunkelter 16:9-Hintergrund */}
      <AbsoluteFill
        style={{
          filter: "blur(16px)",
          transform: "scale(1.06)",
          opacity: 0.72,
        }}
      >
        {hintergrund ?? children}
      </AbsoluteFill>
      <AbsoluteFill style={{ backgroundColor: "rgba(13, 19, 29, 0.62)" }} />

      {/* 2. Handyumriss im Format 9:16 zentriert im 16:9-Bild */}
      <div
        style={{
          position: "absolute",
          left: (1920 - RAHMEN_B) / 2,
          top: (1080 - RAHMEN_H) / 2,
          width: RAHMEN_B,
          height: RAHMEN_H,
        }}
      >
        {/* Flacher Gehäuseschatten (Stil B: klar umrissene Fläche) */}
        <div
          style={{
            position: "absolute",
            left: 16,
            top: 18,
            width: RAHMEN_B,
            height: RAHMEN_H,
            borderRadius: 48,
            backgroundColor: "rgba(8, 12, 20, 0.55)",
          }}
        />

        {/* Seitentasten links und rechts */}
        <div
          style={{
            position: "absolute",
            left: -5,
            top: 196,
            width: 6,
            height: 64,
            borderRadius: 3,
            backgroundColor: "#2a3546",
          }}
        />
        <div
          style={{
            position: "absolute",
            left: -5,
            top: 278,
            width: 6,
            height: 64,
            borderRadius: 3,
            backgroundColor: "#2a3546",
          }}
        />
        <div
          style={{
            position: "absolute",
            right: -5,
            top: 230,
            width: 6,
            height: 92,
            borderRadius: 3,
            backgroundColor: "#2a3546",
          }}
        />

        {/* Handy-Gehäuse */}
        <div
          style={{
            position: "relative",
            width: RAHMEN_B,
            height: RAHMEN_H,
            borderRadius: 46,
            backgroundColor: "#18202c",
            border: "4px solid #303d50",
            boxSizing: "border-box",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          {/* Oberer Lautsprecher-Schlitz & Frontkamera */}
          <div
            style={{
              position: "absolute",
              top: 14,
              left: "50%",
              transform: "translateX(-50%)",
              width: 112,
              height: 14,
              borderRadius: 7,
              backgroundColor: "#0e131b",
              display: "flex",
              alignItems: "center",
              justifyContent: "flex-end",
              paddingRight: 8,
              boxSizing: "border-box",
            }}
          >
            <div
              style={{
                width: 7,
                height: 7,
                borderRadius: "50%",
                backgroundColor: "#263448",
              }}
            />
          </div>

          {/* 9:16-Bildschirm (522 × 928) */}
          <div
            style={{
              position: "relative",
              width: SCHIRM_B,
              height: SCHIRM_H,
              borderRadius: 28,
              overflow: "hidden",
              backgroundColor: "#252f3d",
            }}
          >
            {/* Gefilmter Inhalt (children), mittig eingepasst */}
            <div
              style={{
                position: "absolute",
                left: "50%",
                top: "50%",
                width: 1920,
                height: 1080,
                transform: `translate(-50%, -50%) translate(${dx.toFixed(1)}px, ${dy.toFixed(1)}px) rotate(${gesamtNeigung.toFixed(2)}deg) scale(${inhaltSkala.toFixed(4)})`,
                transformOrigin: "center center",
              }}
            >
              {children}
            </div>

            {/* Kamera- & Livestream-Overlay als scharfes Stil-B-SVG */}
            <svg
              width={SCHIRM_B}
              height={SCHIRM_H}
              viewBox={`0 0 ${SCHIRM_B} ${SCHIRM_H}`}
              style={{ position: "absolute", inset: 0, pointerEvents: "none" }}
              fontFamily="Arial, sans-serif"
            >
              {/* Dezente Sucher-Ecken (flache Winkel, keine Konturen/Verläufe) */}
              {[
                "M22 76V52H46V56H26V76Z",
                `M${SCHIRM_B - 22} 76V52H${SCHIRM_B - 46}V56H${SCHIRM_B - 26}V76Z`,
                `M22 ${SCHIRM_H - 96}V${SCHIRM_H - 72}H46V${SCHIRM_H - 76}H26V${SCHIRM_H - 96}Z`,
                `M${SCHIRM_B - 22} ${SCHIRM_H - 96}V${SCHIRM_H - 72}H${SCHIRM_B - 46}V${SCHIRM_H - 76}H${SCHIRM_B - 26}V${SCHIRM_H - 96}Z`,
              ].map((d, i) => (
                <path key={i} d={d} fill="#ffffff" opacity="0.48" />
              ))}

              {/* Obere Leiste links: roter REC-Punkt + REC + laufender Timer */}
              <rect
                x="18"
                y="18"
                width="174"
                height="40"
                rx="10"
                fill="#111824"
                opacity="0.76"
              />
              <circle
                cx="38"
                cy="38"
                r="7.5"
                fill="#e63946"
                opacity={recSichtbar}
              />
              <text
                x="54"
                y="45"
                fill="#ffffff"
                fontSize="20"
                fontWeight="700"
                letterSpacing="1"
              >
                REC
              </text>
              <text
                x="110"
                y="45"
                fill="#d7e4f2"
                fontSize="20"
                fontWeight="700"
                fontFamily="Consolas, 'Courier New', monospace"
              >
                {timerText}
              </text>

              {/* Obere Leiste rechts bei live={true}: LIVE-Badge + steigende Zuschauerzahl */}
              {live ? (
                <g>
                  <rect
                    x={SCHIRM_B - 210}
                    y="18"
                    width="82"
                    height="40"
                    rx="10"
                    fill="#e63946"
                  />
                  <text
                    x={SCHIRM_B - 169}
                    y="45"
                    textAnchor="middle"
                    fill="#ffffff"
                    fontSize="20"
                    fontWeight="700"
                    letterSpacing="1.2"
                  >
                    LIVE
                  </text>

                  <rect
                    x={SCHIRM_B - 120}
                    y="18"
                    width="102"
                    height="40"
                    rx="10"
                    fill="#111824"
                    opacity="0.76"
                  />
                  {/* Flaches Augen-Symbol */}
                  <path
                    d={`M${SCHIRM_B - 106} 38Q${SCHIRM_B - 94} 28 ${SCHIRM_B - 82} 38Q${SCHIRM_B - 94} 48 ${SCHIRM_B - 106} 38Z`}
                    fill="#dce8f5"
                  />
                  <circle cx={SCHIRM_B - 94} cy="38" r="4.2" fill="#111824" />
                  <text
                    x={SCHIRM_B - 74}
                    y="45"
                    fill="#ffffff"
                    fontSize="20"
                    fontWeight="700"
                    fontFamily="Consolas, 'Courier New', monospace"
                  >
                    {zuschauer}
                  </text>
                </g>
              ) : (
                /* Szene-3-Kamera-Tag (nur REC, kein LIVE) */
                <g>
                  <rect
                    x={SCHIRM_B - 92}
                    y="18"
                    width="74"
                    height="40"
                    rx="10"
                    fill="#111824"
                    opacity="0.72"
                  />
                  <text
                    x={SCHIRM_B - 55}
                    y="44"
                    textAnchor="middle"
                    fill="#d7e4f2"
                    fontSize="18"
                    fontWeight="700"
                  >
                    HD
                  </text>
                </g>
              )}

              {/* Untere Ebene bei live={true}: Kanal, Chat-Zeilen & schwebende Reaktionen */}
              {live ? (
                <g>
                  {/* Kanal-Chip */}
                  <rect
                    x="18"
                    y="66"
                    width="164"
                    height="30"
                    rx="8"
                    fill="#111824"
                    opacity="0.62"
                  />
                  <circle cx="33" cy="81" r="7" fill="#d98b3a" />
                  <text x="48" y="86" fill="#eef4fb" fontSize="15" fontWeight="700">
                    {konto}
                  </text>

                  {/* Kurze Chat-Zeilen links unten */}
                  {KOMMENTARE.map((k, idx) => {
                    const y = 720 + idx * 42;
                    return (
                      <g key={k.name} transform={`translate(18 ${y})`}>
                        <rect
                          width="360"
                          height="34"
                          rx="10"
                          fill="#111824"
                          opacity={0.62 + idx * 0.08}
                        />
                        <text
                          x="12"
                          y="22"
                          fill="#a8c7e0"
                          fontSize="16"
                          fontWeight="700"
                        >
                          {k.name}
                        </text>
                        <text x="86" y="22" fill="#ffffff" fontSize="16">
                          {k.text}
                        </text>
                      </g>
                    );
                  })}

                  {/* Schwebende Reaktionen rechts unten (Stil B, rein geometrisch) */}
                  {REAKTIONEN.map((r, i) => {
                    const zyklus = (frame * r.geschwindigkeit) % 240;
                    const y = r.basisY - zyklus * 0.7;
                    const x = r.x + Math.sin(frame * 0.1 + r.phase) * 9;
                    const alpha =
                      y < 520 ? Math.max(0, (y - 460) / 60) : 0.92;
                    return (
                      <g
                        key={i}
                        transform={`translate(${x.toFixed(1)} ${y.toFixed(1)}) scale(${r.groesse})`}
                        opacity={alpha}
                      >
                        {r.typ === "herz" && (
                          <path
                            d="M0 10C-14 0 -16 -12 -7 -14C-2 -15 0 -10 0 -8C0 -10 2 -15 7 -14C16 -12 14 0 0 10Z"
                            fill={r.farbe}
                          />
                        )}
                        {r.typ === "stern" && (
                          <polygon
                            points="0,-13 3.5,-4 13,-4 5.5,2 8,11 0,6 -8,11 -5.5,2 -13,-4 -3.5,-4"
                            fill={r.farbe}
                          />
                        )}
                        {r.typ === "ruf" && (
                          <g>
                            <circle r="13" fill={r.farbe} />
                            <rect x="-2.2" y="-7.5" width="4.4" height="9" rx="2" fill="#111824" />
                            <circle cy="5.5" r="2.3" fill="#111824" />
                          </g>
                        )}
                      </g>
                    );
                  })}

                  {/* Eingabefeld-Andeutung ganz unten */}
                  <rect
                    x="18"
                    y={SCHIRM_H - 64}
                    width="396"
                    height="42"
                    rx="21"
                    fill="#111824"
                    opacity="0.72"
                  />
                  <text
                    x="38"
                    y={SCHIRM_H - 37}
                    fill="#9db0c5"
                    fontSize="17"
                  >
                    Add a comment...
                  </text>
                  <circle
                    cx={SCHIRM_B - 48}
                    cy={SCHIRM_H - 43}
                    r="21"
                    fill="#e63946"
                  />
                  <path
                    transform={`translate(${SCHIRM_B - 48} ${SCHIRM_H - 42}) scale(0.85)`}
                    d="M0 10C-14 0 -16 -12 -7 -14C-2 -15 0 -10 0 -8C0 -10 2 -15 7 -14C16 -12 14 0 0 10Z"
                    fill="#ffffff"
                  />
                </g>
              ) : (
                /* Aufnahme-Button unten für Nicht-Livestream (Szene 3) */
                <g transform={`translate(${SCHIRM_B / 2} ${SCHIRM_H - 54})`}>
                  <circle r="30" fill="#111824" opacity="0.65" />
                  <path
                    fillRule="evenodd"
                    fill="#ffffff"
                    d="M0 -24A24 24 0 1 1 0 24A24 24 0 1 1 0 -24ZM0 -19A19 19 0 1 0 0 19A19 19 0 1 0 0 -19Z"
                  />
                  <rect x="-9" y="-9" width="18" height="18" rx="4" fill="#e63946" />
                </g>
              )}
            </svg>
          </div>

          {/* Untere Home-Leiste am Gehäuse */}
          <div
            style={{
              position: "absolute",
              bottom: 11,
              left: "50%",
              transform: "translateX(-50%)",
              width: 132,
              height: 5,
              borderRadius: 3,
              backgroundColor: "#3a4759",
            }}
          />
        </div>
      </div>
    </AbsoluteFill>
  );
};
