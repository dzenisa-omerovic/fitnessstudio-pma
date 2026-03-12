package com.example.demo.user;

import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
@AllArgsConstructor
@Slf4j
public class UserController {

    private final UserService userService;

    @PostMapping("/password-reset/initiate")
    public ResponseEntity<Void> initiatePasswordReset(@RequestBody Email email) {
        log.info("Initiating password reset for email: {}", email.getEmail());
        userService.initiatePasswordReset(email.getEmail());
        return ResponseEntity.ok().build();
    }

    @PostMapping("/password-reset/confirm")
    public ResponseEntity<Void> resetPassword(@RequestBody ResetPasswordRequest resetRequest) {
        userService.resetPassword(
                resetRequest.getEmail(),
                resetRequest.getGeneratedCode(),
                resetRequest.getNewPassword()
        );
        return ResponseEntity.ok().build();
    }
}
