import type { ComponentType, RefObject } from "react";
import type { Vector3 } from "three";

export const PATH_WORLDS = ["VALLEY", "STARS", "GARDEN", "SEA", "SUMMIT"] as const;
export type PathWorld = (typeof PATH_WORLDS)[number];

export const STATIONS = 30;
/** Milestone stages: 0, then one at 5, 10, 15, 20, 25 and 30. */
export const stageOf = (completed: number) => Math.floor(completed / 5);

/** Streak tiers at 3, 7, 14 and 30 days; 0 hides the spirit. */
export function spiritTier(streak: number): number {
  if (!(streak >= 1)) return 0;
  return 1 + [3, 7, 14, 30].filter((days) => streak >= days).length;
}

export type StationState = "lit" | "next" | "dim";

export function clampCompleted(completed: number): number {
  if (Number.isNaN(completed)) return 0;
  return Math.min(STATIONS, Math.max(0, Math.floor(completed)));
}

export function stationState(index: number, completed: number): StationState {
  if (index < completed) return "lit";
  return index === completed ? "next" : "dim";
}

// --- flat (SVG) side -------------------------------------------------------

export type LayoutKind = "wide" | "tall" | "compact";
export type Point = { x: number; y: number };
/** Coordinates are in the SVG viewBox "0 0 width height". */
export type FlatLayout = { width: number; height: number; path: string; stations: Point[] };

export type FlatProps = {
  layout: FlatLayout;
  kind: LayoutKind;
  rtl: boolean;
  completed: number;
  stage: number;
};

export type FlatWorld = {
  layout: (kind: LayoutKind, rtl: boolean) => FlatLayout;
  /** Full static picture: an <svg> filling its parent. */
  Art: ComponentType<FlatProps>;
  /** Small animated card picture for the picker (SVG + CSS only). */
  Preview: ComponentType<{ completed: number; rtl: boolean }>;
};

// --- 3D side ---------------------------------------------------------------

export type PathLayout = {
  /** 30 station positions, first to last. */
  stations: Vector3[];
  /** Dense, evenly spaced polyline from station 0 to station 29. */
  line: Vector3[];
  /** Points the overview camera must keep in the frame. */
  bounds: Vector3[];
};

export type Shot = { position: Vector3; target: Vector3 };

export type CameraPlan<L extends PathLayout = PathLayout> = {
  fov: number;
  /** Downward viewing angle in radians. */
  pitch: (tall: boolean) => number;
  /** 0-1: how far the overview leans towards the current station. */
  lean?: number;
  /** Share of the frame kept free above the bounds (for sky). */
  headroom?: number;
  /** Replaces the default framing of all bounds. */
  overview?: (layout: L, current: Vector3, aspect: number) => Shot;
  /** Replaces the default arrival flight; u runs 0-1 along layout.line. */
  follow?: (layout: L, u: number, overview: Shot) => Shot;
  /** Replaces the default ceremony orbit around a station; u runs 0-1 over its 4 s. */
  closeUp?: (layout: L, station: number, u: number, overview: Shot) => Shot;
};

/** Uniform objects shared by reference: put them into any ShaderMaterial. */
export type SharedUniforms = {
  /** Seconds since the world mounted. */
  uTime: { value: number };
  /** Smoothed completed / 30. */
  uProgress: { value: number };
  /** Smoothed stage, 0-6. */
  uGrowth: { value: number };
  /** Drawing-buffer height / 600, to size gl_PointSize. */
  uPixel: { value: number };
};

/** Per-frame values, read inside useFrame. */
export type Live = {
  /** Arrival flight, 0-1. */
  arrival: number;
  /** Seconds into the lighting ceremony, or -1. */
  ceremony: number;
};

export type WorldProps<L extends PathLayout = PathLayout> = {
  layout: L;
  /** Lit stations. Held one back during a ceremony until ignition. */
  completed: number;
  stage: number;
  tall: boolean;
  rtl: boolean;
  /** 1, or 0.5 after the automatic quality step. */
  quality: number;
  uniforms: SharedUniforms;
  live: RefObject<Live>;
};

export type WorldDefinition<L extends PathLayout = PathLayout> = {
  build: (options: { tall: boolean; rtl: boolean }) => L;
  camera: CameraPlan<L>;
  /** Height above a station where its button and effects sit. */
  lift: (tall: boolean) => number;
  /** Colour of the ceremony and the streak spirit. */
  accent: string;
  Scene: ComponentType<WorldProps<L>>;
  Stations: ComponentType<WorldProps<L>>;
  /** Tones down the engine's ceremony effects for this world. */
  ceremony?: CeremonyStyle;
};

export type CeremonyStyle = {
  /** Shockwave rings on the ground. Default true. */
  rings?: boolean;
  /** 0-1: brightness of comet, flash, pillar, rings and sparks. Default 1. */
  strength?: number;
};

/** Keeps a world's own layout type while the engine sees the generic one. */
export function defineWorld<L extends PathLayout>(world: WorldDefinition<L>): WorldDefinition {
  return world as unknown as WorldDefinition;
}
