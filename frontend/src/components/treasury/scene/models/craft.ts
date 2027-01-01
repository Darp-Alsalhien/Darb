import { at, ball, lathe, outline, ring, slab, type Kit } from "../kit";

/** EXCELLENT_10: a brilliant-cut rose gem. */
export function cutGem(k: Kit) {
  const g = k.group();
  const body = lathe([[0, -1.0], [1.08, 0.16], [1.08, 0.24], [0.82, 0.55], [0.56, 0.7], [0, 0.7]], 10);
  k.part(g, k.gem(0xe60f62, { color2: 0xff5c9d }), body);
  k.glow(k.root, [0, 0, -0.8], 1.4, 0xff3d86, 0.5);
  const glints = [[-0.62, 0.52, 0.85], [0.7, 0.2, 0.9]].map(([x, y, z]) => k.glow(k.root, [x, y, z], 0.26, 0xffffff, 0.9));
  k.dust(k.root, 16, 1.3, 0xffc2da);
  k.tick((t) => {
    g.rotation.y = t * 0.5;
    g.position.y = 0.05 * Math.sin(t * 1.4);
    glints.forEach((s, i) => (s.uniforms.uIntensity.value = Math.pow(Math.max(0, Math.sin(t * 1.9 + i * 2.4)), 6) * 0.9 + 0.15));
  });
}

/** EXCELLENT_50: a sapphire held inside a turning eight-point star, with a second star behind. */
export function starGem(k: Kit) {
  const star = (outer: number, inner: number, hole: number) => {
    const points = (r1: number, r2: number) =>
      Array.from({ length: 16 }, (_, i) => {
        const a = (i / 16) * Math.PI * 2;
        const r = i % 2 ? r2 : r1;
        return [Math.sin(a) * r, Math.cos(a) * r] as [number, number];
      });
    const shape = outline(points(outer, inner));
    shape.holes.push(outline(points(hole * 1.12, hole).reverse()));
    return shape;
  };
  const front = k.group(k.root, [0, 0, 0.04]);
  k.part(front, k.gold({ rough: 0.14 }), slab(star(1.2, 0.86, 0.66), 0.1, 0.04));
  k.part(
    front, k.light(0x8fd8ff, 0xffffff, { glow: 1.4 }),
    ...Array.from({ length: 8 }, (_, i) => ball(0.07, [Math.sin((i / 8) * 6.283) * 1.02, Math.cos((i / 8) * 6.283) * 1.02, 0.11], 10, 8)),
  );
  const back = k.group(k.root, [0, 0, -0.18]);
  k.part(back, k.metal(0x4f74ff, { rough: 0.16 }), slab(star(1.16, 0.8, 0.62), 0.07, 0.03));
  const core = k.group();
  k.part(core, k.gem(0x2456ff, { color2: 0x6fd8ff }), at(lathe([[0, -0.34], [0.6, -0.04], [0.6, 0.04], [0.38, 0.28], [0, 0.28]], 8), { r: [Math.PI / 2, 0, 0] }));
  k.part(core, k.silver(), ring(0.62, 0.045, undefined, 8, 6));
  k.glow(k.root, [0, 0, -0.5], 1.6, 0x3b6cff, 0.6);
  k.dust(k.root, 18, 1.45, 0xbfe4ff);
  k.tick((t) => {
    front.rotation.z = t * 0.2;
    back.rotation.z = Math.PI / 8 - t * 0.2;
    core.rotation.y = Math.sin(t * 0.9) * 0.5;
    core.rotation.z = Math.PI / 8;
  });
}
