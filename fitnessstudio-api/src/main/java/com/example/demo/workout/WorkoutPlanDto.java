package com.example.demo.workout;

import lombok.Data;

@Data
public class WorkoutPlanDto {
    private String title;
    private String description;
    private Long userId;
}
