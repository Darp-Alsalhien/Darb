import { flat as garden } from "../worlds/garden/fallback";
import { flat as sea } from "../worlds/sea/fallback";
import { flat as stars } from "../worlds/stars/fallback";
import { flat as summit } from "../worlds/summit/fallback";
import { flat as valley } from "../worlds/valley/fallback";
import type { FlatWorld, PathWorld, WorldDefinition } from "./types";

export const FLAT_WORLDS: Record<PathWorld, FlatWorld> = {
  VALLEY: valley,
  STARS: stars,
  GARDEN: garden,
  SEA: sea,
  SUMMIT: summit,
};

/**
 * Shown behind each world until its canvas has faded in, close to the colour
 * of its 3D sky so nothing flashes. Kept here so it needs no three.js.
 */
export const BACKGROUNDS: Record<PathWorld, string> = {
  VALLEY: "#0a2733",
  STARS: "#110d30",
  GARDEN: "#b3aed3",
  SEA: "#0a4a57",
  SUMMIT: "#b97a9a",
};

const LOADERS: Record<PathWorld, () => Promise<{ default: WorldDefinition }>> = {
  VALLEY: () => import("../worlds/valley/valley"),
  STARS: () => import("../worlds/stars/stars"),
  GARDEN: () => import("../worlds/garden/garden"),
  SEA: () => import("../worlds/sea/sea"),
  SUMMIT: () => import("../worlds/summit/summit"),
};

const cache = new Map<PathWorld, Promise<WorldDefinition>>();

export function loadWorld(world: PathWorld): Promise<WorldDefinition> {
  let promise = cache.get(world);
  if (!promise) {
    promise = LOADERS[world]().then((module) => module.default);
    promise.catch(() => {});
    cache.set(world, promise);
  }
  return promise;
}

export function forgetWorld(world: PathWorld) {
  cache.delete(world);
}
