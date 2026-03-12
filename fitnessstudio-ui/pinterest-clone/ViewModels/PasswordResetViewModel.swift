import Foundation
import Combine

class PasswordResetViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isResetRequestSent = false  // This will trigger navigation to confirmation view
    
    private let userService = UserService.shared
    private var cancellables = Set<AnyCancellable>()
    
    func initiatePasswordReset(email: String) {
        isLoading = true
        errorMessage = nil
        
        userService.initiatePasswordReset(email: email)
            .receive(on: DispatchQueue.main) // Ensure updates happen on the main thread
            .sink { [weak self] completion in
                self?.isLoading = false
                switch completion {
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                case .finished:
                    break
                }
            } receiveValue: { [weak self] _ in
                // Successfully initiated the password reset
                self?.errorMessage = nil // Clear any previous errors
                self?.isResetRequestSent = true  // Trigger navigation
                print("Password reset code sent successfully")
            }
            .store(in: &cancellables)
    }
}
