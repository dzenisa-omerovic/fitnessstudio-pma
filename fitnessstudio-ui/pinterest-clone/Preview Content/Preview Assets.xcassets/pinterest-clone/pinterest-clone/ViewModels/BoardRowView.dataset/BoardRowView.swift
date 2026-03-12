//
//  BoardRowView.swift
//  pinterest-clone
//
//  Created by apple on 17.01.25.
//

import Foundation
import SwiftUI

struct BoardRowView: View {
    let board: BoardResponseDto
    let pinId: Int64
    let boardService: BoardService
    let onPinAdded: () -> Void // Callback to refresh UI

    var body: some View {
        HStack {
            if let urlString = board.optimizedUrl, let url = URL(string: urlString), !urlString.isEmpty {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else if phase.error != nil {
                        Color.gray
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        ProgressView()
                            .frame(width: 50, height: 50)
                    }
                }
            } else {
                Color.white
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
            }

            Text(board.title)
                .font(.headline)
                .padding(.leading, 10)

            Spacer()

            Button(action: {
                boardService.addPinToBoard(pinId: pinId, boardId: board.id) {
                    onPinAdded() // Refresh the boards after adding a pin
                }
            }) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
            }
        }
    }
}


