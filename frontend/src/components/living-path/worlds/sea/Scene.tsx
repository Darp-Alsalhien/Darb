import type { WorldProps } from "../../engine/types";
import { Dhow } from "./Dhow";
import type { SeaLayout } from "./layout";
import { Scenery } from "./Scenery";
import { Sea, Wake } from "./Sea";

export function Scene(props: WorldProps<SeaLayout>) {
  return (
    <>
      <Sea {...props} />
      <Wake {...props} />
      <Scenery {...props} />
      <Dhow {...props} />
    </>
  );
}
