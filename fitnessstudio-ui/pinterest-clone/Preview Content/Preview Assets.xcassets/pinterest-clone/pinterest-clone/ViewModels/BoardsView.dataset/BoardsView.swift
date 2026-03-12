import Foundation
import SwiftUI
import CoreGraphics

struct BoardsView: View {
    let boards: [BoardResponseDto]
    private let columnCount = 2
    private let spacing: CGFloat = 10

    private var columnWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let totalSpacing = spacing * CGFloat(columnCount - 1)
        let availableWidth = screenWidth - (totalSpacing + 32)
        return availableWidth / CGFloat(columnCount)
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount), spacing: spacing) {
                ForEach(boards, id: \.id) { board in
                    BoardItemView(board: board, width: columnWidth)
                }
            }
            .padding()
        }
    }
}

struct BoardItemView: View {
    let board: BoardResponseDto
    let width: CGFloat

    var body: some View {
        NavigationLink(destination: BoardDetailView(boardId: board.id)) {
            VStack {
                Group {
                    if let urlString = board.optimizedUrl, let imageUrl = URL(string: urlString) {
                        AsyncImage(url: imageUrl) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            Color.gray
                        }
                    } else {
                        Color.gray // Placeholder when no URL is available
                    }
                }
                .frame(width: width, height: width / 1.5) // Ensure frame is applied always
                .cornerRadius(8)
                .clipped()
                
                Text(board.title)
                    .font(.headline)
                    .padding(.top, 4)
                
                Text("\(board.pinsCount) pins")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
}

