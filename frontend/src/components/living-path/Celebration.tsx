import { useEffect, useRef, useState, type CSSProperties } from "react";

import "./living-path.css";

export type CelebrationProps = { active: boolean; onDone?: () => void };

const DURATION_MS = 1700;

const PARTICLES = Array.from({ length: 64 }, (_, i) => {
  // Golden-angle spread: even, and identical on every run.
  const angle = i * 2.39996;
  const reach = 22 + ((i * 37) % 29);
  return {
    "--dx": `${(Math.cos(angle) * reach).toFixed(2)}cqmax`,
    "--dy": `${(Math.sin(angle) * reach * 0.8).toFixed(2)}cqmax`,
    "--size": `${4 + ((i * 13) % 7)}px`,
    "--delay": `${(i % 8) * 25}ms`,
  } as CSSProperties;
});

function Burst({ onDone }: Pick<CelebrationProps, "onDone">) {
  const [finished, setFinished] = useState(false);
  const done = useRef(onDone);

  useEffect(() => {
    done.current = onDone;
  }, [onDone]);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      setFinished(true);
      done.current?.();
    }, DURATION_MS);
    return () => window.clearTimeout(timer);
  }, []);

  if (finished) return null;

  return (
    <div aria-hidden="true" className="living-path-burst">
      <span className="living-path-flash" />
      {PARTICLES.map((style, i) => (
        <span key={i} className="living-path-spark" style={style} />
      ))}
    </div>
  );
}

/** Gold burst filling the nearest positioned ancestor. */
export function Celebration({ active, onDone }: CelebrationProps) {
  return active ? <Burst onDone={onDone} /> : null;
}
