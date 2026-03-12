package com.example.demo.comment;
import org.springframework.stereotype.Service;

@Service
public class CommentMapper {

    public CommentResponseDto mapToDto(Comment comment) {
        CommentResponseDto dto = new CommentResponseDto();
        dto.setId(comment.getId());
        dto.setContent(comment.getContent());
        dto.setExerciseId(comment.getExercise().getId());
        dto.setUserId(comment.getUser().getId());
        dto.setCreatedAt(comment.getCreatedAt());
        dto.setOwnerUsername(comment.getUser().getUsername());
        return dto;
    }


}
