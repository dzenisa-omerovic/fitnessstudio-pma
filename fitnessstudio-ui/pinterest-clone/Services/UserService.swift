import Foundation
import Combine

class UserService {
    
    static let shared = UserService()  // Singleton for easy usage
    
    private var cancellables = Set<AnyCancellable>()
    
    // Define the base URL for the backend API
    private let baseURL = URL(string: "http://127.0.0.1:8080/api")!
    
    // API Request headers (optional, if needed for authentication)
    private var headers: [String: String] {
        return [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }
    
    // Initiate password reset (send email with reset code)
    func initiatePasswordReset(email: String) -> AnyPublisher<Void, Error> {
        let url = baseURL.appendingPathComponent("/users/password-reset/initiate")
        
        let params = ["email": email]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = headers
        
        do {
            // Use JSONEncoder to encode the params into the request body
            request.httpBody = try JSONEncoder().encode(params)
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                // Handle response validation if needed
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                return ()
            }
            .eraseToAnyPublisher()
    }
    
    // Confirm password reset with generated code and new password
    func resetPassword(email: String, generatedCode: String, newPassword: String) -> AnyPublisher<Void, Error> {
        let url = baseURL.appendingPathComponent("/users/password-reset/confirm")
        
        let params = [
            "email": email,
            "generatedCode": generatedCode,
            "newPassword": newPassword
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = headers
        
        do {
            // Use JSONEncoder to encode the params into the request body
            request.httpBody = try JSONEncoder().encode(params)
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                // Handle response validation if needed
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                return ()
            }
            .eraseToAnyPublisher()
    }
}
