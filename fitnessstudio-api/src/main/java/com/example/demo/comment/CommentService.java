package com.example.demo.comment;

import com.example.demo.exercise.Exercise;
import com.example.demo.exercise.ExerciseRepository;
import com.example.demo.user.User;
import com.example.demo.user.UserRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class CommentService {
    private CommentRepository commentRepository;
    private ExerciseRepository exerciseRepository;
    private UserRepository userRepository;

    public Comment addComment(CommentDto commentDto) {
        User user = userRepository.findById(commentDto.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        Exercise exercise = exerciseRepository.findById(commentDto.getExerciseId())
                .orElseThrow(() -> new IllegalArgumentException("Exercise not found"));

        Comment comment = Comment.builder()
                .content(commentDto.getContent())
                .user(user)
                .exercise(exercise)
                .build();

        return commentRepository.save(comment);
    }

    public List<Comment> getCommentsByExercise(Long exerciseId) {
        return commentRepository.findByExerciseId(exerciseId);
    }

    public void deleteComment(Long commentId) {
        if (!commentRepository.existsById(commentId)) {
            throw new IllegalArgumentException("Comment not found");
        }
        commentRepository.deleteById(commentId);
    }
}

