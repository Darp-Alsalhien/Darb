import type { WorldProps } from "../../engine/types";
import type { StarsLayout } from "./layout";
import { Patterns } from "./Patterns";
import { Sky } from "./Sky";

export function Scene(props: WorldProps<StarsLayout>) {
  return (
    <>
      <Sky {...props} />
      <Patterns {...props} />
    </>
  );
}
