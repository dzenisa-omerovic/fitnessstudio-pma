import Foundation
import SwiftUI
import Combine

import Foundation
import SwiftUI
import Combine

class PasswordResetConfirmationViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isPasswordResetSuccessful = false  // Trigger navigation to AuthenticationView
    
    private let userService = UserService.shared
    private var cancellables = Set<AnyCancellable>()
    
    func resetPassword(email: String, generatedCode: String, newPassword: String) {
        isLoading = true
        errorMessage = nil
        
        userService.resetPassword(email: email, generatedCode: generatedCode, newPassword: newPassword)
            .receive(on: DispatchQueue.main)  // Ensure updates happen on the main thread
            .sink { [weak self] completion in
                self?.isLoading = false
                switch completion {
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                case .finished:
                    break
                }
            } receiveValue: { [weak self] in
                // Successfully reset the password
                self?.isPasswordResetSuccessful = true  // Trigger navigation
                print("Password reset successfully")
            }
            .store(in: &cancellables)
    }
}

struct PasswordResetConfirmationView: View {
    @StateObject private var viewModel = PasswordResetConfirmationViewModel()
    @State private var generatedCode: String = ""
    @State private var newPassword: String = ""
    
    var email: String
    
    var body: some View {
            NavigationView {
                ZStack {
                    PinterestColors.darkBackground.ignoresSafeArea()
                    
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.shield.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 50)
                                .foregroundColor(PinterestColors.primaryRed)
                                .padding(.top, 100)
                            
                            Text("Confirm Password Reset")
                                .font(Pinteresttypography.title(size: 22))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        // Form Container
                        VStack(spacing: 20) {
                            // Reset Code Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Reset Code")
                                    .font(Pinteresttypography.body())
                                    .foregroundColor(.gray)
                                
                                PinterestTextField(
                                    placeholder: "Enter reset code",
                                    text: $generatedCode,
                                    icon: "number"
                                )
                            }
                            
                            // New Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("New Password")
                                    .font(Pinteresttypography.body())
                                    .foregroundColor(.gray)
                                
                                PinterestTextField(
                                    placeholder: "Enter new password",
                                    text: $newPassword,
                                    isSecure: true,
                                    icon: "lock"
                                )
                            }
                            
                            if viewModel.errorMessage != nil {
                                ErrorMessageView(message: "The verification code is incorrect")
                            }
                            
                            PinterestPrimaryButton(
                                title: "Reset Password",
                                action: {
                                    viewModel.resetPassword(
                                        email: email,
                                        generatedCode: generatedCode,
                                        newPassword: newPassword
                                    )
                                },
                                isLoading: viewModel.isLoading
                            )
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                        .padding()
                        
                        Spacer()
                        
                        // Navigation to AuthenticationView when password reset is successful
                        NavigationLink(
                            destination: AuthenticationView(),
                            isActive: $viewModel.isPasswordResetSuccessful
                        ) {
                            EmptyView()
                        }
                    }
                }
                .navigationBarHidden(true)
                .preferredColorScheme(.dark)
            }
        }
    }
