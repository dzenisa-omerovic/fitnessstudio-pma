//
//  SearchTabView.swift
//  pinterest-clone
//
//  Created by apple on 09.01.25.
//

import Foundation
import SwiftUI

import Foundation
import SwiftUI

struct SearchTabView: View {
    @State private var searchQuery: String = ""
    @State private var allBoards: [BoardWithPinsDto] = []
    @State private var matchingBoards: [BoardWithPinsDto] = []
    @State private var matchingPins: [Pin] = []
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                TextField("Search for ideas", text: $searchQuery)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onChange(of: searchQuery) { _ in filterResults() }

                if isLoading {
                    ProgressView("Loading...").padding()
                } else {
                    if searchQuery.isEmpty {
                        // Show all boards initially
                        BoardsView(boards: allBoards.map { BoardResponseDto(id: $0.id, title: $0.title, url: $0.optimizedUrl, pinsCount: $0.pinsCount) })
                    } else {
                        // Show filtered results
                        ScrollView {
                            VStack(alignment: .leading) {
                                if !matchingBoards.isEmpty {
                                    Text("Matching Boards")
                                        .font(.title2)
                                        .bold()
                                        .padding(.leading)

                                    BoardsView(boards: matchingBoards.map { BoardResponseDto(id: $0.id, title: $0.title, url: $0.optimizedUrl, pinsCount: $0.pinsCount) })
                                        .padding(.bottom)
                                }

                                if !matchingPins.isEmpty {
                                    Text("Matching Pins")
                                        .font(.title2)
                                        .bold()
                                        .padding(.leading)

                                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                                        ForEach(matchingPins, id: \.id) { pin in
                                            NavigationLink(destination: PinInfoView(pin: pin, pins: matchingPins)) {
                                                PinView(pin: pin, width: 180)
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                    }
                }
            }
            .onAppear(perform: fetchBoards)
        }
    }

    private func fetchBoards() {
        isLoading = true
        guard let url = URL(string: "http://127.0.0.1:8080/api/boards/with-pins") else {
            print("Invalid URL")
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            URLSession.shared.dataTask(with: request) { data, _, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

                if let error = error {
                    print("Error fetching boards: \(error)")
                    return
                }

                guard let data = data else { return }

                do {
                    let boards = try JSONDecoder().decode([BoardWithPinsDto].self, from: data)
                    DispatchQueue.main.async {
                        self.allBoards = boards
                    }
                } catch {
                    print("Failed to decode boards: \(error)")
                }
            }.resume()
        } catch {
            print("Failed to create request for boards: \(error)")
        }
    }

    private func filterResults() {
        if searchQuery.isEmpty {
            matchingBoards = []
            matchingPins = []
            return
        }

        matchingBoards = allBoards.filter { $0.title.localizedCaseInsensitiveContains(searchQuery) }

        matchingPins = allBoards.flatMap { $0.pins }.filter {
            $0.title.localizedCaseInsensitiveContains(searchQuery) ||
            $0.description.localizedCaseInsensitiveContains(searchQuery) ||
            $0.categories.contains { $0.localizedCaseInsensitiveContains(searchQuery) }
        }
    }
}
