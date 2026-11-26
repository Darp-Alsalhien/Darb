import { cn } from "@/lib/utils";

import { MushafTextPanel } from "@/features/mushaf/index.ts";
import type { MemorizationStamp } from "@/features/memorization/types/index.ts";

interface MushafSpotlightProps {
  ayahs: Array<{ surah: number; ayah: number }>;
  ayahTextMap?: Map<string, string>;
  stamps: MemorizationStamp[];
  readonly?: boolean;
  onAyahClick?: (surah: number, ayah: number) => void;
  className?: string;
}

export function MushafSpotlight({
  ayahs,
  ayahTextMap,
  stamps,
  readonly,
  onAyahClick,
  className,
}: MushafSpotlightProps) {
  return (
    <MushafTextPanel
      ayahs={ayahs}
      ayahTextMap={ayahTextMap}
      stamps={stamps}
      readonly={readonly}
      onAyahClick={readonly ? undefined : onAyahClick}
      className={cn(className)}
    />
  );
}
