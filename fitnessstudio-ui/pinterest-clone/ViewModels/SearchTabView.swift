import SwiftUI

struct SearchTabView: View {
    @State private var searchQuery: String = ""
    @State private var allWorkoutPlans: [WorkoutplanWithExercisesDto] = []
    @State private var matchingWorkoutPlans: [WorkoutplanWithExercisesDto] = []
    @State private var matchingExercises: [Exercise] = []
    @State private var isLoading = false
    @StateObject private var authService = AuthService.shared
    // tagovi za popular searches
    private let popularSearches = [
        "Arms", "Legs", "Front", "Chest",
        "Back", "Full", "Cardio", "Core"
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Search & explore")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Find exercises or workout plans for any goal.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    // MARK: - Search bar
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)

                        TextField("Search exercises or workout plans", text: $searchQuery)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                            .onChange(of: searchQuery) { _ in
                                filterResults()
                            }
                    }
                    .padding(10)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    .padding(.horizontal)

                    if isLoading {
                        Spacer()
                        HStack {
                            Spacer()
                            ProgressView("Loading...")
                            Spacer()
                        }
                        Spacer()
                    } else {
                        if searchQuery.isEmpty {
                            // MARK: - Discover state (nema aktivne pretrage)

                            // Popular searches
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Popular searches")
                                    .font(.headline)
                                    .padding(.horizontal)

                                LazyVGrid(
                                    columns: [GridItem(.adaptive(minimum: 80), spacing: 8)],
                                    alignment: .leading,
                                    spacing: 8
                                ) {
                                    ForEach(popularSearches, id: \.self) { term in
                                        Button {
                                            searchQuery = term
                                            filterResults()
                                        } label: {
                                            Text(term)
                                                .font(.subheadline)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color(.secondarySystemBackground))
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal)
                            }

                            // Workout plan ideas
                            if !allWorkoutPlans.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Workout plan ideas")
                                        .font(.headline)
                                        .padding(.horizontal)

                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(allWorkoutPlans, id: \.id) { plan in
                                                        NavigationLink(
                                                            destination: PublicWorkoutPlanDetailView(plan: plan)   // direktno u detalj
                                                        ) {
                                                            WorkoutPlanIdeaCard(plan: plan)
                                                        }
                                                    }
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                            }

                            Spacer(minLength: 0)
                        } else {
                            // MARK: - Rezultati pretrage
                            ScrollView {
                                VStack(alignment: .leading, spacing: 24) {

                                    if !matchingWorkoutPlans.isEmpty {
                                        Text("Matching workout plans")
                                            .font(.headline)
                                            .padding(.horizontal)

                                        WorkoutPlansView(
                                            workoutplans: matchingWorkoutPlans.map {
                                                WorkoutPlanResponseDto(
                                                    id: $0.id,
                                                    title: $0.title,
                                                    url: $0.optimizedUrl,
                                                    exercisesCount: $0.exercisesCount
                                                )
                                            }
                                        )
                                    }

                                    if !matchingExercises.isEmpty {
                                        Text("Matching exercises")
                                            .font(.headline)
                                            .padding(.horizontal)

                                        LazyVGrid(
                                            columns: [GridItem(.adaptive(minimum: 150), spacing: 10)],
                                            spacing: 10
                                        ) {
                                            ForEach(matchingExercises, id: \.id) { exercise in
                                                NavigationLink(
                                                    destination: ExerciseInfoView(
                                                        exercise: exercise,
                                                        exercises: matchingExercises, onDelete: nil
                                                    )
                                                ) {
                                                    ExerciseView(exercise: exercise, width: 160)
                                                }
                                            }
                                        }
                                        .padding(.horizontal)
                                    }

                                    if matchingWorkoutPlans.isEmpty && matchingExercises.isEmpty {
                                        VStack(spacing: 8) {
                                            Image(systemName: "questionmark.circle")
                                                .font(.system(size: 32))
                                                .foregroundColor(.secondary)
                                            Text("No results")
                                                .font(.headline)
                                            Text("Try a different keyword or check the popular searches above.")
                                                .font(.footnote)
                                                .foregroundColor(.secondary)
                                                .multilineTextAlignment(.center)
                                                .padding(.horizontal)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                }
            }
            .onAppear(perform: fetchWorkoutPlans)
            .navigationBarHidden(true)
        }
    }

    private func fetchWorkoutPlans() {
        isLoading = true
        guard let url = URL(string: "http://127.0.0.1:8080/api/workout-plans/with-exercises") else {
            print("Invalid URL")
            isLoading = false
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, _, error in
                DispatchQueue.main.async {
                    isLoading = false
                }

                if let error = error {
                    print("Error fetching workoutplans: \(error)")
                    return
                }

                guard let data = data else { return }

                do {
                    let workoutplans = try JSONDecoder().decode([WorkoutplanWithExercisesDto].self, from: data)

                    DispatchQueue.main.async {
                        // samo tuđi planovi u search tabu
                        let othersPlans = filterOutMyPlans(workoutplans)
                        self.allWorkoutPlans = othersPlans

                        // ako je već nešto upisano u search bar, odmah osveži rezultate
                        self.filterResults()
                    }
                } catch {
                    print("Failed to decode workoutplans: \(error)")
                }
            }.resume()
        } catch {
            print("Failed to create request for workoutplans: \(error)")
            isLoading = false
        }
    }

    private func filterResults() {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            matchingWorkoutPlans = []
            matchingExercises = []
            return
        }

        let query = trimmed.lowercased()
        let othersPlans = filterOutMyPlans(allWorkoutPlans)

        matchingWorkoutPlans = othersPlans.filter {
            $0.title.lowercased().contains(query)
        }

        matchingExercises = othersPlans
            .flatMap { $0.exercises }
            .filter {
                $0.title.lowercased().contains(query)
                || $0.description.lowercased().contains(query)
                || $0.categories.contains { $0.lowercased().contains(query) }
            }
    }

    private func filterOutMyPlans(_ plans: [WorkoutplanWithExercisesDto]) -> [WorkoutplanWithExercisesDto] {
        guard let currentId = authService.currentUser?.id else {
            return plans          // ako nema usera, ne filtriramo
        }
        return plans.filter { plan in
            plan.userId != Int64(currentId)
        }
    }

}


struct WorkoutPlanIdeaCard: View {
    let plan: WorkoutplanWithExercisesDto

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: plan.optimizedUrl ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 160, height: 110)
            .clipped()
            .cornerRadius(12)

            Text(plan.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)

            Text("\(plan.exercisesCount) exercises")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 160, alignment: .leading)
        .padding(8)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
}
struct PublicWorkoutPlanDetailView: View {
    let plan: WorkoutplanWithExercisesDto
    @StateObject private var authService = AuthService.shared

    private var ownerName: String? {
        // ako nema usera → samo prikaži šta je došlo sa servera
        guard let currentId = authService.currentUser?.id else {
            return plan.ownerUsername
        }
        // ako je moj plan → ne piši “by ja”
        if plan.userId == Int64(currentId) {
            return nil
        }
        return plan.ownerUsername
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                VStack(alignment: .leading, spacing: 6) {
                    Text(plan.title)
                        .font(.title)
                        .fontWeight(.bold)
                    if let description = plan.description, !description.isEmpty {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.secondary)
                                            // ili više/ukloni ako hoćeš full tekst
                        }

                    if let ownerName = ownerName {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                

                            Text("Plan by \(ownerName)")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 2)
                    }

                    Text("\(plan.exercisesCount) exercises")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Divider().padding(.vertical, 4)

                // lista vežbi u planu
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(plan.exercises, id: \.id) { exercise in
                        NavigationLink(
                            destination: ExerciseInfoView(
                                exercise: exercise,
                                exercises: plan.exercises,
                                onDelete: nil
                            )
                        ) {
                            ExerciseView(exercise: exercise, width: UIScreen.main.bounds.width - 40)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Workout plan")
        .navigationBarTitleDisplayMode(.inline)
    }
}
