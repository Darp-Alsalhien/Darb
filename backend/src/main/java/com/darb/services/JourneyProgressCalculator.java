package com.darb.services;

import com.darb.dtos.mushaf.HalfPageEntry;
import com.darb.repositories.AssessedHalf;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Derives journey progress from assessed half-pages. A page counts as complete only when every half the
 * mushaf map defines for it was assessed. Runs in O(attempts) using a per-page half count built once.
 */
@Component
public class JourneyProgressCalculator {

    private final Map<Integer, Integer> halvesPerPage;

    public JourneyProgressCalculator(MushafMapService mushafMapService) {
        this.halvesPerPage = mushafMapService.getAllHalves().stream()
                .collect(Collectors.toUnmodifiableMap(
                        HalfPageEntry::getPage, half -> 1, Integer::sum));
    }

    /** Attempts of one student, possibly spanning several circles; repeats of a half-page count once. */
    public JourneyProgress compute(Collection<AssessedHalf> attempts) {
        Set<String> distinctHalves = new HashSet<>();
        Map<Integer, Integer> assessedPerPage = new HashMap<>();
        for (AssessedHalf attempt : attempts) {
            int page = attempt.page();
            if (halvesPerPage.containsKey(page)
                    && distinctHalves.add(page + "-" + attempt.half().name())) {
                assessedPerPage.merge(page, 1, Integer::sum);
            }
        }

        int furthestPage = 0;
        int pagesComplete = 0;
        for (Map.Entry<Integer, Integer> entry : assessedPerPage.entrySet()) {
            if (entry.getValue().equals(halvesPerPage.get(entry.getKey()))) {
                pagesComplete++;
                furthestPage = Math.max(furthestPage, entry.getKey());
            }
        }
        return new JourneyProgress(furthestPage, pagesComplete, distinctHalves.size());
    }

    public record JourneyProgress(int furthestPage, int pagesComplete, int halvesAssessed) {
    }
}
