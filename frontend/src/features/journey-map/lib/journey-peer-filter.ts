import type { JourneyCircleRef, PeerJourneyMarker } from "../api/journey-peers-api.ts";

export type PeerFilter = { kind: "mosque" } | { kind: "circle"; circleId: string };

const MOSQUE_KEY = "mosque";
const CIRCLE_KEY_PREFIX = "circle:";

export function filterPeers(
  markers: readonly PeerJourneyMarker[],
  filter: PeerFilter,
): PeerJourneyMarker[] {
  if (filter.kind === "mosque") {
    return [...markers];
  }
  return markers.filter(
    (marker) => marker.isSelf || marker.circles.some((circle) => circle.id === filter.circleId),
  );
}

export function peerCircleOptions(markers: readonly PeerJourneyMarker[]): JourneyCircleRef[] {
  const circlesById = new Map<string, JourneyCircleRef>();
  for (const marker of markers) {
    for (const circle of marker.circles) {
      circlesById.set(circle.id, { id: circle.id, name: circle.name });
    }
  }
  return [...circlesById.values()].sort((a, b) => a.name.localeCompare(b.name));
}

export function peerFilterKey(filter: PeerFilter): string {
  return filter.kind === "mosque" ? MOSQUE_KEY : `${CIRCLE_KEY_PREFIX}${filter.circleId}`;
}

export function parsePeerFilterKey(key: string): PeerFilter {
  if (key.startsWith(CIRCLE_KEY_PREFIX) && key.length > CIRCLE_KEY_PREFIX.length) {
    return { kind: "circle", circleId: key.slice(CIRCLE_KEY_PREFIX.length) };
  }
  return { kind: "mosque" };
}
