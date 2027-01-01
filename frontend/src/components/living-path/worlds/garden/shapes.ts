import {
  BoxGeometry,
  BufferGeometry,
  Color,
  ConeGeometry,
  CylinderGeometry,
  Euler,
  ExtrudeGeometry,
  Float32BufferAttribute,
  IcosahedronGeometry,
  LatheGeometry,
  Matrix4,
  Path,
  Quaternion,
  Shape,
  SphereGeometry,
  Vector2,
  Vector3,
} from "three";

import { seeded } from "../../engine/three/path";

type Triple = [number, number, number];
type Options = { at?: Triple; turn?: Triple; size?: number | Triple; glow?: number; bloom?: boolean };
type Part = [BufferGeometry, string, Options?];

/** One flat list of triangles with a colour, a glow and a "blossom only at the finale" mark per vertex. */
export function merge(parts: Part[]): BufferGeometry {
  const position: number[] = [];
  const normal: number[] = [];
  const tint: number[] = [];
  const fx: number[] = [];
  const colour = new Color();
  for (const [source, hex, { at = [0, 0, 0], turn = [0, 0, 0], size = 1, glow = 0, bloom = false } = {}] of parts) {
    const part = source.index ? source.toNonIndexed() : source.clone();
    part.applyMatrix4(
      new Matrix4().compose(
        new Vector3(...at),
        new Quaternion().setFromEuler(new Euler(...turn)),
        typeof size === "number" ? new Vector3(size, size, size) : new Vector3(...size),
      ),
    );
    const points = part.attributes.position;
    colour.set(hex);
    for (let i = 0; i < points.count; i++) {
      position.push(points.getX(i), points.getY(i), points.getZ(i));
      const n = part.attributes.normal;
      normal.push(n.getX(i), n.getY(i), n.getZ(i));
      tint.push(colour.r, colour.g, colour.b);
      fx.push(glow, bloom ? 1 : 0);
    }
    part.dispose();
  }
  for (const [source] of parts) source.dispose();
  const out = new BufferGeometry();
  out.setAttribute("position", new Float32BufferAttribute(position, 3));
  out.setAttribute("normal", new Float32BufferAttribute(normal, 3));
  out.setAttribute("tint", new Float32BufferAttribute(tint, 3));
  out.setAttribute("fx", new Float32BufferAttribute(fx, 2));
  return out;
}

const box = (w: number, h: number, d: number) => new BoxGeometry(w, h, d);
const rod = (top: number, bottom: number, h: number, sides = 8) => new CylinderGeometry(top, bottom, h, sides);
const ball = (r: number, detail = 1) => new IcosahedronGeometry(r, detail);
const lathe = (points: [number, number][], sides = 10) =>
  new LatheGeometry(points.map(([x, y]) => new Vector2(x, y)), sides);

/** Small spheres scattered over an ellipsoid: fruit and blossom. */
function scatter(seed: number, count: number, centre: Triple, radius: Triple, r: number, hex: string, glow: number, bloom = false): Part[] {
  const random = seeded(seed);
  return Array.from({ length: count }, (_, i) => {
    const y = 1 - (2 * (i + 0.5)) / count;
    const a = i * 2.4 + random();
    const flat = Math.sqrt(1 - y * y);
    return [
      ball(r * (0.8 + random() * 0.45), 0),
      hex,
      {
        at: [centre[0] + Math.cos(a) * flat * radius[0], centre[1] + y * radius[1], centre[2] + Math.sin(a) * flat * radius[2]],
        glow,
        bloom,
      },
    ] as Part;
  });
}

/** A palm frond or a leaf: a tapering strip that rises and then droops. */
function frond(length: number, width: number, rise: number, droop: number) {
  const vertices: number[] = [];
  const at = (t: number, side: number) => [t * length, t * rise - t * t * droop, side * width * Math.sin(Math.PI * Math.min(0.95, t + 0.06))];
  for (let i = 0; i < 6; i++) {
    const [a, b] = [i / 6, (i + 1) / 6];
    for (const side of [1, -1]) {
      const fold = width * 0.35;
      const [mid1, mid2] = [at(a, 0), at(b, 0)];
      mid1[1] += fold;
      mid2[1] += fold;
      vertices.push(...at(a, side), ...mid1, ...at(b, side), ...mid1, ...mid2, ...at(b, side));
    }
  }
  const strip = new BufferGeometry();
  strip.setAttribute("position", new Float32BufferAttribute(vertices, 3));
  strip.computeVertexNormals();
  return strip;
}

const trunk = (h: number, r = 0.13): Part => [rod(r * 0.7, r * 1.3, h, 7), "#9a6248", { at: [0, h / 2, 0] }];

function cypress() {
  return merge([
    trunk(0.6),
    [lathe([[0, 0.45], [0.4, 0.7], [0.56, 1.25], [0.45, 2], [0.25, 2.65], [0, 3.15]], 11), "#1f8a62"],
    [lathe([[0.48, 1], [0.4, 1.7], [0.14, 2.5], [0, 2.8]], 7), "#37b074", { turn: [0, 0.6, 0.05], at: [0.1, 0.05, 0.1] }],
    ...scatter(5, 16, [0, 1.5, 0], [0.54, 0.85, 0.54], 0.07, "#fff3a8", 0.9),
    ...scatter(17, 22, [0, 1.6, 0], [0.56, 1.05, 0.56], 0.11, "#ffb3d2", 0.55, true),
  ]);
}

function canopy(y: number, r: number, dark: string, light: string): Part[] {
  return [
    [ball(r, 2), dark, { at: [0, y, 0], size: [1, 0.88, 1] }],
    [ball(r * 0.66), light, { at: [-r * 0.45, y + r * 0.35, r * 0.3] }],
    [ball(r * 0.6), light, { at: [r * 0.5, y + r * 0.2, -r * 0.1] }],
    [ball(r * 0.55), dark, { at: [r * 0.15, y - r * 0.15, r * 0.55] }],
  ];
}

function orange() {
  return merge([
    trunk(1.2),
    ...canopy(1.65, 0.82, "#2f9a4c", "#62c257"),
    ...scatter(7, 15, [0, 1.68, 0], [0.94, 0.8, 0.94], 0.145, "#ff9a1f", 0.45),
    ...scatter(19, 26, [0, 1.75, 0], [0.96, 0.85, 0.96], 0.1, "#fffdf2", 0.6, true),
  ]);
}

function palm() {
  const parts: Part[] = [];
  for (let i = 0; i < 6; i++) {
    parts.push([rod(0.12 - i * 0.008, 0.16 - i * 0.008, 0.38, 7), i % 2 ? "#b07a52" : "#966343", { at: [Math.sin(i * 0.4) * 0.14, 0.18 + i * 0.34, 0] }]);
  }
  for (let i = 0; i < 10; i++) {
    parts.push([frond(1.35, 0.27, 0.95, 1.35), i % 2 ? "#2fae63" : "#79cc4c", { at: [0.1, 2.18, 0], turn: [0, i * 0.628, i % 2 ? 0.25 : 0] }]);
  }
  return merge([
    ...parts,
    ...scatter(11, 11, [0.1, 1.98, 0], [0.24, 0.2, 0.24], 0.12, "#ffc23a", 0.55),
    ...scatter(23, 20, [0.1, 2.45, 0], [0.8, 0.4, 0.8], 0.1, "#fff0b0", 0.7, true),
  ]);
}

function almond() {
  const puffs: [number, number, number, number, string][] = [
    [0, 1.75, 0, 0.62, "#ffc4da"], [-0.58, 1.5, 0.15, 0.44, "#ff9dc2"], [0.6, 1.55, -0.05, 0.46, "#ffaecd"],
    [0.2, 2.25, 0.1, 0.42, "#ffe2ee"], [-0.34, 2.1, -0.2, 0.4, "#ffd0e3"], [0.1, 1.45, 0.45, 0.38, "#ffb8d4"],
  ];
  return merge([
    trunk(1.25, 0.11),
    [rod(0.05, 0.08, 0.8, 6), "#9a6248", { at: [-0.25, 1.2, 0], turn: [0, 0, 0.75] }],
    [rod(0.05, 0.08, 0.8, 6), "#9a6248", { at: [0.25, 1.3, 0], turn: [0, 0, -0.75] }],
    ...puffs.map(([x, y, z, r, hex]) => [ball(r), hex, { at: [x, y, z], glow: 0.2 }] as Part),
    ...scatter(13, 24, [0, 1.8, 0], [0.92, 0.75, 0.75], 0.07, "#ffffff", 0.8),
    ...scatter(29, 16, [0, 1.95, 0], [1.05, 0.85, 0.85], 0.14, "#ff7fb0", 0.55, true),
  ]);
}

function pomegranate() {
  const fruit: Part[] = [[-0.55, 1.2, 0.55], [0.6, 1.35, 0.5], [0, 1.9, 0.62], [0.75, 1.65, -0.2], [-0.72, 1.7, 0.1], [0.1, 1.05, 0.72]].flatMap(
    ([x, y, z]) => [
      [ball(0.17), "#e6283c", { at: [x, y, z], glow: 0.35 }] as Part,
      [new ConeGeometry(0.075, 0.11, 6), "#ffb02e", { at: [x, y - 0.19, z], turn: [Math.PI, 0, 0], glow: 0.3 }] as Part,
    ],
  );
  return merge([
    trunk(0.8, 0.15),
    ...canopy(1.45, 0.74, "#1f7d5c", "#3fa565"),
    ...fruit,
    ...scatter(31, 24, [0, 1.55, 0], [0.88, 0.75, 0.88], 0.11, "#ff6f4d", 0.55, true),
  ]);
}

export const TREES = [cypress, orange, palm, almond, pomegranate];
export function bud() {
  return merge([
    [rod(0.05, 0.07, 0.35, 6), "#3f9a55", { at: [0, 0.45, 0] }],
    [lathe([[0, 0], [0.2, 0.12], [0.22, 0.3], [0.1, 0.5], [0, 0.6]], 8), "#b47f9f", { at: [0, 0.56, 0], size: [1.15, 1, 1.15] }],
    ...[0, 1, 2].map((i) => [frond(0.42, 0.13, 0.45, 0.15), "#5c9470", { at: [0, 0.52, 0], turn: [0, i * 2.1, 0.4] }] as Part),
  ]);
}

export function sprout() {
  return merge([
    [rod(0.06, 0.09, 1.1, 6), "#48ad55", { at: [0, 0.85, 0] }],
    ...[0, 1, 2, 3].map((i) => [frond(0.9, 0.3, 0.75, 0.55), i % 2 ? "#63c85a" : "#3fae62", { at: [0, 0.55 + (i % 2) * 0.3, 0], turn: [0, i * 1.57 + 0.5, 0], glow: 0.2 }] as Part),
    [lathe([[0, 0], [0.3, 0.16], [0.33, 0.42], [0.17, 0.68], [0, 0.85]], 9), "#ff6fa5", { at: [0, 1.3, 0], glow: 0.55 }],
    ...[0, 1, 2, 3, 4].map((i) => [frond(0.45, 0.17, 0.55, 0.1), "#ffc1d8", { at: [0, 1.36, 0], turn: [0, i * 1.256, 0.35], glow: 0.6 }] as Part),
  ]);
}

/** Eight-pointed planter: two squares, a tile band and soil. */
export function planter() {
  const parts: Part[] = [];
  for (const turn of [0, Math.PI / 4]) {
    parts.push(
      [box(1.62, 0.3, 1.62), "#fff1d8", { at: [0, 0.2, 0], turn: [0, turn, 0] }],
      [box(1.68, 0.11, 1.68), "#19b3b8", { at: [0, 0.19, 0], turn: [0, turn, 0], glow: 0.12 }],
    );
  }
  parts.push(
    [rod(0.72, 0.72, 0.06, 16), "#e8b64c", { at: [0, 0.37, 0], glow: 0.25 }],
    [rod(0.61, 0.61, 0.06, 16), "#5f9a4a", { at: [0, 0.39, 0] }],
  );
  return merge(parts);
}

/** A wall panel `w` wide and `h` high with a pointed arch cut out of it. */
function archPanel(w: number, h: number, depth: number) {
  const shape = new Shape();
  shape.moveTo(-w / 2, 0).lineTo(w / 2, 0).lineTo(w / 2, h).lineTo(-w / 2, h).closePath();
  const half = w * 0.36;
  const spring = h * 0.5;
  const hole = new Path();
  hole.moveTo(-half, 0.01).lineTo(-half, spring);
  hole.quadraticCurveTo(-half, h * 0.8, 0, h * 0.9);
  hole.quadraticCurveTo(half, h * 0.8, half, spring);
  hole.lineTo(half, 0.01).closePath();
  shape.holes.push(hole);
  return new ExtrudeGeometry(shape, { depth, bevelEnabled: false, curveSegments: 6 }).translate(0, 0, -depth / 2);
}

const dome = (r: number, at: Triple): Part[] => [
  [rod(r * 0.95, r * 0.95, 0.4, 16), "#fff1d8", { at }],
  [lathe([[r * 0.95, 0], [r * 1.08, r * 0.38], [r * 0.95, r * 0.75], [r * 0.55, r * 1.08], [r * 0.18, r * 1.3], [0, r * 1.55]], 18), "#17a9b4", { at: [at[0], at[1] + 0.2, at[2]], glow: 0.08 }],
  [rod(0.04, 0.07, 0.7, 6), "#f4bf3e", { at: [at[0], at[1] + 0.3 + r * 1.55 + 0.25, at[2]], glow: 0.5 }],
  [ball(0.16), "#ffd257", { at: [at[0], at[1] + 0.3 + r * 1.55 + 0.45, at[2]], glow: 0.7 }],
];

export function pavilion() {
  const parts: Part[] = [];
  for (const x of [-3, 0, 3]) {
    for (const z of [-1.7, 1.7]) {
      parts.push([archPanel(3, 3.5, 0.34), x ? "#ffe6c4" : "#fff3dc", { at: [x, 0.6, z] }]);
    }
  }
  for (const x of [-4.5, 4.5]) parts.push([archPanel(3.4, 3.5, 0.34), "#ffdcba", { at: [x, 0.6, 0], turn: [0, Math.PI / 2, 0] }]);
  parts.push(
    [box(9.6, 0.34, 4.2), "#19b3b8", { at: [0, 4.27, 0], glow: 0.1 }],
    [box(10, 0.16, 4.6), "#f4bf3e", { at: [0, 4.52, 0], glow: 0.3 }],
    ...dome(1.6, [0, 4.8, 0]),
    ...dome(0.75, [-3.6, 4.8, 0]),
    ...dome(0.75, [3.6, 4.8, 0]),
  );
  for (let i = -9; i <= 9; i++) parts.push([new ConeGeometry(0.17, 0.42, 4), "#fff1d8", { at: [i * 0.52, 4.8, 2.2] }]);
  return merge(parts);
}

/** The tiled terrace the pavilion stands on: there from the start. */
export function terrace() {
  const parts: Part[] = [
    [box(11.4, 0.3, 5.6), "#fff1d8", { at: [0, 0.15, 0] }],
    [box(10.4, 0.3, 4.7), "#19b3b8", { at: [0, 0.45, 0], glow: 0.08 }],
    [box(10, 0.04, 4.3), "#ffe3c0", { at: [0, 0.62, 0] }],
  ];
  for (const x of [-4.5, -1.5, 1.5, 4.5]) {
    for (const z of [-1.7, 1.7]) parts.push([rod(0.27, 0.33, 0.55, 8), "#f8d9b4", { at: [x, 0.88, z] }]);
  }
  return merge(parts);
}

export function basin() {
  return merge([
    [rod(2.35, 2.5, 0.45, 8), "#fff1d8", { at: [0, 0.22, 0] }],
    [rod(2.42, 2.42, 0.14, 8), "#19b3b8", { at: [0, 0.24, 0], glow: 0.1 }],
    [rod(2, 2, 0.04, 8), "#3fd0dc", { at: [0, 0.46, 0], glow: 0.3 }],
    [rod(0.18, 0.34, 1.1, 8), "#ffe6c4", { at: [0, 0.95, 0] }],
    [rod(0.9, 0.3, 0.3, 12), "#fff1d8", { at: [0, 1.6, 0] }],
    [rod(0.75, 0.75, 0.04, 12), "#3fd0dc", { at: [0, 1.76, 0], glow: 0.3 }],
    [ball(0.2), "#f4bf3e", { at: [0, 1.92, 0], glow: 0.6 }],
  ]);
}

/** The garden wall, the tiled plinth it stands on and the corner turrets. */
export function walls(halfW: number, zFront: number, zBack: number) {
  const depth = zFront - zBack;
  const middle = (zFront + zBack) / 2;
  const parts: Part[] = [
    [box(halfW * 2 + 0.8, 1.6, depth + 0.8), "#f0a98c", { at: [0, -0.85, middle] }],
    [box(halfW * 2 + 1.1, 0.34, depth + 1.1), "#19a7b4", { at: [0, -0.55, middle] }],
    [box(halfW * 2 + 1.3, 0.2, depth + 1.3), "#fff0d6", { at: [0, -0.1, middle] }],
    [box(halfW * 2 - 0.6, 1.3, depth - 0.6), "#c9708a", { at: [0, -2.3, middle] }],
    [box(halfW * 2 - 3, 0.9, depth - 3), "#8f5f9c", { at: [0, -3.4, middle] }],
  ];
  const run = (length: number, height: number, at: (along: number) => Triple, turn: number) => {
    const count = Math.max(1, Math.round(length / 2.3));
    const step = length / count;
    for (let i = 0; i < count; i++) {
      const [x, , z] = at(-length / 2 + step * (i + 0.5));
      const angle: Triple = [0, turn, 0];
      parts.push(
        [archPanel(step, height, 0.42), "#ffe3bd", { at: [x, 0, z], turn: angle }],
        [box(step, height * 0.86, 0.1), i % 2 ? "#e98f86" : "#f3a98a", { at: [x - Math.sin(turn) * 0.12, height * 0.43, z - Math.cos(turn) * 0.12], turn: angle }],
        [box(step + 0.02, 0.2, 0.62), "#19a7b4", { at: [x, height + 0.1, z], turn: angle, glow: 0.08 }],
        [new ConeGeometry(0.2, 0.42, 4), "#fff0d6", { at: [x, height + 0.4, z] }],
      );
    }
  };
  run(halfW * 2, 2.5, (a) => [a, 0, zBack], 0);
  run(depth, 1.15, (a) => [-halfW, 0, middle + a], Math.PI / 2);
  run(depth, 1.15, (a) => [halfW, 0, middle + a], -Math.PI / 2);
  for (const x of [-halfW, halfW]) {
    parts.push([box(0.5, 0.42, depth), "#fff0d6", { at: [x, 0.2, middle] }]);
    for (const [z, h] of [[zBack, 3.6], [zFront, 1]] as const) {
      parts.push(
        [rod(0.62, 0.72, h, 8), "#ffe3bd", { at: [x, h / 2, z] }],
        [rod(0.74, 0.74, 0.18, 8), "#19a7b4", { at: [x, h, z] }],
        [new SphereGeometry(0.62, 12, 6, 0, Math.PI * 2, 0, Math.PI / 2), "#f4bf3e", { at: [x, h + 0.06, z], size: [1, 1.2, 1], glow: 0.25 }],
      );
    }
  }
  // The front is a low kerb, so nothing hides the first beds.
  parts.push(
    [box(halfW * 2, 0.36, 0.5), "#fff0d6", { at: [0, 0.18, zFront] }],
    [box(halfW * 2, 0.1, 0.56), "#19a7b4", { at: [0, 0.4, zFront], glow: 0.08 }],
  );
  for (let x = -halfW + 2; x < halfW - 1; x += 2.3) parts.push([ball(0.19), "#f4bf3e", { at: [x, 0.58, zFront], glow: 0.3 }]);
  return merge(parts);
}

/** Wooden pergolas along both side walls. */
export function pergola(halfW: number, zFront: number, zBack: number) {
  const parts: Part[] = [];
  const from = zBack + 2.5;
  const to = zFront - 4;
  for (const side of [-1, 1]) {
    const x = side * (halfW - 0.75);
    for (let z = from; z <= to; z += 3) {
      parts.push(
        [rod(0.09, 0.11, 2.7, 6), "#fff0d6", { at: [x - 0.55, 1.35, z] }],
        [rod(0.09, 0.11, 2.7, 6), "#fff0d6", { at: [x + 0.55, 1.35, z] }],
        [box(1.55, 0.13, 0.18), "#b9694a", { at: [x, 2.72, z] }],
      );
    }
    for (const dx of [-0.45, 0, 0.45]) parts.push([box(0.1, 0.1, to - from + 1), "#b9694a", { at: [x + dx, 2.84, (from + to) / 2] }]);
  }
  return merge(parts);
}
