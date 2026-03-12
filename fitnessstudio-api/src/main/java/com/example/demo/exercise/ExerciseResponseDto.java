package com.example.demo.exercise;

import lombok.Data;

import java.util.List;

@Data
public class ExerciseResponseDto {
    private Long id;
    private String title;
    private String description;
    private List<String> categories;
    private String imageUrl;
    private Long userId;
    private float aspectRatio;
    private String ownerUsername;
}

