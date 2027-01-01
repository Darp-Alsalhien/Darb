import { at, ball, box, lathe, outline, ring, slab, tube, type Kit } from "../kit";

/** GOALS_5: an open brass compass with a restless needle. */
export function compass(k: Kit) {
  const brass = k.brass({ pattern: 1, freq: 9 });
  const base = k.group(k.root, [0, -0.34, 0.12]);
  base.rotation.x = 0.82;
  k.part(base, brass, lathe([[0, -0.24], [0.8, -0.24], [0.94, -0.1], [0.96, 0.08], [0.86, 0.1], [0.82, 0.02], [0, 0.02]], 48));
  k.part(base, k.matte(0xf4ead2, { glow: 0.12 }), tube(0.83, 0.83, 0.02, [0, 0.03, 0], 48));
  const marks = [];
  for (let i = 0; i < 16; i++) {
    const a = (i / 16) * Math.PI * 2;
    marks.push(box(0.028, 0.012, i % 4 === 0 ? 0.18 : 0.08, [0, 0.05, -0.68]).rotateY(a));
  }
  const rose = [];
  for (let i = 0; i < 4; i++) rose.push(at(slab(outline([[-0.09, 0], [0, 0.55], [0.09, 0]]), 0.004, 0), { r: [-Math.PI / 2, 0, 0] }).rotateY((i * Math.PI) / 2 + Math.PI / 4));
  k.part(base, k.matte(0x1d5960), ...marks, ...rose.map((r) => r.translate(0, 0.05, 0)));
  const needle = k.group(base, [0, 0.1, 0]);
  const half = () => at(slab(outline([[-0.11, 0], [0, 0.72], [0.11, 0]]), 0.02, 0.012), { r: [-Math.PI / 2, 0, 0] });
  k.part(needle, k.matte(0xe2432d, { glow: 0.25 }), half());
  k.part(needle, k.silver(), half().rotateY(Math.PI));
  k.part(needle, k.gold(), ball(0.09, [0, 0.04, 0]));

  // The lid stands open behind, its inside a mirror of teal enamel with a gold star.
  const lid = k.group(k.root, [0, 0.36, -0.5]);
  lid.rotation.x = -0.18;
  k.part(lid, k.brass(), at(lathe([[0, -0.1], [0.8, -0.08], [0.93, 0.02], [0.93, 0.1], [0.84, 0.1], [0.8, 0.04], [0, 0.04]], 48), { r: [Math.PI / 2, 0, 0] }), ring(0.14, 0.045, [0, 1.04, 0], 24), tube(0.07, 0.07, 0.16, [0, 0.93, 0], 12));
  k.part(lid, k.metal(0x1f8a86, { rough: 0.08 }), at(tube(0.81, 0.81, 0.02, undefined, 48), { r: [Math.PI / 2, 0, 0], p: [0, 0, 0.055] }));
  const star = [] as [number, number][];
  for (let i = 0; i < 16; i++) {
    const r = i % 2 ? 0.2 : 0.56;
    star.push([Math.sin((i / 16) * 6.283) * r, Math.cos((i / 16) * 6.283) * r]);
  }
  k.part(lid, k.gold(), slab(outline(star), 0.02, 0.01).translate(0, 0, 0.09));
  // The back of the lid carries an eight-point star inside two raised circles.
  k.part(lid, k.gold(), slab(outline(star), 0.02, 0.01).translate(0, 0, -0.12), ring(0.66, 0.025, [0, 0, -0.1], 48, 6), ring(0.8, 0.018, [0, 0, -0.085], 48, 5));
  k.glow(k.root, [0, -0.1, -0.7], 1.4, 0x35c8b4, 0.45);
  k.dust(k.root, 12, 1.25, 0xfff0c4);
  k.tick((t) => {
    needle.rotation.y = -0.7 + Math.sin(t * 1.3) * 0.35 + Math.sin(t * 3.7) * 0.08;
  });
}

/** GOALS_20: an astrolabe of nested rings turning on a stand. */
export function astrolabe(k: Kit) {
  const brass = k.brass({ rough: 0.18 });
  k.part(
    k.root, k.brass({ pattern: 3, freq: 2 }),
    lathe([[0, -1.45], [0.62, -1.45], [0.66, -1.34], [0.3, -1.24], [0.12, -1.1], [0.2, -0.98], [0.09, -0.88], [0.07, -0.72], [0, -0.72]], 32),
  );
  const head = k.group(k.root, [0, 0.24, 0]);
  head.rotation.z = -0.36;
  k.part(head, brass, ring(0.99, 0.085, undefined, 64), tube(0.022, 0.022, 2.4, undefined, 8), ball(0.08, [0, 1.2, 0]), ball(0.08, [0, -1.02, 0]));
  const ringOf = (r: number, mat: ReturnType<Kit["gold"]>, ticks: number) => {
    const g = k.group(head);
    k.part(
      g, mat, ring(r, 0.06, undefined, 56, 6),
      ...Array.from({ length: ticks }, (_, i) => box(0.05, 0.14, 0.05, [0, r, 0]).rotateZ((i / ticks) * 6.283)),
    );
    return g;
  };
  const a = ringOf(0.82, k.gold(), 12);
  const b = ringOf(0.62, k.metal(0x3fb3a7, { rough: 0.15 }), 8);
  const c = ringOf(0.43, k.silver(), 0);
  k.part(head, k.gem(0x1fc7a6, { color2: 0xaef7e4 }), ball(0.23, undefined, 10, 7));
  k.glow(head, [0, 0, -0.3], 1.3, 0x2fd0b0, 0.45);
  k.dust(k.root, 16, 1.35, 0xc8fff0);
  k.tick((t) => {
    a.rotation.set(t * 0.45, 0.5, 0);
    b.rotation.set(1.2, t * 0.65, 0);
    c.rotation.set(t * -0.8, t * 0.35, 0.6);
  });
}

/** GOALS_ON_TIME_5: an hourglass whose golden sand really runs. */
export function hourglass(k: Kit) {
  const wood = k.metal(0x8a4b2a, { rough: 0.3, pattern: 1, freq: 16 });
  const gold = k.gold();
  for (const y of [1.14, -1.14]) {
    k.part(k.root, wood, tube(0.82, 0.82, 0.18, [0, y, 0], 8));
    k.part(k.root, gold, at(ring(0.8, 0.035, undefined, 8, 6), { r: [Math.PI / 2, Math.PI / 8, 0], p: [0, y + Math.sign(y) * 0.1, 0] }), ball(0.13, [0, y + Math.sign(y) * 0.16, 0]));
  }
  const posts = [];
  for (let i = 0; i < 3; i++) {
    const a = (i / 3) * Math.PI * 2 + Math.PI / 3;
    const x = Math.sin(a) * 0.68;
    const z = Math.cos(a) * 0.68;
    posts.push(tube(0.05, 0.05, 2.12, [x, 0, z], 10), ball(0.095, [x, 0.55, z]), ball(0.095, [x, -0.55, z]), ball(0.11, [x, 0, z]));
  }
  k.part(k.root, gold, ...posts);
  const glass: [number, number][] = [
    [0.4, -1.05], [0.52, -0.86], [0.54, -0.64], [0.43, -0.4], [0.18, -0.17], [0.07, 0], [0.18, 0.17], [0.43, 0.4], [0.54, 0.64], [0.52, 0.86], [0.4, 1.05],
  ];
  k.part(k.root, k.glass(0x9fe8ff, { color2: 0xffffff, opacity: 0.14 }), lathe(glass, 28));
  const sand = k.light(0xc87408, 0xffd45a, { glow: 1.05, freq: 14 });
  const top = k.group(k.root, [0, 0.06, 0]);
  k.part(top, sand, lathe([[0, 0], [0.06, 0.04], [0.17, 0.14], [0.39, 0.36], [0.48, 0.55], [0.3, 0.5], [0, 0.4]], 24));
  const pile = k.group(k.root, [0, -1.04, 0]);
  k.part(pile, sand, lathe([[0, 0], [0.4, 0], [0.48, 0.12], [0.34, 0.24], [0.12, 0.46], [0, 0.54]], 24));
  const stream = k.group(k.root);
  k.part(stream, sand, tube(0.022, 0.028, 0.92, [0, -0.43, 0], 8));
  const grains = [0, 1, 2, 3].map(() => {
    const g = k.group();
    k.part(g, sand, ball(0.045, undefined, 8, 6));
    return g;
  });
  k.glow(k.root, [0, -0.6, 0], 0.9, 0xffa81f, 0.6);
  k.glow(k.root, [0, 0.4, 0], 0.7, 0xffb52e, 0.4);
  k.dust(k.root, 14, 1.3, 0xffe29a);
  k.tick((t) => {
    const flow = 0.5 + 0.5 * Math.sin(t * 0.25);
    top.scale.setScalar(1.02 - flow * 0.2);
    pile.scale.y = 0.82 + flow * 0.3;
    stream.scale.x = stream.scale.z = 1 + 0.3 * Math.sin(t * 17);
    grains.forEach((g, i) => {
      const s = (t * 1.6 + i / 4) % 1;
      g.position.set(Math.sin(i * 2.1) * 0.08 * s, -0.05 - s * 0.62, Math.cos(i * 3.3) * 0.08 * s);
    });
  });
}
