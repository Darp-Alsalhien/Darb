import { useEffect, useId, useRef, useState, type CSSProperties, type KeyboardEvent } from "react";
import { useTranslation } from "react-i18next";
import { cn } from "../../../lib/utils.ts";
import { getJuzName, toAppLocale } from "../../mushaf/juz-names.ts";
import {
  BOARD_CELL_SIZE,
  BOARD_VIEW_HEIGHT,
  BOARD_VIEW_WIDTH,
  NODE_HIT_RADIUS,
  START_ANCHOR,
  furthestJuzWithProgress,
  juzNodeCenter,
  landmarkSymbolId,
  roadAnchors,
  roadFractions,
  smoothRoadPath,
} from "../lib/journey-board-layout.ts";
import { JUZ_COUNT, nextJuzForArrowKey } from "../lib/journey-grid.ts";
import type { JourneyBackdropKind } from "../lib/journey-map-packs.ts";
import type { JourneyModel, JourneyPeerFigure, JuzCardModel } from "../lib/journey-view-model.ts";
import { JourneyFigure } from "./journey-figure.tsx";
import { LANDMARK_HEIGHT, LANDMARK_WIDTH, JourneyBoardScene } from "./journey-board-scene.tsx";
import { JourneyStamp } from "./journey-stamp.tsx";

// Phones show two inline figures per card; from sm up a third figure appears.
const MAX_INLINE_PEERS_PHONE = 2;
const MAX_INLINE_PEERS_SM = 3;
const MAX_BOARD_PEERS = 3;

const LEGEND_ITEMS = [
  { state: "fog", labelKey: "journey.legend.fog" },
  { state: "sprout", labelKey: "journey.legend.sprout" },
  { state: "stamped", labelKey: "journey.legend.stamp" },
  { state: "gate", labelKey: "journey.legend.gate" },
] as const;

const ROAD_ANCHORS = roadAnchors();
const ROAD_PATH = smoothRoadPath(ROAD_ANCHORS);
const ROAD_FRACTIONS = roadFractions(ROAD_ANCHORS);

const BADGE_RADIUS = 27;
const BADGE_STROKE = 5;
const SELF_RING_RADIUS = 33;
const GLYPH_SIZE = 16;
const FIGURE_SIZE = 24;
const PEER_CENTER_Y = 30;
// Gap between figures and padding inside the token capsule, in viewBox units.
const PEER_GAP = 6;
const PEER_CAPSULE_PADDING = 4;
const START_ARCH_HALF_WIDTH = 45;
const START_ARCH_TOP = 6;
const START_FIGURE_SIZE = 18;

const TINT_INK_LINE = "color-mix(in srgb, var(--journey-ink) 24%, transparent)";
const NODE_TEXT_OUTLINE: CSSProperties = {
  fill: "var(--journey-ink)",
  stroke: "var(--journey-bg)",
  strokeWidth: 3,
  paintOrder: "stroke",
};

interface JourneyBoardProps {
  model: JourneyModel;
  selfJuz: number;
  // The juz the student opened last; focus returns to it when the board replaces the street.
  focusJuz?: number | null;
  onOpenJuz: (juz: number) => void;
  // Scene drawn behind the road; the shell passes the active pack's backdrop.
  world?: JourneyBackdropKind;
}

export function JourneyBoard({
  model,
  selfJuz,
  focusJuz = null,
  onOpenJuz,
  world = "walls",
}: JourneyBoardProps) {
  const { t } = useTranslation("app");
  const titleId = useId();
  const peersIdPrefix = useId();
  const boardRef = useRef<SVGSVGElement>(null);
  const hasCentredSelfRef = useRef(false);
  const [focusedJuz, setFocusedJuz] = useState(focusJuz ?? selfJuz);
  const [isRoadDrawn, setIsRoadDrawn] = useState(false);

  useEffect(() => {
    // Starting from "not drawn" lets the progress road animate in once when motion is allowed.
    const frame = requestAnimationFrame(() => setIsRoadDrawn(true));
    return () => cancelAnimationFrame(frame);
  }, []);

  useEffect(() => {
    // Strict Mode runs effects twice in development; centre the player's juz only once.
    if (hasCentredSelfRef.current) {
      return;
    }
    hasCentredSelfRef.current = true;
    const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    findJuzNode(boardRef.current, selfJuz)?.scrollIntoView({
      block: "center",
      behavior: prefersReducedMotion ? "auto" : "smooth",
    });
  }, [selfJuz]);

  useEffect(() => {
    if (focusJuz === null) {
      return;
    }
    findJuzNode(boardRef.current, focusJuz)?.focus();
  }, [focusJuz]);

  function moveFocusWithKey(event: KeyboardEvent<SVGGElement>, juz: number) {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      onOpenJuz(juz);
      return;
    }
    const nextJuz =
      event.key === "Home" ? 1 : event.key === "End" ? JUZ_COUNT : nextJuzForArrowKey(juz, event.key);
    if (nextJuz === juz) {
      return;
    }
    event.preventDefault();
    findJuzNode(boardRef.current, nextJuz)?.focus();
  }

  const furthestJuz = furthestJuzWithProgress(model.juzCards);
  const progressFraction = furthestJuz === 0 ? 0 : ROAD_FRACTIONS[furthestJuz];
  const startNamesId = `${peersIdPrefix}-peers-start`;

  return (
    <section aria-labelledby={titleId} className="flex flex-col gap-4 text-[var(--journey-ink)]">
      <header className="flex flex-col gap-3">
        <h2 id={titleId} className="text-lg font-bold">
          {t("journey.boardTitle")}
        </h2>
        <p className="text-sm">{t("journey.boardHint")}</p>
        <ul className="flex flex-wrap gap-x-4 gap-y-2 text-xs">
          {LEGEND_ITEMS.map((item) => (
            <li key={item.state} className="flex items-center gap-1.5">
              <JourneyStamp state={item.state} size={16} />
              <span>{t(item.labelKey)}</span>
            </li>
          ))}
        </ul>
      </header>
      {/* Board coordinates are visual, so the geometry must not mirror in RTL locales. */}
      <svg
        ref={boardRef}
        style={{ direction: "ltr" }}
        role="group"
        aria-labelledby={titleId}
        viewBox={`0 0 ${BOARD_VIEW_WIDTH} ${BOARD_VIEW_HEIGHT}`}
        preserveAspectRatio="xMidYMid meet"
        className="mx-auto block h-auto w-full max-w-[640px]"
      >
        <defs>
          {/* Same glyph shapes as JourneyStamp, as symbols so each node costs one element. */}
          <symbol id="journey-board-glyph-progress" viewBox="0 0 24 24" fill="currentColor">
            <path d="M11 21h2v-8h-2z M12 13c0-5-4-7-8-7 0 4 3 7 8 7z M12 12c0-5 4-7 8-7 0 4-3 7-8 7z" />
          </symbol>
          <symbol id="journey-board-glyph-gate" viewBox="0 0 24 24" fill="currentColor">
            <path d="M4 21V11Q4 3 12 3Q20 3 20 11V21H16V11Q16 8 12 8Q8 8 8 11V21Z" />
          </symbol>
        </defs>
        <JourneyBoardScene world={world} />
        <g aria-hidden="true" fill="none" strokeLinecap="round" strokeLinejoin="round" pointerEvents="none">
          <path d={ROAD_PATH} strokeWidth="23" style={{ stroke: TINT_INK_LINE }} />
          <path
            d={ROAD_PATH}
            strokeWidth="16"
            style={{ stroke: "color-mix(in srgb, var(--journey-path) 85%, transparent)" }}
          />
          <path
            d={ROAD_PATH}
            pathLength={1}
            strokeWidth="2"
            strokeDasharray="0.004 0.006"
            strokeLinecap="butt"
            style={{ stroke: "color-mix(in srgb, var(--journey-card) 65%, transparent)" }}
          />
          {progressFraction > 0 && (
            <path
              d={ROAD_PATH}
              pathLength={1}
              strokeWidth="9"
              strokeDasharray="1 1"
              strokeDashoffset={isRoadDrawn ? 1 - progressFraction : 1}
              className="motion-safe:transition-[stroke-dashoffset] motion-safe:duration-[1400ms] motion-safe:ease-out"
              style={{ stroke: "var(--journey-stamp)" }}
            />
          )}
        </g>
        <JourneyBoardStart peers={model.startPeers} namesId={startNamesId} />
        {model.juzCards.map((card) => (
          <JourneyJuzNode
            key={card.juz}
            card={card}
            world={world}
            selfFigure={model.selfFigure}
            peersId={`${peersIdPrefix}-peers-${card.juz}`}
            isTabStop={card.juz === focusedJuz}
            onFocus={() => setFocusedJuz(card.juz)}
            onKeyDown={(event) => moveFocusWithKey(event, card.juz)}
            onOpen={() => onOpenJuz(card.juz)}
          />
        ))}
      </svg>
      <div className="sr-only">
        <span id={startNamesId}>{model.startPeers.map((peer) => peer.displayName).join(", ")}</span>
        {model.juzCards
          .filter((card) => card.peers.length > 0)
          .map((card) => (
            <span key={card.juz} id={`${peersIdPrefix}-peers-${card.juz}`}>
              {card.peers.map((peer) => peer.displayName).join(", ")}
            </span>
          ))}
      </div>
    </section>
  );
}

export function JourneyPeerMarks({
  peers,
  figureSize,
  figureClassName,
  namesId,
}: {
  peers: readonly JourneyPeerFigure[];
  figureSize: number;
  figureClassName?: string;
  namesId: string;
}) {
  if (peers.length === 0) {
    return null;
  }
  const visiblePeers = peers.slice(0, MAX_INLINE_PEERS_SM);
  const phoneOverflowCount = peers.length - MAX_INLINE_PEERS_PHONE;
  const smOverflowCount = peers.length - MAX_INLINE_PEERS_SM;
  return (
    <>
      <span
        aria-hidden="true"
        className="flex max-w-full min-w-0 flex-wrap items-center justify-center gap-0.5 text-[var(--journey-peer)]"
      >
        {visiblePeers.map((peer, index) => (
          <JourneyFigure
            key={peer.studentId}
            figure={peer.figure}
            size={figureSize}
            className={cn(
              figureClassName,
              index >= MAX_INLINE_PEERS_PHONE && "hidden sm:block",
            )}
          />
        ))}
      </span>
      {phoneOverflowCount > 0 && (
        <JourneyPeerBadge count={phoneOverflowCount} className="sm:hidden" />
      )}
      {smOverflowCount > 0 && (
        <JourneyPeerBadge count={smOverflowCount} className="hidden sm:flex" />
      )}
      <span id={namesId} className="sr-only">
        {peers.map((peer) => peer.displayName).join(", ")}
      </span>
    </>
  );
}

// Corner badge for peers beyond the inline cap; the accessible name already carries the count.
function JourneyPeerBadge({ count, className }: { count: number; className: string }) {
  const { t } = useTranslation("app");
  return (
    <span
      aria-hidden="true"
      className={cn(
        "absolute -top-1 -right-1 flex items-center justify-center rounded-full border bg-[var(--journey-card)] px-1 text-[10px] leading-none font-bold text-[var(--journey-card-ink)]",
        className,
      )}
      style={{ borderColor: "var(--journey-ink)" }}
    >
      {t("journey.morePeers", { count })}
    </span>
  );
}

function BoardPeerFigures({
  peers,
  centerX,
  centerY,
  size,
}: {
  peers: readonly JourneyPeerFigure[];
  centerX: number;
  centerY: number;
  size: number;
}) {
  const { t } = useTranslation("app");
  if (peers.length === 0) {
    return null;
  }
  const visiblePeers = peers.slice(0, MAX_BOARD_PEERS);
  const spacing = size + PEER_GAP;
  const capsuleWidth = (visiblePeers.length - 1) * spacing + size + PEER_CAPSULE_PADDING * 2;
  const capsuleHeight = size + PEER_CAPSULE_PADDING * 2;
  const overflowCount = peers.length - visiblePeers.length;
  return (
    <>
      {/* One token capsule per stack keeps figures readable on any card colour. */}
      <rect
        x={centerX - capsuleWidth / 2}
        y={centerY - capsuleHeight / 2}
        width={capsuleWidth}
        height={capsuleHeight}
        rx={capsuleHeight / 2}
        strokeWidth="1.5"
        style={{
          fill: "color-mix(in srgb, var(--journey-card) 94%, transparent)",
          stroke: "var(--journey-peer)",
        }}
      />
      {visiblePeers.map((peer, index) => (
        <use
          key={peer.studentId}
          href={`#journey-figure-${peer.figure}`}
          x={centerX + (index - (visiblePeers.length - 1) / 2) * spacing - size / 2}
          y={centerY - size / 2}
          width={size}
          height={size}
        />
      ))}
      {overflowCount > 0 && (
        <text
          x={centerX + capsuleWidth / 2 - 2}
          y={centerY - capsuleHeight / 2 - 3}
          textAnchor="middle"
          fontSize="12"
          fontWeight="700"
          style={NODE_TEXT_OUTLINE}
        >
          {t("journey.morePeers", { count: overflowCount })}
        </text>
      )}
    </>
  );
}

function JourneyBoardStart({
  peers,
  namesId,
}: {
  peers: readonly JourneyPeerFigure[];
  namesId: string;
}) {
  const { t } = useTranslation("app");
  const label = [
    t("journey.startLabel"),
    peers.length > 0 && t("journey.classmatesHere", { count: peers.length }),
  ]
    .filter(Boolean)
    .join(". ");
  const left = START_ANCHOR.x - START_ARCH_HALF_WIDTH;
  const right = START_ANCHOR.x + START_ARCH_HALF_WIDTH;
  const archShoulder = START_ARCH_TOP + START_ARCH_HALF_WIDTH * 0.55;
  return (
    <g
      role="img"
      aria-label={label}
      aria-describedby={peers.length > 0 ? namesId : undefined}
      style={{ color: "var(--journey-peer)" }}
    >
      <path
        d={`M${left} ${START_ANCHOR.y}V${archShoulder}Q${left} ${START_ARCH_TOP} ${START_ANCHOR.x} ${START_ARCH_TOP}Q${right} ${START_ARCH_TOP} ${right} ${archShoulder}V${START_ANCHOR.y}Z`}
        strokeWidth="3"
        style={{ fill: "var(--journey-card)", stroke: TINT_INK_LINE }}
      />
      <BoardPeerFigures
        peers={peers}
        centerX={START_ANCHOR.x}
        centerY={START_ARCH_TOP + 24}
        size={START_FIGURE_SIZE}
      />
      <text
        x={START_ANCHOR.x}
        y={START_ANCHOR.y - 6}
        textAnchor="middle"
        fontSize="11"
        fontWeight="700"
        style={{ fill: "var(--journey-card-ink)" }}
      >
        {t("journey.startLabel")}
      </text>
    </g>
  );
}

interface JourneyJuzNodeProps {
  card: JuzCardModel;
  world: JourneyBackdropKind;
  selfFigure: JourneyModel["selfFigure"];
  peersId: string;
  isTabStop: boolean;
  onFocus: () => void;
  onKeyDown: (event: KeyboardEvent<SVGGElement>) => void;
  onOpen: () => void;
}

function JourneyJuzNode({
  card,
  world,
  selfFigure,
  peersId,
  isTabStop,
  onFocus,
  onKeyDown,
  onOpen,
}: JourneyJuzNodeProps) {
  const { t, i18n } = useTranslation("app");
  const center = juzNodeCenter(card.juz);
  const juzName = getJuzName(card.juz, toAppLocale(i18n.language));
  const completion = card.pageCount === 0 ? 0 : card.pagesComplete / card.pageCount;
  const isFog = card.gate === "fog";
  const isGateOpen = card.gate === "gate";
  const accessibleName = [
    t("journey.juzAria", {
      juz: card.juz,
      state: t(`journey.state.${card.gate}`),
      done: card.pagesComplete,
      total: card.pageCount,
    }),
    card.hasSelf && t("journey.youAreHere"),
    card.hasNextStop && t("journey.nextStop"),
  ]
    .filter(Boolean)
    .join(" ");

  return (
    <g
      role="button"
      data-juz={card.juz}
      tabIndex={isTabStop ? 0 : -1}
      aria-label={accessibleName}
      aria-describedby={card.peers.length > 0 ? peersId : undefined}
      transform={`translate(${center.x} ${center.y})`}
      onClick={onOpen}
      onFocus={onFocus}
      onKeyDown={onKeyDown}
      className="group cursor-pointer outline-none select-none"
      style={{ color: "var(--journey-peer)" }}
    >
      <use
        href={`#${landmarkSymbolId(world, card.juz)}`}
        x={-LANDMARK_WIDTH / 2}
        y={-BOARD_CELL_SIZE / 2 + 3}
        width={LANDMARK_WIDTH}
        height={LANDMARK_HEIGHT}
        opacity={isFog ? 0.55 : 1}
        pointerEvents="none"
      />
      {/* Transparent hit target (>= 44 CSS px at 360 px wide) that doubles as the focus ring. */}
      <circle
        r={NODE_HIT_RADIUS}
        strokeWidth="4.5"
        strokeDasharray="5 3"
        className="fill-transparent stroke-transparent group-focus-visible:stroke-[color:var(--journey-self)]"
      />
      {card.hasSelf && (
        <circle
          r={SELF_RING_RADIUS}
          fill="none"
          strokeWidth="3.5"
          pointerEvents="none"
          className="motion-safe:animate-[journey-self-arrive_400ms_ease-out_both]"
          style={{ stroke: "var(--journey-self)" }}
        />
      )}
      {/* Fog is a dashed rim; started juz fill an arc around it, so state never relies on colour. */}
      <circle
        r={BADGE_RADIUS}
        strokeWidth={BADGE_STROKE}
        strokeDasharray={isFog ? "4 4" : undefined}
        pointerEvents="none"
        style={{
          fill: "var(--journey-card)",
          stroke: "color-mix(in srgb, var(--journey-ink) 30%, transparent)",
        }}
      />
      {completion > 0 && (
        <circle
          r={BADGE_RADIUS}
          pathLength={1}
          fill="none"
          strokeWidth={BADGE_STROKE}
          strokeDasharray={`${completion} 1`}
          transform="rotate(-90)"
          pointerEvents="none"
          style={{ stroke: isGateOpen ? "var(--journey-gate)" : "var(--journey-sprout)" }}
        />
      )}
      <text
        y={isFog ? 7 : -2}
        textAnchor="middle"
        fontSize="20"
        fontWeight="700"
        pointerEvents="none"
        style={{ fill: "var(--journey-card-ink)" }}
      >
        {card.juz}
      </text>
      {!isFog && (
        <use
          href={`#journey-board-glyph-${isGateOpen ? "gate" : "progress"}`}
          x={-GLYPH_SIZE / 2}
          y="3"
          width={GLYPH_SIZE}
          height={GLYPH_SIZE}
          pointerEvents="none"
          style={{ color: isGateOpen ? "var(--journey-gate)" : "var(--journey-sprout)" }}
        />
      )}
      <text
        y="45"
        textAnchor="middle"
        fontSize="10"
        fontWeight="600"
        pointerEvents="none"
        className="hidden sm:inline"
        style={NODE_TEXT_OUTLINE}
      >
        {juzName}
      </text>
      <BoardPeerFigures peers={card.peers} centerX={0} centerY={PEER_CENTER_Y} size={FIGURE_SIZE} />
      {card.hasNextStop && (
        <circle
          cx="-23"
          cy="-23"
          r="6"
          strokeWidth="2.5"
          pointerEvents="none"
          style={{ fill: "var(--journey-gate)", stroke: "var(--journey-bg)" }}
        />
      )}
      {card.hasSelf && (
        <>
          <circle
            cy="-52"
            r="14"
            strokeWidth="2.5"
            pointerEvents="none"
            style={{ fill: "var(--journey-card)", stroke: "var(--journey-self)" }}
          />
          <use
            href={`#journey-figure-${selfFigure}`}
            x="-9"
            y="-61"
            width="18"
            height="18"
            pointerEvents="none"
            style={{ color: "var(--journey-self)" }}
          />
        </>
      )}
    </g>
  );
}

function findJuzNode(board: SVGSVGElement | null, juz: number): SVGGElement | null {
  return board?.querySelector<SVGGElement>(`[data-juz="${juz}"]`) ?? null;
}
