import SwiftUI

import SDWebImageSwiftUI
struct HomeView: View {
    @StateObject private var authService = AuthService.shared
    @State private var selectedTab: Tab = .home
    @State private var pins: [Pin] = []
    @State private var boardTitles: [String] = []
    @State private var selectedBoard: String? = nil
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Board Selection Tabs - Display only when on the "home" tab
                if selectedTab == .home {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 12) {
                            // "Home" breadcrumb
                            BoardTab(title: "Home", isSelected: selectedBoard == nil) {
                                selectedBoard = nil
                                fetchPins(for: nil) // Fetch all pins when "Home" is selected
                            }

                            // Board titles
                            ForEach(boardTitles, id: \.self) { board in
                                BoardTab(title: board, isSelected: selectedBoard == board) {
                                    selectedBoard = board
                                    fetchPins(for: board)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .frame(height: 40)
                    }
                }

                // Content for selected tab
                switch selectedTab {
                case .home:
                    HomeTabView(pins: $pins)
                        .refreshable {
                            await refreshPins()
                        }
                case .search:
                    SearchTabView()
                case .add:
                    AddPinView()
                case .profile:
                    ProfileTabView(user: authService.currentUser)
                }

                Spacer()
                BottomTabBar(selectedTab: $selectedTab)
            }
            .onAppear {
                if boardTitles.isEmpty { fetchBoardTitles() }
                if pins.isEmpty { fetchPins() }
            }
        }
    }

    // Fetches pins with authentication
    private func fetchPins(for board: String? = nil) {
        let encodedBoardTitle = board?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "http://127.0.0.1:8080/api/pins" + (encodedBoardTitle.isEmpty ? "" : "?boardTitle=\(encodedBoardTitle)")) else {
            print("Invalid URL")
            return
        }

        isLoading = true

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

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
                    let fetchedPins = try JSONDecoder().decode([Pin].self, from: data)
                    DispatchQueue.main.async {
                        pins = fetchedPins
                        // Prefetch optimized images
                        let imageUrls = fetchedPins.map { URL(string: $0.optimizedImageUrl)! }
                        SDWebImagePrefetcher.shared.prefetchURLs(imageUrls)
                    }
                } catch {
                    print("Failed to decode pins: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create request: \(error)")
        }
    }

    // Fetches board titles with authentication
    private func fetchBoardTitles() {
        guard let userId = authService.currentUser?.id,
              let url = URL(string: "http://127.0.0.1:8080/api/boards/names/\(userId)") else {
            print("Invalid URL")
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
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
                    let fetchedTitles = try JSONDecoder().decode([String].self, from: data)
                    DispatchQueue.main.async {
                        boardTitles = fetchedTitles
                        // Removed the automatic selection of the first board
                        fetchPins() // Fetch all pins initially
                    }
                } catch {
                    print("Failed to decode board titles: \(error)")
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    // Refreshes pins with authentication
    private func refreshPins() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchPins(for: selectedBoard)
            continuation.resume()
        }
    }
}

// Board Selection Tab Component
struct BoardTab: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 4) { // Added spacing for the underline
            Text(title)
                .padding(.horizontal, 14)
                .padding(.vertical, 2)
                .foregroundColor(.white)
                .cornerRadius(8)
                .onTapGesture {
                    action()
                }

            // Underline with rounded edges
            if isSelected {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white)
                    .frame(height: 3)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

