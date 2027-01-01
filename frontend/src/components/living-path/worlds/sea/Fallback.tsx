import { useId } from "react";

import { flatPath } from "../../engine/flat";
import { stageOf, stationState, type FlatProps, type Point } from "../../engine/types";
import { CARD, HORIZON, TOWER } from "./spec";

/** Deterministic 0-1 numbers, so every visit looks the same. */
const rnd = (n: number) => Math.abs(Math.sin(n * 91.7 + 13.1) * 43758.5) % 1;
const list = (n: number) => Array.from({ length: n }, (_, i) => i);
const clamp = (v: number, a: number, b: number) => Math.min(b, Math.max(a, v));

/** The harbour: [x, width, height, 0 house | 1 domed house | 2 slim tower]. */
const TOWN = [
  [0, 16, 14, 0], [15, 18, 24, 1], [33, 14, 18, 0], [49, 6, 62, 2], [57, 20, 30, 0], [76, 30, 36, 1], [106, 18, 26, 0],
  [126, 6, 54, 2], [134, 22, 20, 1], [155, 14, 28, 0], [168, 18, 16, 1], [186, 16, 11, 0],
];

/** Stop offsets with their colours (and opacities). */
const stops = (all: [number, string, number?][]) =>
  all.map(([offset, color, opacity]) => <stop key={offset} offset={offset} stopColor={color} stopOpacity={opacity} />);

/** A sea of turquoise light: the wake, the lighthouses, the dhow and the scenery that grows with each stage. */
export function Art({ layout, kind, rtl, completed, stage }: FlatProps) {
  const id = useId().replace(/:/g, "");
  const url = (name: string) => `url(#${id}${name})`;
  const { width: W, height: H, stations, path } = layout;
  const banner = kind === "compact";
  // The picker card: ten large beacons and only the big shapes.
  const card = banner && W < 600;
  const last = stations.length - 1;
  const u = kind === "wide" ? 1.8 : kind === "tall" ? 1.3 : card ? 1.45 : 1.15;
  const hz = HORIZON[kind];
  const mx = (x: number) => (rtl ? W - x : x);
  const side = rtl ? -1 : 1;
  const depth = (y: number) => clamp(0.75 + (0.4 * (y - hz)) / (H - hz), 0.7, 1.15);
  const dawn = stage >= 6;
  const tower = { x: mx(W * TOWER[kind].x), y: H * TOWER[kind].y };
  const moon = { x: mx(W * 0.13), y: hz * 0.42 };
  const sun = { x: mx(W * 0.7), y: hz };
  /** True when nothing drawn at this spot would touch a beacon or the great lighthouse. */
  const clear = (x: number, y: number, r: number) =>
    stations.every((p) => Math.hypot(p.x - x, p.y - 16 * u - y) > r) && Math.hypot(tower.x - x, tower.y - y) > r + 20 * u;
  /** n repeatable open-water spots. */
  const spots = (seed: number, n: number, r: number) =>
    list(n * 8)
      .map((i) => ({ x: W * (0.04 + rnd(seed + i) * 0.92), y: hz + 14 * u + rnd(seed + i + 500) * (H - hz - 22 * u) }))
      .filter((p) => clear(p.x, p.y, r))
      .slice(0, n);

  // The dhow rides beside the current beacon, wherever the water around it is widest.
  const home = stations[Math.max(0, completed - 1)];
  const room = (p: Point) =>
    p.x < 26 * u || p.x > W - 26 * u || p.y > H - 17 * u || p.y < hz + 8 * u
      ? -1
      : Math.min(...stations.map((s) => Math.hypot((s.x - p.x) * 0.8, s.y - 18 * u - (p.y - 16 * u))));
  const boat = [[48, 4], [-48, 4], [38, 30], [-38, 30], [44, -22], [-44, -22], [0, 40]]
    .map(([dx, dy]) => ({ x: home.x + side * dx * u, y: home.y + dy * u }))
    .reduce((best, p) => (room(p) > room(best) + 2 * u ? p : best));

  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${W} ${H}`} className="absolute inset-0 h-full w-full">
      <defs>
        <linearGradient id={`${id}sky`} x1="0" y1="0" x2="0" y2="1">
          {stops(dawn ? [[0, "#3d5a80"], [0.5, "#e58f86"], [1, "#ffd089"]] : [[0, "#030b1c"], [0.6, "#093447"], [1, "#146a70"]])}
        </linearGradient>
        <linearGradient id={`${id}sea`} x1="0" y1="0" x2="0" y2="1">
          {stops(dawn ? [[0, "#e8b77c"], [0.18, "#3f9c95"], [1, "#07475a"]] : [[0, "#1d8b87"], [0.45, "#0a5563"], [1, "#042a38"]])}
        </linearGradient>
        <radialGradient id={`${id}warm`}>{stops([[0, "#ffe6a0", 0.95], [1, "#ffc968", 0]])}</radialGradient>
        <radialGradient id={`${id}cool`}>{stops([[0, "#8ffff0", 0.55], [1, "#2ef0d8", 0]])}</radialGradient>
        <radialGradient id={`${id}sun`}>{stops([[0, "#ffd34d"], [1, "#ffa126"]])}</radialGradient>
        <radialGradient id={`${id}rose`}>{stops([[0, "#ff8a70", 0.5], [1, "#ff8a70", 0]])}</radialGradient>
        <linearGradient id={`${id}beam`} x1="0" y1="0" x2="1" y2="0">
          {stops([[0, "#fff0b8", 0.6], [1, "#fff0b8", 0]])}
        </linearGradient>

        {/* Lighthouses stand on rocky islets; their foot is at 0,0. */}
        <g id={`${id}rock`}>
          <path d="M-14 3 L-10 -3 L-4 -5 L5 -4 L11 -2 L14 3 Q0 7 -14 3Z" fill="#123f45" />
          <path d="M-10 -3 L-4 -5 L5 -4 L11 -2 L3 -1 L-3 -2Z" fill="#4fa293" />
          <path d="M-17 4 Q0 10 17 4" fill="none" stroke="#a5fff0" strokeWidth={1} opacity={0.5} />
        </g>
        <g id={`${id}dim`}>
          <use href={`#${id}rock`} />
          <path d="M-5 -4 L-3.2 -22 H3.2 L5 -4Z M-3.4 -22 V-26 Q0 -31 3.4 -26 V-22Z" fill="#0b2b36" stroke="#8ff5e6" strokeWidth={1.1} strokeLinejoin="round" />
        </g>
        <g id={`${id}next`}>
          <use href={`#${id}rock`} />
          <path d="M-6 -4 L-4 -28 H4 L6 -4Z" fill="#d9fff6" />
          <path d="M-5.2 -13 H5.2 L4.7 -19 H-4.7Z" fill="#5fc9bb" />
          <path d="M-4 -28 V-34 H4 V-28Z" fill="#0b3b46" stroke="#ffd98a" strokeWidth={1.2} />
          <path d="M-5.5 -34 Q0 -43 5.5 -34Z" fill="#ffd98a" />
        </g>
        <g id={`${id}lit`}>
          {[9, 14, 19].map((y, k) => (
            <path key={y} d={`M${-7 + k * 2} ${y} h${14 - k * 4}`} stroke="#ffd98a" strokeWidth={2} strokeLinecap="round" opacity={0.7 - k * 0.2} />
          ))}
          <use href={`#${id}rock`} />
          <circle cy={-37} r={21} fill={url("warm")} />
          <path d="M-6.5 -4 L-4.2 -33 H4.2 L6.5 -4Z" fill="#fff6e2" />
          <path d="M1 -4 L1 -33 H4.2 L6.5 -4Z" fill="#e8d3bd" />
          <path d="M-5.7 -14 H5.7 L5.2 -21 H-5.2Z" fill="#ff7866" />
          <path d="M-6 -33 H6 V-35 H-6Z" fill="#7a3f36" />
          <path d="M-3.8 -35 V-41 H3.8 V-35Z" fill="#ffe45c" />
          <path d="M-5.6 -41 Q0 -51 5.6 -41Z" fill="#ff7866" />
        </g>
        <g id={`${id}coral`} fill="none" strokeLinecap="round">
          <ellipse rx={34} ry={12} fill={url("rose")} />
          <path d="M-14 4 q0 -8 -6 -11 M-14 -1 q3 -5 6 -6 M2 6 v-11 q0 -4 -5 -6 M2 -2 q6 -1 7 -8 M16 4 q-1 -7 5 -10 M16 0 l-4 -5" stroke="#ff8a70" strokeWidth={2.6} opacity={0.75} />
        </g>
        <g id={`${id}palm`}>
          <ellipse cy={3} rx={30} ry={7} fill="#e9c07e" />
          <ellipse cy={1} rx={22} ry={5} fill="#2b9a72" />
          <path d="M-2 0 Q-1 -18 8 -30 M-6 1 Q-10 -9 -15 -19" fill="none" stroke="#a96f46" strokeWidth={2.6} strokeLinecap="round" />
          {["translate(8 -30)", "translate(-15 -19) scale(.7)"].map((t) => (
            <path key={t} transform={t} d="M0 0 Q-9 -10 -19 0 Q-8 -5 0 0 Q-7 3 -10 13 Q-1 5 0 0 Q6 6 6 14 Q9 3 0 0 Q12 -4 19 4 Q12 -10 0 0 Q5 -10 14 -12 Q2 -15 0 0Z" fill="#3fd394" />
          ))}
        </g>
        <g id={`${id}lantern`}>
          <circle cy={-3} r={11} fill={url("warm")} />
          <path d="M-4 1 H4" stroke="#7a4526" strokeWidth={2} />
          <path d="M-3 0 L-2 -7 H2 L3 0Z" fill="#ffb45e" />
          <path d="M-2.5 -7 L0 -9.5 L2.5 -7Z" fill="#ff6f61" />
        </g>
      </defs>

      <rect width={W} height={hz + 2} fill={url("sky")} />
      {stage >= 5 && !dawn && (
        <g transform={`translate(${W / 2} ${hz * 0.4}) rotate(${-9 * side})`}>
          <ellipse rx={W * 0.55} ry={hz * 0.24} fill={url("cool")} opacity={0.55} />
          <ellipse rx={W * 0.3} ry={hz * 0.13} fill={url("rose")} />
          {list(banner ? 30 : 80).map((i) => (
            <circle key={i} cx={(rnd(i + 300) - 0.5) * W} cy={(rnd(i + 400) - 0.5) * (rnd(i + 401) - 0.2) * hz * 0.4} r={(0.5 + rnd(i) * 0.8) * u} fill="#eafffa" />
          ))}
        </g>
      )}
      {list(banner ? 16 : 34).map((i) => (
        <circle key={i} cx={rnd(i) * W} cy={rnd(i + 50) * hz * 0.82} r={(0.5 + rnd(i + 9) * 0.8) * u} fill="#e8fff8" opacity={(dawn ? 0.3 : 0.45) + rnd(i + 3) * 0.4} />
      ))}

      {/* A crescent moon; it fades as the sun comes up. */}
      <g opacity={dawn ? 0.35 : 1}>
        <circle cx={moon.x} cy={moon.y} r={(banner ? 34 : 56) * u} fill={url("cool")} />
        <path transform={`translate(${moon.x} ${moon.y}) scale(${side * u * (banner ? 0.6 : 1)} ${u * (banner ? 0.6 : 1)})`} d="M-3 -21 A21 21 0 1 1 -20 8 A18 18 0 0 0 -3 -21Z" fill="#f2fff9" />
      </g>

      {dawn && (
        <g>
          <ellipse cx={sun.x} cy={hz} rx={190 * u} ry={110 * u} fill={url("warm")} opacity={0.8} />
          <path d={`M${sun.x - 36 * u} ${hz} a${36 * u} ${36 * u} 0 0 1 ${72 * u} 0Z`} fill={url("sun")} />
        </g>
      )}

      <rect y={hz} width={W} height={H - hz} fill={url("sea")} />
      {/* Swell: the closer the wave, the longer and taller it is. */}
      {list(banner ? 4 : 8).map((k) => {
        const t = (k + 0.4) / (banner ? 4 : 8);
        const y = hz + (H - hz) * t ** 1.5;
        const half = (22 + 75 * t) * u;
        const rise = (2 + 9 * t) * u;
        const waves = `M${-half * rnd(k + 70) * 2} ${y}q${half / 2} ${-rise} ${half} 0${`t${half} 0`.repeat(Math.ceil(W / half) + 2)}`;
        return (
          <g key={k}>
            <path d={`${waves}V${H}H${-half * 3}Z`} fill="#021c2a" opacity={0.09} />
            <path d={waves} fill="none" stroke={dawn ? "#ffe7b0" : "#8ff5e6"} strokeWidth={(0.6 + t * 1.6) * u} opacity={0.1 + t * 0.14} />
          </g>
        );
      })}
      <path d={`M0 ${hz}H${W}`} stroke={dawn ? "#ffe2a0" : "#6ff0de"} strokeWidth={2.5 * u} opacity={0.5} />

      {/* The moon's path on the water, or the sun's golden road. */}
      <g fill={dawn ? "#ffd45e" : "#d8fff8"}>
        {list(banner ? 14 : 34).map((i) => {
          const t = (i + 0.5) / (banner ? 14 : 34);
          const x = (dawn ? sun.x : moon.x) + (rnd(i + 80) - 0.5) * (dawn ? 44 : 64) * u * (0.2 + t);
          const half = (2 + t * (dawn ? 34 : 16)) * u * (0.3 + rnd(i + 90));
          return <rect key={i} x={x - half} y={hz + 3 + (H - hz - 8) * t ** 1.4} width={half * 2} height={(1.2 + t * 2) * u} rx={u} opacity={(dawn ? 0.75 : 0.5) - t * 0.3} />;
        })}
      </g>

      {stage >= 2 && !card && spots(900, banner ? 3 : 6, 34 * u).map((p, i) => (
        <use key={i} href={`#${id}coral`} transform={`translate(${p.x} ${p.y}) scale(${u * depth(p.y) * (i % 2 ? -1 : 1)} ${u * depth(p.y)})`} />
      ))}

      {stage >= 1 && spots(100, card ? 0 : banner ? 14 : 36, 16 * u).map((p, i) => (
        <g key={i} className={i % 3 ? undefined : "lp-twinkle"}>
          <circle cx={p.x} cy={p.y} r={6 * u} fill={url("cool")} />
          <circle cx={p.x} cy={p.y} r={1.5 * u} fill="#c9fff4" />
        </g>
      ))}

      {stage >= 4 && (
        // The harbour on the horizon: domes, two slim towers, warm windows.
        <g transform={`translate(${mx(W * 0.4)} ${hz}) scale(${u * (banner ? 0.7 : 1)}) translate(-101 0)`}>
          <path d="M-18 2 Q0 -6 12 -4 H190 Q205 -5 220 2Z" fill="#0f333c" />
          {TOWN.map(([x, w, h, type]) => (
            <g key={x} transform={`translate(${x} -3)`}>
              <rect y={-h} width={w} height={h + 3} fill={type === 2 ? "#174a55" : "#14404b"} />
              {type === 1 && <path d={`M1 ${-h} C-2 ${-h - w * 0.5} ${w * 0.4} ${-h - w * 0.45} ${w / 2} ${-h - w * 0.75} C${w * 0.6} ${-h - w * 0.45} ${w + 2} ${-h - w * 0.5} ${w - 1} ${-h}Z`} fill="#1f6570" />}
              {type === 2 && <path d={`M-2 ${-h}h${w + 4}v-3h${-w - 4}Z M0 ${-h - 3}L${w / 2} ${-h - 14}L${w} ${-h - 3}Z`} fill="#1f6570" />}
              <path d={type === 2 ? `M2 ${-h + 7}h2v4h-2Z` : `M4 ${-h + 5}h3v4h-3Z M${w - 7} ${-h / 2 + 1}h3v4h-3Z`} fill="#ffd879" />
            </g>
          ))}
          <path d="M6 6h40 M70 7h62 M150 5h34" stroke="#ffd879" strokeWidth={2} opacity={0.45} />
        </g>
      )}

      {stage >= 3 && (
        <g>
          {[[0.07, 30], [0.79, 24], [0.24, 20], [0.95, 120], [0.035, 150], [0.6, 26], [0.5, 180], [0.3, 100]]
            .map(([fx, dy]) => ({ x: mx(W * fx), y: hz + dy * u * (banner ? 0.5 : 1) }))
            .filter((p) => clear(p.x, p.y - 12 * u, 40 * u))
            .slice(0, banner ? 2 : 4)
            .map((p, i) => (
              <use key={i} href={`#${id}palm`} transform={`translate(${p.x} ${p.y}) scale(${u * depth(p.y) * (i % 2 ? -1 : 1)} ${u * depth(p.y)})`} />
            ))}
          {spots(200, card ? 0 : banner ? 5 : 14, 24 * u).map((p, i) => (
            <use key={i} href={`#${id}lantern`} transform={`translate(${p.x} ${p.y}) scale(${u * depth(p.y)})`} />
          ))}
        </g>
      )}

      {dawn && [0.2, 0.5, 0.61, 0.79, 0.86].slice(0, banner ? 3 : 5).map((fx, i) => (
        <g key={fx} transform={`translate(${mx(W * fx)} ${hz + (banner ? 8 : 16 + (i % 3) * 8) * u}) scale(${u * (banner ? 0.6 : 0.9)})`}>
          <circle cy={-6} r={18} fill={url("warm")} />
          <path d="M-10 0H10L6 5H-6Z" fill="#8a4a2c" />
          <path d="M0 -16Q10 -8 8 -2H0Z M-1 -12L-7 -2H-1Z" fill="#fff0d0" />
        </g>
      ))}

      {/* The great lighthouse at the end of the path. */}
      <g transform={`translate(${tower.x} ${tower.y}) scale(${u * (banner ? 0.62 : 1)})`}>
        {dawn && [1, -1].map((s) => <path key={s} transform={`scale(${s} 1)`} d="M0 -87L170 -112V-64Z" fill={url("beam")} />)}
        <path d="M-36 6L-28 -5L-10 -10L14 -9L30 -4L38 6Q0 14 -36 6Z" fill="#123f45" />
        <path d="M-28 -5L-10 -10L14 -9L30 -4L8 -3L-9 -5Z" fill="#4fa293" />
        <path d="M-42 9Q0 20 44 9" fill="none" stroke="#a5fff0" strokeWidth={1.4} opacity={0.5} />
        <circle cy={-87} r={stage >= 4 ? 52 : 30} fill={url("warm")} opacity={stage >= 4 ? 1 : 0.5} />
        <path d="M-16 -8L-9 -78H9L16 -8Z" fill="#f4ecdc" />
        <path d="M-14.6 -22H14.6L13 -37H-13Z M-11.6 -52H11.6L10.2 -66H-10.2Z" fill="#f4705f" />
        <path d="M2 -8V-78H9L16 -8Z" fill="#0a3440" opacity={dawn ? 0.1 : 0.28} />
        <path d="M-3 -8v-8q3 -4 6 0v8Z M-2 -47h4v6h-4Z" fill="#ffd879" />
        <path d="M-13 -78H13V-81H-13Z" fill="#e9b765" />
        <path d="M-7 -81V-93H7V-81Z" fill={stage >= 4 ? "#ffe45c" : "#ffd98a"} />
        <path d="M-10 -93Q0 -112 10 -93Z M-1 -106h2v-6h-2Z" fill="#f4705f" />
      </g>

      {/* The path: dots ahead, a smooth glowing wake behind. */}
      <g fill="none" strokeLinecap="round">
        <path d={path} stroke="#9ffbee" strokeWidth={2.4 * u} strokeDasharray={`${0.1} ${7.5 * u}`} opacity={0.8} />
        {completed > 1 &&
          [
            [18, "#2ef0d8", 0.13],
            [10, "#2ef0d8", 0.25],
            [4.5, "#7ff8ee", 0.85],
            [1.6, dawn ? "#fff0b8" : "#eafffb", 0.95],
          ].map(([w, color, o]) => (
            <path key={w} d={path} pathLength={last} strokeDasharray={`${completed - 1} 40`} stroke={color as string} strokeWidth={(w as number) * u * (banner ? 0.8 : 1)} opacity={o as number} />
          ))}
      </g>

      {stations.map((p, i) => {
        const state = stationState(i, completed);
        const s = u * depth(p.y);
        return (
          <g key={i} data-state={state} transform={`translate(${p.x} ${p.y}) scale(${s})`}>
            {state === "next" && (
              <g className="living-path-pulse" fill="none" stroke="#ffd98a">
                <ellipse cy={1} rx={23} ry={8.5} strokeWidth={2.4} />
                <ellipse cy={1} rx={29} ry={11.5} strokeWidth={1} opacity={0.5} />
              </g>
            )}
            <use href={`#${id}${state}`} />
          </g>
        );
      })}

      {/* The dhow: raised stern, mast, slanting yard and a bellied sail. */}
      <g transform={`translate(${boat.x} ${boat.y}) scale(${side * u * depth(boat.y)} ${u * depth(boat.y)})`}>
        <path d="M-22 9Q0 14 24 9" fill="none" stroke="#c8fff4" strokeWidth={1.4} opacity={0.6} />
        <g className="lp-float">
          <circle cy={-14} r={30} fill={url("warm")} opacity={0.35} />
          <path d="M2 2V-34" stroke="#7a4526" strokeWidth={2} />
          <path d="M-15 -12L19 -42C22 -24 14 -10 -13 -5Z" fill="#ffb37a" />
          <path d="M-4 -15L19 -42C18 -27 11 -16 -4 -15Z" fill="#ffd9a0" />
          <path d="M-17 -10L20 -43" stroke="#a9693a" strokeWidth={1.6} />
          <path d="M-22 -8L-15 -2H14L25 -6Q21 6 12 8H-12Q-20 5 -22 -8Z" fill="#8a4a2c" />
          <path d="M-20 -3Q0 3 22 -3" fill="none" stroke="#ffcf6b" strokeWidth={1.6} />
          <circle cx={-21} cy={-11} r={2.4} fill="#ffe08a" />
        </g>
      </g>
    </svg>
  );
}

export function Preview({ completed, rtl }: { completed: number; rtl: boolean }) {
  const full = flatPath(CARD, "compact", rtl);
  const layout = { ...full, stations: full.stations.filter((_, i) => i % 3 === 1) };
  return (
    <div className="relative h-full w-full">
      <Art layout={layout} kind="compact" rtl={rtl} completed={Math.ceil(completed / 3)} stage={stageOf(completed)} />
    </div>
  );
}
