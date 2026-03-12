package com.example.demo.workout;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface WorkoutPlanRepository extends JpaRepository<WorkoutPlan, Long> {
    List<WorkoutPlan> findAllByUser_Id(Long userId);
    WorkoutPlan findByTitle(String title);
}
