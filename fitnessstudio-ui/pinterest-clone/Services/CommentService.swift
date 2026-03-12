import Foundation

struct CommentDto: Codable {
    let content: String
    let exerciseId: Int64
    let userId: Int64
    
}

struct Comment: Codable, Identifiable {
    let id: Int64
    let content: String
    let userId: Int64
    let exerciseId: Int64
    let createdAt: String
    let ownerUsername: String?
}

class CommentService: ObservableObject {
    @Published var comments: [Comment] = []
    private let baseURL = "http://127.0.0.1:8080/api/comments"  // Adjust this URL
        
    // Fetch comments for a specific exercise
    func fetchComments(for exerciseId: Int64, completion: @escaping ([Comment]) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(exerciseId)") else {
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
    func addComment(content: String, exerciseId: Int64, userId: Int64, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: baseURL) else {
            print("Invalid URL")
            return
        }
        
        let commentDto = CommentDto(content: content, exerciseId: exerciseId, userId: userId)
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
    // Delete comment
    func deleteComment(commentId: Int64, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(commentId)") else {
            print("Invalid URL")
            completion(false)
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(
                url: url,
                method: "DELETE"
            )

            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error (delete): \(error)")
                        completion(false)
                        return
                    }

                    guard let httpResponse = response as? HTTPURLResponse,
                          (200...299).contains(httpResponse.statusCode) else {
                        print("Invalid delete response or status code")
                        completion(false)
                        return
                    }

                    // skini iz lokalnog niza u servisu
                    self?.comments.removeAll { $0.id == commentId }
                    completion(true)
                }
            }.resume()
        } catch {
            print("Failed to create request (delete): \(error)")
            completion(false)
        }
    }

}
