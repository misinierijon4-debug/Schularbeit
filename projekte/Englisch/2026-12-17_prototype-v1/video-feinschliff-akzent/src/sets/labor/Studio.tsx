import { Folder, Still } from "remotion";
import { Labor, bilder } from "./Labor";

export const LaborOrdner = () => (
  <Folder name="Labor">
    {Object.entries(bilder).map(([name, props]) => (
      <Still
        key={name}
        id={`Labor-${name}`}
        component={() => <Labor {...props} />}
        width={1920}
        height={1080}
      />
    ))}
    <Still
      id="Labor-Vergleich"
      component={() => (
        <div style={{ display: "flex" }}>
          <Labor />
          <Labor szene="4.07" />
        </div>
      )}
      width={3840}
      height={1080}
    />
  </Folder>
);
