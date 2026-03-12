import SwiftUI
import SDWebImageSwiftUI
import CoreGraphics


struct ProfileTabView: View {
    let user: User?
    @StateObject private var authService = AuthService.shared
    @State private var selectedTab: String = "Pins"  // Track the selected tab
    @State private var pins: [Pin] = [] // Store pins fetched for the user
    @State private var boards: [BoardResponseDto] = [] // Store boards fetched for the user
    @State private var isLoading = false // Loading state
    @State private var isLoggedOut = false // To track logout state
    
    var body: some View {
        NavigationView {
            VStack {
                // Top bar with user circle and center tabs
                HStack {
                    // User circle on the left
                    if let user = user {
                        NavigationLink(destination: UserProfileView(user: user)) {
                            Circle()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.blue)
                                .overlay(
                                    Text(user.username.prefix(1))
                                        .foregroundColor(.white)
                                        .font(.headline)
                                )
                                .padding(.leading)
                        }
                    }

                    Spacer()

                    // Tabs in the center
                    LazyHStack(spacing: 12) {
                        BoardTab(title: "Pins", isSelected: selectedTab == "Pins") {
                            selectedTab = "Pins"
                            fetchPins(for: Int64(authService.currentUser?.id ?? 0))
                        }

                        BoardTab(title: "Boards", isSelected: selectedTab == "Boards") {
                            selectedTab = "Boards"
                            fetchBoards(for: Int64(authService.currentUser?.id ?? 0))
                        }
                    }
                    .padding(.horizontal)
                    .frame(height: 40)
                }
                .padding(.top)

                // Content based on the selected tab
                if isLoading {
                    ProgressView("Loading...")
                        .progressViewStyle(CircularProgressViewStyle())
                        .padding()
                } else if selectedTab == "Pins" {
                    PinsView(pins: pins)
                } else if selectedTab == "Boards" {
                    BoardsView(boards: boards)
                }

                Spacer()
            }
            .onAppear {
                if let userId = authService.currentUser?.id {
                    fetchPins(for: Int64(userId))
                    fetchBoards(for: Int64(userId))
                } else {
                    isLoggedOut = true
                }
            }
            // Navigate to AuthenticationView if the user is logged out
            .background(
                NavigationLink("", destination: AuthenticationView(), isActive: $isLoggedOut)
                    .hidden()
            )
        }
    }

    private func fetchPins(for userId: Int64) {
        guard let url = URL(string: "http://127.0.0.1:8080/api/pins/users/\(userId)") else {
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
                    print("Error fetching pins: \(error)")
                    return
                }

                guard let data = data else { return }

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
            print("Failed to create request for pins: \(error)")
        }
    }

    private func fetchBoards(for userId: Int64) {
        isLoading = true
        guard let url = URL(string: "http://127.0.0.1:8080/api/boards/user/small/\(userId)") else {
            print("Invalid URL")
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

                if let error = error {
                    print("Error fetching boards: \(error)")
                    return
                }

                guard let data = data else { return }

                do {
                    let fetchedBoards = try JSONDecoder().decode([BoardResponseDto].self, from: data)
                    DispatchQueue.main.async {
                        boards = fetchedBoards
                    }
                } catch {
                    print("Failed to decode boards: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create request for boards: \(error)")
        }
    }
}

// View to display the pins in 3 columns
struct PinsView: View {
    let pins: [Pin]
    private let columnCount = 3
    private let spacing: CGFloat = 10
    
    // Get screen width and calculate column width
    private var columnWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let totalSpacing = spacing * CGFloat(columnCount - 1)
        let availableWidth = screenWidth - (totalSpacing + 32) // 32 for padding
        return availableWidth / CGFloat(columnCount)
    }

    var body: some View {
        ScrollView {
            HStack(alignment: .top, spacing: spacing) {
                let columns = distributePinsIntoColumns(pins)
                
                ForEach(0..<columnCount, id: \.self) { columnIndex in
                    LazyVStack(spacing: spacing) {
                        ForEach(columns[columnIndex], id: \.id) { pin in
                            NavigationLink(destination: PinInfoView(pin: pin, pins: pins)) {
                                PinView(pin: pin, width: columnWidth)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func distributePinsIntoColumns(_ pins: [Pin]) -> [[Pin]] {
        var columns = Array(repeating: [Pin](), count: columnCount)
        var columnHeights = Array(repeating: CGFloat(0), count: columnCount)
        
        for pin in pins {
            let pinHeight = sizeFromAspectRatio(CGFloat(pin.aspectRatio), fixedWidth: columnWidth).height
            let minHeightColumnIndex = columnHeights.enumerated()
                .min(by: { $0.element < $1.element })?
                .offset ?? 0
            
            columns[minHeightColumnIndex].append(pin)
            columnHeights[minHeightColumnIndex] += pinHeight + spacing
        }
        
        return columns
    }
}

