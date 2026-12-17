import { Folder, Still } from "remotion";
import { Parkbank, parkbankBilder } from "./Parkbank";

export const ParkbankOrdner = () => (
  <Folder name="Parkbank">
    {Object.entries(parkbankBilder).map(([name, props]) => (
      <Still
        key={name}
        id={`Parkbank-${name}`}
        component={() => <Parkbank {...props} />}
        width={1920}
        height={1080}
      />
    ))}
  </Folder>
);
