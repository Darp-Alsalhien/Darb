let engine: Promise<typeof import("./scene/engine")> | undefined;

/** The one lazy 3D chunk. */
export function loadEngine() {
  engine ??= import("./scene/engine").catch((error: unknown) => {
    engine = undefined;
    throw error;
  });
  return engine;
}

/**
 * Fetch the 3D chunk ahead of time, for example just before an unlocking.
 * Resolves when it is there, and also when it cannot be had (the drawn
 * treasures are used then).
 */
export function preloadTreasury(): Promise<void> {
  return loadEngine().then(
    () => {},
    () => {},
  );
}
