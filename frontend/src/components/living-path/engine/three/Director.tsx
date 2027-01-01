import { useFrame, useThree } from "@react-three/fiber";
import { useEffect, useMemo, useRef, type RefObject } from "react";
import { MathUtils, PerspectiveCamera, Vector3 } from "three";

import { STATIONS, stageOf, type Live, type PathLayout, type SharedUniforms, type Shot, type WorldDefinition } from "../types";
import { frameAll, orbit } from "./camera";
import { CEREMONY_SECONDS, IGNITE_AT } from "./Drama";
import { poke } from "./gpu";
import { lineAt } from "./path";

const SESSION_KEY = "darb-living-path-arrived";
const FULL_ARRIVAL = 3;
const SHORT_ARRIVAL = 0.8;

/** Whether the full arrival is still owed this browser session. */
function claimArrival(): number {
  try {
    if (sessionStorage.getItem(SESSION_KEY)) return SHORT_ARRIVAL;
    sessionStorage.setItem(SESSION_KEY, "1");
  } catch {
    // Storage can be blocked; then every visit gets the full flight.
  }
  return FULL_ARRIVAL;
}

type Props = {
  world: WorldDefinition;
  layout: PathLayout;
  tall: boolean;
  completed: number;
  /** A ceremony is waiting to be played. */
  held: boolean;
  /** Called with the station index when a ceremony starts. */
  onCeremony: (station: number) => void;
  onIgnite: () => void;
  onCeremonyEnd: () => void;
  onReady: () => void;
  onSlow: () => void;
  uniforms: SharedUniforms;
  live: RefObject<Live>;
  pointerArea: HTMLElement | null;
  buttons: RefObject<(HTMLButtonElement | null)[]>;
};

/** Owns time, camera, parallax, button projection and the quality check. */
export function Director({
  world, layout, tall, completed, held, onCeremony, onIgnite, onCeremonyEnd, onReady, onSlow,
  uniforms, live, pointerArea, buttons,
}: Props) {
  const width = useThree((state) => state.size.width);
  const height = useThree((state) => state.size.height);
  const aspect = width / height;
  const plan = world.camera;
  const pitch = plan.pitch(tall);
  const current = Math.min(completed, STATIONS - 1);

  const overview = useMemo<Shot>(() => {
    const at = layout.stations[current];
    return plan.overview?.(layout, at, aspect) ?? frameAll(layout, at, aspect, plan, pitch);
  }, [layout, current, aspect, plan, pitch]);

  const pointer = useRef({ x: 0, y: 0 });
  const clock = useRef({
    frames: 0,
    time: 0,
    arrival: 0,
    duration: 0,
    ceremony: -1,
    station: 0,
    ignited: false,
    wasHeld: false,
    slowTime: 0,
    slowFrames: 0,
  });
  const eased = useRef({ x: 0, y: 0, position: new Vector3(), target: new Vector3() });
  const scratch = useRef({ a: new Vector3(), b: new Vector3(), c: new Vector3() });

  useEffect(() => {
    if (!pointerArea) return;
    const move = (event: PointerEvent) => {
      const rect = pointerArea.getBoundingClientRect();
      pointer.current.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
      pointer.current.y = ((event.clientY - rect.top) / rect.height) * 2 - 1;
    };
    const reset = () => {
      pointer.current.x = 0;
      pointer.current.y = 0;
    };
    const skip = () => {
      const c = clock.current;
      if (c.duration) c.arrival = c.duration;
    };
    pointerArea.addEventListener("pointermove", move, { passive: true });
    pointerArea.addEventListener("pointerdown", move, { passive: true });
    pointerArea.addEventListener("pointerleave", reset);
    pointerArea.addEventListener("pointercancel", reset);
    window.addEventListener("pointerdown", skip, true);
    window.addEventListener("keydown", skip, true);
    return () => {
      pointerArea.removeEventListener("pointermove", move);
      pointerArea.removeEventListener("pointerdown", move);
      pointerArea.removeEventListener("pointerleave", reset);
      pointerArea.removeEventListener("pointercancel", reset);
      window.removeEventListener("pointerdown", skip, true);
      window.removeEventListener("keydown", skip, true);
    };
  }, [pointerArea]);

  useFrame(({ camera, viewport }, delta) => {
    const c = clock.current;
    // Capped so a resumed tab does not jump; still real time down to 4 fps.
    const step = Math.min(delta, 0.25);
    c.time += step;
    c.frames += 1;
    poke(uniforms.uTime, c.time);
    poke(uniforms.uPixel, (height * viewport.dpr) / 600);
    const settle = 1 - Math.exp(-3 * step);
    poke(uniforms.uProgress, MathUtils.lerp(uniforms.uProgress.value, completed / STATIONS, settle));
    poke(uniforms.uGrowth, MathUtils.lerp(uniforms.uGrowth.value, stageOf(completed), settle));

    // Quality step: mean frame time above 24 ms over 2 s.
    if (delta < 0.5 && c.frames > 10) {
      c.slowTime += delta;
      c.slowFrames += 1;
      if (c.slowTime >= 2) {
        if (c.slowTime / c.slowFrames > 0.024) onSlow();
        c.slowTime = 0;
        c.slowFrames = 0;
      }
    }

    if (c.frames === 2) {
      c.duration = claimArrival();
      onReady();
    }
    if (c.duration) c.arrival = Math.min(c.duration, c.arrival + step);
    const t = c.duration ? c.arrival / c.duration : 0;
    
    const { a, b } = scratch.current;
    const position = scratch.current.c;
    const target = a;

    if (c.duration === SHORT_ARRIVAL || (c.duration === 0 && hasArrived())) {
      const away = (1 - t) ** 3;
      target.copy(overview.target);
      position.copy(overview.position).sub(overview.target).multiplyScalar(1 + 0.2 * away).add(overview.target);
    } else {
      // Full flight along the walked path, then out to the overview.
      const u = (current / (STATIONS - 1)) * MathUtils.smootherstep(Math.min(1, t / 0.8), 0, 1);
      if (plan.follow) {
        const shot = plan.follow(layout, u, overview);
        target.copy(shot.target);
        position.copy(shot.position);
      } else {
        lineAt(layout.line, u + 0.03, target);
        target.y += world.lift(tall);
        const distance = overview.position.distanceTo(overview.target) * (tall ? 0.34 : 0.3);
        const side = layout.line[layout.line.length - 1].x > layout.line[0].x ? 1 : -1;
        orbit(target, distance, pitch * 0.62, side * 0.55 * Math.cos(Math.PI * t), position);
      }
      const out = MathUtils.smoothstep(t, 0.55, 1);
      target.lerp(overview.target, out);
      position.lerp(overview.position, out);
    }

    // Lighting ceremony. A new celebration replaces one that is still playing.
    if (held && !c.wasHeld) c.ceremony = -1;
    c.wasHeld = held;
    if (held && c.ceremony < 0 && t >= 1) {
      c.ceremony = 0;
      c.ignited = false;
      // While held, `completed` is one short of the new station count.
      c.station = Math.min(completed, STATIONS - 1);
      onCeremony(c.station);
    } else if (c.ceremony >= 0) {
      c.ceremony += step;
      if (!c.ignited && c.ceremony >= IGNITE_AT) {
        c.ignited = true;
        onIgnite();
      }
      if (c.ceremony >= CEREMONY_SECONDS) {
        c.ceremony = -1;
        onCeremonyEnd();
      }
    }
    Object.assign(live.current, { arrival: t, ceremony: c.ceremony });
    if (c.ceremony >= 0) {
      const s = c.ceremony;
      const weight = MathUtils.smoothstep(s, 0.1, 1.2) * (1 - MathUtils.smoothstep(s, 3.1, CEREMONY_SECONDS));
      let shot = plan.closeUp?.(layout, c.station, s / CEREMONY_SECONDS, overview);
      if (!shot) {
        b.copy(layout.stations[c.station]);
        b.y += world.lift(tall) * 1.6;
        const distance = overview.position.distanceTo(overview.target) * (tall ? 0.36 : 0.32);
        const yaw = -0.7 + (s / CEREMONY_SECONDS) * 1.5;
        shot = { target: b, position: orbit(b, distance, pitch * 0.7, yaw, new Vector3()) };
      }
      target.lerp(shot.target, weight);
      position.lerp(shot.position, weight);
    }

    const state = eased.current;
    const follow = c.frames <= 2 ? 1 : 1 - Math.exp(-9 * step);
    state.position.lerp(position, follow);
    state.target.lerp(target, follow);
    const drift = 1 - Math.exp(-4 * step);
    state.x += (pointer.current.x - state.x) * drift;
    state.y += (pointer.current.y - state.y) * drift;

    // Parallax: swing the camera a little around its target.
    camera.position.copy(state.position).sub(state.target);
    const radius = camera.position.length();
    const yaw = Math.atan2(camera.position.x, camera.position.z) + state.x * 0.06;
    const tilt = Math.asin(camera.position.y / radius) + state.y * 0.03;
    orbit(state.target, radius, tilt, yaw, camera.position);
    camera.lookAt(state.target);
    const perspective = camera as PerspectiveCamera;
    if (perspective.aspect !== aspect || perspective.fov !== plan.fov) {
      perspective.aspect = aspect;
      perspective.fov = plan.fov;
      perspective.updateProjectionMatrix();
    }
    camera.updateMatrixWorld();

    const lift = world.lift(tall);
    layout.stations.forEach((station, i) => {
      const button = buttons.current[i];
      if (!button) return;
      b.copy(station);
      b.y += lift;
      b.project(camera);
      // A station behind the camera would mirror into view.
      button.style.left = `${b.z > 1 ? -100 : (b.x + 1) * 50}%`;
      button.style.top = `${(1 - b.y) * 50}%`;
    });
  }, -1);

  return null;
}

/** Before the second frame: has this session already seen the flight? */
function hasArrived(): boolean {
  try {
    return sessionStorage.getItem(SESSION_KEY) !== null;
  } catch {
    return false;
  }
}
