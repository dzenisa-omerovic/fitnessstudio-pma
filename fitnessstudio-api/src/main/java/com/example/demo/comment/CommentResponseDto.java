package com.example.demo.comment;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class CommentResponseDto {
    private Long id;
    private String content;
    private Long exerciseId;
    private Long userId;
    private LocalDateTime createdAt;
    private String ownerUsername;
}

