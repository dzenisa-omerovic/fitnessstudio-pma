import SwiftUI

struct UserProfileView: View {
    let user: User?
    
    @State private var isLoggedOut = false

    var body: some View {
        VStack(spacing: 24) {
            // Avatar + ime
            VStack(spacing: 12) {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.blue, Color.green],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 90, height: 90)
                    .overlay(
                        Text(user?.username.prefix(1).uppercased() ?? "U")
                            .foregroundColor(.white)
                            .font(.system(size: 38, weight: .bold))
                    )

                Text(user?.username ?? "Unknown user")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(user?.email ?? "No email provided")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 32)

            // Sekcije
            List {
                Section {
                    NavigationLink(destination: ProfileSettingsView(user: user)) {
                        HStack {
                            Image(systemName: "person.crop.circle")
                                .foregroundColor(.blue)
                            Text("Profile Settings")
                        }
                    }

                    NavigationLink(destination: SupportHelpView()) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(.blue)
                            Text("Support & Help")
                        }
                    }
                }

                Section {
                    Button {
                        AuthService.shared.logout()
                        isLoggedOut = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                            Text("Log Out")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())

            NavigationLink(destination: AuthenticationView(), isActive: $isLoggedOut) {
                EmptyView()
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Placeholder ekran za Profile Settings
struct ProfileSettingsView: View {
    let user: User?

    var body: some View {
        Form {
            Section(header: Text("Account")) {
                HStack {
                    Text("Username")
                    Spacer()
                    Text(user?.username ?? "")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Email")
                    Spacer()
                    Text(user?.email ?? "")
                        .foregroundColor(.secondary)
                }
            }

            Section(header: Text("Preferences")) {
                Toggle("Dark mode (placeholder)", isOn: .constant(true))
                Toggle("Notifications (placeholder)", isOn: .constant(false))
            }
        }
        .navigationTitle("Profile Settings")
    }
}

// Placeholder ekran za Support & Help
struct SupportHelpView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Support & Help")
                .font(.title2)
                .fontWeight(.semibold)

            Text("For now this is just a placeholder screen. Here you could add FAQ, contact form, or link to email support.")
                .font(.body)

            Spacer()
        }
        .padding()
        .navigationTitle("Support & Help")
    }
}
