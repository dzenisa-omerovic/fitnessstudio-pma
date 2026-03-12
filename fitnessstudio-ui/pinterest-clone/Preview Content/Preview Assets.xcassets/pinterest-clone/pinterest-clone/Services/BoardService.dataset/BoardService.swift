//
//  BoardService.swift
//  pinterest-clone
//
//  Created by apple on 17.01.25.
//

import Foundation
import Foundation

struct BoardDto: Codable {
    let title: String
    let description: String?
    let userId: Int64
}

struct BoardResponseDto: Codable, Identifiable {
    let id: Int64
    let title: String
    let url: String?
    let pinsCount: Int
    
    var optimizedUrl: String {
        return url?.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/") ?? ""
        }
}

struct Board: Codable, Identifiable {
    let id: Int64
    let title: String
    let description: String?
    let userId: Int
    let createdAt: String
    let updatedAt: String
}

class BoardService: ObservableObject {
    @Published var boards: [Board] = []
    @Published var smallBoards: [BoardResponseDto] = []
    private let baseURL = "http://127.0.0.1:8080/api/boards"  // Adjust this URL
    
    // Fetch boards for a specific user
    func fetchBoards(for userId: Int) {
        guard let url = URL(string: "\(baseURL)/user/\(userId)") else {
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
                        let fetchedBoards = try JSONDecoder().decode([Board].self, from: data)
                        DispatchQueue.main.async {
                            self?.boards = fetchedBoards
                        }
                    } catch {
                        print("Failed to decode boards: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }
    
    func fetchSmallBoards(for userId: Int64, completion: @escaping () -> Void) {
        guard let url = URL(string: "\(baseURL)/user/small/\(userId)") else {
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
                        let fetchedBoards = try JSONDecoder().decode([BoardResponseDto].self, from: data)
                        DispatchQueue.main.async {
                            self?.smallBoards = fetchedBoards
                            completion() // Notify the UI that data is ready
                        }
                    } catch {
                        print("Failed to decode boards: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    // Create a new board
    func createBoard(title: String, description: String?, userId: Int64, completion: @escaping () -> Void) {
        guard let url = URL(string: baseURL) else {
            print("Invalid URL")
            return
        }
        
        let boardDto = BoardDto(title: title, description: description, userId: userId)
        guard let body = try? JSONEncoder().encode(boardDto) else {
            print("Failed to encode board data")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "POST", body: body)
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 else {
                        print("Invalid response or status code")
                        return
                    }
                    
                    guard let data = data else {
                        print("No data received")
                        return
                    }
                    
                    do {
                        let createdBoard = try JSONDecoder().decode(BoardResponseDto.self, from: data)
                        DispatchQueue.main.async {
                            self?.smallBoards.append(createdBoard) // Update smallBoards immediately
                            completion()
                        }
                    } catch {
                        print("Failed to decode created board: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    
    // Add a pin to a board
    func addPinToBoard(pinId: Int64, boardId: Int64, completion: @escaping () -> Void) {
        guard let url = URL(string: "\(baseURL)/\(pinId)/\(boardId)") else {
            print("Invalid URL")
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "POST")

            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error: \(error)")
                        return
                    }

                    guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                        print("Failed to add pin to board, invalid response")
                        return
                    }

                    print("Pin successfully added to board")

                    // Refresh the board list after adding a pin
                    self?.fetchSmallBoards(for: boardId) {
                        completion()
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

}

