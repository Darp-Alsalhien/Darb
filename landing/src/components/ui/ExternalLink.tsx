import type { AnchorHTMLAttributes, ReactNode } from "react";

import { cn } from "@/lib/utils.ts";

type ExternalLinkProps = Omit<
  AnchorHTMLAttributes<HTMLAnchorElement>,
  "href" | "rel" | "target"
> & {
  href: string;
  children: ReactNode;
};

/** Hardens outbound links: new tab + noopener noreferrer. */
export function ExternalLink({
  href,
  children,
  className,
  ...rest
}: ExternalLinkProps) {
  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      className={cn(className)}
      {...rest}
    >
      {children}
    </a>
  );
}
