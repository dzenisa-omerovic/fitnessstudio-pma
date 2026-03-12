package com.example.demo.exercise;

import lombok.Data;

@Data
public class DailyChallengeDto {
    private Long id;
    private String title;
    private String description;
    private String imageUrl;
    private float aspectRatio;
    private String challengeText;
}
