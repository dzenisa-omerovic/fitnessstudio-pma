package com.example.demo.exercise;

import com.example.demo.stats.StatsService;
import com.example.demo.workout.WorkoutPlan;
import com.example.demo.workout.WorkoutPlanRepository;
import com.example.demo.user.User;
import com.example.demo.user.UserRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

@Service
@AllArgsConstructor
public class ExerciseService {
    private final ExerciseRepository exerciseRepository;
    private final UserRepository userRepository;

    private final WorkoutPlanRepository workoutPlanRepository;
    private final StatsService statsService;


    public DailyChallengeDto getDailyChallenge() {

        Exercise exercise = exerciseRepository.findRandomExercise();
        if (exercise == null) {
            throw new IllegalStateException("No exercises in database");
        }

        List<String> challenges = List.of(
                "Uradi 3 serije po 12 ponavljanja",
                "Pokušaj 4 serije sa kraćim pauzama",
                "Dodaj 2 ponavljanja u svakoj seriji",
                "Radi 60 sekundi bez prestanka",
                "Izvedi serije što sporije, fokus na formu"
        );

        String randomChallenge = challenges.get((int)(Math.random() * challenges.size()));

        DailyChallengeDto dto = new DailyChallengeDto();
        dto.setId(exercise.getId());
        dto.setTitle(exercise.getTitle());
        dto.setDescription(exercise.getDescription());
        dto.setImageUrl(exercise.getImageUrl());
        dto.setAspectRatio(exercise.getAspectRatio());
        dto.setChallengeText(randomChallenge);

        return dto;
    }



    public Exercise createExercise(ExerciseDto exerciseDto) {
        User user = userRepository.findById(exerciseDto.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        List<String> categories = Arrays.asList(exerciseDto.getCategories().split(","));
        float aspectRatio = exerciseDto.getImageHeight() / exerciseDto.getImageWidth(); // Calculate aspect ratio

        Exercise exercise = Exercise.builder()
                .title(exerciseDto.getTitle())
                .description(exerciseDto.getDescription())
                .imageUrl(exerciseDto.getImageUrl())
                .categories(categories)
                .user(user)
                .imageHeight(exerciseDto.getImageHeight())
                .imageWidth(exerciseDto.getImageWidth())
                .aspectRatio(aspectRatio)
                .build();

        return exerciseRepository.save(exercise);
    }


    public Exercise getExercise(Long id) {
        return exerciseRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Exercise not found"));
    }

    public List<Exercise> getExercisesByWorkoutPlan(String workoutitle) {
        System.out.println("➡️ getExercisesByWorkoutPlan called with title = '" + workoutitle + "'");
        WorkoutPlan workoutPlan = workoutPlanRepository.findByTitle(workoutitle);

        if (workoutPlan != null) {
            System.out.println("Found workout plan id=" + workoutPlan.getId()
                    + " with title='" + workoutPlan.getTitle() + "'");
            System.out.println("   Current exercises size in plan entity = " + workoutPlan.getExercises().size());

            List<Exercise> list = exerciseRepository.findAllByWorkoutPlans(workoutPlan);

            System.out.println("Exercises returned from repository = " + list.size());
            return list;
        } else {
            System.out.println("No workout plan found for title='" + workoutitle + "'");
            return Collections.emptyList();
        }
    }

    public List<Exercise> getAllExercises() {
        return exerciseRepository.findAll();
    }

public boolean addExerciseToWorkoutPlan(Long exerciseId, Long workoutPlanId) {
    Exercise exercise = exerciseRepository.findById(exerciseId)
            .orElseThrow(() -> new IllegalArgumentException("Exercise not found"));

    WorkoutPlan workoutPlan = workoutPlanRepository.findById(workoutPlanId)
            .orElseThrow(() -> new IllegalArgumentException("Workout plan not found"));

    // ako već sadrži ovu vežbu – ne dodaj ponovo
    if (workoutPlan.getExercises().contains(exercise)) {
        return false; // već je u ovom planu
    }

    workoutPlan.getExercises().add(exercise);
    workoutPlanRepository.save(workoutPlan);
    statsService.recordExerciseAddedToPlan(workoutPlan.getUser().getId());

    return true; // uspešno dodato
}


public void deleteExercise(Long exerciseId) {
    Exercise exercise = exerciseRepository.findById(exerciseId)
            .orElseThrow(() -> new IllegalArgumentException("Exercise not found"));

    // prvo raskini veze sa workout planovima da join tabela bude čista
    for (WorkoutPlan plan : exercise.getWorkoutPlans()) {
        plan.getExercises().remove(exercise);
    }
    exercise.getWorkoutPlans().clear();

    exerciseRepository.delete(exercise);
}


    public List<Exercise> getAllExercisesByUser(Long userId) {
        return exerciseRepository.findAllByUserId(userId);
    }
}
