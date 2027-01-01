import type { ButtonHTMLAttributes, ReactNode } from "react";

import { cn } from "@/lib/utils.ts";

const variants = {
  primary:
    "bg-primary text-primary-foreground shadow-[0_10px_30px_-12px_rgba(12,74,78,0.55)] hover:bg-primary/90",
  secondary:
    "border border-border bg-card/80 text-foreground hover:border-accent/50 hover:bg-secondary",
  ghost: "text-muted-foreground hover:text-foreground hover:bg-secondary/70",
  onDark:
    "border border-primary-foreground/35 bg-primary-foreground/10 text-primary-foreground hover:border-accent hover:bg-primary-foreground/15",
  accent:
    "bg-accent text-accent-foreground shadow-[0_10px_28px_-14px_rgba(184,149,43,0.55)] hover:bg-accent/90",
} as const;

type Variant = keyof typeof variants;

type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: Variant;
  children: ReactNode;
};

export function Button({
  variant = "primary",
  className,
  children,
  type = "button",
  ...rest
}: ButtonProps) {
  return (
    <button
      type={type}
      className={cn(
        "inline-flex items-center justify-center gap-2 min-h-11 rounded-full px-5 py-2.5 text-sm font-semibold tracking-tight transition-[transform,background-color,box-shadow,border-color,color] duration-200",
        "active:translate-y-px disabled:pointer-events-none disabled:opacity-50",
        variants[variant],
        className,
      )}
      {...rest}
    >
      {children}
    </button>
  );
}

type ButtonLinkProps = {
  href: string;
  external?: boolean;
  download?: boolean | string;
  variant?: Variant;
  className?: string;
  children: ReactNode;
};

export function ButtonLink({
  href,
  external = false,
  download,
  variant = "primary",
  className,
  children,
}: ButtonLinkProps) {
  const classes = cn(
    "inline-flex items-center justify-center gap-2 min-h-11 rounded-full px-5 py-2.5 text-sm font-semibold tracking-tight transition-[transform,background-color,box-shadow,border-color,color] duration-200",
    "active:translate-y-px no-underline",
    variants[variant],
    className,
  );

  if (external && !download) {
    return (
      <a
        href={href}
        target="_blank"
        rel="noopener noreferrer"
        className={classes}
      >
        {children}
      </a>
    );
  }

  return (
    <a href={href} className={classes} download={download || undefined}>
      {children}
    </a>
  );
}
