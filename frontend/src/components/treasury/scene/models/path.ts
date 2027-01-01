import { ConeGeometry, DodecahedronGeometry, Path, Shape, type BufferGeometry } from "three";

import { at, ball, box, lathe, outline, ring, sheet, slab, tube, wire, type Kit } from "../kit";

const leaf = (length: number, width: number, curl: number) =>
  sheet(
    (u, v) => {
      const w = Math.sin(Math.PI * Math.pow(u, 0.8)) * width * (v - 0.5);
      return [u * length, curl * u * u + Math.abs(v - 0.5) * width * 0.35, w];
    },
    16, 6,
  );

const onion = (r: number, h: number): [number, number][] => [
  [r * 0.86, 0], [r * 1.02, h * 0.16], [r, h * 0.34], [r * 0.82, h * 0.54], [r * 0.5, h * 0.7], [r * 0.2, h * 0.83], [r * 0.07, h * 0.93], [0, h],
];

/** JUZ_1: a seed of light, just opening, floating above its cradle. */
export function lightSeed(k: Kit) {
  const seed = k.group();
  const drop: [number, number][] = [[0, -0.55], [0.3, -0.48], [0.5, -0.24], [0.52, 0.04], [0.4, 0.34], [0.2, 0.62], [0.06, 0.86], [0, 0.98]];
  k.part(seed, k.light(0x9fdc2a, 0xfff7b0, { glow: 1.25, freq: 3 }), lathe(drop, 30));
  const husk = () =>
    sheet((u, v) => {
      const a = (v - 0.5) * 2.2;
      const r = 0.66 * Math.sin(Math.PI * (0.12 + u * 0.7)) * (1 - u * 0.12);
      return [Math.sin(a) * r, -0.64 + u * 1.05, Math.cos(a) * r];
    }, 12, 16);
  const huskMat = k.metal(0xb4742c, { rough: 0.3, double: true, pattern: 3, freq: 2 });
  const left = k.group(seed, [0, -0.6, 0]);
  const right = k.group(seed, [0, -0.6, 0]);
  k.part(left, huskMat, husk().rotateY(-Math.PI / 2 - 0.25).translate(0, 0.6, 0));
  k.part(right, huskMat, husk().rotateY(Math.PI / 2 + 0.25).translate(0, 0.6, 0));
  const cradle = k.group(k.root, [0, -0.98, 0]);
  k.part(cradle, k.gold(), at(ring(0.7, 0.035), { r: [Math.PI / 2, 0, 0] }), at(ring(0.46, 0.025), { r: [Math.PI / 2, 0, 0], p: [0, -0.14, 0] }));
  k.glow(seed, [0, 0.1, 0.1], 1.25, 0xd9ff5a, 0.7);
  const motes = k.group();
  k.part(motes, k.light(0xfff3a0, 0xffffff, { glow: 1.6 }), ball(0.06, [0.86, 0.2, 0], 8, 6), ball(0.045, [-0.8, -0.2, 0.2], 8, 6), ball(0.035, [0.1, 0.6, -0.84], 8, 6));
  k.dust(k.root, 14, 1.15, 0xf1ffb0);
  k.tick((t) => {
    seed.position.y = 0.07 * Math.sin(t * 1.3);
    left.rotation.z = 0.2 + 0.06 * Math.sin(t * 1.3);
    right.rotation.z = -0.2 - 0.06 * Math.sin(t * 1.3);
    motes.rotation.y = t * 0.8;
  });
}

/** JUZ_5: a sprout of jade with two broad leaves in a clay pot. */
export function sprout(k: Kit) {
  k.part(k.root, k.matte(0xd2683a, { color2: 0x8f3b22 }), lathe([[0, -1.25], [0.4, -1.25], [0.62, -0.66], [0.72, -0.62], [0.72, -0.48], [0.58, -0.46], [0.56, -0.56], [0, -0.56]], 32));
  k.part(k.root, k.gold(), at(ring(0.67, 0.028), { r: [Math.PI / 2, 0, 0], p: [0, -0.66, 0] }));
  k.part(k.root, k.matte(0x3a2416), at(ball(0.55, undefined, 20, 8), { s: [1, 0.2, 1], p: [0, -0.54, 0] }));
  const jade = k.metal(0x35c95a, { rough: 0.32, double: true });
  const stem = k.group(k.root, [0, -0.52, 0]);
  k.part(stem, k.matte(0x49b552, { glow: 0.1 }), wire([[0, 0, 0], [0.06, 0.4, 0], [-0.04, 0.85, 0], [0.02, 1.2, 0]], 0.07, 24, 8));
  const big = k.group(stem, [0, 0.72, 0]);
  const other = k.group(stem, [0, 0.98, 0]);
  k.part(big, jade, at(leaf(1.18, 0.74, 0.3), { r: [0.75, 0, 0.16] }));
  k.part(other, jade, at(leaf(1.04, 0.64, 0.34), { r: [0.75, 0, 0.3] }).rotateY(Math.PI));
  const vein = k.light(0x9dff5a, 0xf4ffc0, { glow: 0.9 });
  k.part(big, vein, at(wire([[0, 0, 0], [0.55, 0.1, 0], [1.1, 0.29, 0]], 0.018, 12, 5), { r: [0.75, 0, 0.16] }));
  k.part(other, vein, at(wire([[0, 0, 0], [0.5, 0.1, 0], [0.96, 0.32, 0]], 0.018, 12, 5), { r: [0.75, 0, 0.3] }).rotateY(Math.PI));
  const bud = k.group(stem, [0.02, 1.27, 0]);
  k.part(bud, k.light(0xffd24a, 0xfff6c0, { glow: 1.2 }), lathe([[0, -0.08], [0.13, 0.02], [0.12, 0.14], [0, 0.34]], 16));
  k.glow(bud, [0, 0.1, 0], 0.55, 0xffe066, 0.8);
  k.glow(k.root, [0, 0.1, -0.6], 1.45, 0x4be36a, 0.4);
  k.dust(k.root, 14, 1.3, 0xd5ffb0);
  k.tick((t) => {
    stem.rotation.z = Math.sin(t * 0.9) * 0.05;
    big.rotation.z = Math.sin(t * 1.5) * 0.09;
    other.rotation.z = -Math.sin(t * 1.5 + 0.9) * 0.09;
  });
}

function archPath(shape: Shape | Path, half: number, spring: number, top: number) {
  shape.lineTo(-half, spring);
  shape.quadraticCurveTo(-half, top - (top - spring) * 0.35, 0, top);
  shape.quadraticCurveTo(half, top - (top - spring) * 0.35, half, spring);
}

/** JUZ_10: a small gate with a pointed arch and light in the doorway. */
export function smallGate(k: Kit) {
  const wall = new Shape();
  wall.moveTo(-0.82, -1);
  wall.lineTo(-0.82, 0.86);
  wall.lineTo(0.82, 0.86);
  wall.lineTo(0.82, -1);
  wall.lineTo(0.5, -1);
  wall.lineTo(0.5, -0.14);
  wall.quadraticCurveTo(0.5, 0.36, 0, 0.66);
  wall.quadraticCurveTo(-0.5, 0.36, -0.5, -0.14);
  wall.lineTo(-0.5, -1);
  const stone = k.matte(0xf0c98a, { color2: 0xb9713f });
  k.part(k.root, stone, slab(wall, 0.34, 0.035), box(2.1, 0.14, 0.62, [0, -1.08, 0]), box(2.36, 0.12, 0.8, [0, -1.2, 0]));
  const merlons = [];
  for (let i = -2; i <= 2; i++) merlons.push(slab(outline([[-0.12, 0], [-0.12, 0.14], [0, 0.26], [0.12, 0.14], [0.12, 0]]), 0.3, 0.02).translate(i * 0.36, 0.89, 0));
  k.part(k.root, stone, ...merlons);
  const teal = k.matte(0x13a3a0, { color2: 0x0b6d76, glow: 0.08 });
  for (const x of [-1.0, 1.0]) {
    k.part(k.root, stone, tube(0.19, 0.22, 2.1, [x, 0.03, 0], 8));
    k.part(k.root, teal, at(lathe(onion(0.26, 0.5), 16), { p: [x, 1.14, 0] }));
    k.part(k.root, k.gold(), tube(0.25, 0.25, 0.09, [x, 1.1, 0], 8), ball(0.055, [x, 1.68, 0]));
  }
  const trim = new Shape();
  trim.moveTo(-0.58, -1);
  archPath(trim, 0.58, -0.14, 0.76);
  trim.lineTo(0.58, -1);
  const hole = new Path();
  hole.moveTo(-0.48, -1);
  archPath(hole, 0.48, -0.14, 0.63);
  hole.lineTo(0.48, -1);
  trim.holes.push(hole);
  k.part(k.root, k.gold(), slab(trim, 0.42, 0.012));
  const door = new Shape();
  door.moveTo(-0.5, -1);
  archPath(door, 0.5, -0.14, 0.66);
  door.lineTo(0.5, -1);
  k.part(k.root, k.light(0xff9d1f, 0xfff0b8, { glow: 1.15, freq: 2.2 }), slab(door, 0.04, 0).translate(0, 0, -0.08));
  k.glow(k.root, [0, -0.35, 0.25], 0.85, 0xffbf4a, 0.55);
  k.glow(k.root, [0, 0, -0.6], 1.6, 0x35b8c8, 0.3);
  k.dust(k.root, 14, 1.3, 0xffe6a8);
  // Sparks drift up through the doorway, and the light behind them breathes.
  const sparks = [0, 1, 2, 3, 4].map(() => {
    const g = k.group();
    g.userData.air = true;
    k.part(g, k.light(0xfff3a0, 0xffffff, { glow: 1.7 }), ball(0.035, undefined, 8, 6));
    return g;
  });
  const threshold = k.glow(k.root, [0, -0.55, 0.3], 0.55, 0xfff0b0, 0.6);
  k.tick((t) => {
    sparks.forEach((g, i) => {
      const s = (t * 0.28 + i / 5) % 1;
      g.position.set(Math.sin(i * 2.4 + t) * 0.24, -0.95 + s * 1.45, 0.24);
      g.scale.setScalar(Math.sin(Math.PI * s));
    });
    threshold.uniforms.uIntensity.value = 0.5 + 0.22 * Math.sin(t * 1.8);
  });
}

/** JUZ_15: a bridge of three arches over water of light, halfway across. */
export function bridge(k: Kit) {
  const deck = (x: number) => 0.34 - 0.2 * x * x;
  const body = new Shape();
  body.moveTo(-1.55, -0.62);
  body.lineTo(-1.55, deck(-1.55));
  for (let i = 1; i <= 20; i++) {
    const x = -1.55 + (3.1 * i) / 20;
    body.lineTo(x, deck(x));
  }
  body.lineTo(1.55, -0.62);
  const arch = (x: number, r: number, h: number) => {
    body.lineTo(x + r, -0.62);
    body.quadraticCurveTo(x + r, -0.62 + h, x, -0.62 + h);
    body.quadraticCurveTo(x - r, -0.62 + h, x - r, -0.62);
  };
  arch(1.0, 0.3, 0.52);
  arch(0, 0.45, 0.82);
  arch(-1.0, 0.3, 0.52);
  const stone = k.matte(0xe08a5a, { color2: 0x9c4a3a });
  k.part(k.root, stone, slab(body, 0.6, 0.03));
  const rail: [number, number, number][] = Array.from({ length: 9 }, (_, i) => {
    const x = -1.55 + (3.1 * i) / 8;
    return [x, deck(x) + 0.28, 0];
  });
  const posts = [];
  for (let i = 0; i <= 8; i++) posts.push(tube(0.035, 0.035, 0.28, [rail[i][0], rail[i][1] - 0.14, 0], 6));
  const gold = k.gold();
  for (const z of [0.27, -0.27]) k.part(k.root, gold, wire(rail, 0.045, 30, 6).translate(0, 0, z), ...posts.map((p) => p.clone().translate(0, 0, z)));
  posts.forEach((p) => p.dispose());
  const lamp = k.light(0xffc23a, 0xfff6c8, { glow: 1.6 });
  for (const x of [-1.55, 0, 1.55]) {
    const y = deck(x) + (x === 0 ? 0.72 : 0.56);
    k.part(k.root, gold, tube(0.028, 0.04, y - deck(x), [x, (y + deck(x)) / 2, 0.27], 8), at(new ConeGeometry(0.13, 0.14, 6), { p: [x, y + 0.2, 0.27] }));
    k.part(k.root, lamp, ball(0.1, [x, y + 0.07, 0.27], 10, 8));
    k.glow(k.root, [x, y + 0.07, 0.4], 0.38, 0xffc23a, 0.8);
  }
  const water = k.group(k.root, [0, -0.72, 0]);
  k.part(water, k.light(0x0a7fb8, 0x8ff6ff, { glow: 0.95, freq: 3 }), at(tube(1, 1, 0.05, undefined, 48), { s: [1.8, 1, 0.85] }));
  const ripples = [0, 1].map(() => {
    const g = k.group(water, [0, 0.05, 0]);
    k.part(g, k.light(0xbdf8ff, 0xffffff, { glow: 1.2 }), at(ring(0.4, 0.012, undefined, 40, 4), { r: [Math.PI / 2, 0, 0] }));
    return g;
  });
  k.glow(k.root, [0, -0.6, 0], 1.7, 0x24c8e8, 0.35);
  k.dust(k.root, 14, 1.5, 0xcffaff);
  k.tick((t) => {
    ripples.forEach((g, i) => {
      const s = (t * 0.35 + i / 2) % 1;
      g.scale.set(0.4 + s * 2.6, 1, 0.4 + s * 1.4);
      g.visible = s < 0.9;
    });
  });
}

/** JUZ_20: a great turquoise dome with golden ribs and lit windows. */
export function dome(k: Kit) {
  const stone = k.matte(0xf3e2bd, { color2: 0xc99c66 });
  k.part(
    k.root, stone,
    tube(0.9, 0.9, 0.56, [0, -0.62, 0], 16),
    tube(1.08, 1.14, 0.16, [0, -0.98, 0], 8),
    tube(1.24, 1.3, 0.14, [0, -1.12, 0], 8),
  );
  const windows = [];
  for (let i = 0; i < 16; i++) {
    const a = ((i + 0.5) / 16) * Math.PI * 2;
    const pane = slab(outline([[-0.07, -0.17], [0.07, -0.17], [0.07, 0.07], [0, 0.18], [-0.07, 0.07]]), 0.03, 0);
    windows.push(at(pane, { p: [0, -0.62, 0.89] }).rotateY(a));
  }
  k.part(k.root, k.light(0xffa526, 0xfff0b0, { glow: 1.3, freq: 3 }), ...windows);
  const profile = onion(1.02, 1.62);
  k.part(k.root, k.metal(0x14b8b0, { rough: 0.2, pattern: 2, freq: 3 }), at(lathe(profile, 40), { p: [0, -0.3, 0] }));
  const ribs = [];
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2;
    ribs.push(wire(profile.map(([r, y]) => [Math.sin(a) * (r + 0.012), y - 0.3, Math.cos(a) * (r + 0.012)]), 0.026, 28, 5));
  }
  const gold = k.gold();
  k.part(
    k.root, gold, ...ribs,
    at(ring(0.91, 0.055, undefined, 56), { r: [Math.PI / 2, 0, 0], p: [0, -0.32, 0] }),
    tube(0.03, 0.05, 0.36, [0, 1.46, 0], 8), ball(0.11, [0, 1.4, 0]), ball(0.07, [0, 1.58, 0]), ball(0.04, [0, 1.7, 0], 8, 6),
  );
  k.glow(k.root, [0, 1.6, 0.1], 0.42, 0xffe28a, 0.85);
  k.glow(k.root, [0, 0, -1], 1.7, 0x22d3c8, 0.4);
  k.dust(k.root, 18, 1.45, 0xfff0c4);
  // Eight lights circle the drum, one for each rib.
  const halo = k.group(k.root, [0, -0.2, 0]);
  halo.userData.air = true;
  k.part(
    halo, k.light(0xffd66b, 0xffffff, { glow: 1.6 }),
    ...Array.from({ length: 8 }, (_, i) => ball(0.045, [Math.sin((i / 8) * 6.283) * 1.25, Math.sin(i * 2.4) * 0.09, Math.cos((i / 8) * 6.283) * 1.25], 8, 6)),
  );
  const crownLight = k.glow(k.root, [0, 0.45, 1.05], 0.5, 0xbffcf5, 0.3);
  k.tick((t) => {
    halo.rotation.y = t * 0.5;
    crownLight.uniforms.uIntensity.value = 0.28 + 0.18 * Math.sin(t * 1.5);
  });
}

/** JUZ_25: a slender minaret with two balconies, its crown alight. */
export function minaret(k: Kit) {
  k.root.scale.set(1.25, 1, 1.25);
  const stone = k.matte(0xf6e7c4, { color2: 0xc58f5e });
  const teal = k.metal(0x1783c9, { rough: 0.24, pattern: 2, freq: 8 });
  const gold = k.gold();
  k.part(k.root, stone, tube(0.46, 0.52, 0.34, [0, -1.72, 0], 8), tube(0.25, 0.33, 1.5, [0, -0.82, 0], 12), tube(0.19, 0.22, 0.86, [0, 0.46, 0], 12), tube(0.13, 0.15, 0.4, [0, 1.19, 0], 10));
  k.part(k.root, teal, tube(0.3, 0.3, 0.2, [0, -1.0, 0], 12), tube(0.215, 0.22, 0.2, [0, 0.5, 0], 12), at(lathe(onion(0.27, 0.62), 20), { p: [0, 1.52, 0] }));
  for (const [y, r] of [[-0.04, 0.47], [0.95, 0.38]]) {
    k.part(k.root, stone, tube(r, r * 0.55, 0.18, [0, y - 0.07, 0], 16));
    const rails = [];
    for (let i = 0; i < 12; i++) rails.push(tube(0.016, 0.016, 0.15, [Math.sin((i / 12) * 6.283) * (r - 0.03), y + 0.09, Math.cos((i / 12) * 6.283) * (r - 0.03)], 5));
    k.part(k.root, gold, ...rails, at(ring(r - 0.03, 0.024, undefined, 32, 5), { r: [Math.PI / 2, 0, 0], p: [0, y + 0.17, 0] }));
  }
  k.part(k.root, gold, tube(0.2, 0.2, 0.08, [0, 1.43, 0], 16), tube(0.02, 0.03, 0.34, [0, 2.24, 0], 6), ball(0.07, [0, 2.2, 0]), ball(0.04, [0, 2.38, 0], 8, 6));
  const panes = [];
  for (const [y, r] of [[-1.34, 0.32], [-0.5, 0.265], [0.24, 0.205], [1.18, 0.14]])
    for (let i = 0; i < 4; i++) panes.push(at(box(0.075, 0.2, 0.02), { p: [0, y, r] }).rotateY((i / 4) * 6.283 + 0.3));
  k.part(k.root, k.light(0xffa81f, 0xfff3bd, { glow: 1.45 }), ...panes);
  const beacon = k.glow(k.root, [0, 1.25, 0.2], 0.8, 0xffcb52, 0.75);
  k.glow(k.root, [0, 2.3, 0.1], 0.36, 0xfff0b0, 0.85);
  const lights = k.group(k.root, [0, 1.18, 0]);
  k.part(lights, k.light(0xfff3a0, 0xffffff, { glow: 1.6 }), ball(0.05, [0.58, 0, 0], 8, 6), ball(0.05, [-0.58, 0.1, 0], 8, 6), ball(0.04, [0, -0.1, 0.58], 8, 6));
  k.dust(k.root, 16, 1.2, 0xfff0c4);
  k.tick((t) => {
    lights.rotation.y = t * 0.9;
    beacon.uniforms.uIntensity.value = 0.6 + 0.2 * Math.sin(t * 2);
  });
}

/** JUZ_30: a whole city of light on a floating rock, under a ring of stars. */
export function glowingCity(k: Kit) {
  const world = k.group();
  const rock = new ConeGeometry(1.5, 1.15, 9, 3);
  const p = rock.getAttribute("position");
  for (let i = 0; i < p.count; i++) {
    const y = p.getY(i);
    if (y < 0.55 && y > -0.55) {
      const n = 1 + 0.22 * Math.sin(p.getX(i) * 9 + y * 13) * Math.cos(p.getZ(i) * 7);
      p.setXYZ(i, p.getX(i) * n, y, p.getZ(i) * n);
    }
  }
  k.part(world, k.matte(0x57407a, { color2: 0x241a3d }), at(rock.toNonIndexed(), { r: [Math.PI, 0, 0], p: [0, -0.92, 0] }));
  k.part(world, k.matte(0x1f8a6a), tube(1.52, 1.5, 0.1, [0, -0.32, 0], 9));
  const gold = k.gold();
  k.part(world, gold, at(ring(1.5, 0.04, undefined, 64), { r: [Math.PI / 2, 0, 0], p: [0, -0.27, 0] }));
  const walls: BufferGeometry[] = [];
  const domes: BufferGeometry[] = [];
  const caps: BufferGeometry[] = [];
  const panes: BufferGeometry[] = [];
  const house = (x: number, z: number, w: number, h: number, top: "dome" | "spire" | "flat") => {
    walls.push(box(w, h, w, [x, -0.27 + h / 2, z]));
    if (top === "dome") domes.push(at(lathe(onion(w * 0.56, w * 0.85), 14), { p: [x, -0.27 + h, z] }));
    if (top === "spire") caps.push(at(new ConeGeometry(w * 0.72, w * 1.5, 8), { p: [x, -0.27 + h + w * 0.75, z] }));
    if (top === "flat") caps.push(box(w * 1.16, 0.06, w * 1.16, [x, -0.27 + h + 0.03, z]));
    for (let row = 0; row < Math.max(1, Math.floor(h / 0.24)); row++)
      for (const dx of w > 0.3 ? [-0.22, 0.22] : [0]) panes.push(box(0.06, 0.1, 0.02, [x + dx * w, -0.13 + row * 0.23, z + w / 2 + 0.005]));
  };
  house(0, -0.15, 0.62, 0.86, "flat");
  house(-0.62, 0.1, 0.34, 0.46, "dome");
  house(0.64, 0.12, 0.36, 0.56, "dome");
  house(-1.02, -0.1, 0.2, 1.12, "spire");
  house(1.04, -0.12, 0.2, 1.3, "spire");
  house(-0.44, -0.66, 0.18, 1.34, "spire");
  house(0.5, -0.7, 0.3, 0.8, "flat");
  house(-0.3, 0.62, 0.3, 0.26, "flat");
  house(0.3, 0.7, 0.26, 0.34, "dome");
  house(-0.9, 0.55, 0.22, 0.3, "flat");
  house(0.95, 0.55, 0.22, 0.24, "flat");
  house(0.02, 0.98, 0.2, 0.2, "dome");
  k.part(world, k.matte(0xffd99a, { color2: 0xc9744a, glow: 0.1 }), ...walls);
  k.part(world, k.metal(0x17c6bd, { rough: 0.18 }), ...domes);
  k.part(world, k.metal(0xd9516e, { rough: 0.25 }), ...caps);
  k.part(world, k.light(0xffb02e, 0xfff6c0, { glow: 1.7 }), ...panes);
  k.part(
    world, k.gold({ rough: 0.12, pattern: 3, freq: 2.6 }),
    at(lathe(onion(0.46, 0.82), 24), { p: [0, 0.65, -0.15] }),
    ball(0.09, [0, 1.52, -0.15]), ball(0.05, [0, 1.66, -0.15], 8, 6), tube(0.022, 0.022, 0.3, [0, 1.55, -0.15], 6),
  );
  const falls = k.light(0x0a86d8, 0x9fefff, { glow: 1, double: true, freq: 7 });
  k.part(world, falls, sheet((u, v) => [(v - 0.5) * 0.12 * (1 + u) + 0.62, -0.3 - u * u * 0.95, 1.3 + u * 0.14], 10, 3));
  const crown = k.group(world, [0, 0.55, 0]);
  crown.userData.air = true;
  crown.rotation.x = 0.22;
  k.part(crown, k.light(0xffd66b, 0xffffff, { glow: 1.5 }), at(ring(1.72, 0.022, undefined, 96, 5), { r: [Math.PI / 2, 0, 0] }), ...Array.from({ length: 12 }, (_, i) => at(new DodecahedronGeometry(0.09), { p: [Math.cos((i / 12) * 6.283) * 1.72, 0, Math.sin((i / 12) * 6.283) * 1.72] })));
  k.glow(world, [0, 0.45, -0.9], 2.1, 0x8b5cf6, 0.6);
  k.glow(world, [0, 0.8, -1.2], 2.2, 0xffc23a, 0.55, 2);
  k.glow(world, [0, 0.15, 0.9], 1.15, 0xffb83a, 0.35);
  k.glow(world, [0, 1.6, -0.1], 0.6, 0xffe28a, 0.9);
  k.dust(k.root, 46, 1.75, 0xfff0c4);
  k.tick((t) => {
    world.position.y = 0.05 * Math.sin(t * 0.9);
    world.rotation.y = Math.sin(t * 0.35) * 0.32;
    crown.rotation.y = t * 0.4;
  });
}
