import { Canvas, useThree } from "@react-three/fiber";
import { Suspense, use, useEffect, useLayoutEffect, useMemo, useRef, useState, type ReactNode, type RefObject } from "react";
import { Group, Mesh, type Material } from "three";

import { spiritTier, stageOf, type Live, type PathWorld, type SharedUniforms } from "../types";
import { loadWorld } from "../worlds";
import { Director } from "./Director";
import { Drama } from "./Drama";

type Props = {
  world: PathWorld;
  completed: number;
  streak: number;
  celebrate: boolean;
  rtl: boolean;
  showing: boolean;
  ready: boolean;
  pointerArea: HTMLElement | null;
  buttons: RefObject<(HTMLButtonElement | null)[]>;
  onReady: () => void;
  onLost: () => void;
  onCeremonyEnd: () => void;
};

function ContextGuard({ onLost }: { onLost: () => void }) {
  const canvas = useThree((state) => state.gl.domElement);
  useEffect(() => {
    canvas.addEventListener("webglcontextlost", onLost);
    return () => canvas.removeEventListener("webglcontextlost", onLost);
  }, [canvas, onLost]);
  return null;
}

/** Frees every geometry and material of a world when it leaves. */
function Disposer({ children }: { children: ReactNode }) {
  const ref = useRef<Group>(null);
  useLayoutEffect(() => {
    const group = ref.current;
    return () => {
      group?.traverse((object) => {
        const mesh = object as Mesh;
        mesh.geometry?.dispose();
        const materials: (Material | undefined)[] = Array.isArray(mesh.material) ? mesh.material : [mesh.material];
        for (const material of materials) material?.dispose();
      });
    };
  }, []);
  return <group ref={ref}>{children}</group>;
}

type StageProps = Omit<Props, "showing" | "ready" | "onLost"> & {
  held: boolean;
  quality: number;
  onIgnite: () => void;
  onSlow: () => void;
};

function Stage({
  world: name, completed, streak, rtl, held, quality, pointerArea, buttons, onReady, onIgnite, onSlow, onCeremonyEnd,
}: StageProps) {
  const world = use(loadWorld(name));
  const tall = useThree((state) => state.size.width / state.size.height < 1.15);
  const layout = useMemo(() => world.build({ tall, rtl }), [world, tall, rtl]);
  const shown = held ? completed - 1 : completed;
  const [uniforms] = useState<SharedUniforms>(() => ({
    uTime: { value: 0 },
    uProgress: { value: shown / 30 },
    uGrowth: { value: stageOf(shown) },
    uPixel: { value: 1 },
  }));
  const live = useRef<Live>({ arrival: 0, ceremony: -1 });
  const [target, setTarget] = useState(-1);
  const { Scene, Stations } = world;
  const props = { layout, completed: shown, stage: stageOf(shown), tall, rtl, quality, uniforms, live };

  return (
    <>
      <Director
        world={world}
        layout={layout}
        tall={tall}
        completed={shown}
        held={held}
        onCeremony={setTarget}
        onIgnite={onIgnite}
        onCeremonyEnd={onCeremonyEnd}
        onReady={onReady}
        onSlow={onSlow}
        uniforms={uniforms}
        live={live}
        pointerArea={pointerArea}
        buttons={buttons}
      />
      <Disposer key={`${tall}-${rtl}`}>
        <Scene {...props} />
        <Stations {...props} />
        <Drama
          layout={layout}
          uniforms={uniforms}
          live={live}
          accent={world.accent}
          ceremony={world.ceremony}
          lift={world.lift(tall)}
          completed={shown}
          target={target}
          tier={spiritTier(streak)}
        />
      </Disposer>
    </>
  );
}

/** The one canvas: visibility pausing, context loss, pixel ratio and quality. */
export default function PathScene({ showing, ready, onLost, ...props }: Props) {
  const { celebrate, completed, world } = props;
  const [ignited, setIgnited] = useState(false);
  const [quality, setQuality] = useState(1);
  // A new celebration needs a new ignition.
  if (!celebrate && ignited) setIgnited(false);
  const held = celebrate && !ignited && completed > 0;

  // Two celebrations have no ceremony to finish: nothing to light, or the
  // world was switched after ignition and the new one will not replay it.
  const { onCeremonyEnd } = props;
  const previous = useRef(world);
  useEffect(() => {
    const switched = previous.current !== world;
    previous.current = world;
    if (celebrate && (completed <= 0 || (switched && ignited))) onCeremonyEnd();
  }, [celebrate, completed, world, ignited, onCeremonyEnd]);

  return (
    <div
      aria-hidden="true"
      className={`absolute inset-0 transition-opacity duration-700 ${ready ? "opacity-100" : "opacity-0"}`}
    >
      <Canvas
        flat
        dpr={quality < 1 ? 1 : [1, 1.75]}
        frameloop={showing ? "always" : "never"}
        camera={{ fov: 34, near: 0.5, far: 600 }}
        gl={{ antialias: true, alpha: true }}
        resize={{ scroll: false, debounce: 0 }}
      >
        <ContextGuard onLost={onLost} />
        <Suspense fallback={null}>
          <Stage
            key={world}
            {...props}
            held={held}
            quality={quality}
            onIgnite={() => setIgnited(true)}
            onSlow={() => setQuality(0.5)}
          />
        </Suspense>
      </Canvas>
    </div>
  );
}
