import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef } from "react";
import { Color, Group, InstancedBufferAttribute, InstancedMesh } from "three";

import { STATIONS, stationState, type WorldProps } from "../../engine/types";
import { GlowMaterial, setInstance, useDisposable } from "../../engine/three/gpu";
import type { GardenLayout } from "./layout";
import { Burst } from "./Life";
import { useGardenMaterial } from "./material";
import { bud, planter, sprout, TREES } from "./shapes";
import { treeOf } from "./species";

const BED = { lit: "#ffffff", next: "#ffffff", dim: "#aa9fc0" };

/** How many of the 30 stations carry each tree. */
const COUNTS = TREES.map((_, kind) => Array.from({ length: STATIONS }, (_, i) => treeOf(i)).filter((k) => k === kind).length);

export function Stations(props: WorldProps<GardenLayout>) {
  const { layout, completed, uniforms, live } = props;
  const beds = useRef<InstancedMesh>(null);
  const buds = useRef<InstancedMesh>(null);
  const trees = useRef<(InstancedMesh | null)[]>([]);
  const marker = useRef<Group>(null);
  const glow = useRef<InstancedMesh>(null);
  const before = useRef(completed);

  const bed = useDisposable(planter, []);
  const closed = useDisposable(bud, []);
  const young = useDisposable(sprout, []);
  const shapes = useDisposable(() => {
    const list = TREES.map((make, kind) => {
      const geometry = make();
      geometry.setAttribute("born", new InstancedBufferAttribute(new Float32Array(COUNTS[kind]).fill(-99), 1));
      return geometry;
    });
    return { list, dispose: () => list.forEach((g) => g.dispose()) };
  }, []);
  const stone = useGardenMaterial(uniforms);
  const gentle = useGardenMaterial(uniforms, { sway: 0.03 });
  const leafy = useGardenMaterial(uniforms, { sway: 0.012, grows: true });
  const next = completed < STATIONS ? completed : -1;
  const size = layout.scale < 1 ? 1.12 : 1;
  const grown = layout.scale < 1 ? 1.25 : 1.3;

  useLayoutEffect(() => {
    const fresh = completed === before.current + 1 && (live.current?.ceremony ?? -1) >= 0;
    before.current = completed;
    const colour = new Color();
    const used = TREES.map(() => 0);
    layout.stations.forEach((p, i) => {
      const state = stationState(i, completed);
      const kind = treeOf(i);
      const slot = used[kind]++;
      const turn: [number, number, number] = [0, ((i * 37) % 11) * 0.12 - 0.6, 0];
      const width = size * (state === "dim" ? 0.74 : state === "next" ? 1.08 : 1);
      if (beds.current) {
        setInstance(beds.current, i, p.x, 0, p.z, width);
        beds.current.setColorAt(i, colour.set(BED[state]));
      }
      if (buds.current) setInstance(buds.current, i, p.x, 0, p.z, state === "dim" ? size * 1.5 : 0, turn);
      const tree = trees.current[kind];
      if (!tree) return;
      setInstance(tree, slot, p.x, 0.36, p.z, state === "lit" ? grown : 0, turn);
      const born = tree.geometry.getAttribute("born") as InstancedBufferAttribute;
      if (fresh && i === completed - 1) born.setX(slot, uniforms.uTime.value);
      else if (state !== "lit") born.setX(slot, -99);
      born.needsUpdate = true;
    });
    for (const mesh of [beds.current, buds.current, ...trees.current]) {
      if (!mesh) continue;
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
  }, [layout, completed, size, grown, uniforms, live]);

  useLayoutEffect(() => {
    glow.current?.setColorAt(0, new Color("#d99a1c"));
    glow.current?.setColorAt(1, new Color("#ffe9a0"));
    if (glow.current?.instanceColor) glow.current.instanceColor.needsUpdate = true;
  }, [next]);

  useFrame(() => {
    const t = uniforms.uTime.value;
    const group = marker.current;
    if (!group) return;
    const pulse = 1 + 0.09 * Math.sin(t * 3);
    group.children[0].scale.setScalar(pulse);
    group.children[1].scale.setScalar(pulse);
    const mesh = glow.current;
    if (!mesh) return;
    setInstance(mesh, 0, 0, 1.2, 0, 4.6 * pulse);
    setInstance(mesh, 1, 0, 3.6, 0, [1.3, 6.5 * pulse, 1]);
    mesh.instanceMatrix.needsUpdate = true;
  });

  const at = useMemo(() => layout.stations[Math.max(0, next)], [layout, next]);

  return (
    <>
      <instancedMesh ref={beds} args={[bed, stone, STATIONS]} />
      <instancedMesh ref={buds} args={[closed, gentle, STATIONS]} />
      {shapes.list.map((geometry, kind) => (
        <instancedMesh
          key={kind}
          ref={(mesh) => {
            trees.current[kind] = mesh;
          }}
          args={[geometry, leafy, COUNTS[kind]]}
        />
      ))}
      {next >= 0 && (
        <group position={at}>
          <group ref={marker}>
            {/* Ring of light: gold with a white rim. */}
            <mesh position-y={0.34} rotation-x={-Math.PI / 2}>
              <ringGeometry args={[1.28, 1.62, 48]} />
              <meshBasicMaterial color="#ffc420" />
            </mesh>
            <mesh position-y={0.35} rotation-x={-Math.PI / 2}>
              <ringGeometry args={[1.62, 1.76, 48]} />
              <meshBasicMaterial color="#ffffff" />
            </mesh>
          </group>
          <mesh geometry={young} material={gentle} position-y={0.1} scale={size * 1.3} />
          <instancedMesh ref={glow} args={[undefined, undefined, 2]} frustumCulled={false} renderOrder={3}>
            <planeGeometry args={[1, 1]} />
            <GlowMaterial />
          </instancedMesh>
        </group>
      )}
      <Burst {...props} />
    </>
  );
}
