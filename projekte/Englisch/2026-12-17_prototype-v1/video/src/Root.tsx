import { Folder, Still } from "remotion";
import { Figurenblatt } from "./blaetter/Figurenblatt";
import { KopfTest } from "./blaetter/KopfTest";

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Folder name="Figuren">
        <Still id="Figurenblatt-Erijon" component={Figurenblatt} width={1920} height={1080} />
        <Still id="Kopf-Erijon" component={KopfTest} width={1300} height={800} />
      </Folder>
    </>
  );
};
