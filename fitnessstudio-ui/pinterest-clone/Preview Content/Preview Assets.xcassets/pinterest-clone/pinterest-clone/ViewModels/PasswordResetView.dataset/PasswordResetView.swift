import SwiftUI

struct PasswordResetView: View {
    @StateObject private var viewModel = PasswordResetViewModel()
    @State private var email = ""
    
    var body: some View {
            NavigationView {
                ZStack {
                    PinterestColors.darkBackground.ignoresSafeArea()
                    
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 40) {
                            Image(systemName: "lock.shield.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 50)
                                .foregroundColor(PinterestColors.primaryRed)
                                .padding(.top, 100)
                            
                            Text("Password Reset")
                                .font(Pinteresttypography.title(size: 22))
                                .foregroundColor(.white)
                        }
                        
                        // Form Container
                        VStack(spacing: 20) {
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email Address")
                                    .font(Pinteresttypography.body())
                                    .foregroundColor(.gray)
                                
                                PinterestTextField(
                                    placeholder: "Enter your email",
                                    text: $email,
                                    icon: "envelope"
                                )
                            }
                            
                            if let errorMessage = viewModel.errorMessage {
                                ErrorMessageView(message: errorMessage)
                            }
                            
                            PinterestPrimaryButton(
                                title: "Send Reset Code",
                                action: {
                                    viewModel.initiatePasswordReset(email: email)
                                },
                                isLoading: viewModel.isLoading
                            )
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                        .padding()
                        
                        Spacer()
                        
                        // Navigation to Confirmation View
                        NavigationLink(
                            destination: PasswordResetConfirmationView(email: email),
                            isActive: $viewModel.isResetRequestSent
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
