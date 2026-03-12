//
//  CreateBoardView.swift
//  pinterest-clone
//
//  Created by apple on 19.01.25.
//

import Foundation

import SwiftUI

struct CreateBoardView: View {
    let boardService: BoardService
    let userId: Int64
    let onBoardCreated: () -> Void

    @State private var title: String = ""
    @State private var description: String = ""
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            VStack {
                TextField("Board Title", text: $title)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                TextField("Description (Optional)", text: $description)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                Button(action: {
                    boardService.createBoard(title: title, description: description, userId: userId) {
                        boardService.fetchSmallBoards(for: userId) { // Ensure update
                            onBoardCreated()
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }) {
                    Text("Create Board")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding()


                Spacer()
            }
            .navigationTitle("New Board")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}
