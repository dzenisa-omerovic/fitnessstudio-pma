package com.example.demo.stats;

import lombok.Data;

@Data
public class WeeklyStatsDto {
    private int exercisesViewedThisWeek;
    private int exercisesAddedToPlanThisWeek;
    private int workoutPlansCreatedThisWeek;
    private int appOpensThisWeek;
}
