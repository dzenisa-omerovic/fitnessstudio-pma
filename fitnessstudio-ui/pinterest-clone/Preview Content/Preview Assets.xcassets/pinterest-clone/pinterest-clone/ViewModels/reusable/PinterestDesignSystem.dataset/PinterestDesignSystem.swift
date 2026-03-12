import Foundation
import SwiftUI
import CoreGraphics


// Custom Colors
struct PinterestColors {
    static let darkBackground = Color.black
    static let primaryRed = Color(hex: "E60023")
    static let lightGray = Color(hex: "EFEFEF")
    static let darkGray = Color(hex: "333333")
    static let backgroundColor = Color(hex: "F5F5F5")
}

// Custom Typography
struct Pinteresttypography {
    static func title(size: CGFloat = 18) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    
    static func body(size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    
    static func caption(size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
}

// Extension to support hex color initialization
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
