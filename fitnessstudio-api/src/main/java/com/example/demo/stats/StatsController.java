package com.example.demo.stats;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/stats")
@RequiredArgsConstructor
public class StatsController {

    private final StatsService statsService;

    // app open – zove frontend na startu
    @PostMapping("/app-open")
    public ResponseEntity<Void> appOpen(@RequestParam Long userId) {
        statsService.recordAppOpen(userId);
        return ResponseEntity.ok().build();
    }

    // exercise view – zove ExerciseInfoView u onAppear
    @PostMapping("/exercise-view")
    public ResponseEntity<Void> exerciseView(@RequestParam Long userId) {
        statsService.recordExerciseView(userId);
        return ResponseEntity.ok().build();
    }

    // weekly stats card
    @GetMapping("/weekly")
    public ResponseEntity<WeeklyStatsDto> getWeekly(@RequestParam Long userId) {
        return ResponseEntity.ok(statsService.getWeeklyStats(userId));
    }
}
