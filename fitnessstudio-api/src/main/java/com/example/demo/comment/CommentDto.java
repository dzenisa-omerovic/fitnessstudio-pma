package com.example.demo.comment;

import lombok.Data;

@Data
public class CommentDto {
    private String content;
    private Long exerciseId;
    private Long userId;
}
