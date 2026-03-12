package com.example.demo.user;

import lombok.Data;

@Data
public class ResetPasswordRequest {
    private String email;
    private Long generatedCode;
    private String newPassword;

}
