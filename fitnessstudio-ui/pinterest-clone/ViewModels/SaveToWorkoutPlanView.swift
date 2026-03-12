import Foundation
import SwiftUI

struct SaveToWorkoutPlanView: View {
    let exerciseId: Int64
    @ObservedObject var workoutplanService: WorkoutPlanService
    let userId: Int64

    @State private var isLoadingWorkoutPlans = true
    @State private var isCreatingWorkoutPlan = false
    @State private var showMiniAlert = false
        @State private var miniAlertText = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 16) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Save to workout plan")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Choose an existing plan or create a new one for this exercise.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Lista planova
                    if isLoadingWorkoutPlans {
                        VStack {
                            ProgressView()
                            Text("Loading your workout plans…")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if workoutplanService.smallworkoutplans.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "list.bullet.rectangle")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)

                            Text("You don't have any workout plans yet.")
                                .font(.body)
                            Text("Create your first plan and save this exercise there.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                        .multilineTextAlignment(.center)
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List {
                            Section(header: Text("Your workout plans")) {
                                ForEach(workoutplanService.smallworkoutplans, id: \.id) { workoutplan in
                                    WorkoutPlanRowView(
                                        workoutplan: workoutplan,
                                        exerciseId: exerciseId,
                                        workoutplanService: workoutplanService
                                    ) { alreadyInPlan in
                                                                            if alreadyInPlan {
                                                                                // 👇 mini obaveštenje
                                                                                miniAlertText = "Vežba je već u ovom workout planu."
                                                                                showMiniAlert = true
                                                                            } else {
                                                                                // uspešno prvi put dodato → zatvori sheet
                                                                                dismiss()
                                                                            }
                                                                        }
                                }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                    }

                    // Dugme za kreiranje novog plana
                    Button(action: { isCreatingWorkoutPlan = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                            Text("Create new workout plan")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
            }
            .navigationTitle("Save exercise")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            refreshWorkoutPlans()
        }
        .sheet(isPresented: $isCreatingWorkoutPlan) {
            CreateWorkoutPlanView(
                workoutplanService: workoutplanService,
                userId: userId
            ) {
                refreshWorkoutPlans()
            }
        }
        .alert(miniAlertText, isPresented: $showMiniAlert) {
                    Button("OK", role: .cancel) { }
                }
    }

    private func refreshWorkoutPlans() {
        isLoadingWorkoutPlans = true
        workoutplanService.fetchSmallWorkoutPlans(for: userId) {
            DispatchQueue.main.async {
                isLoadingWorkoutPlans = false
            }
        }
    }
}
