package com.example.demo.exercise;

import org.springframework.stereotype.Service;

@Service
public class ExerciseMapper {

    public ExerciseResponseDto mapToDto(Exercise exercise) {
        ExerciseResponseDto dto = new ExerciseResponseDto();
        dto.setId(exercise.getId());
        dto.setTitle(exercise.getTitle());
        dto.setDescription(exercise.getDescription());
        dto.setCategories(exercise.getCategories());
        dto.setImageUrl(exercise.getImageUrl());
        dto.setUserId(exercise.getUser().getId());
        dto.setAspectRatio(exercise.getImageWidth() / exercise.getImageHeight());
        dto.setOwnerUsername(exercise.getUser().getUsername());
        return dto;
    }

}

