import { IcosahedronGeometry } from "three";

import { at, ball, lathe, ring, sheet, tube, wire, type Kit } from "../kit";

function flameShape(k: Kit, g: ReturnType<Kit["group"]>, size: number) {
  const outer: [number, number][] = [[0, -0.42], [0.22, -0.34], [0.32, -0.14], [0.27, 0.08], [0.13, 0.3], [0.04, 0.5], [0, 0.66]];
  const scale = (f: number): [number, number][] => outer.map(([x, y]) => [x * f * size, (y + (1 - f) * -0.2) * size]);
  const flame = k.group(g);
  k.part(flame, k.light(0xff3b0a, 0xff9d1f, { glow: 1.15, freq: 4 }), lathe(scale(1), 18));
  k.part(flame, k.light(0xffc23a, 0xfff3c4, { glow: 1.5, freq: 5 }), at(lathe(scale(0.6), 14), { p: [0, 0, 0.2 * size] }));
  k.tick((t) => {
    flame.scale.set(1 + 0.06 * Math.sin(t * 9.1), 1 + 0.1 * Math.sin(t * 6.7) + 0.05 * Math.sin(t * 13), 1);
    flame.rotation.z = 0.07 * Math.sin(t * 4.3);
  });
}

/** STREAK_7: an ember kept alive in a round brass cage. */
export function emberCage(k: Kit) {
  const cage = k.group();
  const brass = k.brass({ rough: 0.2 });
  const bars = [];
  for (let i = 0; i < 6; i++) {
    const a = (i / 6) * Math.PI * 2 + 0.26;
    const pts: [number, number, number][] = [[0.3, -0.78], [0.8, -0.45], [0.96, 0.02], [0.78, 0.5], [0.34, 0.8], [0.1, 0.96]]
      .map(([r, y]) => [Math.cos(a) * r, y, Math.sin(a) * r]);
    bars.push(wire(pts, 0.042, 28, 7));
  }
  k.part(cage, brass, ...bars);
  k.part(
    k.root, k.brass({ pattern: 1, freq: 14 }),
    lathe([[0, -1.04], [0.5, -1.0], [0.54, -0.9], [0.36, -0.82], [0.28, -0.74], [0, -0.74]], 28),
    lathe([[0, 0.9], [0.2, 0.94], [0.12, 1.05], [0.04, 1.1], [0.03, 1.26], [0, 1.3]], 18),
    at(ring(0.965, 0.035, undefined, 56), { r: [Math.PI / 2, 0, 0] }),
    ...[0, 1, 2].map((i) => ball(0.09, [Math.cos((i / 3) * 6.283 + 1.57) * 0.42, -1.08, Math.sin((i / 3) * 6.283 + 1.57) * 0.42])),
  );
  const ember = k.group(k.root, [0, -0.45, 0]);
  k.part(ember, k.light(0x7a0e02, 0xff8a1e, { glow: 1.35, freq: 6 }), at(new IcosahedronGeometry(0.36, 1), { s: [1.2, 0.8, 1.1] }));
  flameShape(k, k.group(k.root, [0, 0.02, 0]), 1.05);
  const halo = k.glow(k.root, [0, -0.15, 0], 1.3, 0xff6a14, 0.75);
  k.dust(k.root, 18, 0.95, 0xffb347);
  k.tick((t) => {
    cage.rotation.y = t * 0.35;
    halo.uniforms.uIntensity.value = 0.7 + 0.12 * Math.sin(t * 7) * Math.sin(t * 3.1);
  });
}

/** STREAK_30: a tall six-sided lantern swinging from its ring. */
export function lantern(k: Kit) {
  k.root.scale.set(1.16, 1, 1.16);
  const swing = k.group(k.root, [0, 1.42, 0]);
  const g = k.group(swing, [0, -1.42, 0]);
  const brass = k.gold({ pattern: 2, freq: 6, rough: 0.22 });
  const dome = lathe([[0.66, 0.46], [0.7, 0.54], [0.5, 0.62], [0.52, 0.76], [0.4, 0.94], [0.18, 1.04], [0.08, 1.14], [0.07, 1.2], [0, 1.2]], 6);
  const foot = lathe([[0, -1.3], [0.46, -1.3], [0.5, -1.18], [0.26, -1.08], [0.22, -0.98], [0.46, -0.9], [0.5, -0.8], [0, -0.8]], 6);
  const posts = [];
  for (let i = 0; i < 6; i++) {
    const a = (i / 6) * Math.PI * 2;
    const x = Math.sin(a);
    const z = Math.cos(a);
    posts.push(wire([[x * 0.48, -0.82, z * 0.48], [x * 0.54, -0.4, z * 0.54], [x * 0.66, 0.46, z * 0.66]], 0.04, 10, 6));
  }
  k.part(g, brass, dome, foot, ring(0.17, 0.045, [0, 1.36, 0], 24), ...posts);
  k.part(g, k.glass(0xff9a1f, { color2: 0xffe3a1, opacity: 0.3 }), lathe([[0.47, -0.8], [0.53, -0.4], [0.64, 0.46]], 6).toNonIndexed());
  flameShape(k, k.group(g, [0, -0.3, 0]), 0.85);
  k.part(g, brass, tube(0.1, 0.16, 0.16, [0, -0.72, 0], 12));
  k.glow(g, [0, -0.2, 0], 1.25, 0xffa526, 0.75);
  k.dust(k.root, 14, 1.2, 0xffd27a);
  k.tick((t) => {
    swing.rotation.z = Math.sin(t * 1.25) * 0.09;
    g.rotation.y = 0.26 + Math.sin(t * 0.5) * 0.35;
  });
}

/** STREAK_100: a small sun wearing two turning rings. */
export function smallSun(k: Kit) {
  k.part(k.root, k.light(0xff6200, 0xffe36b, { glow: 1.3, freq: 4.5 }), ball(0.7, undefined, 36, 24));
  // A corona of flame tongues, all leaning the same way, so it reads as fire and not as a star.
  const rays = k.group(k.root);
  const tongue = (angle: number, length: number, width: number) =>
    sheet(
      (u, v) => {
        const r = 0.64 + u * length;
        const a = angle + u * u * 0.95;
        const w = ((v - 0.5) * width * (1 - u)) / r;
        return [Math.cos(a + w) * r, Math.sin(a + w) * r, 0.05 * Math.sin(u * 5)];
      },
      16, 4,
    );
  const nine = Array.from({ length: 9 }, (_, i) => (i / 9) * Math.PI * 2);
  k.part(rays, k.light(0xff5a00, 0xffc232, { glow: 1.2, double: true }), ...nine.map((a) => tongue(a, 0.66, 0.7)));
  k.part(rays, k.light(0xffc22a, 0xfff6c0, { glow: 1.35, double: true }), ...nine.map((a) => tongue(a + 0.35, 0.38, 0.42)));
  const hoop = (radius: number, colour: number, beads: number) => {
    const g = k.group();
    const inner = k.group(g);
    k.part(inner, k.metal(colour, { rough: 0.12 }), ring(radius, 0.045, undefined, 72, 8));
    k.part(
      inner, k.light(0xffd66b, 0xffffff, { glow: 1.5 }),
      ...Array.from({ length: beads }, (_, i) => ball(0.075, [Math.cos((i / beads) * 6.283) * radius, Math.sin((i / beads) * 6.283) * radius, 0], 12, 8)),
    );
    return { g, inner };
  };
  const a = hoop(1.24, 0xffd477, 2);
  const b = hoop(1.45, 0xff9a62, 3);
  k.glow(k.root, [0, 0, -0.2], 1.7, 0xff8a12, 0.85);
  k.glow(k.root, [0, 0, -0.4], 1.9, 0xffc85a, 0.4, 2);
  k.dust(k.root, 30, 1.5, 0xfff0b0);
  k.tick((t) => {
    rays.rotation.z = -t * 0.22;
    const s = 1 + 0.045 * Math.sin(t * 2.6);
    rays.scale.set(s, s, 1);
    a.g.rotation.set(0.98 + 0.14 * Math.sin(t * 0.8), 0, -0.55);
    a.inner.rotation.z = t * 0.9;
    b.g.rotation.set(0.98, 0.2 * Math.sin(t * 0.55), 0.6);
    b.inner.rotation.z = -t * 0.6;
  });
}

