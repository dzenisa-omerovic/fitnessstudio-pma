import SwiftUI
import CoreGraphics

import SDWebImageSwiftUI
import Foundation

func sizeFromAspectRatio(_ aspectRatio: CGFloat, fixedWidth: CGFloat) -> CGSize {
    let height = fixedWidth * aspectRatio
    return CGSize(width: fixedWidth, height: height)
}

struct HomeTabView: View {
    @Binding var pins: [Pin]
    private let columnCount = 2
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

struct PinView: View {
    let pin: Pin
    let width: CGFloat
    
    var body: some View {
        VStack {
            AsyncImage(url: URL(string: pin.optimizedImageUrl)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.gray
            }
            .frame(width: width, height: sizeFromAspectRatio(CGFloat(pin.aspectRatio), fixedWidth: width).height)
            .cornerRadius(8)
            .clipped()
        }
    }
}
