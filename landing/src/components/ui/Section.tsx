import type { ReactNode } from "react";

import { cn } from "@/lib/utils.ts";

type SectionProps = {
  id?: string;
  eyebrow?: string;
  title: string;
  subtitle?: string;
  children: ReactNode;
  className?: string;
  tone?: "paper" | "muted" | "primary";
};

export function Section({
  id,
  eyebrow,
  title,
  subtitle,
  children,
  className,
  tone = "paper",
}: SectionProps) {
  const tones = {
    paper: "bg-background text-foreground",
    muted: "bg-secondary/70 text-foreground",
    primary: "bg-primary text-primary-foreground",
  } as const;

  return (
    <section
      id={id}
      className={cn("relative px-4 py-20 sm:px-6 sm:py-24 lg:px-8", tones[tone], className)}
    >
      <div className="mx-auto w-full max-w-6xl">
        <header className="mx-auto mb-12 max-w-3xl text-center sm:mb-14">
          {eyebrow ? (
            <p
              className={cn(
                "mb-3 text-xs font-semibold tracking-[0.22em] uppercase",
                tone === "primary" ? "text-accent" : "text-accent",
              )}
            >
              {eyebrow}
            </p>
          ) : null}
          <h2
            className={cn(
              "font-serif text-balance text-3xl font-semibold tracking-tight sm:text-4xl md:text-[2.75rem]",
              tone === "primary" ? "text-primary-foreground" : "text-foreground",
            )}
          >
            {title}
          </h2>
          {subtitle ? (
            <p
              className={cn(
                "mt-4 text-base leading-relaxed sm:text-lg",
                tone === "primary"
                  ? "text-primary-foreground/85"
                  : "text-muted-foreground",
              )}
            >
              {subtitle}
            </p>
          ) : null}
        </header>
        {children}
      </div>
    </section>
  );
}
