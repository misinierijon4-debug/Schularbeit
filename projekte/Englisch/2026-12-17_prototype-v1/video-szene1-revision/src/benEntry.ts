import { registerRoot } from "remotion";
import { BenCompositions } from "./blaetter/FigurenblattBen";

/**
 * Eigener Remotion-Einstiegspunkt für Ben (Victor), damit parallel arbeitende
 * Agenten konfliktfrei ohne Änderung an Root.tsx entwickeln und rendern können.
 *
 * Aufruf aus video/:
 *   npx remotion still src/benEntry.ts Figurenblatt-Ben out/Ben_Figurenblatt_Stil-B.png
 *   npx remotion still src/benEntry.ts Kopf-Ben out/Ben_Kopf_Stil-B.png
 *   npx remotion still src/benEntry.ts SzenenTest-Ben out/Ben_SzenenTest_Stil-B.png
 *   npx remotion studio src/benEntry.ts
 */
registerRoot(BenCompositions);
