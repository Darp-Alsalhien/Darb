package com.darb.dtos.memorization;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PeerJourneyMarkersResponse {

    private List<PeerJourneyMarkerDto> markers;
}
