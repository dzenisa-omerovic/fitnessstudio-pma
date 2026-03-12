import Foundation
import Combine

class AuthService: ObservableObject {
    // Singleton instance
    static let shared = AuthService()
    
    // Base URL for your backend
    private let baseURL = URL(string: "http://127.0.0.1:8080/auth")!
    
    // Current authenticated user
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    
    private init() {}
    
    // Register new user
    func register(request: RegisterRequest) -> AnyPublisher<AuthenticationResponse, Error> {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent("register"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: AuthenticationResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] response in
                self?.currentUser = response.user
                self?.isAuthenticated = true
                self?.saveToken(response.token)
            })
            .eraseToAnyPublisher()
    }
    
    // Login user
    func login(request: LoginRequest) -> AnyPublisher<AuthenticationResponse, Error> {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent("login"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: urlRequest)
            .map { $0.data }
            .decode(type: AuthenticationResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] response in
                self?.currentUser = response.user
                self?.isAuthenticated = true
                self?.saveToken(response.token)
            })
            .eraseToAnyPublisher()
    }
    
    // Token Management
    private func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "authToken")
    }
    
    func getToken() -> String? {
        return UserDefaults.standard.string(forKey: "authToken")
    }
    
    func logout() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: "authToken")
    }
    
    // Authentication Errors
    enum AuthError: Error {
        case noToken
        case invalidCredentials
    }
    
    func createAuthenticatedRequest(url: URL, method: String, body: Data? = nil) throws -> URLRequest {
        guard let token = getToken() else {
            throw AuthError.noToken
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        return request
    }

}
