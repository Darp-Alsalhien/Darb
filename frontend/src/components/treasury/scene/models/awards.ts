import { ConeGeometry, DodecahedronGeometry, Shape } from "three";

import { at, ball, box, lathe, outline, ring, sheet, slab, tube, wire, type Kit } from "../kit";

function starShape(points: number, outer: number, inner: number) {
  return outline(
    Array.from({ length: points * 2 }, (_, i) => {
      const a = (i / (points * 2)) * Math.PI * 2;
      const r = i % 2 ? inner : outer;
      return [Math.sin(a) * r, Math.cos(a) * r] as [number, number];
    }),
  );
}

/** AWARD_MEMORIZATION: a treasure chest, open, with what was kept shining out. */
export function keptChest(k: Kit) {
  const chest = k.group();
  chest.rotation.y = 0.5;
  const wood = k.metal(0xa3263f, { rough: 0.32, pattern: 1, freq: 4.5 });
  const gold = k.gold();
  k.part(chest, wood, box(1.9, 0.86, 1.1, [0, -0.62, 0]));
  k.part(chest, gold, ...[-0.5, 0.5].map((x) => box(0.11, 0.92, 1.16, [x, -0.62, 0])), ...[-0.93, 0.93].flatMap((x) => [-0.53, 0.53].map((z) => box(0.13, 0.92, 0.13, [x, -0.62, z]))), ...[-0.95, 0.95].flatMap((x) => [box(0.06, 0.11, 1.12, [x, -0.19, 0]), box(0.06, 0.11, 1.12, [x, -1.06, 0]), at(ring(0.2, 0.035, undefined, 24), { r: [0, Math.PI / 2, 0], p: [x * 1.02, -0.56, 0] })]), ...[-0.56, 0.56].flatMap((z) => [box(1.98, 0.11, 0.07, [0, -0.19, z]), box(1.98, 0.11, 0.07, [0, -1.06, z])]), slab(outline([[-0.17, 0.12], [0.17, 0.12], [0.17, -0.1], [0, -0.26], [-0.17, -0.1]]), 0.06, 0.02).translate(0, -0.36, 0.6));
  const lid = k.group(chest, [0, -0.16, -0.55]);
  const half = new Shape();
  half.moveTo(-0.55, 0);
  half.absarc(0, 0, 0.55, Math.PI, 0, true);
  half.lineTo(-0.55, 0);
  const arc = (width: number, x: number, grow: number) => at(slab(half, width, 0.015), { r: [0, Math.PI / 2, 0], s: [1, grow, grow], p: [x, 0, 0.55] });
  k.part(lid, wood, arc(1.88, 0, 1));
  k.part(lid, gold, arc(0.11, -0.5, 1.06), arc(0.11, 0.5, 1.06), ...[-0.95, 0.95].flatMap((x) => [
    ring(0.56, 0.05, undefined, 32, 6, Math.PI).rotateY(Math.PI / 2).translate(x, 0, 0.55),
    box(0.1, 0.09, 1.16, [x, 0, 0.55]),
  ]));
  const hoard = [];
  for (let i = 0; i < 26; i++) {
    const x = Math.sin(i * 7.3) * 0.72;
    hoard.push(at(tube(0.15, 0.15, 0.05, undefined, 12), { r: [Math.sin(i * 3.1) * 0.6, 0, Math.cos(i * 5.7) * 0.6], p: [x, -0.14 + 0.12 * (1 - Math.abs(x)) + Math.sin(i) * 0.05, Math.cos(i * 4.9) * 0.34] }));
  }
  k.part(chest, gold, ...hoard);
  const jewels = [[-0.45, 0.02, 0.18, 0x2fd6e8], [0.1, 0.13, 0.08, 0xff3d86], [0.52, 0.02, 0.2, 0x4be36a]].map(([x, y, z, c]) => {
    const j = k.group(chest, [x, y, z]);
    k.part(j, k.gem(c), at(new DodecahedronGeometry(0.19, 0), { s: [1, 1.2, 1] }));
    return j;
  });
  const beam = k.glow(chest, [0, 0.12, 0.3], 1.15, 0xffc845, 0.7);
  k.glow(chest, [0, 0.2, 0], 1.6, 0xffdd77, 0.45, 2);
  k.dust(k.root, 26, 1.35, 0xfff0a8);
  k.tick((t) => {
    lid.rotation.x = -1.3 - 0.08 * Math.sin(t * 1.2);
    jewels.forEach((j, i) => {
      j.position.y += (0.1 + 0.07 * Math.sin(t * 1.7 + i * 2) + (i === 1 ? 0.12 : 0) - j.position.y) * 1;
      j.rotation.y = t * 0.8 + i;
    });
    beam.uniforms.uIntensity.value = 0.62 + 0.14 * Math.sin(t * 2.3);
  });
}

/** AWARD_ATTENDANCE: a sundial that has seen every day. */
export function sundial(k: Kit) {
  const stone = k.matte(0xece2d0, { color2: 0xa9927a });
  const dial = k.group(k.root, [0, -0.1, 0]);
  k.part(k.root, stone, lathe([[0, -1.0], [0.62, -1.0], [0.62, -0.88], [0.3, -0.76], [0.28, -0.3], [0, -0.3]], 8));
  k.part(dial, stone, tube(1.42, 1.3, 0.2, [0, -0.12, 0], 40));
  const gold = k.gold({ pattern: 1, freq: 14 });
  k.part(dial, gold, at(ring(1.42, 0.06, undefined, 72), { r: [Math.PI / 2, 0, 0] }), at(ring(0.94, 0.022, undefined, 56), { r: [Math.PI / 2, 0, 0], p: [0, 0, 0] }));
  const hours = [];
  for (let i = 0; i < 12; i++) hours.push(at(box(0.07, 0.03, i % 3 ? 0.18 : 0.3), { p: [0, 0, 1.17] }).rotateY((i / 12) * 6.283));
  k.part(dial, k.metal(0x1f6f8a, { rough: 0.2 }), ...hours, tube(0.9, 0.9, 0.02, [0, -0.015, 0], 48));
  k.part(dial, k.gold({ rough: 0.12 }), at(slab(outline([[-0.75, 0], [0.62, 0], [0.62, 1.34], [0.45, 1.1]]), 0.09, 0.02), { r: [0, 0.5, 0] }), ball(0.11, [0.54, 1.4, -0.34]));
  const sun = k.group(k.root, [0, 0, 0]);
  const orb = k.group(sun, [1.35, 0.9, 0]);
  k.part(orb, k.light(0xffa312, 0xfff1ae, { glow: 1.5 }), ball(0.17));
  k.glow(orb, [0, 0, 0], 0.62, 0xffc23a, 0.9);
  k.glow(k.root, [0, 0, -0.8], 1.5, 0x5fb4ff, 0.3);
  k.dust(k.root, 12, 1.4, 0xfff0c4);
  k.tick((t) => {
    sun.rotation.y = Math.PI * 0.85 + Math.sin(t * 0.35) * 0.55;
  });
}

/** AWARD_RECITATION: a two-tier fountain pouring light. */
export function fountain(k: Kit) {
  const marble = k.matte(0xf4f0ea, { color2: 0x9fb8c8, glow: 0.04 });
  const gold = k.gold();
  k.part(k.root, marble, lathe([[0, -1.25], [0.5, -1.25], [0.34, -1.12], [0.2, -0.95], [0.44, -0.86], [1.12, -0.66], [1.2, -0.52], [1.06, -0.52], [0.9, -0.62], [0, -0.66]], 16));
  k.part(k.root, marble, lathe([[0, -0.66], [0.17, -0.6], [0.1, -0.3], [0.14, 0.02], [0.62, 0.2], [0.68, 0.32], [0.56, 0.32], [0.4, 0.24], [0, 0.22]], 16));
  k.part(k.root, gold, at(ring(1.13, 0.045, undefined, 16, 6), { r: [Math.PI / 2, 0, 0], p: [0, -0.52, 0] }), at(ring(0.62, 0.035, undefined, 16, 6), { r: [Math.PI / 2, 0, 0], p: [0, 0.32, 0] }), tube(0.05, 0.08, 0.34, [0, 0.4, 0], 8), ball(0.1, [0, 0.6, 0]));
  const water = k.light(0x0f8fd0, 0xbff9ff, { glow: 1.1, freq: 5 });
  k.part(k.root, water, tube(0.98, 0.98, 0.03, [0, -0.57, 0], 32), tube(0.52, 0.52, 0.03, [0, 0.28, 0], 24), tube(0.035, 0.05, 0.7, [0, 0.98, 0], 8));
  const jets = [];
  const drops: ReturnType<Kit["group"]>[] = [];
  const arcs: { a: number; from: number[]; vel: number[] }[] = [];
  for (let i = 0; i < 6; i++) {
    const a = (i / 6) * Math.PI * 2 + 0.2;
    arcs.push({ a, from: [0.0, 1.3], vel: [0.74, 1.1] });
    arcs.push({ a: a + 0.52, from: [0.66, 0.34], vel: [0.4, 0.9] });
  }
  const point = (arc: (typeof arcs)[number], s: number): [number, number, number] => {
    const r = arc.from[0] + arc.vel[0] * s;
    const y = arc.from[1] + (arc.from[0] ? 0.1 * s : 0.3 * s) - (arc.from[0] ? 0.96 : 1.28) * s * s;
    return [Math.sin(arc.a) * r, y, Math.cos(arc.a) * r];
  };
  for (const arc of arcs) jets.push(wire(Array.from({ length: 8 }, (_, i) => point(arc, i / 7)), 0.018, 14, 5));
  k.part(k.root, k.glass(0x6fe0ff, { color2: 0xffffff, opacity: 0.6 }), ...jets);
  const bead = k.light(0x8fe8ff, 0xffffff, { glow: 1.6 });
  for (let i = 0; i < arcs.length; i += 1) {
    const d = k.group();
    k.part(d, bead, ball(0.048, undefined, 8, 6));
    drops.push(d);
  }
  k.glow(k.root, [0, 1.35, 0], 0.55, 0x8fe8ff, 0.8);
  k.glow(k.root, [0, 0, -0.8], 1.6, 0x2aa8ff, 0.4);
  k.dust(k.root, 20, 1.3, 0xdffcff);
  k.tick((t) => drops.forEach((d, i) => d.position.set(...point(arcs[i], (t * 0.8 + i * 0.37) % 1))));
}

/** AWARD_COMPETITION: a golden cup with two handles and a star above it. */
export function championCup(k: Kit) {
  const cup = k.group();
  const gold = k.gold({ rough: 0.12 });
  k.part(cup, gold, lathe([[0, -0.52], [0.12, -0.5], [0.34, -0.3], [0.62, 0.02], [0.74, 0.46], [0.84, 0.82], [0.76, 0.84], [0.66, 0.48], [0, 0.3]], 40), lathe([[0, -1.0], [0.36, -0.98], [0.14, -0.86], [0.09, -0.66], [0.17, -0.56], [0, -0.52]], 24));
  const handle = (side: number) => wire([[0.66 * side, 0.66, 0], [1.08 * side, 0.7, 0], [1.14 * side, 0.34, 0], [0.86 * side, 0.02, 0], [0.46 * side, -0.14, 0]], 0.065, 32, 8);
  k.part(cup, gold, handle(1), handle(-1));
  k.part(cup, k.metal(0x2f4fd0, { rough: 0.18, pattern: 2, freq: 6 }), lathe([[0.66, 0.14], [0.715, 0.34], [0.755, 0.52]], 40), tube(0.46, 0.54, 0.34, [0, -1.17, 0], 8));
  k.part(cup, gold, at(ring(0.56, 0.035, undefined, 8, 6), { r: [Math.PI / 2, Math.PI / 8, 0], p: [0, -1.34, 0] }));
  const star = k.group(k.root, [0, 1.36, 0]);
  k.part(star, k.light(0xffb52e, 0xfff3b0, { glow: 1.45 }), slab(starShape(5, 0.4, 0.18), 0.12, 0.04));
  k.glow(star, [0, 0, -0.1], 0.8, 0xffc23a, 0.75);
  k.glow(k.root, [0, 0.1, -0.8], 1.7, 0x4a6cff, 0.45);
  k.dust(k.root, 20, 1.4, 0xfff0a8);
  k.tick((t) => {
    cup.rotation.y = Math.sin(t * 0.7) * 0.5;
    star.rotation.y = t * 1.3;
    star.position.y = 1.36 + 0.07 * Math.sin(t * 2);
  });
}

/** AWARD_MILESTONE: a crystal summit with a pennant planted on top. */
export function summitFlag(k: Kit) {
  const peak = (r: number, h: number, x: number, z: number) => at(new ConeGeometry(r, h, 5, 1).toNonIndexed(), { p: [x, -1.15 + h / 2, z] });
  k.part(k.root, k.gem(0x7a5cff, { color2: 0xc4b5fd }), peak(0.82, 1.66, 0, 0), peak(0.5, 0.92, -0.68, 0.14), peak(0.46, 0.7, 0.72, 0.22));
  k.part(k.root, k.matte(0xfdfbff, { glow: 0.28 }), at(new ConeGeometry(0.25, 0.5, 5, 1).toNonIndexed(), { p: [0, 0.28, 0], s: [1.04, 1, 1.04] }));
  k.part(k.root, k.gold(), at(ring(1.12, 0.05, undefined, 48), { r: [Math.PI / 2, 0, 0], p: [0, -1.18, 0] }), tube(0.032, 0.032, 1.06, [0, 1.02, 0], 8), ball(0.08, [0, 1.58, 0]));
  const flag = k.group(k.root, [0.03, 1.27, 0]);
  const cloth = sheet((u, v) => [u * 0.95, (v - 0.5) * 0.52 * (1 - u * 0.75), Math.sin(u * 7) * 0.09 * u], 24, 6);
  k.part(flag, k.metal(0xff5a3c, { rough: 0.3, double: true }), cloth);
  k.glow(k.root, [0, 0.45, 0.4], 0.45, 0xffffff, 0.55);
  k.glow(k.root, [0, -0.2, -0.8], 1.6, 0x8b6cff, 0.5);
  k.dust(k.root, 18, 1.35, 0xe9ddff);
  k.tick((t) => {
    flag.rotation.y = Math.sin(t * 2.1) * 0.24;
    flag.scale.y = 1 + 0.05 * Math.sin(t * 5.3);
  });
}
