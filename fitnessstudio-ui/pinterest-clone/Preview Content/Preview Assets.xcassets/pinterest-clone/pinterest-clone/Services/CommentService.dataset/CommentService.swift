import Foundation

struct CommentDto: Codable {
    let content: String
    let pinId: Int64
    let userId: Int64
}

struct Comment: Codable, Identifiable {
    let id: Int64
    let content: String
    let userId: Int64
    let pinId: Int64
    let createdAt: String
}

class CommentService: ObservableObject {
    @Published var comments: [Comment] = []
    private let baseURL = "http://127.0.0.1:8080/api/comments"  // Adjust this URL
        
    // Fetch comments for a specific pin
    func fetchComments(for pinId: Int64, completion: @escaping ([Comment]) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(pinId)") else {
            print("Invalid URL")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                        print("Invalid response or status code")
                        return
                    }
                    
                    guard let data = data else {
                        print("No data received")
                        return
                    }
                    
                    do {
                        let fetchedComments = try JSONDecoder().decode([Comment].self, from: data)
                        self?.comments = fetchedComments
                        completion(fetchedComments)  // Pass the comments to the completion handler
                    } catch {
                        print("Failed to decode comments: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    // Add a new comment
    func addComment(content: String, pinId: Int64, userId: Int64, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: baseURL) else {
            print("Invalid URL")
            return
        }
        
        let commentDto = CommentDto(content: content, pinId: pinId, userId: userId)
        guard let body = try? JSONEncoder().encode(commentDto) else {
            print("Failed to encode comment")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "POST", body: body)
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error: \(error)")
                        completion(false)
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 else {
                        print("Invalid response or status code")
                        completion(false)
                        return
                    }
                    
                    guard let data = data else {
                        print("No data received")
                        completion(false)
                        return
                    }
                    
                    do {
                        let addedComment = try JSONDecoder().decode(Comment.self, from: data)
                        DispatchQueue.main.async {
                            self?.comments.append(addedComment)
                            completion(true)  // Indicate success to the caller
                        }
                    } catch {
                        print("Failed to decode added comment: \(error)")
                        completion(false)
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
            completion(false)
        }
    }
}
