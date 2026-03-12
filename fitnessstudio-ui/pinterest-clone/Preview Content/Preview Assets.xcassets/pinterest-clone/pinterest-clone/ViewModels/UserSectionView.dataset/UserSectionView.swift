import SwiftUI

struct UserProfileView: View {
    let user: User?
    
    @State private var isLoggedOut = false

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                // User email at the top
                HStack {
                    Circle()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.blue)
                        .overlay(
                            Text(user?.username.prefix(1) ?? "U")
                                .foregroundColor(.white)
                                .font(.largeTitle)
                        )
                        .padding()

                    VStack(alignment: .leading) {
                        Text(user?.username ?? "Unknown User")
                            .font(.title)
                            .fontWeight(.bold)
                        Text(user?.email ?? "No email provided")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .padding(.top, 5)
                    }
                    Spacer()
                }
                .padding(.top)

                // List of links
                VStack(alignment: .leading, spacing: 15) {
                    // Profile Settings
                    HStack {
                        Text("Profile Settings")
                            .font(.title2)
                            .foregroundColor(.blue)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)

                    // Support & Help
                    HStack {
                        Text("Support & Help")
                            .font(.title2)
                            .foregroundColor(.blue)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)

                    // Log Out
                    HStack {
                        Text("Log Out")
                            .font(.title2)
                            .foregroundColor(.red)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .onTapGesture {
                        // Call logout method from AuthService
                        AuthService.shared.logout()
                        isLoggedOut = true
                    }
                }
                .padding(.top)

                Spacer()
            }
            .navigationTitle("User Profile")
            .padding()
            
            // Navigation to AuthenticationView after logout
            .background(
                NavigationLink(destination: AuthenticationView(), isActive: $isLoggedOut) {
                    EmptyView()
                }
            )
        }
    }
}
