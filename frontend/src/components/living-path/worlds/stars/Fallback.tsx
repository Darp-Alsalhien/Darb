import { useId } from "react";

import { stationState, type FlatProps } from "../../engine/types";
import { FLAT, flatRing } from "./flatRing";
import { NEST, PATTERNS, ringPoint } from "./ring";

const TINTS = ["#ffd27a", "#7fe0e6", "#ff9ccc", "#b9a2ff", "#8fd0ff", "#ffe6a8"];

/** Eight-pointed star and crystal shard, radius 14. */
const STAR = `M${Array.from({ length: 16 }, (_, i) => {
  const a = (i / 16) * Math.PI * 2;
  const r = i % 2 ? 7 : i % 4 ? 12 : 15;
  return `${(Math.sin(a) * r).toFixed(1)} ${(-Math.cos(a) * r).toFixed(1)}`;
}).join("L")}Z`;
const SHARD = "M0-10L5 0L0 10L-5 0Z";

const patternPath = (group: number) =>
  PATTERNS[group]
    .map(([a, b, c, d]) => `M${a.toFixed(3)} ${b.toFixed(3)}L${c.toFixed(3)} ${d.toFixed(3)}`)
    .join("");

/** Scattered background stars as shares of the frame. */
const SKY = Array.from({ length: 90 }, (_, i) => [(i * 61.8) % 100, (i * 38.3 + i * i * 0.7) % 100, 1 + (i % 4) / 2]);

export function Art({ layout, kind, rtl, completed, stage }: FlatProps) {
  const id = useId();
  const { width, height, stations, path } = layout;
  const { rx, ry, unit } = FLAT[kind];
  const cx = width / 2;
  const cy = height / 2;
  const side = rtl ? -1 : 1;
  const whole = stage >= 6;
  const rosette = Math.min(rx, ry) * 0.72;

  const glow = (name: string, colour: string, opacity: number) => (
    <radialGradient id={`${id}${name}`}>
      <stop offset="0" stopColor={colour} stopOpacity={opacity} />
      <stop offset="1" stopColor={colour} stopOpacity="0" />
    </radialGradient>
  );

  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${width} ${height}`} className="absolute inset-0 h-full w-full">
      <defs>
        {glow("deep", "#2c1452", 0.9)}
        {glow("rose", "#c0327e", 0.6)}
        {glow("teal", "#0f8c9c", 0.55)}
        {glow("gold", "#ffc650", 0.85)}
        {glow("ice", "#8fdcff", 0.8)}
      </defs>
      <rect width={width} height={height} fill="#04030f" />
      <ellipse cx={cx} cy={cy} rx={width * 0.62} ry={height * 0.62} fill={`url(#${id}deep)`} />
      {stage >= 2 && (
        <>
          <ellipse cx={cx - width * 0.36 * side} cy={height * 0.2} rx={width * 0.42} ry={height * 0.45} fill={`url(#${id}rose)`} />
          <ellipse cx={cx + width * 0.38 * side} cy={height * 0.76} rx={width * 0.4} ry={height * 0.45} fill={`url(#${id}teal)`} />
        </>
      )}
      {stage >= 5 && (
        <g transform={`translate(${cx} ${height * 0.22}) rotate(${-17 * side})`}>
          <ellipse rx={width * 0.75} ry={height * 0.13} fill={`url(#${id}ice)`} opacity="0.3" />
          <ellipse rx={width * 0.6} ry={height * 0.035} fill={`url(#${id}gold)`} opacity="0.35" />
        </g>
      )}
      {SKY.slice(0, 40 + stage * 8).map(([x, y, r]) => (
        <circle key={`${x}-${y}`} cx={(x / 100) * width} cy={(y / 100) * height} r={r * (width / 1600) * 1.6} fill="#e6e0ff" opacity={0.25 + r * 0.18} />
      ))}
      {stage >= 3 && (
        <g stroke="#cfe4ff" strokeWidth={2 * unit} strokeLinecap="round" strokeOpacity="0.75" transform={rtl ? `matrix(-1 0 0 1 ${width} 0)` : undefined}>
          <path d={`M${width * 0.06} ${height * 0.1}l${width * 0.07} ${-height * 0.05}`} />
          <path d={`M${width * 0.83} ${height * 0.13}l${width * 0.05} ${-height * 0.045}`} />
          <path d={`M${width * 0.91} ${height * 0.3}l${width * 0.04} ${-height * 0.035}`} />
        </g>
      )}
      {stage >= 4 && (
        <g transform={`translate(${cx + width * 0.44 * side} ${height * 0.88}) scale(${side} 1) rotate(-18)`}>
          <circle r={height * 0.085} fill="#b06a86" />
          <path d={`M${-height * 0.08} ${-height * 0.02}H${height * 0.08}M${-height * 0.075} ${height * 0.035}H${height * 0.075}`} stroke="#f3c29a" strokeWidth={height * 0.014} />
          <ellipse rx={height * 0.15} ry={height * 0.035} fill="none" stroke="#e9cfae" strokeWidth={height * 0.012} />
        </g>
      )}

      {whole && <circle cx={cx} cy={cy} r={rosette * 1.5} fill={`url(#${id}gold)`} opacity="0.4" />}
      {PATTERNS.map((_, group) => {
        const done = completed >= group * 5 + 5;
        if (!done && completed < group * 5) return null;
        const [x, y] = ringPoint(group * 5 + 2);
        const scale = whole ? rosette * NEST[group] : Math.min(rx, ry) * 0.26;
        const at = whole ? [cx, cy] : [cx + x * rx * 0.56 * side, cy - y * ry * 0.56];
        return (
          <path
            key={group}
            d={patternPath(group)}
            transform={`translate(${at[0]} ${at[1]}) scale(${scale})`}
            fill="none"
            stroke={whole ? "#ffdf9a" : TINTS[group]}
            strokeWidth={(1.8 * unit) / scale}
            strokeOpacity={done ? 0.7 : 0.18}
          />
        );
      })}

      <path d={path} fill="none" stroke="#7d92dd" strokeOpacity="0.5" strokeWidth={2 * unit} strokeDasharray={`${2 * unit} ${7 * unit}`} />
      {completed > 1 && (
        <path
          d={stations.slice(0, completed).map((p, i) => `${i ? "L" : "M"}${p.x.toFixed(1)} ${p.y.toFixed(1)}`).join("")}
          fill="none"
          stroke="#ffc650"
          strokeWidth={3.5 * unit}
          strokeLinejoin="round"
        />
      )}

      {stations.map((point, index) => {
        const state = stationState(index, completed);
        return (
          <g key={index} data-state={state} transform={`translate(${point.x} ${point.y}) scale(${unit})`}>
            {state !== "dim" && <circle r="30" fill={`url(#${id}${state === "lit" ? "gold" : "ice"})`} />}
            {state === "lit" ? (
              <>
                <path d={STAR} fill="#ffc650" stroke="#fff3cf" strokeWidth="1.2" />
                <path d={SHARD} fill="#fff8e4" transform="scale(0.55)" />
              </>
            ) : (
              <path d={SHARD} fill={state === "next" ? "#d9f5ff" : "#315d8c"} stroke={state === "next" ? "#fff" : "#8fbbe6"} strokeWidth="1.3" />
            )}
            {state === "next" && (
              <g className="living-path-pulse" fill="none" stroke="#e8fbff" strokeWidth="2">
                <path d="M-14-14H14V14H-14Z" />
                <path d="M0-20L20 0L0 20L-20 0Z" />
              </g>
            )}
          </g>
        );
      })}
    </svg>
  );
}

export function Preview({ completed, rtl }: { completed: number; rtl: boolean }) {
  // The wide picture, cropped by the 5:3 card as the hero crops its own sky.
  const layout = flatRing("tall", rtl);
  return (
    <div className="relative h-full w-full overflow-hidden bg-[#04030f]">
      <svg viewBox="0 0 200 120" preserveAspectRatio="xMidYMid slice" className="absolute inset-0 h-full w-full">
        <g transform={rtl ? "matrix(-1 0 0 1 200 0)" : undefined}>
          <ellipse cx="48" cy="30" rx="80" ry="50" fill="#c0327e" opacity="0.22" />
          <ellipse cx="158" cy="92" rx="76" ry="46" fill="#0f8c9c" opacity="0.24" />
          {SKY.slice(0, 26).map(([x, y, r], i) => (
            <circle key={`${x}-${y}`} cx={x * 2} cy={y * 1.2} r={r / 2} fill="#e6e0ff" className="lp-twinkle" style={{ animationDelay: `${(i % 7) * 0.35}s` }} />
          ))}
          <path d={patternPath(0)} transform="translate(100 60) scale(30)" fill="none" stroke="#ffd27a" strokeWidth="0.03" className="lp-float" />
        </g>
        <g transform="translate(100 60) scale(0.235 0.115) translate(-400 -500)">
          <path d={layout.path} fill="none" stroke="#7d92dd" strokeOpacity="0.55" strokeWidth="7" />
          {layout.stations.map((p, i) => (
            <path
              key={i}
              d={i < completed ? STAR : SHARD}
              transform={`translate(${p.x} ${p.y}) scale(1.7 3.4)`}
              fill={i < completed ? "#ffc650" : i === completed ? "#e8fbff" : "#4f86b8"}
              className={i === completed ? "lp-twinkle" : undefined}
            />
          ))}
        </g>
      </svg>
    </div>
  );
}
