import { TREASURE_CODES, type TreasureCode } from "@/components/treasury/index.ts";

export const isTreasureCode = (code: string): code is TreasureCode =>
  (TREASURE_CODES as readonly string[]).includes(code);
