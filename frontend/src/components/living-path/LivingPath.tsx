import { Component, Suspense, lazy, useCallback, useEffect, useLayoutEffect, useRef, useState, type ReactNode } from "react";

import { Celebration } from "./Celebration";
import { FallbackView } from "./engine/FallbackView";
import { StationButtons } from "./engine/StationButtons";
import { hasWebGL, useIsRtl, useIsShowing, useMediaQuery } from "./engine/hooks";
import { clampCompleted, type LayoutKind, type PathWorld } from "./engine/types";
import { BACKGROUNDS, FLAT_WORLDS, forgetWorld, loadWorld } from "./engine/worlds";
import "./living-path.css";

const PathScene = lazy(() => import("./engine/three/PathScene"));

/** The portal closes for this long before the world is swapped. */
const PORTAL_CLOSE_MS = 400;

export type LivingPathProps = {
  /** Memorized stations, 0-30. Clamped and floored. */
  completed: number;
  size?: "hero" | "compact";
  /** Translated accessible description of the visual. */
  label: string;
  celebrate?: boolean;
  onStationSelect?: (index: number) => void;
  stationLabel?: (index: number) => string;
  world?: PathWorld;
  /** Consecutive days; feeds the streak spirit. */
  streak?: number;
  /**
   * Called exactly once for each celebration: when its ceremony (3D) or burst
   * (SVG) has finished, or when `celebrate` is withdrawn before that. Not
   * called if the path unmounts first; keep a timeout if something waits on it.
   */
  onCelebrateEnd?: () => void;
};

class SceneBoundary extends Component<
  { onError: () => void; children: ReactNode },
  { failed: boolean }
> {
  state = { failed: false };

  static getDerivedStateFromError() {
    return { failed: true };
  }

  componentDidCatch() {
    this.props.onError();
  }

  render() {
    return this.state.failed ? null : this.props.children;
  }
}

/** Turns the many ways a celebration can end into one call. */
function useCelebrationEnd(celebrate: boolean, onEnd: (() => void) | undefined) {
  const callback = useRef(onEnd);
  const running = useRef(false);
  const fired = useRef(false);
  const [over, setOver] = useState(false);
  if (!celebrate && over) setOver(false);

  useEffect(() => {
    callback.current = onEnd;
  }, [onEnd]);

  // Ignored outside a celebration: a 3D ceremony may still be playing out
  // after `celebrate` was withdrawn.
  const finish = useCallback(() => {
    if (!running.current || fired.current) return;
    fired.current = true;
    setOver(true);
    callback.current?.();
  }, []);

  // A layout effect, so it runs before any child's effect can call `finish`.
  useLayoutEffect(() => {
    if (celebrate) {
      if (!running.current) fired.current = false;
      running.current = true;
    } else {
      finish();
      running.current = false;
    }
  }, [celebrate, finish]);

  return { over, finish };
}

export function LivingPath({
  completed,
  size = "hero",
  label,
  celebrate = false,
  onStationSelect,
  stationLabel,
  world = "VALLEY",
  streak = 0,
  onCelebrateEnd,
}: LivingPathProps) {
  const done = clampCompleted(completed);
  const [root, setRoot] = useState<HTMLDivElement | null>(null);
  const [lost, setLost] = useState(false);
  const [broken, setBroken] = useState<PathWorld | null>(null);
  const [ready, setReady] = useState(false);
  const [shown, setShown] = useState(world);
  const [opening, setOpening] = useState(false);
  const buttons = useRef<(HTMLButtonElement | null)[]>([]);
  const rtl = useIsRtl(root);
  const showing = useIsShowing(root);
  const narrow = useMediaQuery("(max-width: 639.98px)");
  const reducedMotion = useMediaQuery("(prefers-reduced-motion: reduce)");

  const kind: LayoutKind = size === "compact" ? "compact" : narrow ? "tall" : "wide";
  // Without motion there is no portal: the new world is simply shown.
  if (reducedMotion && shown !== world) setShown(world);
  const active = reducedMotion ? world : shown;
  const closing = active !== world;

  const use3d = size === "hero" && !reducedMotion && !lost && broken !== active && hasWebGL();
  const projected = use3d && ready;
  // A remounted scene has to report its first frame again.
  if (!use3d && ready) setReady(false);

  useEffect(() => {
    if (!closing) return;
    let cancelled = false;
    const closed = new Promise((resolve) => window.setTimeout(resolve, PORTAL_CLOSE_MS));
    const loaded = size === "hero" ? loadWorld(world).catch(() => null) : null;
    Promise.all([closed, loaded]).then(() => {
      if (cancelled) return;
      setShown(world);
      setBroken(null);
      setOpening(true);
    });
    return () => {
      cancelled = true;
    };
  }, [closing, world, size]);

  const flat = FLAT_WORLDS[active];
  const { over, finish } = useCelebrationEnd(celebrate, onCelebrateEnd);

  return (
    <div
      ref={setRoot}
      style={{ backgroundColor: BACKGROUNDS[active] }}
      className={`relative isolate w-full overflow-hidden rounded-2xl ${
        size === "compact" ? "aspect-[3/1]" : "aspect-[4/5] sm:aspect-video"
      }`}
    >
      <div role="img" aria-label={label} className="absolute inset-0">
        {!projected && <FallbackView flat={flat} kind={kind} rtl={rtl} completed={done} streak={streak} />}
        {use3d && (
          <SceneBoundary
            onError={() => {
              forgetWorld(active);
              setBroken(active);
            }}
          >
            <Suspense fallback={null}>
              <PathScene
                world={active}
                completed={done}
                streak={streak}
                celebrate={celebrate}
                rtl={rtl}
                showing={showing}
                ready={ready}
                pointerArea={root}
                buttons={buttons}
                onReady={() => setReady(true)}
                onLost={() => setLost(true)}
                onCeremonyEnd={finish}
              />
            </Suspense>
          </SceneBoundary>
        )}
      </div>
      {onStationSelect && (
        <StationButtons
          flat={flat}
          kind={kind}
          rtl={rtl}
          completed={done}
          projected={projected}
          buttons={buttons}
          onSelect={onStationSelect}
          label={stationLabel}
        />
      )}
      {(closing || opening) && !reducedMotion && (
        <div
          aria-hidden="true"
          className={`living-path-portal ${closing ? "living-path-portal-in" : "living-path-portal-out"}`}
          onAnimationEnd={(event) => {
            if (event.animationName === "living-path-portal-out") setOpening(false);
          }}
        >
          <span />
        </div>
      )}
      {/* The 3D scene has its own ceremony. */}
      {/* Not replayed if 3D is lost after its ceremony already ended. */}
      <Celebration active={celebrate && !use3d && !over} onDone={finish} />
    </div>
  );
}
