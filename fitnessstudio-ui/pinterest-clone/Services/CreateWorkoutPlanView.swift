import SwiftUI

struct CreateWorkoutPlanView: View {
    let workoutplanService: WorkoutPlanService
    let userId: Int64
    let onWorkoutPlanCreated: () -> Void

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var isSaving: Bool = false
    @State private var errorMessage: String?
    
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 20) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("New workout plan")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Give your plan a clear name and short description.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                    // Card s inputima
                    VStack(spacing: 16) {

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Title")
                                .font(.footnote)
                                .foregroundColor(.secondary)

                            TextField("e.g. Push day – upper body", text: $title)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(10)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Description (optional)")
                                .font(.footnote)
                                .foregroundColor(.secondary)

                            TextField("Short description of the workout", text: $description)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(10)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal)

                    // Error poruka
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }

                    // Dugme
                    Button(action: createWorkoutPlan) {
                        if isSaving {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Create Workout Plan")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? Color.gray.opacity(0.4)
                                : Color.blue)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSaving)

                    Spacer()
                }
            }
            .navigationTitle("New Workout Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Logic

    private func createWorkoutPlan() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            errorMessage = "Title is required."
            return
        }

        errorMessage = nil
        isSaving = true

        workoutplanService.createWorkoutPlan(
            title: trimmedTitle,
            description: description,
            userId: userId
        ) {
            // ovo je tvoj completion
            workoutplanService.fetchSmallWorkoutPlans(for: userId) {
                // refresh liste + zatvaranje
                DispatchQueue.main.async {
                    isSaving = false
                    onWorkoutPlanCreated()
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
    }
}
