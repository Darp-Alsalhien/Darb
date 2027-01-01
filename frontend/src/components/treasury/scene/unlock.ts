import { Group } from "three";

import type { Actor } from "./actor";
import { Kit } from "./kit";

const GOLD = 0xffd36b;
const clamp = (v: number) => Math.min(1, Math.max(0, v));
const ease = (v: number) => {
  const x = clamp(v);
  return x * x * (3 - 2 * x);
};

/** Fragments fly in and lock together, light runs out from the centre, one last turn, gold dust. */
export function makeUnlock(actor: Actor, tier: 1 | 2 | 3) {
  const kit = new Kit(actor.shared, false);
  const stage = new Group();
  kit.root.add(stage);
  const core = kit.glow(stage, [0, 0, -0.2], 1, 0xfff0c0, 0);
  const flash = kit.glow(stage, [0, 0, 1.2], 1, 0xfff6dc, 0);
  const rings = Array.from({ length: tier }, (_, i) => kit.glow(stage, [0, 0, -0.1], 1, [GOLD, 0x8ff0e4, 0xffffff][i], 0, 1));
  const rays = tier > 1 ? kit.glow(stage, [0, 0, -1.4], 3.4, GOLD, 0, 2) : null;
  const dust = kit.dust(stage, [110, 220, 440][tier - 1], 1, GOLD, 0.11 + tier * 0.012, true);
  const stars = tier === 3 ? kit.dust(stage, 160, 1.3, 0xbfe8ff, 0.09, true) : null;
  const orbit = new Group();
  stage.add(orbit);
  if (tier === 3)
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * Math.PI * 2;
      kit.glow(orbit, [Math.cos(a) * 1.55, 0, Math.sin(a) * 1.55], 0.26, i % 2 ? GOLD : 0xffffff, 1);
    }

  const LAND = 1.55;
  function frame(t: number) {
    actor.shared.uAssemble.value = t < LAND ? Math.min(0.999, ease(t / LAND) * 0.35 + 0.65 * (t / LAND)) : 1;
    const after = t - LAND;
    for (const light of actor.lights) light.visible = !kit.locked && after > 0;
    actor.shared.uWave.value = after > 0 && after < 1 ? after * 2.4 : 0;

    const turn = clamp(after / 1.4);
    actor.holder.rotation.y = (1 - Math.pow(1 - turn, 3)) * Math.PI * 2;
    const pop = Math.exp(-Math.pow((after - 0.08) * 7, 2));
    actor.holder.scale.setScalar(0.9 + 0.1 * ease(t / LAND) + 0.14 * pop);

    core.uniforms.uSize.value = 0.3 + 1.9 * ease(t / LAND) * (after > 0 ? Math.max(0.55, 1 - after) : 1);
    core.uniforms.uIntensity.value = after > 0 ? Math.max(0.22, 0.8 - after) : 0.55 * ease(t / LAND);
    flash.uniforms.uSize.value = 1.2 + after * (2 + tier);
    flash.uniforms.uIntensity.value = after > 0 ? Math.max(0, 0.45 + 0.15 * tier - after * 2.6) : 0;
    rings.forEach((ring, i) => {
      const s = clamp((after - i * 0.22) / 1.1);
      ring.uniforms.uSize.value = 0.3 + (1 - Math.pow(1 - s, 2)) * (2.2 + i * 0.5);
      ring.uniforms.uIntensity.value = s > 0 && s < 1 ? (1 - s) * 0.95 : 0;
    });
    if (rays) rays.uniforms.uIntensity.value = ease(after / 0.5) * (tier === 3 ? 0.75 : 0.45);
    dust.uniforms.uBurst.value = Math.max(0, after);
    if (stars) stars.uniforms.uBurst.value = Math.max(0, after - 0.35);
    orbit.visible = after > 0;
    orbit.rotation.set(0.32, after * 2.4, 0.1);
    orbit.scale.setScalar(ease(after / 0.6));
  }

  return { root: kit.root, frame, dispose: () => kit.dispose() };
}
