package com.example.demo.user;

import com.example.demo.smtp.EmailSenderService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
@Slf4j
public class UserService {

    private final UserRepository userRepository;
    private final EmailSenderService emailSenderService;
    private final PasswordEncoder passwordEncoder;

    public void initiatePasswordReset(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        long generatedCode = (long) (100000 + Math.random() * 900000);
        user.setGeneratedCode(generatedCode);

        userRepository.save(user);

        String htmlBody = createPasswordResetEmailBody(generatedCode);
        emailSenderService.sendEmail(
                user.getEmail(),
                "Password Reset Code",
                htmlBody
        );
    }

    public void resetPassword(String email, Long generatedCode, String newPassword) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        if (!user.getGeneratedCode().equals(generatedCode)) {
            throw new IllegalArgumentException("Invalid reset code");
        }

        log.info("Resetting password for user: " + user.getEmail());
        log.info("New password: " + newPassword);

        user.setPassword(passwordEncoder.encode(newPassword));
        user.setGeneratedCode(null);
        userRepository.save(user);
    }

    private String createPasswordResetEmailBody(long generatedCode) {
        return String.format("""
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <style>
                body { 
                    font-family: 'Inter', Arial, sans-serif; 
                    line-height: 1.6; 
                    color: #333; 
                    background-color: #f0f0f0;
                    margin: 0;
                    padding: 0;
                }
                .container { 
                    max-width: 600px; 
                    margin: 0 auto; 
                    padding: 20px; 
                    background-color: white; 
                    border-radius: 10px; 
                    box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
                }
                .message { 
                    text-align: center; 
                }
                .code { 
                    background-color: #E60023; 
                    color: white; 
                    padding: 10px 20px; 
                    font-size: 24px; 
                    letter-spacing: 3px; 
                    border-radius: 5px; 
                    display: inline-block; 
                    margin: 20px 0; 
                    font-weight: 600;
                }
                .footer {
                    text-align: center;
                    font-size: 12px;
                    color: #666;
                    margin-top: 20px;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="message">
                    <h2>Password Reset</h2>
                    <p>You have requested to reset your password. Use the code below to complete the process:</p>
                    <div class="code">%d</div>
                    <p>If you did not request this, please ignore this email.</p>
                </div>
                <div class="footer">
                    © 2025 Your Pinterest Clone
                </div>
            </div>
        </body>
        </html>
    """, generatedCode);
    }
}

