import SwiftUI
import SDWebImageSwiftUI

struct HomeView: View {
    @StateObject private var authService = AuthService.shared
    @State private var selectedTab: Tab = .home
    @State private var exercises: [Exercise] = []
    @State private var workoutPlans: [RemoteWorkoutPlan] = []
    @State private var selectedPlan: RemoteWorkoutPlan? = nil

    @State private var isLoading = false

    @State private var dailyExercise: Exercise?
    @State private var isLoadingDaily = false

    private var currentUserId: Int? {
        authService.currentUser?.id
    }
    private func ownerText(for plan: RemoteWorkoutPlan) -> String {
        if let currentId = currentUserId, currentId == plan.userId {
            return ""
        }
        if let name = plan.ownerUsername, !name.isEmpty {
            return name
        }
        return "User #\(plan.userId)"
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 0) {

                    // MARK: - Header (samo za Home tab)
                    if selectedTab == .home {
                        VStack(alignment: .center, spacing: 10) {
                            VStack(spacing: 8) {
                                // MANJI LOGO
                                Image("fitnessstudio")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 160, height: 110) // srednja veličina
                                    .clipShape(RoundedRectangle(cornerRadius: 16))

                                // Tekst sa malo većim fontom
                                VStack(spacing: 4) {
                                    Text("Fitness Studio")
                                        .font(.title3)          // mrvicu veći naslov
                                        .fontWeight(.semibold)

                                    Text("Browse exercises or filter by workout plans from the community.")
                                        .font(.subheadline)    // veći od footnote
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 6) // manji padding oko loga

                            // Mali “info chip”
                            HStack(spacing: 6) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 13))
                                Text("Tip: group exercises by muscle focus for clean workout plans.")
                                    .font(.caption)
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundColor(.orange)
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.orange.opacity(0.08))
                            )
                            .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .padding(.horizontal)
                        .padding(.top, 12)
                    }

                    // MARK: - Daily exercise card (Home tab)
                    if selectedTab == .home, let daily = dailyExercise {
                        DailyExerciseCard(exercise: daily, allExercises: exercises.isEmpty ? [daily] : exercises)
                            .padding(.horizontal)
                            .padding(.top, 8)
                    }

                    if selectedTab == .home {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                workoutplanTab(
                                    title: "All exercises",
                                    isSelected: selectedPlan == nil
                                ) {
                                    selectedPlan = nil
                                    fetchExercises(for: nil)
                                }

                                ForEach(workoutPlans) { plan in
                                    workoutplanTab(
                                        title: plan.title,
                                        isSelected: selectedPlan?.id == plan.id
                                    ) {
                                        selectedPlan = plan
                                        fetchExercises(for: plan.title)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }

                        //  ovo dodaj odmah ispod filter trake
                        if let plan = selectedPlan {
                            HStack(spacing: 6) {
                                Image(systemName: "person.fill")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                Text("Plan by")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                Text(ownerText(for: plan))
                                    .font(.caption)
                                    .fontWeight(.semibold)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 4)
                        }
                    }




                    // MARK: - Sadržaj taba
                    Group {
                        switch selectedTab {
                        case .home:
                            if isLoading {
                                VStack(spacing: 12) {
                                    ProgressView()
                                    Text("Loading exercises...")
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            } else if exercises.isEmpty {
                                VStack(spacing: 10) {
                                    Image(systemName: "dumbbell.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)

                                    Text("No exercises yet")
                                        .font(.headline)

                                    Text("Add a new exercise from the + tab to get started.")
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            } else {
                                HomeTabView(exercises: $exercises)
                                    .refreshable {
                                        await refreshExercises()
                                    }
                            }

                        case .search:
                            SearchTabView()

                        case .add:
                            AddExerciseView {
                                selectedTab = .home }
                        case .daily:
                            DailyChallengeView()
                        case .more:
                            Image3DView()
                        case .stats:
                            StatisticsView()
                        case .profile:
                            ProfileTabView(user: authService.currentUser)
                        }
                    }

                    // Bottom tab bar
                    BottomTabBar(selectedTab: $selectedTab)
                }
            }
            .onAppear {
                if workoutPlans.isEmpty { fetchWorkoutplanTitles() }
                if exercises.isEmpty { fetchExercises() }
                if let userId = authService.currentUser?.id {
                    StatsService.shared.recordAppOpen(userId: Int64(userId))
                }
                fetchDailyExercise()
            }
            .navigationBarHidden(selectedTab != .add)
        }
    }

    // MARK: - Fetch exercises (SAMO TUĐE)
    private func fetchExercises(for workoutplan: String? = nil) {
        let encodedTitle = workoutplan?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString: String
        if encodedTitle.isEmpty {
            urlString = "http://127.0.0.1:8080/api/exercises"
        } else {
            // bitno: backend očekuje ?workoutTitle=
            urlString = "http://127.0.0.1:8080/api/exercises?workoutTitle=\(encodedTitle)"
        }
        print("➡️ Fetching exercises for workoutplan title = '\(workoutplan ?? "ALL")'")
            print("🌐 URL: \(urlString)")

        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return
        }

        isLoading = true

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    self.isLoading = false
                }

                if let error = error {
                    print("Network error: \(error)")
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    print("Invalid response or status code")
                    return
                }

                guard let data = data else {
                    print("No data received")
                    return
                }

                do {
                    let fetched = try JSONDecoder().decode([Exercise].self, from: data)

                    DispatchQueue.main.async {
                        if let currentId = self.currentUserId {
                            // filtriraj da ostanu samo TUĐE vježbe
                            self.exercises = fetched.filter { $0.userId != currentId }
                        } else {
                            self.exercises = fetched
                        }

                        let urls = self.exercises.compactMap { URL(string: $0.optimizedImageUrl) }
                        SDWebImagePrefetcher.shared.prefetchURLs(urls)
                    }
                } catch {
                    print("Failed to decode exercises: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create request: \(error)")
        }
    }

    // Ostavljam tvoj postojeći random endpoint, samo čišćenje koda
    private func fetchDailyExercise() {
        guard let url = URL(string: "http://127.0.0.1:8080/api/exercises/challenge") else {
            print("Invalid URL for daily exercise")
            return
        }

        isLoadingDaily = true

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    self.isLoadingDaily = false
                }

                if let error = error {
                    print("Error fetching daily exercise: \(error)")
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("Invalid response for daily exercise")
                    return
                }

                guard let data = data else {
                    print("No data for daily exercise")
                    return
                }

                do {
                    let exercise = try JSONDecoder().decode(Exercise.self, from: data)
                    DispatchQueue.main.async {
                        self.dailyExercise = exercise
                    }
                } catch {
                    print("Failed to decode daily exercise: \(error)")
                }
            }.resume()
        } catch {
            isLoadingDaily = false
            print("Failed to create request for daily exercise: \(error)")
        }
    }

    private func fetchWorkoutplanTitles() {
        guard let url = URL(string: "http://127.0.0.1:8080/api/workout-plans/with-exercises") else {
            print("Invalid URL")
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Network error: \(error)")
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    print("Invalid response or status code")
                    return
                }

                guard let data = data else {
                    print("No data received")
                    return
                }

                do {
                    let fetchedPlans = try JSONDecoder().decode([RemoteWorkoutPlan].self, from: data)

                    DispatchQueue.main.async {
                        if let currentId = self.currentUserId {
                            self.workoutPlans = fetchedPlans
                                .filter { $0.userId != currentId }   // samo tuđi planovi
                        } else {
                            self.workoutPlans = fetchedPlans
                        }
                    }
                } catch {
                    print("Failed to decode workoutplan titles: \(error)")
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    private func refreshExercises() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchExercises(for: selectedPlan?.title)
            continuation.resume()
        }
    }

}


struct workoutplanTab: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(
                    isSelected ? Color.blue : Color(.secondarySystemBackground)
                )
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
struct DailyExerciseCard: View {
    let exercise: Exercise
    let allExercises: [Exercise]

    var body: some View {
        NavigationLink(
            destination: ExerciseInfoView(
                exercise: exercise,
                exercises: allExercises,
                onDelete: nil      // daily card ne utiče na listu
            )
        ) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: exercise.optimizedImageUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily exercise")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(exercise.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)

                    if !exercise.description.isEmpty {
                        Text(exercise.description)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
struct RemoteWorkoutPlan: Codable, Identifiable {
    let id: Int
    let title: String
    let userId: Int
    let ownerUsername: String?
}
