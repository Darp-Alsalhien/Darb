import type { ReactNode } from "react";

import { cn } from "@/lib/utils.ts";

type CardProps = {
  title: string;
  tag?: ReactNode;
  children: ReactNode;
  className?: string;
};

export function Card({ title, tag, children, className }: CardProps) {
  return (
    <article
      className={cn(
        "flex min-w-0 flex-col rounded-3xl border border-border bg-card p-5 shadow-[0_20px_50px_-40px_rgba(26,24,20,0.45)] sm:p-6",
        className,
      )}
    >
      <div className="mb-4 flex items-start justify-between gap-3">
        <h3 className="font-serif text-2xl leading-tight font-semibold text-foreground">{title}</h3>
        {tag}
      </div>
      {children}
    </article>
  );
}
