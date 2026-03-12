package com.example.demo.exercise;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.List;

@RestController
@RequestMapping("/api/exercises")
public class ExerciseController {
    private final ExerciseService exerciseService;
    private final ExerciseMapper exerciseMapper;

    public ExerciseController(ExerciseService exerciseService, ExerciseMapper exerciseMapper) {
        this.exerciseService = exerciseService;
        this.exerciseMapper = exerciseMapper;
    }

    @PostMapping
    public ResponseEntity<ExerciseResponseDto> createExercise(@RequestBody ExerciseDto exerciseDto) {
        return ResponseEntity.ok(exerciseMapper.mapToDto(exerciseService.createExercise(exerciseDto)));
    }
    @GetMapping("/daily-challenge")
    public DailyChallengeDto getDailyChallenge() {
        return exerciseService.getDailyChallenge();
    }

    @GetMapping("/{id}")
    public ResponseEntity<ExerciseResponseDto> getExercise(@PathVariable Long id) {
        Exercise exercise = exerciseService.getExercise(id);
        return ResponseEntity.ok(exerciseMapper.mapToDto(exercise));
    }

    @GetMapping
    public ResponseEntity<List<ExerciseResponseDto>> getExercises(@RequestParam(required = false) String workoutTitle) {
        List<Exercise> exercises;

        if (workoutTitle != null && !workoutTitle.isEmpty()) {
            exercises = exerciseService.getExercisesByWorkoutPlan(workoutTitle);
        } else {
            exercises = exerciseService.getAllExercises();
        }

        Collections.shuffle(exercises);

        return ResponseEntity.ok(exercises.stream().map(exerciseMapper::mapToDto).toList());
    }


    @DeleteMapping("/{exerciseId}")
    public ResponseEntity<Void> deleteExercise(@PathVariable Long exerciseId) {
        exerciseService.deleteExercise(exerciseId);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/users/{userId}")
    public ResponseEntity<List<ExerciseResponseDto>> getAllExercisesByUser(@PathVariable Long userId) {
        List<Exercise> exercises = exerciseService.getAllExercisesByUser(userId);
        return ResponseEntity.ok(exercises.stream().map(exerciseMapper::mapToDto).toList());
    }


}
