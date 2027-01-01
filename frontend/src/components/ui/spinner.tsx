import { useTranslation } from "react-i18next";
import { Loader2Icon } from "lucide-react";
import type * as React from "react";

import { cn } from "@/lib/utils.ts";

function Spinner({ className, ...props }: React.ComponentProps<"svg">) {
  const { t } = useTranslation("staff");
  return (
    <Loader2Icon
      role="status"
      aria-label={t("ui.loading")}
      className={cn("motion-safe:animate-spin", className)}
      {...props}
    />
  );
}

export { Spinner };
