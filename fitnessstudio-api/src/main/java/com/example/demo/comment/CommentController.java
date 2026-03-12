package com.example.demo.comment;

import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/comments")
public class CommentController {

    private final CommentService commentService;
    private final CommentMapper commentMapper;

    public CommentController(CommentService commentService, CommentMapper commentMapper) {
        this.commentService = commentService;
        this.commentMapper = commentMapper;
    }

    @PostMapping
    public CommentResponseDto addComment(@RequestBody CommentDto commentDto) {
        return commentMapper.mapToDto(commentService.addComment(commentDto));
    }

    @GetMapping("/{exerciseId}")
    public List<CommentResponseDto> getCommentsByExercise(@PathVariable Long exerciseId) {
        return commentService.getCommentsByExercise(exerciseId).stream()
                .map(commentMapper::mapToDto)
                .toList();
    }

    @DeleteMapping("/{commentId}")
    public void deleteComment(@PathVariable Long commentId) {
        commentService.deleteComment(commentId);
    }
}
