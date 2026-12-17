import type { Farben } from "./Raum";

// Gegenlicht von der linken Fensterfront, kühlere Schatten im Raum.
export const morgen: Farben = {
  wand: "#97bec3",
  hell: "#e6f7ed",
  feld: "#709ba8",
  kante: "#436e84",
  tief: "#21435d",
  metall: "#1c435b",
  boden: "#6594a3",
  fuge: "#a4cad0",
  glas: "#48768a",
  licht: "#74fff2",
  schatten: "#16354e",
};

export function Fensterlicht({ id, zoom }: { id: string; zoom: number }) {
  return (
    <defs>
      <filter
        id={id + "-figur"}
        x="-25%"
        y="-25%"
        width="150%"
        height="150%"
        colorInterpolationFilters="sRGB"
      >
        <feOffset in="SourceAlpha" dx="3.3" dy="2" result="innen" />
        <feComposite
          in="SourceAlpha"
          in2="innen"
          operator="out"
          result="kante"
        />
        <feFlood floodColor="#ffe7ad" floodOpacity=".83" />
        <feComposite in2="kante" operator="in" result="licht" />
        <feOffset in="SourceAlpha" dx="-8" dy="-4" result="rechts" />
        <feComposite
          in="SourceAlpha"
          in2="rechts"
          operator="out"
          result="rand"
        />
        <feFlood floodColor="#244776" floodOpacity=".29" />
        <feComposite in2="rand" operator="in" result="schatten" />
        <feMerge>
          <feMergeNode in="SourceGraphic" />
          <feMergeNode in="schatten" />
          <feMergeNode in="licht" />
        </feMerge>
      </filter>
      <filter id={id + "-fokus"} x="-10%" y="-10%" width="120%" height="120%">
        <feGaussianBlur
          stdDeviation={Math.min(2.9, Math.max(0, (zoom - 1) * 1.12))}
          edgeMode="duplicate"
        />
      </filter>
    </defs>
  );
}

export function Streiflicht() {
  return (
    <>
      <path fill="#102d4b" opacity=".23" d="M0 0H1920V1080H0Z" />
      <path
        fill="#fdf9dc"
        opacity=".32"
        d="M0 0H334L1244 742L1583 1080H1043L711 742L0 171Z"
      />
      <path
        fill="#fcf5cc"
        opacity=".23"
        d="M398 0H533L1443 742L1782 1080H1647L1308 742Z"
      />
      <path
        fill="#e1fff9"
        opacity=".2"
        d="M0 214L648 742L980 1080H888L556 742L0 289Z"
      />
      <path
        fill="#fef9eb"
        opacity=".14"
        d="M0 0H226L352 105H0ZM0 128H383L745 425H0ZM0 447H746L1052 697H0Z"
      />
      <path
        fill="#143453"
        opacity=".24"
        d="M0 742H1920V771H0ZM0 934L577 1080H0ZM1920 883L1240 1080H1920Z"
      />
      <path
        fill="#e8fffe"
        opacity=".28"
        d="M790 754H802L661 1080H626ZM1123 754H1135L1300 1080H1264Z"
      />
      <path
        fill="#fffdf3"
        d="M0 128H16V690H0ZM495 127H502V690H495ZM1447 162H1841V168H1447Z"
      />
    </>
  );
}
