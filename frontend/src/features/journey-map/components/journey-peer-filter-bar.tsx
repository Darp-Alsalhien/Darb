import { useId } from "react";
import { useTranslation } from "react-i18next";

import { Label } from "@/components/ui/label.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";

import type { JourneyCircleRef } from "../api/journey-peers-api.ts";
import {
  parsePeerFilterKey,
  peerFilterKey,
  type PeerFilter,
} from "../lib/journey-peer-filter.ts";

interface JourneyPeerFilterBarProps {
  value: PeerFilter;
  options: JourneyCircleRef[];
  // The viewer's current circle gets the "My circle" label instead of its name.
  myCircleId?: string;
  onChange: (filter: PeerFilter) => void;
}

export function JourneyPeerFilterBar({
  value,
  options,
  myCircleId,
  onChange,
}: JourneyPeerFilterBarProps) {
  const { t } = useTranslation("app");
  const triggerId = useId();
  const myCircle = options.find((circle) => circle.id === myCircleId);

  return (
    <div className="flex max-w-xs flex-col gap-2">
      <Label htmlFor={triggerId}>{t("journey.filterLabel")}</Label>
      <Select
        value={peerFilterKey(value)}
        onValueChange={(key) => onChange(parsePeerFilterKey(key))}
      >
        <SelectTrigger id={triggerId} className="min-h-11">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {myCircle ? (
            <SelectItem
              value={peerFilterKey({ kind: "circle", circleId: myCircle.id })}
              className="min-h-11"
            >
              {t("journey.myCircle")}
            </SelectItem>
          ) : null}
          <SelectItem value={peerFilterKey({ kind: "mosque" })} className="min-h-11">
            {t("journey.wholeMosque")}
          </SelectItem>
          {options
            .filter((circle) => circle.id !== myCircleId)
            .map((circle) => (
              <SelectItem
                key={circle.id}
                value={peerFilterKey({ kind: "circle", circleId: circle.id })}
                className="min-h-11"
              >
                {circle.name}
              </SelectItem>
            ))}
        </SelectContent>
      </Select>
    </div>
  );
}
