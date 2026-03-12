import SwiftUI
import CoreGraphics

import SDWebImageSwiftUI
import Foundation

func sizeFromAspectRatio(_ aspectRatio: CGFloat, fixedWidth: CGFloat) -> CGSize {
    let height = fixedWidth * aspectRatio
    return CGSize(width: fixedWidth, height: height)
}
struct HomeTabView: View {
    @Binding var exercises: [Exercise]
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
            HStack(alignment: .top, spacing: spacing) {
                let columns = distributeExercisesIntoColumns(exercises)
                
                ForEach(0..<columnCount, id: \.self) { columnIndex in
                    LazyVStack(spacing: spacing) {
                        ForEach(columns[columnIndex], id: \.id) { exercise in
                            NavigationLink(
                                destination: ExerciseInfoView(exercise: exercise, exercises: exercises, onDelete: nil)
                            ) {
                                ExerciseView(exercise: exercise, width: columnWidth)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
    
    private func distributeExercisesIntoColumns(_ exercises: [Exercise]) -> [[Exercise]] {
        var columns = Array(repeating: [Exercise](), count: columnCount)
        var columnHeights = Array(repeating: CGFloat(0), count: columnCount)
        
        for exercise in exercises {
            let height = sizeFromAspectRatio(CGFloat(exercise.aspectRatio), fixedWidth: columnWidth).height
            let minIndex = columnHeights.enumerated().min(by: { $0.element < $1.element })?.offset ?? 0
            columns[minIndex].append(exercise)
            columnHeights[minIndex] += height + spacing
        }
        
        return columns
    }
}

struct ExerciseView: View {
    let exercise: Exercise
    let width: CGFloat
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: exercise.optimizedImageUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ZStack {
                        Color(.secondarySystemBackground)
                        ProgressView()
                    }
                }
                .frame(
                    width: width,
                    height: sizeFromAspectRatio(CGFloat(exercise.aspectRatio), fixedWidth: width).height
                )
                .clipped()
                
                // Gradient + naslov
                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.6)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .frame(
                    width: width,
                    height: 60
                )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if !exercise.categories.isEmpty {
                        Text(exercise.categories.joined(separator: " • "))
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.8))
                            .lineLimit(1)
                    }
                }
                .padding(8)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
