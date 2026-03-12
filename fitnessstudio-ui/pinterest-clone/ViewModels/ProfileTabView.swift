import SwiftUI
import SDWebImageSwiftUI
import CoreGraphics

enum ProfileSection {
    case exercises
    case workoutPlans
}

struct ProfileTabView: View {
    let user: User?
    @StateObject private var authService = AuthService.shared
    @State private var selectedTab: ProfileSection = .exercises
    @State private var exercises: [Exercise] = []
    @State private var workoutplans: [WorkoutPlanResponseDto] = []
    @State private var isLoading = false
    @State private var isLoggedOut = false


    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                VStack(spacing: 16) {

                    // MARK: - Gornji profil "card"
                    if let user = authService.currentUser {
                        ProfileHeaderCard(user: user)
                    }

                    // MARK: - Tabovi (Exercises / Workout plans)
                    HStack {
                        WorkoutPlanTab(
                            title: "Exercises",
                            isSelected: selectedTab == .exercises
                        ) {
                            selectedTab = .exercises
                            if let userId = authService.currentUser?.id {
                                fetchExercises(for: Int64(userId))
                            }
                        }

                        WorkoutPlanTab(
                            title: "Workout plans",
                            isSelected: selectedTab == .workoutPlans
                        ) {
                            selectedTab = .workoutPlans
                            if let userId = authService.currentUser?.id {
                                fetchWorkoutPlans(for: Int64(userId))
                            }
                        }
                    }
                    .padding(.horizontal)

                    // MARK: - Sadržaj
                    if isLoading {
                        ProgressView("Loading...")
                            .progressViewStyle(CircularProgressViewStyle())
                            .padding()
                    } else {
                        switch selectedTab {
                        case .exercises:
                            ExercisesView(
                                    exercises: exercises,
                                    onExerciseDeleted: { deleted in
                                        // izbaci iz lokalnog state-a odmah
                                        exercises.removeAll { $0.id == deleted.id }
                                    }
                                )
                        case .workoutPlans:
                            WorkoutPlansView(workoutplans: workoutplans)
                        }
                    }

                    Spacer()
                }
            }
            .onAppear {
                if let userId = authService.currentUser?.id {
                    // Po defaultu učitajmo Exercises
                    selectedTab = .exercises
                    fetchExercises(for: Int64(userId))
                    
                } else {
                    isLoggedOut = true
                }
            }
            .background(
                NavigationLink(
                    "",
                    destination: AuthenticationView(),
                    isActive: $isLoggedOut
                )
                .hidden()
            )
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - API pozivi

    private func fetchExercises(for userId: Int64) {
        guard let url = URL(string: "http://127.0.0.1:8080/api/exercises/users/\(userId)") else {
            print("Invalid URL")
            return
        }

        isLoading = true

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

                if let error = error {
                    print("Error fetching exercises: \(error)")
                    return
                }

                guard let data = data else { return }

                do {
                    let fetchedExercises = try JSONDecoder().decode([Exercise].self, from: data)
                    DispatchQueue.main.async {
                        exercises = fetchedExercises
                        let imageUrls = fetchedExercises.compactMap { URL(string: $0.optimizedImageUrl) }
                        SDWebImagePrefetcher.shared.prefetchURLs(imageUrls)
                    }
                } catch {
                    print("Failed to decode exercises: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create request for exercises: \(error)")
        }
    }

    private func fetchWorkoutPlans(for userId: Int64) {
        guard let url = URL(string: "http://127.0.0.1:8080/api/workout-plans/user/small/\(userId)") else {
            print("Invalid URL")
            return
        }

        isLoading = true

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

                if let error = error {
                    print("Error fetching workoutPlans: \(error)")
                    return
                }

                guard let data = data else { return }

                do {
                    let fetchedWorkoutPlans = try JSONDecoder().decode([WorkoutPlanResponseDto].self, from: data)
                    DispatchQueue.main.async {
                        workoutplans = fetchedWorkoutPlans
                    }
                } catch {
                    print("Failed to decode workoutplans: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create request for workoutplans: \(error)")
        }
    }
}

// Card na vrhu profila
struct ProfileHeaderCard: View {
    let user: User

    var body: some View {
        NavigationLink(destination: UserProfileView(user: user)) {
            HStack(spacing: 16) {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.blue, Color.green],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 64, height: 64)
                    .overlay(
                        Text(user.username.prefix(1).uppercased())
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text(user.username)
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text(user.email)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
            )
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Tab komponenta ostaje ista
struct WorkoutPlanTab: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .foregroundColor(isSelected ? .white : .primary)
                .background(
                    isSelected
                    ? Capsule().fill(Color.blue)
                    : Capsule().fill(Color.clear)
                )
                .onTapGesture { action() }

            if isSelected {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.blue)
                    .frame(height: 3)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
struct ExercisesView: View {
    let exercises: [Exercise]
    let onExerciseDeleted: (Exercise) -> Void
    private let columnCount = 3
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
                let columns = distributeExercisesIntoColumns(exercises)

                ForEach(0..<columnCount, id: \.self) { columnIndex in
                    LazyVStack(spacing: spacing) {
                        ForEach(columns[columnIndex], id: \.id) { exercise in
                            NavigationLink(destination: ExerciseInfoView(
                                exercise: exercise,
                                exercises: exercises,
                                onDelete: {
                                    onExerciseDeleted(exercise)   // javi parentu koji da skine
                                }
                            )
                        ) {
                                ExerciseView(exercise: exercise, width: columnWidth)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private func distributeExercisesIntoColumns(_ exercises: [Exercise]) -> [[Exercise]] {
        var columns = Array(repeating: [Exercise](), count: columnCount)
        var columnHeights = Array(repeating: CGFloat(0), count: columnCount)

        for exercise in exercises {
            let exerciseHeight = sizeFromAspectRatio(CGFloat(exercise.aspectRatio), fixedWidth: columnWidth).height
            let minHeightColumnIndex = columnHeights.enumerated()
                .min(by: { $0.element < $1.element })?
                .offset ?? 0

            columns[minHeightColumnIndex].append(exercise)
            columnHeights[minHeightColumnIndex] += exerciseHeight + spacing
        }

        return columns
    }
}
