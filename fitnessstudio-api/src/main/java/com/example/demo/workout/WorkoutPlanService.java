package com.example.demo.workout;


import com.example.demo.stats.StatsService;
import com.example.demo.user.User;
import com.example.demo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class WorkoutPlanService {
    private final WorkoutPlanRepository workoutPlanRepository;

    private final WorkoutPlanMapper workoutPlanMapper;
    private final UserRepository userRepository;
    private final StatsService statsService;

    public WorkoutPlanDetailsDto createWorkoutPlan(WorkoutPlanDto workoutPlanDto) {
        User user = userRepository.findById(workoutPlanDto.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        WorkoutPlan workoutPlan = WorkoutPlan.builder()
                .title(workoutPlanDto.getTitle())
                .description(workoutPlanDto.getDescription())
                .user(user)
                .build();

        WorkoutPlan saved = workoutPlanRepository.save(workoutPlan);

        // ovde upišeš event za statistiku
        statsService.recordWorkoutPlanCreated(workoutPlanDto.getUserId());

        return workoutPlanMapper.toDetailsDto(saved);
    }
    public WorkoutPlanWithExercisesDto getWorkoutPlanWithExercisesById(Long workoutPlanId) {
        WorkoutPlan workoutPlan = workoutPlanRepository.findById(workoutPlanId)
                .orElseThrow(() -> new IllegalArgumentException("Workout plan not found"));

        return workoutPlanMapper.toWithExercisesDto(workoutPlan);
    }

    public List<WorkoutPlanWithExercisesDto> getWorkoutPlansWithExercisesForOthers(Long currentUserId) {
        return workoutPlanRepository.findAll().stream()
                .filter(plan -> !plan.getUser().getId().equals(currentUserId)) // sve OSIM ulogovanog
                .map(workoutPlanMapper::toWithExercisesDto)
                .toList();
    }


    public void deleteWorkoutPlan(Long id) {
        if (!workoutPlanRepository.existsById(id)) {
            throw new IllegalArgumentException("Workout plan not found");
        }
        workoutPlanRepository.deleteById(id);
    }
    public List<WorkoutPlan> getAllWorkoutPlansByUser(Long userId) {
        return workoutPlanRepository.findAllByUser_Id(userId);
    }
    public List<WorkoutPlanCardDto> getAllCardsByUser(Long userId) {
        return workoutPlanRepository.findAllByUser_Id(userId).stream()
                .map(workoutPlanMapper::toCardDto)
                .toList();
    }

    public List<String> getTitlesByUser(Long userId){
        return workoutPlanRepository.findAllByUser_Id(userId).stream()
                .map(WorkoutPlan::getTitle)
                .toList();
    }

    public List<WorkoutPlanWithExercisesDto> getWorkoutPlansWithExercisesByUser(Long userId) {
        return workoutPlanRepository.findAllByUser_Id(userId).stream()
                .map(workoutPlanMapper::toWithExercisesDto)
                .toList();
    }

    public List<WorkoutPlanWithExercisesDto> getAllWorkoutPlansWithExercises() {
        return workoutPlanRepository.findAll().stream()
                .map(workoutPlanMapper::toWithExercisesDto)
                .toList();
    }
}

