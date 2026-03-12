package com.example.demo.workout;

import com.example.demo.exercise.ExerciseResponseDto;
import lombok.Data;

import java.util.List;

@Data
public class WorkoutPlanWithExercisesDto {
    public Long id;
    public String title;
    public String description;
    public Long userId;
    public String ownerUsername;
    public List<ExerciseResponseDto> exercises;
    public String url;
    public Integer exercisesCount;
}
