import { Box3, Group, Mesh, Vector3, type DataTexture } from "three";

import type { TreasureCode } from "../codes";
import { Kit, makeShared, type Shared } from "./kit";
import { MODELS } from "./models";

/** One built treasure, centred and scaled to fit a two-unit frame. */
export type Actor = {
  /** Turn and move this. */
  holder: Group;
  kit: Kit;
  shared: Shared;
  /** Halos and motes: things made of light, hidden while the pieces fly. */
  lights: import("three").Object3D[];
  dispose(): void;
};

/** How large each one should read; small objects are allowed to stay a little smaller. */
const PRESENCE: Partial<Record<TreasureCode, number>> = {
  JUZ_1: 0.92, JUZ_30: 0.97, STREAK_100: 1.14, FIRST_RECITATION: 1.1, JUZ_15: 1.08, RECITATIONS_100: 0.92, JUZ_20: 0.9,
  EXCELLENT_10: 0.9, AWARD_MEMORIZATION: 0.88,
};

export function buildActor(code: TreasureCode, locked: boolean, progress: number, env: DataTexture): Actor {
  const shared = makeShared(env);
  const kit = new Kit(shared, locked);
  MODELS[code](kit);
  kit.update(0);

  kit.root.updateMatrixWorld(true);
  const bounds = new Box3();
  const piece = new Box3();
  const lights: Actor["lights"] = [];
  kit.root.traverse((object) => {
    if (object.userData.light) lights.push(object);
    else if (object instanceof Mesh && !object.parent?.userData.air) {
      object.geometry.computeBoundingBox();
      bounds.union(piece.copy(object.geometry.boundingBox!).applyMatrix4(object.matrixWorld));
    }
  });
  const size = bounds.getSize(new Vector3());
  const center = bounds.getCenter(new Vector3());
  const scale = (2.08 / Math.max(size.y, size.x * 0.96, size.z * 0.8)) * (PRESENCE[code] ?? 1);
  kit.root.position.set(-center.x, -center.y, 0);
  const fit = new Group();
  fit.scale.setScalar(scale);
  fit.add(kit.root);
  const holder = new Group();
  holder.add(fit);

  shared.uMinY.value = (-size.y / 2) * scale;
  shared.uMaxY.value = (size.y / 2) * scale;
  shared.uFill.value = progress;
  return { holder, kit, shared, lights, dispose: () => kit.dispose() };
}
