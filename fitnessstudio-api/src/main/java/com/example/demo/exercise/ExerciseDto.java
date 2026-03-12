package com.example.demo.exercise;

import lombok.Data;

@Data
public class ExerciseDto {
    private String title;
    private String description;
    private String categories;
    private String imageUrl;
    private Long userId;
    private float imageHeight;
    private float imageWidth;
}
