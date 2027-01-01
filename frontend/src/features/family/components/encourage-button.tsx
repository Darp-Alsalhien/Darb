import { HeartIcon } from "lucide-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button.tsx";

import { EncourageDialog } from "./encourage-dialog.tsx";

export function EncourageButton({
  studentId,
  childName,
  className,
}: {
  studentId: string;
  childName: string;
  className?: string;
}) {
  const { t } = useTranslation("family");
  const [open, setOpen] = useState(false);

  return (
    <>
      <Button
        className={className}
        aria-label={t("card.encourageName", { name: childName })}
        aria-haspopup="dialog"
        onClick={() => setOpen(true)}
      >
        <HeartIcon data-icon="inline-start" aria-hidden="true" />
        {t("card.encourage")}
      </Button>
      <EncourageDialog
        studentId={studentId}
        childName={childName}
        open={open}
        onOpenChange={setOpen}
      />
    </>
  );
}
