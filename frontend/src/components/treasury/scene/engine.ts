import { PerspectiveCamera, Scene, WebGLRenderer, WebGLRenderTarget, type DataTexture } from "three";

import { tierOf, type TreasureCode } from "../codes";
import { buildActor, type Actor } from "./actor";
import { makeEnvironment } from "./env";
import { makeUnlock } from "./unlock";

const FOV = 24;
const PITCH = 0.17;
const THUMB = 256;
/** The moment of each idle motion that makes the best still picture. */
const POSE: Partial<Record<TreasureCode, number>> = {
  RECITATIONS_100: 0.55, STREAK_7: 0.3, STREAK_30: 0.1, STREAK_100: 0.35, EXCELLENT_10: 0.55, EXCELLENT_50: 0,
  GOALS_5: 0.4, GOALS_20: 2.6, GOALS_ON_TIME_5: 1.9, JUZ_25: 0.6, JUZ_30: 0.2, PERFECT_WEEK: 2.02, COMEBACK: 1.45,
  ACTIVE_WEEKS_8: 0, JUZ_20: 0, AWARD_ATTENDANCE: 0, AWARD_COMPETITION: 0.25, AWARD_MILESTONE: 0.3,
};

// ---------------------------------------------------------------- the one renderer

/** Everything the treasury draws goes through this single WebGL context. */
let renderer: WebGLRenderer | null = null;
let target: WebGLRenderTarget | null = null;
let environment: DataTexture | null = null;
let releaseTimer = 0;
let failed = false;
let contexts = 0;
const costs: Partial<Record<TreasureCode, { calls: number; triangles: number }>> = {};

const env = () => (environment ??= makeEnvironment());

function onContextLost() {
  failed = true;
  for (const view of [...views]) view.onLost();
}

function acquire(): WebGLRenderer {
  window.clearTimeout(releaseTimer);
  if (!renderer) {
    renderer = new WebGLRenderer({ antialias: true, alpha: true, premultipliedAlpha: true });
    renderer.setClearColor(0x000000, 0);
    renderer.domElement.setAttribute("aria-hidden", "true");
    renderer.domElement.addEventListener("webglcontextlost", onContextLost);
    contexts++;
  }
  return renderer;
}

function releaseWhenIdle() {
  window.clearTimeout(releaseTimer);
  if (views.length || jobs.length) return;
  releaseTimer = window.setTimeout(() => {
    if (!renderer || views.length || jobs.length) return;
    renderer.domElement.removeEventListener("webglcontextlost", onContextLost);
    renderer.domElement.remove();
    target?.dispose();
    target = null;
    environment?.dispose();
    renderer.dispose();
    renderer.forceContextLoss();
    renderer = null;
    contexts--;
  }, 700);
}

function makeCamera(aspect: number, span: number): PerspectiveCamera {
  // `span` is how many units fit across the shorter side.
  const half = Math.tan((FOV * Math.PI) / 360);
  const distance = span / 2 / half;
  const fov = aspect >= 1 ? FOV : (Math.atan(half / aspect) * 360) / Math.PI;
  const camera = new PerspectiveCamera(fov, aspect, 0.1, 100);
  camera.position.set(0, Math.sin(PITCH) * distance, Math.cos(PITCH) * distance);
  camera.lookAt(0, 0, 0);
  return camera;
}

const pixelsPerUnit = (camera: PerspectiveCamera, height: number) => height / (2 * Math.tan((camera.fov * Math.PI) / 360));

// ---------------------------------------------------------------- still pictures

type Job = { code: TreasureCode; locked: boolean; progress: number; done: (url: string) => void; fail: (e: unknown) => void };
const jobs: Job[] = [];
const cache = new Map<string, Promise<string>>();
let working = false;

async function snapshot({ code, locked, progress }: Job): Promise<string> {
  const gl = acquire();
  target ??= new WebGLRenderTarget(THUMB, THUMB, { samples: 4 });
  const actor = buildActor(code, locked, progress, env());
  const scene = new Scene();
  scene.add(actor.holder);
  const camera = makeCamera(1, 2.52);
  actor.shared.uPixel.value = pixelsPerUnit(camera, THUMB);
  const time = POSE[code] ?? 1.1;
  actor.shared.uTime.value = time;
  actor.kit.update(time);
  gl.setRenderTarget(target);
  gl.clear();
  gl.render(scene, camera);
  costs[code] = { calls: gl.info.render.calls, triangles: gl.info.render.triangles };
  const pixels = new Uint8Array(THUMB * THUMB * 4);
  gl.readRenderTargetPixels(target, 0, 0, THUMB, THUMB, pixels);
  gl.setRenderTarget(null);
  actor.dispose();

  // WebGL gives premultiplied rows from the bottom up; a PNG wants straight alpha from the top down.
  const image = new ImageData(THUMB, THUMB);
  for (let y = 0; y < THUMB; y++) {
    for (let x = 0; x < THUMB; x++) {
      const from = ((THUMB - 1 - y) * THUMB + x) * 4;
      const to = (y * THUMB + x) * 4;
      const alpha = pixels[from + 3];
      for (let c = 0; c < 3; c++) image.data[to + c] = alpha ? Math.min(255, (pixels[from + c] * 255) / alpha) : 0;
      image.data[to + 3] = alpha;
    }
  }
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = THUMB;
  canvas.getContext("2d")!.putImageData(image, 0, 0);
  const blob = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/png"));
  if (!blob) throw new Error("toBlob failed");
  return URL.createObjectURL(blob);
}

async function work() {
  if (working) return;
  working = true;
  while (jobs.length) {
    const job = jobs[0];
    try {
      if (failed) throw new Error("WebGL context lost");
      job.done(await snapshot(job));
    } catch (error) {
      job.fail(error);
    }
    jobs.shift();
    // Give the page a turn between pictures.
    await new Promise((resolve) => window.setTimeout(resolve));
  }
  working = false;
  releaseWhenIdle();
}

/** A still picture of a treasure, drawn once per state and kept as an object URL. */
export function thumbnail(code: TreasureCode, locked: boolean, progress: number): Promise<string> {
  const step = locked ? Math.round(progress * 20) / 20 : 0;
  const key = `${code}|${locked}|${step}`;
  let entry = cache.get(key);
  if (!entry) {
    entry = new Promise<string>((done, fail) => {
      jobs.push({ code, locked, progress: step, done, fail });
    });
    entry.catch(() => cache.delete(key));
    cache.set(key, entry);
    window.setTimeout(work);
  }
  return entry;
}

// ---------------------------------------------------------------- live views

export type ViewOptions = {
  host: HTMLElement;
  code: TreasureCode;
  locked: boolean;
  progress: number;
  mode: "viewer" | "unlock";
  onReady: () => void;
  onLost: () => void;
};

export type View = {
  turn(yaw: number, pitch: number): void;
  hold(held: boolean): void;
  reset(): void;
  close(): void;
};

type Live = { onLost: () => void; suspend: () => void; resume: () => void };
/** The newest view owns the canvas; earlier ones wait with their fallback art. */
const views: Live[] = [];

export function openView(options: ViewOptions): View {
  const { host, code, mode } = options;
  if (failed) throw new Error("WebGL context lost");
  let actor: Actor | null = null;
  let effects: ReturnType<typeof makeUnlock> | null = null;
  const scene = new Scene();
  let camera = makeCamera(1, 2.6);
  let frame = 0;
  let started = 0;
  let previous = 0;
  let width = 0;
  let height = 0;
  let onScreen = true;
  let yaw = 0;
  let pitch = 0;
  let spin = 0;
  let held = false;
  let touched = -1e9;

  const draw = (now: number) => {
    frame = requestAnimationFrame(draw);
    const gl = renderer;
    if (!gl || !actor) return;
    const w = host.clientWidth;
    const h = host.clientHeight;
    if (!w || !h) return;
    if (w !== width || h !== height) {
      width = w;
      height = h;
      gl.setPixelRatio(Math.min(window.devicePixelRatio, 1.75));
      gl.setSize(w, h, false);
      camera = makeCamera(w / h, mode === "unlock" ? 4.1 : 2.55);
      actor.shared.uPixel.value = pixelsPerUnit(camera, h * gl.getPixelRatio());
    }
    const first = !started;
    if (first) started = previous = now;
    const t = (now - started) / 1000;
    const dt = Math.min(0.05, (now - previous) / 1000);
    previous = now;
    const time = t + (POSE[code] ?? 1.1);
    actor.shared.uTime.value = time;
    actor.kit.update(time);
    if (effects) effects.frame(t);
    else {
      if (!held) {
        yaw += spin * dt;
        spin *= Math.exp(-dt * 2.5);
      }
      // Left alone, it sways gently so that its depth and reflections show.
      const idle = Math.min(1, Math.max(0, (now - touched) / 1000 - 2));
      actor.holder.rotation.set(pitch, yaw + Math.sin(t * 0.6) * 0.28 * idle, 0, "XYZ");
    }
    gl.render(scene, camera);
    if (first) options.onReady();
  };

  const stop = () => {
    cancelAnimationFrame(frame);
    frame = 0;
  };
  const start = () => {
    if (!frame && views[views.length - 1] === live && onScreen && !document.hidden) frame = requestAnimationFrame(draw);
  };
  const visibility = () => (document.hidden ? stop() : start());
  const observer = new IntersectionObserver((entries) => {
    onScreen = entries[entries.length - 1].isIntersecting;
    if (onScreen) start();
    else stop();
  });

  const live: Live = {
    onLost: () => {
      stop();
      options.onLost();
    },
    suspend: stop,
    resume: () => {
      const gl = acquire();
      gl.setRenderTarget(null);
      host.appendChild(gl.domElement);
      width = 0;
      start();
    },
  };

  actor = buildActor(code, options.locked, options.progress, env());
  scene.add(actor.holder);
  if (mode === "unlock") {
    effects = makeUnlock(actor, tierOf(code));
    scene.add(effects.root);
  }
  views[views.length - 1]?.suspend();
  views.push(live);
  try {
    live.resume();
  } catch (error) {
    views.pop();
    actor.dispose();
    effects?.dispose();
    throw error;
  }
  document.addEventListener("visibilitychange", visibility);
  observer.observe(host);

  return {
    turn(dyaw, dpitch) {
      touched = previous;
      yaw += dyaw;
      pitch = Math.min(0.75, Math.max(-0.75, pitch + dpitch));
      spin = held ? dyaw * 30 : 0;
    },
    hold(value) {
      held = value;
      touched = previous;
    },
    reset() {
      yaw = pitch = spin = 0;
      touched = -1e9;
    },
    close() {
      stop();
      document.removeEventListener("visibilitychange", visibility);
      observer.disconnect();
      const owned = views[views.length - 1] === live;
      views.splice(views.indexOf(live), 1);
      if (owned) {
        if (renderer?.domElement.parentElement === host) renderer.domElement.remove();
        if (!failed) views[views.length - 1]?.resume();
      }
      actor?.dispose();
      effects?.dispose();
      actor = effects = null;
      releaseWhenIdle();
    },
  };
}

/** For checks: live contexts, live geometries, and what each treasure costs to draw. */
export function stageStats() {
  return {
    contexts,
    geometries: renderer?.info.memory.geometries ?? 0,
    views: views.length,
    queued: jobs.length,
    costs,
  };
}
