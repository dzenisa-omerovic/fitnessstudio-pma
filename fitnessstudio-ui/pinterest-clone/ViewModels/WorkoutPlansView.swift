import Foundation
import SwiftUI
import CoreGraphics

struct WorkoutPlansView: View {
    let workoutplans: [WorkoutPlanResponseDto]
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
                ForEach(workoutplans, id: \.id) { workoutplan in
                    WorkoutPlanItemView(workoutplan: workoutplan, width: columnWidth)
                }
            }
            .padding()
        }
    }
}

struct WorkoutPlanItemView: View {
    let workoutplan: WorkoutPlanResponseDto
    let width: CGFloat

    var body: some View {
        NavigationLink(destination: WorkoutPlanDetailView(workoutplanId: workoutplan.id)) {
            VStack {
                Group {
                    if let urlString = workoutplan.optimizedUrl, let imageUrl = URL(string: urlString) {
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
                
                Text(workoutplan.title)
                    .font(.headline)
                    .padding(.top, 4)
                
                Text("\(workoutplan.exercisesCount) exercises")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
}

