import type { JourneyFigureKey } from "../lib/journey-figures.ts";

const FIGURE_PATHS: Record<JourneyFigureKey, string> = {
  lantern:
    "M21 4H27V10H21Z M17 10H31L35 18V30L31 38H17L13 30V18Z M20 16H28L31 21V29L28 33H20L17 29V21Z M19 38H29V42H19Z",
  camel:
    "M8 26Q8 21 13 21Q15 14 21 17Q25 14 27 20L32 19L37 10L43 10L44 14L40 16L36 21Q34 24 34 27V40H31V31H14V40H11V26Z",
  dove:
    "M4 30L14 25Q18 18 27 18C31 18 34 14 34 10C34 7 37 7 38 9L42 12L38 14C37 17 36 20 36 22C40 26 39 36 28 40C22 42 14 40 8 36Z M15 31Q22 22 33 27Q24 33 15 31Z",
  star:
    "M24 4L29.6 16.3L43 17.8L33 26.9L35.8 40.2L24 33.5L12.2 40.2L15 26.9L5 17.8L18.4 16.3Z",
  boat:
    "M22.5 5H25V34H22.5Z M21 8V32H8Z M26 14V32H38Z M4 34H44L38 42H10Z",
  falcon:
    "M4 18Q14 12 24 22Q34 12 44 18Q34 20 26 30Q24 34 22 30Q14 20 4 18Z",
  moon: "M33 8.4A18 18 0 1 0 33 39.6Q3 24 33 8.4Z",
  palm:
    "M21 44Q22 32 25 22H28Q26 32 27 44Z M24 22Q12 10 3 22Q13 20 24 22Z M26 22Q36 10 45 22Q35 20 26 22Z M24 22Q22 10 30 4Q28 12 26 22Z",
  kite: "M24 3L40 18L24 35L8 18Z M22 35H26L24 47H22Z",
  owl:
    "M10 16L14 6L20 12H28L34 6L38 16Q42 26 40 34Q38 44 24 44Q10 44 8 34Q6 26 10 16Z M13 24A5 5 0 1 0 23 24A5 5 0 1 0 13 24Z M25 24A5 5 0 1 0 35 24A5 5 0 1 0 25 24Z M22 30H26L24 34Z",
  fox:
    "M6 6L18 16H30L42 6L40 24Q42 34 24 44Q6 34 8 24Z M12 22L20 24L14 27Z M36 22L28 24L34 27Z M21 36H27L24 40Z",
  key:
    "M16 5A11 11 0 1 0 16 27A11 11 0 1 0 16 5Z M16 11A5 5 0 1 0 16 21A5 5 0 1 0 16 11Z M25.6 22L41.8 38.2L38.2 41.8L22 25.6Z M27.5 31.1L29.9 33.5L26.4 37L24 34.6Z M34 37.6L36.4 40L32.9 43.5L30.5 41.1Z",
};

export function JourneyFigureSprite() {
  return (
    <svg aria-hidden="true" focusable="false" width="0" height="0" className="absolute">
      <symbol id="journey-figure-lantern" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.lantern} />
      </symbol>
      <symbol id="journey-figure-camel" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.camel} />
      </symbol>
      <symbol id="journey-figure-dove" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.dove} />
      </symbol>
      <symbol id="journey-figure-star" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.star} />
      </symbol>
      <symbol id="journey-figure-boat" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.boat} />
      </symbol>
      <symbol id="journey-figure-falcon" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.falcon} />
      </symbol>
      <symbol id="journey-figure-moon" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.moon} />
      </symbol>
      <symbol id="journey-figure-palm" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.palm} />
      </symbol>
      <symbol id="journey-figure-kite" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.kite} />
      </symbol>
      <symbol id="journey-figure-owl" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.owl} />
      </symbol>
      <symbol id="journey-figure-fox" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.fox} />
      </symbol>
      <symbol id="journey-figure-key" viewBox="0 0 48 48" fill="currentColor" fillRule="evenodd">
        <path d={FIGURE_PATHS.key} />
      </symbol>
    </svg>
  );
}

export function JourneyFigure({
  figure,
  size,
  className,
}: {
  figure: JourneyFigureKey;
  size: number;
  className?: string;
}) {
  return (
    <svg
      aria-hidden="true"
      focusable="false"
      width={size}
      height={size}
      viewBox="0 0 48 48"
      className={className}
    >
      <use href={`#journey-figure-${figure}`} />
    </svg>
  );
}
