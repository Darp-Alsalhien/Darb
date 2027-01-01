import { useFrame } from "@react-three/fiber";
import { useMemo, useRef } from "react";
import { AdditiveBlending, BufferGeometry, Color, DoubleSide, Float32BufferAttribute, Mesh, MathUtils } from "three";

import type { WorldProps } from "../../engine/types";
import { poke, useDisposable, useShader } from "../../engine/three/gpu";
import type { StarsLayout } from "./layout";
import { NEST, PATTERNS, ringPoint, type Segment } from "./ring";

type Props = WorldProps<StarsLayout>;

const TINTS = ["#ffd27a", "#7fe0e6", "#ff9ccc", "#b9a2ff", "#8fd0ff", "#ffe6a8"];

/** Each segment as a thin quad; `order` runs 0-1 through them, so the lines can draw themselves. */
function ribbons(segments: Segment[]) {
  const position: number[] = [];
  const offset: number[] = [];
  const order: number[] = [];
  const index: number[] = [];
  segments.forEach(([ax, ay, bx, by], i) => {
    const length = Math.hypot(bx - ax, by - ay) || 1;
    const nx = -(by - ay) / length;
    const ny = (bx - ax) / length;
    for (const [x, y, end] of [[ax, ay, 0], [bx, by, 1]]) {
      for (const across of [-1, 1]) {
        position.push(x, y, 0);
        offset.push(nx * across, ny * across, across);
        order.push((i + end) / segments.length);
      }
    }
    const v = i * 4;
    index.push(v, v + 2, v + 1, v + 1, v + 2, v + 3);
  });
  const geometry = new BufferGeometry();
  geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
  geometry.setAttribute("offset", new Float32BufferAttribute(offset, 3));
  geometry.setAttribute("order", new Float32BufferAttribute(order, 1));
  geometry.setIndex(index);
  return geometry;
}

function Pattern({ group, layout, completed, tall, uniforms }: Props & { group: number }) {
  const ref = useRef<Mesh>(null);
  const state = useRef({ align: 0, draw: 0, glow: 0, done: completed >= group * 5 + 5 });
  const box = useMemo(() => ({ draw: { value: 0 }, glow: { value: 0 }, width: { value: 0.05 }, align: { value: 0 } }), []);
  const geometry = useDisposable(() => ribbons(PATTERNS[group]), [group]);
  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uDraw: box.draw,
        uGlow: box.glow,
        uWidth: box.width,
        uAlign: box.align,
        uRing: { value: NEST[group] },
        uColour: { value: new Color(TINTS[group]) },
      },
      vertexShader: /* glsl */ `
        attribute vec3 offset;
        attribute float order;
        uniform float uWidth;
        varying float vOrder, vAcross;
        void main() {
          vOrder = order;
          vAcross = offset.z;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position + vec3(offset.xy * uWidth, 0.0), 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uDraw, uGlow, uAlign, uRing;
        uniform vec3 uColour;
        varying float vOrder, vAcross;
        void main() {
          float inked = vOrder > uDraw ? 0.45 : 1.0;
          float soft = exp(-vAcross * vAcross * 9.0) + 0.25 * (1.0 - abs(vAcross));
          // A bright pen tip while drawing, then a slow shimmer; at the end a wave crosses the rosette.
          float tip = smoothstep(0.06, 0.0, uDraw - vOrder) * step(vOrder, uDraw) * step(0.001, uDraw) * step(uDraw, 0.999);
          float shimmer = pow(0.5 + 0.5 * sin(vOrder * 25.0 - uTime * 1.3), 10.0) * 0.45;
          float wave = uAlign * pow(0.5 + 0.5 * sin(uRing * 9.0 - uTime * 2.4), 6.0);
          vec3 c = mix(uColour, vec3(1.0, 0.84, 0.5), uAlign * 0.45);
          c = mix(c, vec3(1.0), min(tip + wave * 0.5, 1.0));
          gl_FragColor = vec4(c, inked * soft * uGlow * (1.0 + shimmer + wave * 0.9 + tip * 1.5));
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
      side: DoubleSide,
    }),
    [group, uniforms],
  );

  // Apart: inside the arc of its own five stars.
  const home = useMemo(() => {
    const [x, y] = ringPoint(group * 5 + 2);
    return { x: x * layout.rx * 0.56 * layout.side, y: y * layout.ry * 0.56 };
  }, [group, layout]);

  useFrame((_, delta) => {
    const mesh = ref.current;
    if (!mesh) return;
    const step = Math.min(delta, 0.25);
    const s = state.current;
    const t = uniforms.uTime.value;
    const lit = completed - group * 5;
    const done = lit >= 5;
    // The group being memorized shows faintly, as far as it has come.
    const current = lit >= 0 && lit < 5;
    const draw = done ? 1 : current ? lit / 5 : 0;
    // A group completed before the student's eyes is drawn again, from the first line.
    if (done && !s.done) s.draw = 0;
    s.done = done;
    s.draw += MathUtils.clamp(draw - s.draw, -step, step * 0.45);
    s.align = MathUtils.clamp(s.align + (completed >= 30 ? step : -step) * 0.3, 0, 1);
    const a = MathUtils.smootherstep(s.align, 0, 1);
    s.glow = MathUtils.damp(s.glow, done ? 0.62 + a * 0.12 : current ? 0.38 : 0, 2.5, step);

    const scale = MathUtils.lerp(tall ? 2.3 : 2.9, layout.rosette * NEST[group], a);
    const bob = Math.sin(t * 0.35 + group * 1.9) * 0.25 * (1 - a);
    mesh.position.set(home.x * (1 - a), home.y * (1 - a) + bob, MathUtils.lerp(-4 - (group % 3), -5 - group * 0.12, a));
    mesh.scale.setScalar(scale);
    mesh.rotation.set(
      Math.sin(t * 0.23 + group) * 0.3 * (1 - a),
      Math.cos(t * 0.19 + group * 2) * 0.35 * (1 - a),
      t * (group % 2 ? -0.045 : 0.045) * layout.side,
    );
    mesh.visible = s.glow > 0.005;
    poke(box.draw, s.draw);
    poke(box.glow, s.glow);
    poke(box.align, a);
    poke(box.width, MathUtils.lerp(0.14, 0.11, a) / scale);
  });

  return <mesh ref={ref} geometry={geometry} material={material} frustumCulled={false} />;
}

export function Patterns(props: Props) {
  return (
    <>
      {PATTERNS.map((_, group) => (
        <Pattern key={group} group={group} {...props} />
      ))}
    </>
  );
}
