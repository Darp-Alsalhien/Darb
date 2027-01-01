import { SparklesIcon } from "lucide-react";

import { TreasureThumb } from "@/components/treasury/index.ts";

import { isTreasureCode } from "../treasure-codes.ts";

/**
 * The picture of one badge. Decorative: the text next to it carries the name and state.
 * With `visible={false}` only the space is kept, so pictures are not drawn off screen.
 */
export function BadgeArt({
  code,
  earned,
  progress,
  size = 72,
  visible = true,
}: {
  code: string;
  earned: boolean;
  /** 0-1 */
  progress: number;
  size?: number;
  visible?: boolean;
}) {
  return (
    <span aria-hidden="true" className="flex shrink-0 justify-center">
      {visible && isTreasureCode(code) ? (
        <TreasureThumb
          code={code}
          earned={earned}
          progress={progress}
          size={size}
          label=""
        />
      ) : (
        <span
          className="flex items-center justify-center rounded-full bg-muted text-muted-foreground"
          style={{ width: size, height: size }}
        >
          <SparklesIcon className="size-6" />
        </span>
      )}
    </span>
  );
}
