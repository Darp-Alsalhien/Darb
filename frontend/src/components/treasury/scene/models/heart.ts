import { TorusKnotGeometry } from "three";

import { ball, outline, ring, sheet, slab, type Kit } from "../kit";

/** PERFECT_WEEK: seven pearls on a golden ring, one for every day. */
export function sevenPearls(k: Kit) {
  const g = k.group();
  k.part(g, k.gold(), ring(0.92, 0.04, undefined, 84, 8), ring(0.92, 0.015, [0, 0, -0.12], 84, 6));
  const tints = [0xfff1e6, 0xffd9e6, 0xe4e0ff, 0xd6f1ff, 0xdcfbe8, 0xfff6cf, 0xffe1cc];
  const pearls = tints.map((tint, i) => {
    const a = Math.PI / 2 - (i / 7) * Math.PI * 2;
    const p = k.group(g, [Math.cos(a) * 0.92, Math.sin(a) * 0.92, 0]);
    k.part(p, k.pearl(tint), ball(0.29, undefined, 28, 20));
    k.part(p, k.gold(), ring(0.31, 0.022, undefined, 28, 6));
    return { p, halo: k.glow(p, [0, 0, 0.32], 0.3, 0xffffff, 0) };
  });
  const heart = k.group(g);
  const points = Array.from({ length: 14 }, (_, i) => {
    const a = (i / 14) * Math.PI * 2;
    const r = i % 2 ? 0.19 : 0.47;
    return [Math.sin(a) * r, Math.cos(a) * r] as [number, number];
  });
  k.part(heart, k.gold({ rough: 0.14 }), slab(outline(points), 0.07, 0.035));
  k.part(heart, k.gem(0xa23cff, { color2: 0xd9a6ff }), ball(0.15, [0, 0, 0.08], 10, 7));
  k.tick((t) => (heart.rotation.z = -t * 0.4));
  k.glow(k.root, [0, 0, -0.5], 1.5, 0xc77dff, 0.45);
  k.dust(k.root, 16, 1.4, 0xffe9ff);
  k.tick((t) => {
    g.rotation.y = Math.sin(t * 0.6) * 0.35;
    pearls.forEach(({ p, halo }, i) => {
      // One pearl after another lights up, around the week.
      const lit = Math.max(0, 1 - Math.abs(((t * 1.6) % 7) - i));
      p.scale.setScalar(1 + lit * 0.12);
      halo.uniforms.uIntensity.value = lit * 0.7;
    });
  });
}

/** COMEBACK: ribbons that dip low, cross, and sweep up wider than before around a new flame. */
export function risingRibbon(k: Kit) {
  const g = k.group();
  type V = [number, number, number];
  const bezier = (a: V, b: V, c: V, d: V, t: number): V =>
    [0, 1, 2].map((i) => {
      const m = 1 - t;
      return m * m * m * a[i] + 3 * m * m * t * b[i] + 3 * m * t * t * c[i] + t * t * t * d[i];
    }) as V;
  // A band along a curve: wide in the middle, pointed at both ends, twisting as it goes.
  const band = (p: [V, V, V, V], width: number, twist: number) =>
    sheet(
      (u, v) => {
        const at = bezier(...p, u);
        const next = bezier(...p, Math.min(1, u + 0.01));
        const prev = bezier(...p, Math.max(0, u - 0.01));
        const tx = next[0] - prev[0];
        const ty = next[1] - prev[1];
        const n = Math.hypot(tx, ty) || 1;
        const w = width * Math.pow(Math.sin(Math.PI * (0.04 + u * 0.95)), 0.8) * (v - 0.5);
        const roll = u * twist;
        return [at[0] - (ty / n) * w * Math.cos(roll), at[1] + (tx / n) * w * Math.cos(roll), at[2] + w * Math.sin(roll)];
      },
      80, 6,
    );
  const red = k.metal(0xff3b2f, { rough: 0.22, double: true });
  const amber = k.metal(0xff9a14, { rough: 0.2, double: true });
  const fire = k.light(0xff8a00, 0xffe58a, { glow: 1.2, double: true, freq: 2.5 });
  const wings = [-1, 1].map((s) => {
    const wing = k.group(g);
    k.part(wing, red, band([[0, -0.55, 0], [1.5 * s, -0.75, 0.1], [1.55 * s, 0.35, -0.2], [1.2 * s, 1.25, 0]], 0.5, 1.4 * s));
    k.part(wing, amber, band([[0, -0.5, 0.08], [1.0 * s, -0.4, 0.2], [1.05 * s, 0.3, 0.1], [0.7 * s, 0.98, 0.05]], 0.34, -1.2 * s));
    k.part(wing, fire, band([[0, -0.45, 0.16], [0.55 * s, -0.1, 0.3], [0.6 * s, 0.3, 0.2], [0.34 * s, 0.72, 0.1]], 0.2, s));
    return wing;
  });
  k.part(g, red, band([[0, -0.3, 0], [-0.7, -0.8, 0.2], [0.75, -0.95, -0.2], [-0.1, -1.45, 0]], 0.3, 2.4));
  k.part(g, fire, band([[0, -0.6, 0.1], [0.4, 0.05, 0.1], [-0.35, 0.45, 0.1], [0.04, 1.15, 0.1]], 0.34, 2.2));
  const flare = k.group(k.root, [0.04, 1.3, 0.1]);
  k.part(flare, k.light(0xffd34d, 0xffffff, { glow: 1.6 }), ball(0.14));
  k.glow(flare, [0, 0, 0], 0.62, 0xffb020, 0.9);
  k.glow(k.root, [0, -0.1, -0.5], 1.5, 0xff4a2a, 0.55);
  k.dust(k.root, 24, 1.35, 0xffd27a);
  k.tick((t) => {
    g.rotation.y = Math.sin(t * 0.7) * 0.5;
    wings.forEach((wing, i) => (wing.rotation.y = (i ? -1 : 1) * 0.3 * Math.sin(t * 1.7)));
    flare.scale.setScalar(1 + 0.16 * Math.sin(t * 3.2));
  });
}

/** ACTIVE_WEEKS_8: a knot woven from two cords, with eight beads resting on it. */
export function wovenKnot(k: Kit) {
  const g = k.group();
  const knot = (radius: number, thick: number) => new TorusKnotGeometry(radius, thick, 200, 10, 2, 5);
  k.part(g, k.metal(0x17b39a, { rough: 0.2, pattern: 1, freq: 11 }), knot(0.78, 0.125));
  const inner = k.group(g);
  inner.rotation.z = Math.PI / 5;
  k.part(inner, k.gold({ pattern: 1, freq: 16 }), knot(0.6, 0.065));
  k.part(
    g, k.pearl(0xfff0d0),
    ...Array.from({ length: 8 }, (_, i) => ball(0.085, [Math.cos((i / 8) * 6.283) * 1.3, Math.sin((i / 8) * 6.283) * 1.3, 0], 14, 10)),
  );
  k.glow(k.root, [0, 0, -0.6], 1.5, 0x1fe0b8, 0.45);
  k.dust(k.root, 14, 1.45, 0xc4ffe9);
  k.tick((t) => {
    g.rotation.z = t * 0.2;
    g.rotation.y = Math.sin(t * 0.55) * 0.42;
    g.rotation.x = Math.sin(t * 0.4) * 0.2;
  });
}
