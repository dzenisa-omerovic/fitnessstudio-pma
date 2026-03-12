import Foundation
import SwiftUI

// Custom Text Input Field
struct PinterestTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var icon: String?
    
    var body: some View {
        HStack {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.gray)
            }
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(Pinteresttypography.body())
                    .foregroundColor(.white)
                    .autocapitalization(.none)
            } else {
                TextField(placeholder, text: $text)
                    .font(Pinteresttypography.body())
                    .foregroundColor(.white)
                    .autocapitalization(.none)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .cornerRadius(10)
    }
}


// Pinterest-style Primary Button
struct PinterestPrimaryButton: View {
    let title: String
    let action: () -> Void
    var isLoading: Bool = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(title)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(PinterestColors.primaryRed)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 4)
        }
    }
}
// Error Message View
struct ErrorMessageView: View {
    let message: String
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(message)
                .font(Pinteresttypography.body())
                .foregroundColor(.red)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(8)
    }
}


// Pinterest-style Segmented Control
struct PinterestSegmentedControl: View {
    let options: [String]
    @Binding var selectedOption: Int
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<options.count, id: \.self) { index in
                Text(options[index])
                    .font(Pinteresttypography.body())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        selectedOption == index
                            ? PinterestColors.primaryRed
                            : PinterestColors.lightGray
                    )
                    .foregroundColor(
                        selectedOption == index
                            ? .white
                            : PinterestColors.darkGray
                    )
                    .onTapGesture {
                        selectedOption = index
                    }
                    .cornerRadius(index == 0 ? 10 : 0, antialiased: true)
                    .cornerRadius(index == options.count - 1 ? 10 : 0, antialiased: true)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
