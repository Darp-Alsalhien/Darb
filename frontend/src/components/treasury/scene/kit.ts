import {
  BoxGeometry, BufferAttribute, BufferGeometry, CatmullRomCurve3, Color, CustomBlending, CylinderGeometry,
  DoubleSide, ExtrudeGeometry, Float32BufferAttribute, FrontSide, Group, LatheGeometry, Mesh, Object3D,
  OneFactor, OneMinusSrcAlphaFactor, PlaneGeometry, Points, Shape, ShaderMaterial, SphereGeometry,
  TorusGeometry, TubeGeometry, Vector2, Vector3, type DataTexture, type IUniform,
} from "three";

import { DUST_FRAGMENT, DUST_VERTEX, FRAGMENT, GLOW_FRAGMENT, GLOW_VERTEX, VERTEX } from "./shaders";

export type Shared = Record<
  "uTime" | "uAssemble" | "uFill" | "uMinY" | "uMaxY" | "uWave" | "uOrigin" | "uEnv" | "uPixel",
  IUniform
>;

export function makeShared(env: DataTexture): Shared {
  return {
    uTime: { value: 0 },
    uAssemble: { value: 1 },
    uFill: { value: 0 },
    uMinY: { value: -1 },
    uMaxY: { value: 1 },
    uWave: { value: 0 },
    uOrigin: { value: new Vector3() },
    uEnv: { value: env },
    uPixel: { value: 500 },
  };
}

type Look = {
  color?: number;
  color2?: number;
  rough?: number;
  glow?: number;
  opacity?: number;
  pattern?: 0 | 1 | 2 | 3;
  freq?: number;
  double?: boolean;
};

export type Surface = "METAL" | "GLASS" | "GEM" | "LIGHT" | "PEARL" | "MATTE" | "GHOST";

const premultiplied = {
  blending: CustomBlending,
  blendSrc: OneFactor,
  blendDst: OneMinusSrcAlphaFactor,
  transparent: true,
} as const;

// ---------------------------------------------------------------- geometry

type Placement = { p?: [number, number, number]; r?: [number, number, number]; s?: number | [number, number, number] };

export function at(geometry: BufferGeometry, { p, r, s }: Placement): BufferGeometry {
  if (s !== undefined) {
    if (typeof s === "number") geometry.scale(s, s, s);
    else geometry.scale(...s);
  }
  if (r) {
    geometry.rotateX(r[0]);
    geometry.rotateY(r[1]);
    geometry.rotateZ(r[2]);
  }
  if (p) geometry.translate(...p);
  return geometry;
}

export const box = (w: number, h: number, d: number, p?: [number, number, number]) => at(new BoxGeometry(w, h, d), { p });
export const ball = (r: number, p?: [number, number, number], w = 20, h = 14) => at(new SphereGeometry(r, w, h), { p });
export const tube = (r1: number, r2: number, h: number, p?: [number, number, number], seg = 20, open = false) =>
  at(new CylinderGeometry(r1, r2, h, seg, 1, open), { p });
export const ring = (r: number, thick: number, p?: [number, number, number], seg = 48, side = 8, arc = Math.PI * 2) =>
  at(new TorusGeometry(r, thick, side, seg, arc), { p });
export const lathe = (profile: [number, number][], seg = 32) =>
  new LatheGeometry(profile.map(([x, y]) => new Vector2(x, y)), seg);
export const wire = (points: [number, number, number][], r: number, seg = 32, side = 6, closed = false) =>
  new TubeGeometry(new CatmullRomCurve3(points.map((q) => new Vector3(...q)), closed), seg, r, side, closed);

export function outline(points: [number, number][]): Shape {
  return new Shape(points.map(([x, y]) => new Vector2(x, y)));
}

/** A flat shape given depth, centred on z. */
export function slab(shape: Shape, depth: number, bevel = 0.02, curve = 16): BufferGeometry {
  const geometry = new ExtrudeGeometry(shape, {
    depth,
    bevelEnabled: bevel > 0,
    bevelThickness: bevel,
    bevelSize: bevel,
    bevelSegments: 2,
    curveSegments: curve,
  });
  geometry.translate(0, 0, -depth / 2);
  return geometry;
}

/** A surface from a function of (u, v), for ribbons, leaves, petals and flags. */
export function sheet(fn: (u: number, v: number) => [number, number, number], nu: number, nv: number): BufferGeometry {
  const geometry = new PlaneGeometry(1, 1, nu, nv);
  const position = geometry.getAttribute("position") as BufferAttribute;
  const uv = geometry.getAttribute("uv") as BufferAttribute;
  for (let i = 0; i < position.count; i++) position.setXYZ(i, ...fn(uv.getX(i), uv.getY(i)));
  geometry.computeVertexNormals();
  return geometry;
}

const hash = (a: number, b: number, c: number) => {
  const v = Math.sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453;
  return v - Math.floor(v);
};

/**
 * Merges pieces into one non-indexed geometry (one draw call) and tags every triangle with the shard
 * it belongs to, so that the unlocking can break the object apart.
 */
function merge(pieces: BufferGeometry[], flat: boolean): BufferGeometry {
  const positions: number[] = [];
  const normals: number[] = [];
  for (const piece of pieces) {
    const loose = piece.index ? piece.toNonIndexed() : piece;
    if (flat) loose.computeVertexNormals();
    const p = loose.getAttribute("position").array;
    const n = loose.getAttribute("normal").array;
    for (let i = 0; i < p.length; i++) {
      positions.push(p[i]);
      normals.push(n[i]);
    }
    if (loose !== piece) loose.dispose();
    piece.dispose();
  }
  const count = positions.length / 3;
  const centers = new Float32Array(count * 3);
  const seeds = new Float32Array(count);
  const cell = 0.3;
  for (let t = 0; t < count; t += 3) {
    const key = [0, 1, 2].map((axis) =>
      Math.floor((positions[t * 3 + axis] + positions[t * 3 + 3 + axis] + positions[t * 3 + 6 + axis]) / 3 / cell),
    );
    const seed = hash(key[0], key[1], key[2]);
    for (let v = t; v < t + 3; v++) {
      centers.set([(key[0] + 0.5) * cell, (key[1] + 0.5) * cell, (key[2] + 0.5) * cell], v * 3);
      seeds[v] = seed;
    }
  }
  const out = new BufferGeometry();
  out.setAttribute("position", new Float32BufferAttribute(positions, 3));
  out.setAttribute("normal", new Float32BufferAttribute(normals, 3));
  out.setAttribute("aCenter", new BufferAttribute(centers, 3));
  out.setAttribute("aSeed", new BufferAttribute(seeds, 1));
  return out;
}

// ---------------------------------------------------------------- kit

/** Builds one treasure: its meshes, materials and lights, all disposable together. */
export class Kit {
  readonly root = new Group();
  private readonly materials: ShaderMaterial[] = [];
  private readonly geometries: BufferGeometry[] = [];
  private ticks: ((t: number) => void)[] = [];
  private ghost?: ShaderMaterial;
  private readonly shared: Shared;
  readonly locked: boolean;

  constructor(shared: Shared, locked: boolean) {
    this.shared = shared;
    this.locked = locked;
  }

  private make(surface: Surface, look: Look): ShaderMaterial {
    const s = this.shared;
    const glass = surface === "GLASS";
    const material = new ShaderMaterial({
      vertexShader: VERTEX,
      fragmentShader: FRAGMENT,
      defines: { [surface]: "" },
      uniforms: {
        uTime: s.uTime, uAssemble: s.uAssemble, uFill: s.uFill, uMinY: s.uMinY, uMaxY: s.uMaxY,
        uWave: s.uWave, uOrigin: s.uOrigin, uEnv: s.uEnv,
        uColor: { value: new Color(look.color ?? 0xffffff) },
        uColor2: { value: new Color(look.color2 ?? look.color ?? 0xffffff) },
        uRough: { value: look.rough ?? 0.2 },
        uGlow: { value: look.glow ?? (surface === "LIGHT" ? 1 : 0) },
        uOpacity: { value: look.opacity ?? 0.28 },
        uPattern: { value: look.pattern ?? 0 },
        uFreq: { value: look.freq ?? 4 },
      },
      side: look.double || glass ? DoubleSide : FrontSide,
    });
    if (glass || surface === "GHOST") Object.assign(material, premultiplied);
    if (glass) material.depthWrite = false;
    this.materials.push(material);
    return material;
  }

  metal = (color: number, look: Look = {}) => this.make("METAL", { color, ...look });
  glass = (color: number, look: Look = {}) => this.make("GLASS", { color, ...look });
  gem = (color: number, look: Look = {}) => this.make("GEM", { color, ...look });
  light = (color: number, color2: number, look: Look = {}) => this.make("LIGHT", { color, color2, ...look });
  pearl = (color: number) => this.make("PEARL", { color });
  matte = (color: number, look: Look = {}) => this.make("MATTE", { color, ...look });
  gold = (look: Look = {}) => this.metal(0xf2bd4c, { rough: 0.18, ...look });
  brass = (look: Look = {}) => this.metal(0xc08a3e, { rough: 0.24, ...look });
  silver = (look: Look = {}) => this.metal(0xc9d6de, { rough: 0.16, ...look });

  group(parent: Object3D = this.root, p?: [number, number, number]): Group {
    const group = new Group();
    if (p) group.position.set(...p);
    parent.add(group);
    return group;
  }

  /** One draw call: all pieces that share a material and move together. */
  part(parent: Object3D, material: ShaderMaterial, ...pieces: BufferGeometry[]): Mesh {
    const gem = "GEM" in material.defines;
    const geometry = merge(pieces, gem);
    this.geometries.push(geometry);
    if (this.locked) this.ghost ??= this.make("GHOST", {});
    const mesh = new Mesh(geometry, this.locked ? this.ghost : material);
    mesh.frustumCulled = false;
    if ("GLASS" in material.defines && !this.locked) mesh.renderOrder = 2;
    parent.add(mesh);
    return mesh;
  }

  /** A halo of light. Returns a setter for its strength. Locked treasures give no light yet. */
  glow(parent: Object3D, p: [number, number, number], size: number, color: number, intensity = 0.8, kind = 0) {
    const uniforms = {
      uColor: { value: new Color(color).convertLinearToSRGB() },
      uSize: { value: size },
      uIntensity: { value: intensity },
      uKind: { value: kind },
      uBehind: { value: p[2] < -0.25 ? p[2] : 0 },
      uTime: this.shared.uTime,
    };
    const material = new ShaderMaterial({
      vertexShader: GLOW_VERTEX,
      fragmentShader: GLOW_FRAGMENT,
      uniforms,
      depthWrite: false,
      ...premultiplied,
    });
    const geometry = new PlaneGeometry(2, 2);
    this.materials.push(material);
    this.geometries.push(geometry);
    const mesh = new Mesh(geometry, material);
    mesh.position.set(...p);
    mesh.renderOrder = 3;
    mesh.frustumCulled = false;
    mesh.userData.light = true;
    mesh.visible = !this.locked;
    parent.add(mesh);
    return { mesh, uniforms };
  }

  /** Twinkling motes around the object, or with `burst` the gold dust of an unlocking. */
  dust(parent: Object3D, count: number, radius: number, color: number, size = 0.09, burst = false) {
    const position = new Float32Array(count * 3);
    const data = new Float32Array(count * 4);
    for (let i = 0; i < count; i++) {
      const y = 1 - (2 * (i + 0.5)) / count;
      const r = Math.sqrt(1 - y * y);
      const a = i * 2.39996;
      const k = radius * (0.75 + 0.4 * hash(i, 1, 2));
      const dir = [Math.cos(a) * r, y, Math.sin(a) * r];
      position.set([dir[0] * k, dir[1] * k * 0.85, dir[2] * k * 0.6], i * 3);
      data.set([dir[0], dir[1], dir[2], hash(i, 3, 5)], i * 4);
    }
    const geometry = new BufferGeometry();
    geometry.setAttribute("position", new BufferAttribute(position, 3));
    geometry.setAttribute("aData", new BufferAttribute(data, 4));
    const uniforms = {
      uTime: this.shared.uTime,
      uPixel: this.shared.uPixel,
      uBurst: { value: burst ? 0 : -1 },
      uSize: { value: size },
      uColor: { value: new Color(color).convertLinearToSRGB() },
    };
    const material = new ShaderMaterial({
      vertexShader: DUST_VERTEX,
      fragmentShader: DUST_FRAGMENT,
      uniforms,
      depthWrite: false,
      ...premultiplied,
    });
    this.materials.push(material);
    this.geometries.push(geometry);
    const points = new Points(geometry, material);
    points.renderOrder = 4;
    points.frustumCulled = false;
    points.userData.light = true;
    points.visible = !this.locked;
    parent.add(points);
    return { points, uniforms };
  }

  tick(fn: (t: number) => void) {
    this.ticks.push(fn);
  }

  update(t: number) {
    for (const fn of this.ticks) fn(t);
  }

  dispose() {
    for (const geometry of this.geometries) geometry.dispose();
    for (const material of this.materials) material.dispose();
    this.root.clear();
    this.ticks = [];
  }
}
