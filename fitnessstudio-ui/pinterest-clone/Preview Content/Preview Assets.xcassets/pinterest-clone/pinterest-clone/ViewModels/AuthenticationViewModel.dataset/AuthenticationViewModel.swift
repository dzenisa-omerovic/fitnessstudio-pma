import SwiftUI
import Combine

struct AuthenticationView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var isLoginMode = true
    @State private var showPasswordResetView = false
    
    var body: some View {
            NavigationView {
                ZStack {
                    PinterestColors.darkBackground.ignoresSafeArea()
                    
                    VStack {
                        // Top Logo and Branding
                        VStack(spacing: 12) {
                            Image(systemName: "pin.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 70, height: 70)
                                .foregroundColor(PinterestColors.primaryRed)
                            
                            Text("Welcome to Pinterest")
                                .font(Pinteresttypography.title(size: 26))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 150)
                        
                        Spacer()
                        
                        // Bottom Form Container
                        VStack(spacing: 30) {
                            // Auth Segmented Control
                            PinterestSegmentedControl(
                                options: ["Log In", "Sign Up"],
                                selectedOption: Binding(
                                    get: { isLoginMode ? 0 : 1 },
                                    set: { isLoginMode = $0 == 0 }
                                )
                            )
                            
                            // Form Fields
                            VStack(spacing: 16) {
                                PinterestTextField(
                                    placeholder: "Email",
                                    text: $viewModel.email,
                                    icon: "envelope"
                                )
                                
                                if !isLoginMode {
                                    PinterestTextField(
                                        placeholder: "Username",
                                        text: $viewModel.username,
                                        icon: "person"
                                    )
                                }
                                
                                PinterestTextField(
                                    placeholder: "Password",
                                    text: $viewModel.password,
                                    isSecure: true,
                                    icon: "lock"
                                )
                                
                                if viewModel.errorMessage != nil {
                                    ErrorMessageView(message: "Incorrect credentials")
                                }
                                
                                PinterestPrimaryButton(
                                    title: isLoginMode ? "Log In" : "Continue",
                                    action: { isLoginMode ? viewModel.login() : viewModel.register() },
                                    isLoading: viewModel.isLoading
                                )
                                .padding(.top, 10)
                                
                                if isLoginMode {
                                    Button(action: { showPasswordResetView = true }) {
                                        Text("Forgot Password?")
                                            .font(Pinteresttypography.body())
                                            .foregroundColor(PinterestColors.primaryRed)
                                    }
                                }
                            }
                            
                            // Terms and Privacy
                            VStack(spacing: 8) {
                                Text("By continuing, you agree to")
                                    .font(Pinteresttypography.caption())
                                    .foregroundColor(.gray)
                                
                                HStack(spacing: 4) {
                                    Button("Terms of Service") {}
                                        .font(Pinteresttypography.caption())
                                        .foregroundColor(PinterestColors.primaryRed)
                                    
                                    Text("and")
                                        .font(Pinteresttypography.caption())
                                        .foregroundColor(.gray)
                                    
                                    Button("Privacy Policy") {}
                                        .font(Pinteresttypography.caption())
                                        .foregroundColor(PinterestColors.primaryRed)
                                }
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                        .padding()
                    }
                }
                .navigationBarHidden(true)
            }
            .sheet(isPresented: $showPasswordResetView) {
                PasswordResetView()
            }
            .preferredColorScheme(.dark)
        }
    }

// Custom modifier for Pinterest text fields
struct PinterestTextFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
    }
}

// ViewModel remains the same
class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var username: String = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let authService: AuthService
    private var cancellables = Set<AnyCancellable>()
    
    init(authService: AuthService = AuthService.shared) {
        self.authService = authService
    }
    
    func login() {
        isLoading = true
        errorMessage = nil
        
        let request = LoginRequest(email: email, password: password)
        
        authService.login(request: request)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                switch completion {
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                case .finished:
                    break
                }
            } receiveValue: { _ in
                print("Login successful")
            }
            .store(in: &cancellables)
    }
    
    func register() {
        isLoading = true
        errorMessage = nil
        
        let request = RegisterRequest(
            email: email,
            password: password,
            username: username
        )
        
        authService.register(request: request)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                switch completion {
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                case .finished:
                    break
                }
            } receiveValue: { _ in
                print("Registration successful")
            }
            .store(in: &cancellables)
    }
}
