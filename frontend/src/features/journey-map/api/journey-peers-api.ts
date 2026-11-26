import { fetchData } from "@/lib/api/pagination.ts";

export interface JourneyCircleRef {
  id: string;
  name: string;
}

export interface PeerJourneyMarker {
  studentId: string;
  displayName: string;
  landmarkKey: string;
  isSelf: boolean;
  circles: JourneyCircleRef[];
}

export interface PeerJourneyMarkersResponse {
  markers: PeerJourneyMarker[];
}

export interface JourneyProfileAchievement {
  id: string;
  type: string;
  title: string;
  description: string;
  awardedDate: string | null;
}

export interface JourneyProfileRecentAttempt {
  sessionDate: string;
  page: number;
  half: "A" | "B";
}

export interface StudentJourneyProfile {
  studentId: string;
  displayName: string;
  circles: JourneyCircleRef[];
  furthestPage: number;
  pagesComplete: number;
  halvesAssessed: number;
  lastSessionDate: string | null;
  achievements: JourneyProfileAchievement[];
  recent: JourneyProfileRecentAttempt[];
}

const BASE = "/api/v1/memorization";

function viewerQuery(viewerStudentId: string): string {
  return new URLSearchParams({ viewerStudentId }).toString();
}

export const journeyPeersApi = {
  fetchPeers(viewerStudentId: string) {
    return fetchData<PeerJourneyMarkersResponse>(
      `${BASE}/journey-peers?${viewerQuery(viewerStudentId)}`,
    );
  },
  fetchProfile(studentId: string, viewerStudentId: string) {
    return fetchData<StudentJourneyProfile>(
      `${BASE}/students/${encodeURIComponent(studentId)}/journey-profile?${viewerQuery(viewerStudentId)}`,
    );
  },
};
