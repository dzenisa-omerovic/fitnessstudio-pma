import Foundation
import SwiftUI
import CoreGraphics


struct PinInfoView: View {
    let pin: Pin
    let pins: [Pin]
    @State private var relatedPins: [Pin] = []
    @State private var isLoadingComments = true
    @State private var isLoadingBoards = true
    @State private var comments: [Comment] = []
    @State private var newComment: String = ""
    @State private var isAddingComment: Bool = false
    @State private var showSaveSheet: Bool = false
    
    private let columnCount = 2
    private let spacing: CGFloat = 10
    
    // Calculate column width based on screen width
    private var columnWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let totalSpacing = spacing * CGFloat(columnCount - 1)
        let availableWidth = screenWidth - (totalSpacing + 32) // 32 for padding
        return availableWidth / CGFloat(columnCount)
    }
    
    private let commentService = CommentService()
    private let boardService = BoardService()
    
    @StateObject private var authService = AuthService.shared

    var body: some View {
        ScrollView {
            VStack {
                // Full Image of the Pin
                AsyncImage(url: URL(string: pin.imageUrl)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 650)
                        .cornerRadius(5)
                } placeholder: {
                    Color.gray
                }
                
                // Pin Description
                Text(pin.description)
                    .padding()

                // Save Button
                Button(action: {
                    showSaveSheet = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Save to Board")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(8)
                }
                .padding()

                // Comments Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Comments")
                        .font(.headline)
                    
                    if isLoadingComments {
                        ProgressView()
                            .padding()
                    } else {
                        ForEach(comments) { comment in
                            VStack(alignment: .leading) {
                                Text(comment.content)
                                    .font(.body)
                                    .padding(5)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                                Text("Posted on: \((comment.createdAt).prefix(10).description)")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .padding(.bottom, 10)
                        }
                        
                        if isAddingComment {
                            TextField("Add a comment...", text: $newComment)
                                .padding(8)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                                .padding(.bottom, 10)
                            
                            Button(action: {
                                addComment()
                            }) {
                                Text("Post Comment")
                                    .font(.body)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(8)
                            }
                        } else {
                            Button(action: {
                                isAddingComment = true
                            }) {
                                Text("Add a comment")
                                    .font(.body)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
                .padding()
                
                // Related Pins Section with fixed grid
                if isLoadingBoards {
                    ProgressView()
                        .padding()
                } else {
                    HStack(alignment: .top, spacing: spacing) {
                        let columns = distributePinsIntoColumns(relatedPins)
                        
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
            .onAppear {
                loadRelatedPins()
                loadComments()
            }
            .sheet(isPresented: $showSaveSheet) {
                SaveToBoardView(pinId: pin.id, boardService: boardService, userId: Int64(authService.currentUser?.id ?? 0))
            }
        }
        .navigationTitle("Pin Details")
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
    
    private func getRelatedPins(for pin: Pin) -> [Pin] {
        let selectedPinCategories = Set(pin.categories)
        return pins.filter { otherPin in
            let otherPinCategories = Set(otherPin.categories)
            return !selectedPinCategories.isDisjoint(with: otherPinCategories) && otherPin.id != pin.id
        }
    }

    private func loadRelatedPins() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            relatedPins = getRelatedPins(for: pin)
            isLoadingBoards = false
        }
    }

    private func loadComments() {
        commentService.fetchComments(for: pin.id) { comments in
            self.comments = comments
            isLoadingComments = false
        }
        isLoadingComments = true
    }

    private func addComment() {
        commentService.addComment(content: newComment, pinId: pin.id, userId: Int64(authService.currentUser?.id ?? 0)) { success in
            if success {
                loadComments()
            }
        }
        newComment = ""
        isAddingComment = false
    }
}
