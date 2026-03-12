import SwiftUI
import UIKit
import Combine
import CoreGraphics


struct AddPinView: View {
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var categories: String = ""
    @State private var imageUrl: String = ""  // This will be the image URL to send to the backend
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker: Bool = false
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack {
            if isLoading {
                ProgressView("Creating Pin...")
                    .progressViewStyle(CircularProgressViewStyle())
            } else {
                Form {
                    Section(header: Text("Pin Details")) {
                        TextField("Title", text: $title)
                        TextField("Description", text: $description)
                        TextField("Categories (comma-separated)", text: $categories)
                        
                        // Image selection button
                        Button(action: {
                            showImagePicker.toggle()
                        }) {
                            HStack {
                                Text("Select Image")
                                    .foregroundColor(.blue)
                                Spacer()
                                if let selectedImage = selectedImage {
                                    Image(uiImage: selectedImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                } else {
                                    Text("No image selected")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    
                    Button(action: createPin) {
                        Text("Create Pin")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding()
                    }
                }
                .padding()
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
    }
    
    private func createPin() {
        // Check if the user is authenticated
        guard let token = authService.getToken() else {
            self.errorMessage = "User not authenticated"
            return
        }
        
        // Upload the image first and get the image URL (simulating with mock URL)
        if let selectedImage = selectedImage {
            uploadImage(image: selectedImage) { url in
                self.imageUrl = url
                // Create the PinDto object (Updated with userId and other fields)
                let pinRequest = PinDto(
                    title: title,
                    description: description,
                    categories: categories,
                    imageUrl: url,
                    userId: authService.currentUser?.id ?? 0,
                    imageHeight: selectedImage.size.height,
                    imageWidth: selectedImage.size.width
                )
                
                sendPinRequest(pinRequest: pinRequest, token: token)
            }
        } else {
            self.errorMessage = "Please select an image."
        }
    }
    
    private func uploadImage(image: UIImage, completion: @escaping (String) -> Void) {
        // Convert the image to JPEG data
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            self.errorMessage = "Failed to convert image to data."
            return
        }
        
        // Cloudinary API endpoint
        let cloudinaryURL = "https://api.cloudinary.com/v1_1/diekmgnq3/image/upload"
        
        // Parameters to send
        let parameters = [
            "upload_preset": "basila",  // Replace with your Cloudinary upload preset
            "cloud_name": "diekmgnq3"    // Replace with your Cloudinary cloud name
        ]
        
        // Create a URLRequest with a boundary
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: URL(string: cloudinaryURL)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // Create the body of the request
        var body = Data()
        
        // Helper function to append string data
        func append(_ string: String) {
            if let data = string.data(using: .utf8) {
                body.append(data)
            }
        }
        
        // Append image data to the body
        append("--\(boundary)\r\n")
        append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n")
        append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        append("\r\n")
        
        // Append parameters (upload_preset, cloud_name)
        for (key, value) in parameters {
            append("--\(boundary)\r\n")
            append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            append(value)
            append("\r\n")
        }
        
        // Closing boundary
        append("--\(boundary)--\r\n")
        
        // Set the httpBody for the request
        request.httpBody = body
        
        // Perform the upload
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
                    // Parse the response from Cloudinary
                    let jsonResponse = try JSONSerialization.jsonObject(with: data, options: [])
                    if let responseDict = jsonResponse as? [String: Any], let url = responseDict["secure_url"] as? String {
                        completion(url)  // Return the image URL
                    } else {
                        self.errorMessage = "Failed to get URL from Cloudinary response"
                    }
                } catch {
                    self.errorMessage = "Error parsing Cloudinary response: \(error.localizedDescription)"
                }
            }
        }.resume()
    }


    private func sendPinRequest(pinRequest: PinDto, token: String) {
        guard let url = URL(string: "http://127.0.0.1:8080/api/pins") else {
            self.errorMessage = "Invalid URL"
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            let data = try JSONEncoder().encode(pinRequest)
            urlRequest.httpBody = data
        } catch {
            self.errorMessage = "Failed to encode pin data: \(error)"
            return
        }
        
        // Send the request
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
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.errorMessage = "No data received"
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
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
            }
        }.resume()
    }
}

struct PinDto: Codable {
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
