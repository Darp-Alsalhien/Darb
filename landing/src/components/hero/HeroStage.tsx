import { PauseIcon, PlayIcon, PlusIcon } from "lucide-react";
import { useEffect, useId, useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/Button.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { useReducedMotion } from "@/hooks/useMediaQuery.ts";
import { useOnScreen } from "@/hooks/useOnScreen.ts";
import { currentLocale, isRtlLocale } from "@/i18n/index.ts";
import { FallbackView } from "@/vendor/living-path/engine/FallbackView";
import { PATH_WORLDS, STATIONS, type PathWorld } from "@/vendor/living-path/engine/types";
import { BACKGROUNDS, FLAT_WORLDS } from "@/vendor/living-path/engine/worlds";
import { LivingPath } from "@/vendor/living-path/LivingPath";

const STREAK = 7;
const GROW_STEP_MS = 220;

/** True once the page has painted and the browser is idle: only then is 3D wanted. */
function useAfterFirstPaint(): boolean {
  const [ready, setReady] = useState(false);

  useEffect(() => {
    let timer = 0;
    const idle = () => {
      if (typeof window.requestIdleCallback === "function") {
        window.requestIdleCallback(() => setReady(true), { timeout: 1500 });
      } else {
        timer = window.setTimeout(() => setReady(true), 300);
      }
    };
    if (document.readyState === "complete") idle();
    else window.addEventListener("load", idle, { once: true });
    return () => {
      window.removeEventListener("load", idle);
      window.clearTimeout(timer);
    };
  }, []);

  return ready;
}

export function HeroStage() {
  const { t } = useTranslation();
  const rtl = isRtlLocale(currentLocale());
  const id = useId();
  const reducedMotion = useReducedMotion();
  const [world, setWorld] = useState<PathWorld>("VALLEY");
  const [juz, setJuz] = useState(7);
  const [celebrate, setCelebrate] = useState(false);
  const [growing, setGrowing] = useState(false);
  const [stage, setStage] = useState<HTMLDivElement | null>(null);
  const painted = useAfterFirstPaint();
  const { seen } = useOnScreen(stage);
  const live = painted && seen;
  const safety = useRef(0);

  const stop = () => {
    setGrowing(false);
    setCelebrate(false);
  };

  // Climb to 29, then let the last lantern light with its ceremony.
  useEffect(() => {
    if (!growing || celebrate) return;
    const timer = window.setTimeout(
      () => {
        if (juz < STATIONS - 1) setJuz(juz + 1);
        else {
          setJuz(STATIONS);
          setCelebrate(true);
        }
      },
      juz === 0 ? 900 : GROW_STEP_MS,
    );
    return () => window.clearTimeout(timer);
  }, [growing, celebrate, juz]);

  // The path reports the end of a ceremony; this covers a path that never does.
  useEffect(() => {
    if (!celebrate) return;
    safety.current = window.setTimeout(stop, 20000);
    return () => window.clearTimeout(safety.current);
  }, [celebrate]);

  const value = t("path.value", { count: juz, total: STATIONS });
  const label = t("path.alt", {
    world: t(`worlds.${world}.name`),
    count: juz,
    total: STATIONS,
  });

  return (
    <div className="mt-6">
      <div ref={setStage} className="hero-stage relative" data-stage={live ? "live" : "static"}>
        <div className="overflow-hidden rounded-2xl shadow-[0_50px_90px_-40px_rgba(0,0,0,0.75)] ring-1 ring-primary-foreground/20">
          {live ? (
            <LivingPath
              world={world}
              completed={juz}
              streak={STREAK}
              celebrate={celebrate}
              onCelebrateEnd={stop}
              label={label}
            />
          ) : (
            // The same picture LivingPath draws first, in the prerendered HTML.
            <div
              className="relative isolate aspect-[4/5] w-full overflow-hidden sm:aspect-video"
              style={{ backgroundColor: BACKGROUNDS[world] }}
            >
              <div role="img" aria-label={label} className="absolute inset-0 sm:hidden">
                <FallbackView flat={FLAT_WORLDS[world]} kind="tall" rtl={rtl} completed={juz} streak={STREAK} />
              </div>
              <div role="img" aria-label={label} className="absolute inset-0 hidden sm:block">
                <FallbackView flat={FLAT_WORLDS[world]} kind="wide" rtl={rtl} completed={juz} streak={STREAK} />
              </div>
            </div>
          )}
        </div>
        <div className="pointer-events-none absolute start-3 top-3 z-30 rounded-full bg-card">
          <ExampleTag />
        </div>
      </div>

      <fieldset className="mt-5 min-w-0 border-0 p-0">
        <legend className="mb-2 text-sm font-semibold text-primary-foreground">{t("worlds.legend")}</legend>
        <div className="grid grid-cols-3 gap-2 sm:grid-cols-5 sm:gap-3">
          {PATH_WORLDS.map((name) => {
            const { Preview } = FLAT_WORLDS[name];
            return (
              <label key={name} className="world-card">
                <input
                  type="radio"
                  name={`${id}world`}
                  value={name}
                  checked={name === world}
                  onChange={() => setWorld(name)}
                  className="absolute inset-0 z-10 m-0 cursor-pointer opacity-0"
                />
                <span aria-hidden className="block aspect-[5/3] overflow-hidden">
                  <Preview completed={juz} rtl={rtl} />
                </span>
                <span className="block px-1 py-1.5 text-center text-xs leading-tight font-semibold sm:text-sm">
                  {t(`worlds.${name}.name`)}
                </span>
              </label>
            );
          })}
        </div>
        <p className="mt-3 text-sm text-primary-foreground/85">{t(`worlds.${world}.text`)}</p>
      </fieldset>

      <div className="mt-5 grid gap-4 rounded-2xl border border-primary-foreground/20 bg-[#072b30]/70 p-4 md:grid-cols-[1fr_auto] md:items-center md:gap-8">
        <div className="min-w-0">
          <div className="flex flex-wrap items-baseline justify-between gap-x-4">
            <label htmlFor={`${id}juz`} className="text-sm font-semibold text-primary-foreground">
              {t("path.label")}
            </label>
            <output htmlFor={`${id}juz`} className="text-sm font-semibold text-[#ffd666] tabular-nums">
              {value}
            </output>
          </div>
          <input
            id={`${id}juz`}
            type="range"
            min={0}
            max={STATIONS}
            value={juz}
            aria-valuetext={value}
            onChange={(event) => {
              stop();
              setJuz(Number(event.target.value));
            }}
            className="path-slider w-full"
          />
        </div>
        <div className="flex flex-wrap gap-2">
          <Button
            variant="accent"
            className="flex-1 md:flex-none"
            onClick={() => {
              if (growing) return stop();
              if (reducedMotion) return setJuz(STATIONS);
              setCelebrate(false);
              setJuz(0);
              setGrowing(true);
            }}
          >
            {growing ? <PauseIcon className="size-4" aria-hidden /> : <PlayIcon className="size-4 rtl:-scale-x-100" aria-hidden />}
            {growing ? t("path.stop") : t("path.grow")}
          </Button>
          <Button
            variant="onDark"
            className="flex-1 aria-disabled:opacity-60 md:flex-none"
            aria-disabled={celebrate || growing || juz >= STATIONS}
            onClick={() => {
              if (celebrate || growing || juz >= STATIONS) return;
              setJuz(juz + 1);
              if (!reducedMotion) setCelebrate(true);
            }}
          >
            <PlusIcon className="size-4" aria-hidden />
            {t("path.next")}
          </Button>
        </div>
      </div>
      <p className="mt-2 text-xs text-primary-foreground/75">{t("path.hint")}</p>
    </div>
  );
}
