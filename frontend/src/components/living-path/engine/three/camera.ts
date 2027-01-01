import { MathUtils, PerspectiveCamera, Vector3 } from "three";

import type { CameraPlan, PathLayout, Shot } from "../types";

const probe = new PerspectiveCamera();
const direction = new Vector3();
const projected = new Vector3();

export function orbit(target: Vector3, distance: number, pitch: number, yaw: number, out: Vector3) {
  direction.set(Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch));
  return out.copy(target).addScaledVector(direction, distance);
}

/** Frame all bounds, leaning a little towards the current station. */
export function frameAll(
  layout: PathLayout,
  current: Vector3,
  aspect: number,
  plan: CameraPlan,
  pitch: number,
): Shot {
  const centre = new Vector3();
  for (const point of layout.bounds) centre.add(point);
  centre.divideScalar(layout.bounds.length);
  const target = centre.clone().lerp(current, plan.lean ?? 0.16);
  const headroom = plan.headroom ?? 0.06;
  const halfTan = Math.tan(MathUtils.degToRad(plan.fov / 2));
  const position = new Vector3();
  let distance = 40;

  probe.fov = plan.fov;
  probe.aspect = aspect;
  probe.far = 2000;
  probe.updateProjectionMatrix();
  for (let i = 0; i < 14; i++) {
    probe.position.copy(orbit(target, distance, pitch, 0, position));
    probe.lookAt(target);
    probe.updateMatrixWorld();
    let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;
    for (const point of layout.bounds) {
      projected.copy(point).project(probe);
      minX = Math.min(minX, projected.x);
      maxX = Math.max(maxX, projected.x);
      minY = Math.min(minY, projected.y);
      maxY = Math.max(maxY, projected.y);
    }
    target.y += ((maxY + minY) / 2 + headroom) * distance * halfTan * 0.9;
    const fill = Math.max(
      Math.max(-minX, maxX) / 0.9,
      (maxY - minY) / 2 / (0.92 - headroom),
    );
    distance *= MathUtils.clamp(fill, 0.7, 1.4);
  }
  return { target, position: orbit(target, distance, pitch, 0, new Vector3()) };
}
