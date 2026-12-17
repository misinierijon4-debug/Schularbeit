import type { Farben } from "./Raum";

// Szene 1: helles Tageslabor. Petrol bleibt der gemeinsame Ortsanker der Nachtfassung.
export const morgen: Farben = {
  wand: "#c5dcdb",
  hell: "#f7fbef",
  feld: "#a6c4c7",
  kante: "#749aa5",
  tief: "#345f71",
  metall: "#244a5e",
  boden: "#8ab2b8",
  fuge: "#bbd7d6",
  glas: "#5c8e9f",
  licht: "#39edda",
  schatten: "#284b61",
};

/** Nur der Hintergrund bekommt in nahen Einstellungen eine sehr leichte optische Weichheit. */
export function Fensterlicht({
  id,
  zoom,
  x,
  y,
}: {
  id: string;
  zoom: number;
  x: number;
  y: number;
}) {
  if (zoom < 1.33 || zoom > 10) return null;
  const radius = Math.min(2.7, (zoom - 1) * 0.96) / zoom;
  const margin = 12 / zoom;
  return (
    <defs>
      <filter
        id={id + "-fokus"}
        filterUnits="userSpaceOnUse"
        x={x - 960 / zoom - margin}
        y={y - 540 / zoom - margin}
        width={1920 / zoom + margin * 2}
        height={1080 / zoom + margin * 2}
        colorInterpolationFilters="sRGB"
      >
        <feGaussianBlur stdDeviation={radius} edgeMode="duplicate" />
      </filter>
    </defs>
  );
}

/** Einfall von links. Alle Lichtfelder liegen auf Wand oder Boden, nie über Figuren. */
export function Streiflicht() {
  return (
    <>
      <path
        d="M0 123H76V707H0ZM418 125H500V691H418Z"
        fill="#f3f4db"
        fillOpacity=".15"
      />
      <path
        d="M41 126H45V693H41ZM495 127H502V690H495Z"
        fill="#f7fcf0"
        fillOpacity=".48"
      />
      {/* Der Boden ist weiter hinten kühler, zwischen Tür und Stuhl trägt er das Fensterlicht. */}
      <path d="M0 743H1920V769H0Z" fill="#416d80" fillOpacity=".16" />
      <path
        d="M0 751H485L936 1080H307L0 878Z"
        fill="#d9e8d4"
        fillOpacity=".30"
      />
      <path d="M502 751H571L1021 1080H953Z" fill="#edf1d7" fillOpacity=".21" />
      <path
        d="M0 1004L344 1080H0ZM1920 911V1080H1458Z"
        fill="#476f83"
        fillOpacity=".14"
      />
    </>
  );
}
