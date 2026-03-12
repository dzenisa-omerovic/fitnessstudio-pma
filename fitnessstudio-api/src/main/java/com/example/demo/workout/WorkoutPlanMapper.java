package com.example.demo.workout;

import com.example.demo.exercise.ExerciseMapper;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class WorkoutPlanMapper {

    public final ExerciseMapper exerciseMapper;
    public WorkoutPlanCardDto toCardDto(WorkoutPlan workoutPlan) {
        WorkoutPlanCardDto dto = new WorkoutPlanCardDto();
        dto.id = workoutPlan.getId();
        dto.title = workoutPlan.getTitle();
        dto.url = workoutPlan.getUrlOfFirstExercise();
        dto.exercisesCount = workoutPlan.getExercises().size();
        return dto;
    }

    public WorkoutPlanDetailsDto toDetailsDto(WorkoutPlan workoutPlan) {
        WorkoutPlanDetailsDto dto = new WorkoutPlanDetailsDto();
        dto.id = workoutPlan.getId();
        dto.title = workoutPlan.getTitle();
        dto.description = workoutPlan.getDescription();
        dto.userId = workoutPlan.getUser().getId();
        return dto;
    }

    public WorkoutPlanWithExercisesDto toWithExercisesDto(WorkoutPlan workoutPlan) {
        WorkoutPlanWithExercisesDto dto = new WorkoutPlanWithExercisesDto();
        dto.id = workoutPlan.getId();
        dto.title = workoutPlan.getTitle();
        dto.description = workoutPlan.getDescription();
        dto.userId = workoutPlan.getUser().getId();
        dto.ownerUsername = workoutPlan.getUser().getUsername();
        dto.url = workoutPlan.getUrlOfFirstExercise();
        dto.exercisesCount = workoutPlan.getExercises().size();
        dto.exercises = workoutPlan.getExercises().stream()
                .map(exerciseMapper::mapToDto)
                .toList();
        return dto;
    }
}
