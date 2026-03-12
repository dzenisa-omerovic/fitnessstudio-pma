package com.example.demo.stats;

import com.example.demo.user.User;
import com.example.demo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

@Service
@RequiredArgsConstructor
public class StatsService {

    private final ActivityEventRepository activityEventRepository;
    private final UserRepository userRepository;

    // opći helper
    public void recordEvent(Long userId, ActivityType type) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        ActivityEvent event = ActivityEvent.builder()
                .user(user)
                .type(type)
                .createdAt(Instant.now())
                .build();

        activityEventRepository.save(event);
    }

    // specifični helperi (radi lakšeg pozivanja)
    public void recordAppOpen(Long userId) {
        recordEvent(userId, ActivityType.APP_OPEN);
    }

    public void recordExerciseView(Long userId) {
        recordEvent(userId, ActivityType.EXERCISE_VIEW);
    }

    public void recordExerciseAddedToPlan(Long userId) {
        recordEvent(userId, ActivityType.EXERCISE_ADDED_TO_PLAN);
    }

    public void recordWorkoutPlanCreated(Long userId) {
        recordEvent(userId, ActivityType.WORKOUTPLAN_CREATED);
    }

    // weekly stats
    public WeeklyStatsDto getWeeklyStats(Long userId) {
        Instant weekAgo = Instant.now().minus(7, ChronoUnit.DAYS);

        WeeklyStatsDto dto = new WeeklyStatsDto();
        dto.setExercisesViewedThisWeek(
                activityEventRepository.countByUser_IdAndTypeAndCreatedAtAfter(
                        userId, ActivityType.EXERCISE_VIEW, weekAgo)
        );
        dto.setExercisesAddedToPlanThisWeek(
                activityEventRepository.countByUser_IdAndTypeAndCreatedAtAfter(
                        userId, ActivityType.EXERCISE_ADDED_TO_PLAN, weekAgo)
        );
        dto.setWorkoutPlansCreatedThisWeek(
                activityEventRepository.countByUser_IdAndTypeAndCreatedAtAfter(
                        userId, ActivityType.WORKOUTPLAN_CREATED, weekAgo)
        );
        dto.setAppOpensThisWeek(
                activityEventRepository.countByUser_IdAndTypeAndCreatedAtAfter(
                        userId, ActivityType.APP_OPEN, weekAgo)
        );

        return dto;
    }
}
