import type { TreasureCode } from "./codes";

/** path, paint (0 main, 1 second, 2 light), and a stroke width when it is a line. */
export type Piece = [d: string, paint: 0 | 1 | 2, stroke?: number];
export type Art = { colors: [string, string, string]; pieces: Piece[] };

const dot = (x: number, y: number, r: number, ry = r) => `M${x - r} ${y}a${r} ${ry} 0 1 0 ${2 * r} 0a${r} ${ry} 0 1 0 ${-2 * r} 0Z`;
const at = (i: number, n: number, r: number, cx = 50, cy = 50, turn = 0): [number, number] => {
  const a = (i / n) * Math.PI * 2 + turn;
  return [+(cx + Math.sin(a) * r).toFixed(1), +(cy - Math.cos(a) * r).toFixed(1)];
};
const star = (n: number, outer: number, inner: number, cx = 50, cy = 50) =>
  "M" + Array.from({ length: n * 2 }, (_, i) => at(i, n * 2, i % 2 ? inner : outer, cx, cy).join(" ")).join("L") + "Z";
const bar = (x: number, h: number) => `M${x - 3.5} ${50 - h}a3.5 3.5 0 0 1 7 0V${50 + h}a3.5 3.5 0 0 1 -7 0Z`;

const corona =
  "M" +
  Array.from({ length: 9 }, (_, i) => {
    const [a, b, tip, c] = [at(i, 9, 24), at(i + 0.6, 9, 33), at(i + 1.25, 9, 46), at(i + 1, 9, 24)];
    return `${a}Q${b} ${tip}Q${at(i + 1.1, 9, 32)} ${c}`;
  }).join("L") +
  "Z";
/** The same five-fold woven knot as the 3D model, traced flat. */
const knot = (radius: number, wave: number, turn: number) =>
  "M" +
  Array.from({ length: 80 }, (_, i) => {
    const t = (i / 80) * Math.PI * 2;
    const r = radius + wave * Math.cos(5 * t);
    return `${(50 + r * Math.cos(2 * t + turn)).toFixed(1)} ${(50 + r * Math.sin(2 * t + turn)).toFixed(1)}`;
  }).join("L") +
  "Z";

export const ART: Record<TreasureCode, Art> = {
  FIRST_RECITATION: {
    colors: ["#35d3ea", "#c8f8ff", "#eaffff"],
    pieces: [["M6 50H94", 1, 1.5], ...[7, 17, 11, 29, 40, 23, 32, 13, 6].map((h, i): Piece => [bar(14 + i * 9, h), i % 2 ? 1 : 0])],
  },
  RECITATIONS_25: {
    colors: ["#4b84ff", "#ffd27a", "#d6ecff"],
    pieces: [
      ["M50 52c0-6 9-6 9 1 0 12-20 13-20-3 0-19 31-21 32 1 1 28-44 33-49 3-5-32 26-44 45-35", 0, 10],
      ["M50 52c0-6 9-6 9 1 0 12-20 13-20-3 0-19 31-21 32 1 1 28-44 33-49 3-5-32 26-44 45-35", 2, 2.5],
      [dot(67, 19, 8), 1, 3.5],
    ],
  },
  RECITATIONS_100: {
    colors: ["#a9ceff", "#f2bd4c", "#ffffff"],
    pieces: [
      [dot(50, 12, 5), 1, 3],
      ["M50 18C66 18 69 32 71 47C73 62 78 68 88 72H12C22 68 27 62 29 47C31 32 34 18 50 18Z", 0],
      ["M12 72H88M29 48H71", 1, 4],
      [dot(50, 79, 7), 2],
      ["M22 88Q50 99 78 88M9 82Q3 88 12 92M91 82Q97 88 88 92", 2, 2.5],
    ],
  },
  STREAK_7: {
    colors: ["#ff6a1a", "#d99a45", "#ffe09a"],
    pieces: [
      ["M50 32C58 46 68 50 64 62C61 74 39 74 36 62C33 50 46 48 50 32Z", 0],
      ["M50 51C55 59 59 62 56 68C53 72 47 72 44 68C42 61 48 59 50 51Z", 2],
      ["M50 15C92 22 94 70 66 84M50 15C8 22 6 70 34 84M50 15C68 30 76 62 60 84M50 15C32 30 24 62 40 84M13 52H87", 1, 3.5],
      ["M50 4L54 15H46ZM30 83H70L65 90H35Z" + dot(36, 93, 4) + dot(64, 93, 4), 1],
    ],
  },
  STREAK_30: {
    colors: ["#ffae2b", "#e6b04a", "#fff0b8"],
    pieces: [
      [dot(50, 9, 6), 1, 3],
      ["M50 15L56 22Q68 26 70 36H30Q32 26 44 22Z", 1],
      ["M29 36H71L65 76H35Z", 0],
      ["M50 45C56 55 59 58 57 64C54 70 46 70 43 64C41 57 48 54 50 45Z", 2],
      ["M29 36H71L65 76H35ZM42 36L44 76M58 36L56 76", 1, 3],
      ["M33 76H67L62 83H38ZM44 83H56L63 94H37Z", 1],
    ],
  },
  STREAK_100: {
    colors: ["#ffc13b", "#ff7a2d", "#fff3b0"],
    pieces: [
      [corona, 1],
      [dot(50, 50, 22), 0],
      [dot(50, 50, 12), 2],
      ["M6 68C12 84 99 46 94 32C90 20 3 52 6 68Z", 0, 3],
      ["M20 8C6 18 74 96 86 88C98 78 34 -2 20 8Z", 2, 2],
      [dot(94, 32, 4) + dot(20, 8, 4), 2],
    ],
  },
  EXCELLENT_10: {
    colors: ["#ff3d86", "#ff9fc6", "#ffe3ef"],
    pieces: [
      ["M28 18H72L94 40L50 90L6 40Z", 0],
      ["M28 18L38 40H6ZM72 18L62 40H94ZM38 40L50 18L62 40L50 90Z", 1],
      ["M28 18H72L94 40L50 90L6 40ZM6 40H94", 2, 1.5],
    ],
  },
  EXCELLENT_50: {
    colors: ["#f2bd4c", "#2f66ff", "#cfe6ff"],
    pieces: [
      ["M18 18H82V82H18ZM28 28V72H72V28Z", 0],
      ["M50 4L96 50L50 96L4 50ZM50 18L18 50L50 82L82 50Z", 0],
      ["M50 30L64 36L70 50L64 64L50 70L36 64L30 50L36 36Z", 1],
      ["M50 30L58 50L50 70L42 50Z", 2],
    ],
  },
  GOALS_5: {
    colors: ["#d0a052", "#f6ecd2", "#e2432d"],
    pieces: [
      [dot(50, 8, 5), 0, 3],
      [dot(50, 33, 24, 21), 0],
      [star(8, 17, 6, 50, 33), 1],
      [dot(50, 71, 40, 24), 0],
      [dot(50, 69, 31, 17), 1],
      ["M71 61L53 73L47 66Z", 2],
      ["M29 78L47 66L53 73Z", 0],
    ],
  },
  GOALS_20: {
    colors: ["#e0aa55", "#3fc4b4", "#bff7ea"],
    pieces: [
      [dot(52, 40, 34), 0, 5],
      [dot(52, 40, 30, 12), 1, 3],
      [dot(52, 40, 13, 27), 0, 3],
      [dot(52, 40, 10), 2],
      ["M39 8L65 72", 0, 2.5],
      ["M50 74L54 84Q70 87 72 94H28Q30 87 46 84Z", 0],
    ],
  },
  GOALS_ON_TIME_5: {
    colors: ["#b3652f", "#bdefff", "#ffc42e"],
    pieces: [
      ["M31 15H69C70 36 53 44 53 50C53 56 70 64 69 85H31C30 64 47 56 47 50C47 44 30 36 31 15Z", 1, 2.5],
      ["M37 30H63C60 40 52 45 50 49C48 45 40 40 37 30ZM50 62C58 68 66 72 67 83H33C34 72 42 68 50 62ZM49 49H51V64H49Z", 2],
      ["M20 6H80V16H20ZM20 84H80V94H20ZM24 16H28V84H24ZM72 16H76V84H72Z", 0],
    ],
  },
  JUZ_1: {
    colors: ["#c5ee45", "#c28a3c", "#fffbd0"],
    pieces: [
      ["M50 6C60 26 74 40 70 55C66 72 34 72 30 55C26 40 40 26 50 6Z", 0],
      [dot(50, 52, 10, 13), 2],
      ["M33 40C18 58 26 76 49 76C34 68 29 56 33 40ZM67 40C82 58 74 76 51 76C66 68 71 56 67 40Z", 1],
      [dot(50, 86, 27, 6), 1, 3],
      [dot(16, 34, 2.5) + dot(84, 46, 3) + dot(76, 18, 2), 2],
    ],
  },
  JUZ_5: {
    colors: ["#3fd062", "#d2683a", "#fff0a0"],
    pieces: [
      ["M50 70Q53 48 50 28", 0, 4],
      ["M51 52C50 30 70 22 95 26C90 48 72 60 51 52Z", 0],
      ["M50 42C48 22 30 12 6 18C10 38 28 50 50 42Z", 0],
      ["M50 18C56 24 56 30 50 33C44 30 44 24 50 18Z", 2],
      ["M28 68H72V76H28ZM33 76H67L61 95H39Z", 1],
    ],
  },
  JUZ_10: {
    colors: ["#eab97a", "#16aaa5", "#ffd66b"],
    pieces: [
      ["M37 92V56Q37 40 50 32Q63 40 63 56V92Z", 2],
      ["M24 26H28L32 20L36 26H42L46 20L50 26H54L58 20L62 26H68L72 20L76 26V92H63V56Q63 40 50 32Q37 40 37 56V92H24Z", 0],
      ["M9 30H23V92H9ZM77 30H91V92H77ZM5 92H95V97H5Z", 0],
      ["M9 30C7 20 16 18 16 10C16 18 25 20 23 30ZM77 30C75 20 84 18 84 10C84 18 93 20 91 30Z", 1],
    ],
  },
  JUZ_15: {
    colors: ["#e58c5c", "#26b9e0", "#ffd45a"],
    pieces: [
      ["M3 52Q50 28 97 52V74H88Q88 62 79 62Q70 62 70 74H64Q64 50 50 50Q36 50 36 74H30Q30 62 21 62Q12 62 12 74H3Z", 0],
      ["M3 42Q50 18 97 42M10 40V50M30 33V44M70 33V44M90 40V50M50 30V40", 0, 2.5],
      [dot(5, 34, 4) + dot(50, 20, 4) + dot(95, 34, 4), 2],
      ["M5 80H95M16 86H84M30 92H70", 1, 3],
    ],
  },
  JUZ_20: {
    colors: ["#17bfb6", "#f0d49c", "#ffcf5a"],
    pieces: [
      ["M24 64C6 46 22 32 38 27Q48 23 50 14Q52 23 62 27C78 32 94 46 76 64Z", 0],
      ["M50 14C36 30 32 48 38 64M50 14C64 30 68 48 62 64M50 14V64", 2, 1.8],
      [dot(50, 9, 3.5) + "M49 10H51V16H49Z", 2],
      ["M23 64H77V84H23ZM14 84H86V90H14ZM8 90H92V96H8Z", 1],
      ["M29 80V72l3-3l3 3V80ZM41 80V72l3-3l3 3V80ZM53 80V72l3-3l3 3V80ZM65 80V72l3-3l3 3V80Z", 2],
    ],
  },
  JUZ_25: {
    colors: ["#f2dcae", "#1f8fd6", "#ffd45a"],
    pieces: [
      ["M45 24H55L57 46H43ZM43 46H57L60 90H40ZM34 90H66V97H34Z", 0],
      ["M33 46H67L60 53H40ZM37 24H63L57 30H43Z", 0],
      ["M35 40V46M42 40V46M50 40V46M58 40V46M65 40V46M33 40H67M39 19V24M50 19V24M61 19V24M39 19H61", 2, 1.8],
      ["M44 19C40 10 49 10 50 3C51 10 60 10 56 19Z", 1],
      ["M48 59h4v9h-4ZM48 76h4v9h-4ZM48 33h4v6h-4Z", 2],
    ],
  },
  JUZ_30: {
    colors: ["#f6d9a4", "#18c4ba", "#ffc838"],
    pieces: [
      ["M6 66H94L76 82L62 96L50 88L36 95L24 80Z", 0],
      ["M16 40H24V66H16ZM76 34H84V66H76ZM28 50H42V66H28ZM58 46H72V66H58ZM38 40H62V66H38Z", 0],
      ["M38 40C32 28 46 26 50 16C54 26 68 28 62 40ZM28 50C26 42 34 42 35 36C36 42 44 42 42 50ZM58 46C56 38 64 38 65 32C66 38 74 38 72 46ZM16 40L20 24L24 40ZM76 34L80 16L84 34Z", 1],
      ["M47 66V54q3-5 6 0V66ZM18 47h4v6h-4ZM78 42h4v6h-4ZM33 56h4v6h-4ZM63 53h4v6h-4ZM18 57h4v5h-4ZM78 54h4v6h-4Z", 2],
      ["M4 34C10 2 90 2 96 34", 2, 1.2],
      [dot(5, 30, 2.5) + dot(20, 12, 2) + dot(50, 7, 3) + dot(80, 12, 2) + dot(95, 30, 2.5), 2],
    ],
  },
  PERFECT_WEEK: {
    colors: ["#f4e6ff", "#f2bd4c", "#ffffff"],
    pieces: [
      [dot(50, 50, 34), 1, 3],
      [star(7, 17, 7), 1],
      [Array.from({ length: 7 }, (_, i) => dot(...at(i, 7, 34), 11.5)).join(""), 0],
      [Array.from({ length: 7 }, (_, i) => { const [x, y] = at(i, 7, 34); return dot(x - 4, y - 4, 3); }).join(""), 2],
    ],
  },
  COMEBACK: {
    colors: ["#ff4b2f", "#ffa014", "#fff0a8"],
    pieces: [
      ["M50 74C20 80 0 52 14 8C20 40 30 56 50 62C70 56 80 40 86 8C100 52 80 80 50 74Z", 0],
      ["M50 68C32 66 24 46 28 22C36 42 40 50 50 54C60 50 64 42 72 22C76 46 68 66 50 68Z", 1],
      ["M50 14C62 34 40 40 52 58C56 66 50 72 46 66C36 50 56 40 50 14Z", 2],
      ["M50 72C36 82 62 84 48 96", 0, 4.5],
      [dot(50, 7, 5), 2],
    ],
  },
  ACTIVE_WEEKS_8: {
    colors: ["#1fc4a8", "#f2bd4c", "#fff0d0"],
    pieces: [
      [knot(29, 11, 0), 0, 7],
      [knot(22, 8, Math.PI / 5), 1, 3.5],
      [Array.from({ length: 8 }, (_, i) => dot(...at(i, 8, 47), 3.5)).join(""), 2],
    ],
  },
  AWARD_MEMORIZATION: {
    colors: ["#b32e4a", "#f2bd4c", "#fff0a0"],
    pieces: [
      ["M12 40C10 4 90 4 88 40L80 34C78 18 22 18 20 34Z", 0],
      ["M16 52Q22 38 34 44Q42 30 54 40Q66 32 70 44Q80 40 84 52Z", 2],
      ["M10 52H90V92H10Z", 0],
      ["M10 52H90V59H10ZM10 85H90V92H10ZM20 52H27V92H20ZM73 52H80V92H73ZM43 59H57V70L50 76L43 70Z", 1],
    ],
  },
  AWARD_ATTENDANCE: {
    colors: ["#e8dcc4", "#f2bd4c", "#ffc23a"],
    pieces: [
      ["M36 70H64L70 94H30Z", 0],
      [dot(50, 66, 46, 17), 0],
      [dot(50, 64, 33, 11), 1, 2],
      ["M22 66L72 66V20Z", 1],
      [dot(88, 24, 8), 2],
    ],
  },
  AWARD_RECITATION: {
    colors: ["#eef2f6", "#f2bd4c", "#5fd8ff"],
    pieces: [
      ["M50 14C36 6 30 26 30 46M50 14C64 6 70 26 70 46M50 14C24 2 12 34 12 62M50 14C76 2 88 34 88 62", 2, 3],
      ["M48 12H52V48H48Z", 2],
      ["M26 46H74Q68 58 54 60L56 70H44L46 60Q32 58 26 46Z", 0],
      ["M6 70H94Q86 84 62 86L64 90H72V96H28V90H36L38 86Q14 84 6 70Z", 0],
      ["M6 70H94M26 46H74", 1, 3.5],
    ],
  },
  AWARD_COMPETITION: {
    colors: ["#f2bd4c", "#3a5ae0", "#fff0a0"],
    pieces: [
      [star(5, 15, 7, 50, 16), 2],
      ["M29 36H71C71 58 62 66 55 70L54 80H46L45 70C38 66 29 58 29 36Z", 0],
      ["M30 40C8 36 10 64 38 64M70 40C92 36 90 64 62 64", 0, 5],
      ["M31 46H69L67 54H33Z", 1],
      ["M38 80H62L66 86H34Z", 0],
      ["M29 86H71V95H29Z", 1],
    ],
  },
  AWARD_MILESTONE: {
    colors: ["#8b6cff", "#ff5a3c", "#fbf9ff"],
    pieces: [
      ["M4 92L26 56L36 68L50 38L68 70L78 60L96 92Z", 0],
      ["M50 38L60 56L53 53L48 59L44 52L41 57Z", 2],
      ["M50 40V5", 2, 2.5],
      ["M51 7Q64 2 70 9Q78 14 88 12L70 24Q60 22 51 26Z", 1],
    ],
  },
};
