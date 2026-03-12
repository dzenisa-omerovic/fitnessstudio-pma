import Foundation
import SwiftUI

struct SaveToBoardView: View {
    let pinId: Int64
    @ObservedObject var boardService: BoardService
    let userId: Int64

    @State private var isLoadingBoards = true
    @State private var isCreatingBoard = false // State for the "Create Board" modal

    var body: some View {
        NavigationView {
            VStack {
                if isLoadingBoards {
                    ProgressView().padding()
                } else {
                    List {
                        ForEach(boardService.smallBoards, id: \.id) { board in
                            BoardRowView(board: board, pinId: pinId, boardService: boardService) {
                                refreshBoards() // Refresh after adding pin
                            }
                        }
                    }
                }

                // Create Board Button
                Button(action: {
                    isCreatingBoard = true // Show Create Board Modal
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                        Text("Create New Board")
                            .fontWeight(.bold)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding()
            }
        }
        .onAppear {
            refreshBoards()
        }
        .sheet(isPresented: $isCreatingBoard) {
            CreateBoardView(boardService: boardService, userId: userId) {
                refreshBoards() // Refresh on board creation
            }
        }
    }

    private func refreshBoards() {
        isLoadingBoards = true
        boardService.fetchSmallBoards(for: userId) {
            DispatchQueue.main.async {
                isLoadingBoards = false
            }
        }
    }
}
