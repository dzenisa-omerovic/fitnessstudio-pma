//
//  BoardPinsView.swift
//  pinterest-clone
//
//  Created by apple on 20.01.25.
//

import Foundation
import SwiftUI
import SDWebImageSwiftUI

struct BoardWithPinsDto: Codable, Identifiable {
    let id: Int64
    let title: String
    let description: String?
    let userId: Int64
    let pins: [Pin]
    let url: String
    let pinsCount: Int
    
    var optimizedUrl: String {
            return url.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/")
        }
}

struct BoardDetailView: View {
    let boardId: Int64
    @StateObject private var authService = AuthService.shared
    @State private var board: BoardWithPinsDto? = nil
    @State private var isLoading = true

    var body: some View {
        VStack {
            if isLoading {
                ProgressView("Loading...")
            } else if let board = board {
                ScrollView {
                    VStack(alignment: .leading) {
                        Text(board.title)
                            .font(.largeTitle)
                            .bold()
                            .padding(.bottom, 5)

                        if let description = board.description {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.gray)
                                .padding(.bottom, 10)
                        }

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                            ForEach(board.pins, id: \.id) { pin in
                                NavigationLink(destination: PinInfoView(pin: pin, pins: board.pins)) {
                                    PinView(pin: pin, width: 150) // Reuse existing PinView
                                }
                            }
                        }
                    }
                    .padding()
                }
            } else {
                Text("Failed to load board")
                    .foregroundColor(.red)
            }
        }
        .onAppear {
            fetchBoardWithPins(boardId: boardId)
        }
    }

    private func fetchBoardWithPins(boardId: Int64) {
        guard let userId = authService.currentUser?.id,
              let url = URL(string: "http://127.0.0.1:8080/api/boards/user/\(userId)/with-pins") else {
            print("Invalid URL")
            return
        }
        
        isLoading = true
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    self.isLoading = false
                }
                
                if let error = error {
                    print("Network error: \(error)")
                    return
                }
                
                guard let data = data else {
                    print("No data received")
                    return
                }
                
                do {
                    let decodedResponse = try JSONDecoder().decode([BoardWithPinsDto].self, from: data)
                    
                    DispatchQueue.main.async {
                        self.board = decodedResponse.first(where: { $0.id == boardId })
                        if let board = self.board {
                            let imageUrls = board.pins.map { URL(string: $0.optimizedImageUrl)! }
                            SDWebImagePrefetcher.shared.prefetchURLs(imageUrls)
                        }
                    }
                } catch {
                    print("Decoding error: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create authenticated request: \(error)")
        }
    }

}
