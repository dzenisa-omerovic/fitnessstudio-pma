package com.example.demo.workout;

import com.example.demo.exercise.ExerciseService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/workout-plans")
@RequiredArgsConstructor
public class WorkoutPlanController {
    private final WorkoutPlanService workoutPlanService;

    private final ExerciseService exerciseService;

    @PostMapping
    public ResponseEntity<WorkoutPlanDetailsDto> createWorkoutPlan(@RequestBody WorkoutPlanDto workoutPlanDto) {
        WorkoutPlanDetailsDto created= workoutPlanService.createWorkoutPlan(workoutPlanDto);
        return new ResponseEntity<>(created, HttpStatus.CREATED);
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<WorkoutPlan>> getWorkoutPlansByUser(@PathVariable Long userId) {
        List<WorkoutPlan> workoutPlans = workoutPlanService.getAllWorkoutPlansByUser(userId);
        return ResponseEntity.ok(workoutPlans);
    }

    @GetMapping("/{workoutPlanId}/with-exercises")
    public ResponseEntity<WorkoutPlanWithExercisesDto> getWorkoutPlanWithExercises(
            @PathVariable Long workoutPlanId) {

        WorkoutPlanWithExercisesDto workoutPlan =
                workoutPlanService.getWorkoutPlanWithExercisesById(workoutPlanId);

        return ResponseEntity.ok(workoutPlan);
    }

    @PostMapping("/{exerciseId}/{workoutPlanId}")
    public ResponseEntity<Void> addExerciseToWorkoutPlan(@PathVariable Long exerciseId, @PathVariable Long workoutPlanId) {
//        exerciseService.addExerciseToWorkoutPlan(exerciseId, workoutPlanId);
        boolean added = exerciseService.addExerciseToWorkoutPlan(exerciseId, workoutPlanId);

        if (!added) {
            // already exists
            return ResponseEntity.status(HttpStatus.CONFLICT).build();  // 409
        }

        return ResponseEntity.ok().build();
    }

    @GetMapping("/user/small/{userId}")
    public ResponseEntity<List<WorkoutPlanCardDto>> getCardsByUser(@PathVariable Long userId) {
        List<WorkoutPlanCardDto> cards = workoutPlanService.getAllCardsByUser(userId);
        return ResponseEntity.ok(cards);
    }

    @DeleteMapping("/{workoutPlanId}")
    public ResponseEntity<Void> deleteWorkoutPlan(@PathVariable Long workoutPlanId) {
        workoutPlanService.deleteWorkoutPlan(workoutPlanId);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/names/{userId}")
    public ResponseEntity<List<String>> getWorkoutPlanTitlesByUserId(@PathVariable Long userId){
        List<String> titles = workoutPlanService.getTitlesByUser(userId);
        return ResponseEntity.ok(titles);
    }

    @GetMapping("/user/{userId}/with-exercises")
    public ResponseEntity<List<WorkoutPlanWithExercisesDto>> getWorkoutPlansWithExercisesByUser(@PathVariable Long userId) {
        List<WorkoutPlanWithExercisesDto> workoutPlans = workoutPlanService.getWorkoutPlansWithExercisesByUser(userId);
        return ResponseEntity.ok(workoutPlans);
    }

    @GetMapping("/others/{userId}/with-exercises")
    public ResponseEntity<List<WorkoutPlanWithExercisesDto>> getWorkoutPlansWithExercisesForOthers(
            @PathVariable Long userId) {

        List<WorkoutPlanWithExercisesDto> workoutPlans =
                workoutPlanService.getWorkoutPlansWithExercisesForOthers(userId);

        return ResponseEntity.ok(workoutPlans);
    }


    @GetMapping("/with-exercises")
    public ResponseEntity<List<WorkoutPlanWithExercisesDto>> getAllWorkoutPlansWithExercises() {
        List<WorkoutPlanWithExercisesDto> workoutPlans = workoutPlanService.getAllWorkoutPlansWithExercises();
        return ResponseEntity.ok(workoutPlans);
    }

}

