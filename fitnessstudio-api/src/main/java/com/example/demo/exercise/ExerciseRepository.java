package com.example.demo.exercise;

import com.example.demo.workout.WorkoutPlan;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface ExerciseRepository extends JpaRepository<Exercise, Long> {
    List<Exercise> findAllByUserId(Long userId);
    List<Exercise> findAllByWorkoutPlans(WorkoutPlan workoutPlan);
    @Query(value = "SELECT * FROM exercises ORDER BY RANDOM() LIMIT 1", nativeQuery = true)
    Exercise findRandomExercise();
}
