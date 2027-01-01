import type { ReactNode } from "react";

import type { EncouragementCode } from "@/features/journey";

import { cn } from "@/lib/utils";

const MOTIFS: Record<EncouragementCode, ReactNode> = {
  // Eight-pointed star.
  MASHALLAH: (
    <>
      <path d="M11 11h26v26H11z" />
      <path d="M24 5.6 42.4 24 24 42.4 5.6 24z" />
      <circle cx="24" cy="24" r="5" className="fill-current" />
    </>
  ),
  // Medal with ribbons.
  PROUD: (
    <>
      <path d="m15 6 7 13M33 6l-7 13" />
      <circle cx="24" cy="30" r="12" />
      <path d="m24 23 2.2 4.6 5 .6-3.7 3.4 1 5-4.5-2.5-4.5 2.5 1-5-3.7-3.4 5-.6z" />
    </>
  ),
  // A path leading onward.
  KEEP_GOING: (
    <>
      <path d="M6 40c14 0 6-16 18-16s4-14 17-14" />
      <path d="m34 4 8 6-8 6" />
      <circle cx="6" cy="40" r="3" className="fill-current" />
    </>
  ),
  // Sprout.
  WELL_DONE: (
    <>
      <path d="M24 42V22M12 42h24" />
      <path d="M24 26C12 26 8 18 8 11c10 0 16 5 16 15Z" />
      <path d="M24 22c0-10 6-16 16-16 0 9-5 16-16 16Z" />
    </>
  ),
  // Crescent and star.
  DUA: (
    <>
      <path d="M30 6a19 19 0 1 0 12 28A15 15 0 0 1 30 6Z" />
      <path d="m36 13 1.8 4.2L42 19l-4.2 1.8L36 25l-1.8-4.2L30 19l4.2-1.8z" />
    </>
  ),
};

export function Motif({ code, className }: { code: EncouragementCode; className?: string }) {
  return (
    <svg
      viewBox="0 0 48 48"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.5"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={cn(
        "size-10 shrink-0",
        code === "KEEP_GOING" && "rtl:-scale-x-100",
        className,
      )}
    >
      {MOTIFS[code]}
    </svg>
  );
}
