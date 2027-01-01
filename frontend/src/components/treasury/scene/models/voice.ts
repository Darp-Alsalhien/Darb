import { at, ball, lathe, ring, tube, wire, type Kit } from "../kit";

/** FIRST_RECITATION: a sound wave frozen in glass. */
export function frozenWave(k: Kit) {
  const heights = [0.34, 0.8, 0.52, 1.28, 1.86, 1.06, 1.46, 0.62, 0.3];
  const glass = k.glass(0x2fd6e8, { color2: 0xbdf6ff, opacity: 0.34 });
  const core = k.light(0x17b7d4, 0xd9fdff, { glow: 1.25, freq: 5 });
  const bars = heights.map((h, i) => {
    const g = k.group(k.root, [(i - 4) * 0.245, 0, 0]);
    const profile = (r: number, len: number): [number, number][] => {
      const pts: [number, number][] = [];
      const straight = Math.max(len / 2 - r, 0);
      for (let s = 0; s <= 6; s++) {
        const a = -Math.PI / 2 + (s / 6) * (Math.PI / 2);
        pts.push([Math.cos(a) * r, -straight + Math.sin(a) * r]);
      }
      for (let s = 0; s <= 6; s++) {
        const a = (s / 6) * (Math.PI / 2);
        pts.push([Math.cos(a) * r, straight + Math.sin(a) * r]);
      }
      return pts;
    };
    k.part(g, core, lathe(profile(0.045, h - 0.1), 10));
    k.part(g, glass, lathe(profile(0.108, h), 16));
    return g;
  });
  k.part(k.root, k.silver(), at(tube(0.018, 0.018, 2.3, undefined, 8), { r: [0, 0, Math.PI / 2] }), ball(0.05, [-1.17, 0, 0]), ball(0.05, [1.17, 0, 0]));
  k.glow(k.root, [0, 0, -0.3], 1.25, 0x1fb8d8, 0.5);
  k.dust(k.root, 14, 1.25, 0xbdf6ff);
  k.tick((t) => bars.forEach((g, i) => (g.scale.y = 1 + 0.11 * Math.sin(t * 2.2 - i * 0.75))));
}

/** RECITATIONS_25: an echo coiled into a spiral of blue glass. */
export function echoSpiral(k: Kit) {
  const point = (s: number): [number, number, number] => {
    const a = s * Math.PI * 4.4 + 0.6;
    const r = 0.1 + s * s * 0.72 + s * 0.22;
    return [Math.cos(a) * r, Math.sin(a) * r, 0];
  };
  const path = Array.from({ length: 44 }, (_, i) => point(i / 43));
  const g = k.group();
  const beads = [];
  for (let i = 1; i <= 16; i++) {
    const s = i / 16;
    beads.push(ball(0.02 + 0.09 * s, point(s), 14, 10));
  }
  const shell = wire(path, 0.19, 120, 12);
  // Taper the glass tube from a point to a wide mouth.
  const position = shell.getAttribute("position");
  for (let i = 0; i < position.count; i++) {
    const seg = Math.floor(i / 13) / 120;
    const c = shell.parameters.path.getPointAt(seg);
    const w = 0.18 + 1.05 * seg;
    position.setXYZ(i, c.x + (position.getX(i) - c.x) * w, c.y + (position.getY(i) - c.y) * w, c.z + (position.getZ(i) - c.z) * w);
  }
  const end = point(1);
  k.part(g, k.glass(0x3f7bff, { color2: 0x9fd0ff, opacity: 0.4 }), shell);
  k.part(g, k.light(0x2f66ff, 0xc9e8ff, { glow: 1.2, freq: 3 }), ...beads);
  k.part(g, k.gold(), at(ring(0.24, 0.045, undefined, 32), { r: [Math.PI / 2, 0, Math.atan2(end[1], end[0])], p: end }), ball(0.07, point(0)));
  const halo = k.glow(g, [0, 0, -0.3], 1.3, 0x3a6cff, 0.55);
  k.dust(k.root, 14, 1.2, 0xc9e8ff);
  k.tick((t) => {
    g.rotation.z = Math.sin(t * 0.55) * 0.16;
    halo.uniforms.uIntensity.value = 0.5 + 0.15 * Math.sin(t * 2.4);
  });
}

/** RECITATIONS_100: a crystal bell of light, ringing in visible circles. */
export function crystalBell(k: Kit) {
  const swing = k.group(k.root, [0, 0.95, 0]);
  const bell = k.group(swing, [0, -0.95, 0]);
  const shell: [number, number][] = [
    [0.92, -0.62], [0.82, -0.55], [0.68, -0.4], [0.57, -0.12], [0.52, 0.2], [0.45, 0.45], [0.3, 0.6], [0.0, 0.66],
  ];
  k.part(bell, k.gem(0x6fb4ff, { color2: 0xdff2ff }), lathe(shell, 12));
  k.part(bell, k.glass(0x9fc8ff, { color2: 0xffffff, opacity: 0.1, rough: 0.02 }), lathe(shell.map(([x, y]) => [x * 1.07, y * 1.03]), 12).toNonIndexed());
  k.part(
    bell, k.gold({ pattern: 2, freq: 7 }),
    at(ring(0.92, 0.065, undefined, 56), { r: [Math.PI / 2, 0, 0], p: [0, -0.62, 0] }),
    at(ring(0.555, 0.032, undefined, 40), { r: [Math.PI / 2, 0, 0], p: [0, -0.02, 0] }),
    lathe([[0.3, 0.57], [0.26, 0.68], [0.12, 0.72], [0.09, 0.82], [0.0, 0.84]], 24),
    ring(0.15, 0.045, [0, 0.95, 0], 28),
  );
  const clapper = k.group(bell, [0, 0.55, 0]);
  k.part(clapper, k.silver(), tube(0.02, 0.02, 0.85, [0, -0.42, 0], 8));
  k.part(clapper, k.light(0xffc45a, 0xffffff, { glow: 1.5 }), ball(0.2, [0, -0.92, 0]));
  k.glow(clapper, [0, -0.92, 0], 0.65, 0xffd27a, 0.85);
  k.glow(bell, [0, -0.1, -0.5], 1.5, 0x7fb4ff, 0.6);
  const waves = [0, 1, 2].map(() => {
    const g = k.group(k.root, [0, -0.78, 0]);
    g.userData.air = true;
    k.part(g, k.light(0x6fc4ff, 0xffffff, { glow: 1.1 }), at(ring(1, 0.012, undefined, 64, 5), { r: [Math.PI / 2, 0, 0] }));
    return g;
  });
  k.dust(k.root, 26, 1.35, 0xffffff);
  k.tick((t) => {
    swing.rotation.z = Math.sin(t * 1.6) * 0.1;
    clapper.rotation.z = Math.sin(t * 1.6 - 1.1) * 0.17;
    waves.forEach((g, i) => {
      const s = (t * 0.45 + i / 3) % 1;
      g.position.y = -0.7 - s * 0.32;
      g.scale.setScalar(0.45 + s * 0.85);
      g.scale.y = Math.max(0.05, 1 - s);
    });
  });
}
