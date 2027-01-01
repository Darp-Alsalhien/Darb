import { DataTexture, LinearFilter, LinearMipmapLinearFilter, RepeatWrapping, RGBAFormat } from "three";

type Light = { dir: [number, number, number]; color: [number, number, number]; size: number };

const LIGHTS: Light[] = [
  { dir: [-0.6, 0.65, 0.55], color: [3.6, 3.3, 2.8], size: 0.3 },
  { dir: [0.85, 0.15, 0.35], color: [0.5, 1.5, 1.8], size: 0.26 },
  { dir: [0.1, 0.95, -0.2], color: [2.4, 2.4, 2.6], size: 0.4 },
  { dir: [-0.9, -0.1, -0.35], color: [1.8, 0.7, 1.2], size: 0.3 },
  { dir: [0.45, -0.35, 0.8], color: [1.5, 0.95, 0.35], size: 0.2 },
  { dir: [0.2, 0.35, -0.9], color: [2.2, 1.6, 0.7], size: 0.22 },
  { dir: [0.0, 0.1, 1.0], color: [0.55, 0.55, 0.6], size: 0.55 },
];

/** A small studio made in code: soft boxes over a warm floor and a cool sky. Values are stored / 4. */
export function makeEnvironment(): DataTexture {
  const width = 256;
  const height = 128;
  const data = new Uint8Array(width * height * 4);
  const lights = LIGHTS.map((l) => {
    const n = Math.hypot(...l.dir);
    return { ...l, dir: l.dir.map((v) => v / n) };
  });
  for (let y = 0; y < height; y++) {
    const lat = ((y + 0.5) / height - 0.5) * Math.PI;
    for (let x = 0; x < width; x++) {
      const lon = ((x + 0.5) / width - 0.5) * Math.PI * 2;
      const d = [Math.cos(lat) * Math.cos(lon), Math.sin(lat), Math.cos(lat) * Math.sin(lon)];
      const up = d[1];
      const sky = Math.max(0, up);
      const floor = Math.max(0, -up);
      const horizon = Math.exp(-up * up * 30);
      const c = [
        0.1 + 0.16 * sky + 0.22 * floor + 0.35 * horizon,
        0.13 + 0.3 * sky + 0.13 * floor + 0.3 * horizon,
        0.17 + 0.42 * sky + 0.08 * floor + 0.24 * horizon,
      ];
      // Thin vertical strips give metals and gems crisp moving highlights.
      const strip = Math.pow(Math.max(0, Math.cos(lon * 5 + 0.7)), 24) * (1 - Math.abs(up)) * 0.9;
      for (const light of lights) {
        const cos = d[0] * light.dir[0] + d[1] * light.dir[1] + d[2] * light.dir[2];
        const angle = Math.acos(Math.min(1, Math.max(-1, cos)));
        const k = Math.exp(-Math.pow(angle / light.size, 4));
        for (let i = 0; i < 3; i++) c[i] += light.color[i] * k;
      }
      const o = (y * width + x) * 4;
      for (let i = 0; i < 3; i++) data[o + i] = Math.min(255, Math.round(((c[i] + strip) / 4) * 255));
      data[o + 3] = 255;
    }
  }
  const texture = new DataTexture(data, width, height, RGBAFormat);
  texture.wrapS = RepeatWrapping;
  texture.magFilter = LinearFilter;
  texture.minFilter = LinearMipmapLinearFilter;
  texture.generateMipmaps = true;
  texture.needsUpdate = true;
  return texture;
}
