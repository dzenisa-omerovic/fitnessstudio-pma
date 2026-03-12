struct ExerciseDto: Codable {
    let title: String
    let description: String
    let categories: String
    let imageUrl: String
    let userId: Int
    let imageHeight: CGFloat
    let imageWidth: CGFloat
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?

    func makeCoordinator() -> Coordinator {
        return Coordinator(selectedImage: $selectedImage)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        @Binding var selectedImage: UIImage?

        init(selectedImage: Binding<UIImage?>) {
            _selectedImage = selectedImage
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                selectedImage = image
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
import SwiftUI
import UIKit
import Combine
import CoreGraphics

struct AddExerciseView: View {
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var categories: String = ""
    @State private var imageUrl: String = ""  // This will be the image URL to send to the backend
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker: Bool = false
    @StateObject private var authService = AuthService.shared
    
    @State private var createdExercise: Exercise? = nil
    @State private var navigateToCreatedExercise = false
    var onBack: () -> Void = {}

    
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 12) {
                    ProgressView("Creating Exercise...")
                        .progressViewStyle(CircularProgressViewStyle())
                    Text("Please wait a moment…")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // MARK: - Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Describe the exercise and attach an image so it looks great in your feed.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                        .padding(.top, 4)
                        
                        // MARK: - Card with inputs
                        VStack(spacing: 18) {
                            // Title
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Title")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                
                                TextField("e.g. Dumbbell shoulder press", text: $title)
                                    .modifier(ExerciseInputFieldModifier())
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Description")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                
                                TextEditor(text: $description)
                                    .frame(minHeight: 80, maxHeight: 140)
                                    .modifier(ExerciseInputFieldModifier())
                            }

                            
                            // Categories
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Muscle groups / tags")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                
                                TextField("e.g. shoulders, dumbbells, strength", text: $categories)
                                    .modifier(ExerciseInputFieldModifier())
                            }
                            
                            // Image picker row
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Exercise image")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                
                                Button(action: { showImagePicker.toggle() }) {
                                    HStack(spacing: 12) {
                                        if let selectedImage = selectedImage {
                                            Image(uiImage: selectedImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 60, height: 60)
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                        } else {
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                                                .frame(width: 60, height: 60)
                                                .overlay(
                                                    Image(systemName: "photo")
                                                        .font(.system(size: 20))
                                                        .foregroundColor(.gray)
                                                )
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Select image")
                                                .font(.body)
                                            Text(selectedImage == nil ? "No image selected" : "Tap to change image")
                                                .font(.footnote)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                    }
                                    .padding(10)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                        
                        // MARK: - Error message
                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                        
                        // MARK: - Primary button
                        Button(action: createExercise) {
                            Text("Create Exercise")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                    }
                }
            }
        }
        
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { onBack() }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
            }
        }
        .navigationTitle("Add new exercise")              // ← OVO
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Logic (ostaje isto)

    private func createExercise() {
        guard let token = authService.getToken() else {
            self.errorMessage = "User not authenticated"
            return
        }
        
        if let selectedImage = selectedImage {
            uploadImage(image: selectedImage) { url in
                self.imageUrl = url
                let exerciseRequest = ExerciseDto(
                    title: title,
                    description: description,
                    categories: categories,
                    imageUrl: url,
                    userId: authService.currentUser?.id ?? 0,
                    imageHeight: selectedImage.size.height,
                    imageWidth: selectedImage.size.width
                )
                
                sendExerciseRequest(exerciseRequest: exerciseRequest, token: token)
            }
        } else {
            self.errorMessage = "Please select an image."
        }
    }
    
    private func uploadImage(image: UIImage, completion: @escaping (String) -> Void) {
        // tvoj postojeći kod – ne diramo ga
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            self.errorMessage = "Failed to convert image to data."
            return
        }
        
        let cloudinaryURL = "https://api.cloudinary.com/v1_1/dnsfpehmy/image/upload"
        let parameters = [
            "upload_preset": "fitnessstudio",
            "cloud_name": "dnsfpehmy"
        ]
        
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: URL(string: cloudinaryURL)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        func append(_ string: String) {
            if let data = string.data(using: .utf8) { body.append(data) }
        }
        
        append("--\(boundary)\r\n")
        append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n")
        append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        append("\r\n")
        
        for (key, value) in parameters {
            append("--\(boundary)\r\n")
            append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            append(value)
            append("\r\n")
        }
        
        append("--\(boundary)--\r\n")
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Error uploading image: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else {
                    self.errorMessage = "No data received"
                    return
                }
                
                do {
                    let jsonResponse = try JSONSerialization.jsonObject(with: data, options: [])
                    if let responseDict = jsonResponse as? [String: Any],
                       let url = responseDict["secure_url"] as? String {
                        completion(url)
                    } else {
                        self.errorMessage = "Failed to get URL from Cloudinary response"
                    }
                } catch {
                    self.errorMessage = "Error parsing Cloudinary response: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    private func sendExerciseRequest(exerciseRequest: ExerciseDto, token: String) {
        // tvoj postojeći kod – ne diramo ga
        guard let url = URL(string: "http://127.0.0.1:8080/api/exercises") else {
            self.errorMessage = "Invalid URL"
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            let data = try JSONEncoder().encode(exerciseRequest)
            urlRequest.httpBody = data
        } catch {
            self.errorMessage = "Failed to encode exercise data: \(error)"
            return
        }
        
        isLoading = true
        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Network error: \(error.localizedDescription)"
                }
                return
            }
            
            guard let _ = data,
                  let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                DispatchQueue.main.async {
                    self.errorMessage = "Invalid response or status code"
                }
                return
            }
            
            DispatchQueue.main.async {
                self.title = ""
                self.description = ""
                self.categories = ""
                self.imageUrl = ""
                self.errorMessage = nil
                self.selectedImage = nil
            }
        }.resume()
    }

}

// Malo lepši stil za input polja
struct ExerciseInputFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(10)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
