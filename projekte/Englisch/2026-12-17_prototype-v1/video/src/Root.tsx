import { ErijonBlatt, ErijonPortrait, ErijonVergleich } from "./blaetter/ErijonBlatt";
import { Composition } from "remotion";
import { Bild, Vergleich } from "./stile/Bilder";
import { Folder, Still } from "remotion";
import { Figurenblatt } from "./blaetter/Figurenblatt";
import {
  FigurenblattLewis,
  KopfLewis,
  LewisAnimation,
  LewisSzenenTest,
} from "./blaetter/FigurenblattLewis";
import { KopfTest } from "./blaetter/KopfTest";
import { DucBlatt, DucImLabor, DucKopfBlatt } from "./blaetter/DucBlatt";
import { DanielBlatt, DanielKopfBlatt, ZweiBystander } from "./blaetter/DanielBlatt";

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Folder name="Figuren">
        <Still id="Figurenblatt-Erijon-B" component={ErijonBlatt} width={1920} height={1080} />
        <Still id="Kopf-Erijon-B" component={ErijonPortrait} width={1920} height={1080} />
        <Still id="Vergleich-Erijon-B" component={ErijonVergleich} width={1920} height={1080} />
        <Still
          id="Figurenblatt-Erijon"
          component={Figurenblatt}
          width={1920}
          height={1080}
        />
        <Still
          id="Kopf-Erijon"
          component={KopfTest}
          width={1300}
          height={800}
        />
        <Still id="Figurenblatt-Duc-B" component={DucBlatt} width={1920} height={1080} />
        <Still id="Kopf-Duc-B" component={DucKopfBlatt} width={1300} height={800} />
        <Still id="Labor-Duc-B" component={DucImLabor} width={1920} height={1080} />
        <Still id="Figurenblatt-Daniel-B" component={DanielBlatt} width={1920} height={1080} />
        <Still id="Kopf-Daniel-B" component={DanielKopfBlatt} width={1300} height={800} />
        <Still id="Bystander-B" component={ZweiBystander} width={1920} height={1080} />
        <Still
          id="Figurenblatt-Lewis"
          component={FigurenblattLewis}
          width={1920}
          height={1080}
        />
        <Still
          id="Kopf-Lewis"
          component={KopfLewis}
          width={1920}
          height={1080}
        />
        <Still
          id="SzenenTest-Lewis"
          component={LewisSzenenTest}
          width={1920}
          height={1080}
        />
        <Composition
          id="Animation-Lewis"
          component={LewisAnimation}
          width={1920}
          height={1080}
          fps={30}
          durationInFrames={90}
        />
      </Folder>
      <Folder name="Stile">
        {(["A", "B", "C"] as const).map((s) => (
          <Folder key={s} name={s}>
            {["Labor", "Nacht", "Kopf"].map((motiv) => (
              <Still
                key={motiv}
                id={`Stil-${s}-${motiv}`}
                component={() => <Bild s={s} motiv={motiv} />}
                width={1920}
                height={1080}
              />
            ))}
            <Composition
              id={`Stil-${s}-Bewegung`}
              component={() => <Bild s={s} motiv="Labor" />}
              width={1920}
              height={1080}
              fps={30}
              durationInFrames={90}
            />
          </Folder>
        ))}
        <Still
          id="Stilvergleich"
          component={Vergleich}
          width={1920}
          height={1080}
        />
      </Folder>
    </>
  );
};
