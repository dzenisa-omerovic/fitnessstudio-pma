//
//  BoardRowView.swift
//  pinterest-clone
//
//  Created by apple on 17.01.25.
//

import Foundation
import SwiftUI

struct WorkoutPlanRowView: View {
    let workoutplan: WorkoutPlanResponseDto
    let exerciseId: Int64
    let workoutplanService: WorkoutPlanService
    let onExerciseAdded: (_ alreadyInPlan: Bool) -> Void // Callback to refresh UI
    @State private var isSaving = false
    @State private var infoMessage: String? = nil
    var body: some View {
        HStack {
            if let urlString = workoutplan.optimizedUrl, let url = URL(string: urlString), !urlString.isEmpty {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else if phase.error != nil {
                        Color.gray
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    } else {
                        ProgressView()
                            .frame(width: 50, height: 50)
                    }
                }
            } else {
                Color.white
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
            }

            Text(workoutplan.title)
                .font(.headline)
                .padding(.leading, 10)

            Spacer()
            
            Button(action: addExercise) {
                            if isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            } else {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 22))
                            }
                        }
                        .disabled(isSaving)
        }
        .contentShape(Rectangle())   // da se lakše tapne
    }
    private func addExercise() {
            guard !isSaving else { return }
            isSaving = true
            
        infoMessage = nil

                workoutplanService.addExerciseToWorkoutPlan(
                    exerciseId: exerciseId,
                    workoutPlanId: workoutplan.id
                ) { alreadyInPlan in
                    DispatchQueue.main.async {
                        isSaving = false

                        if alreadyInPlan {
                            infoMessage = "Vežba je već u ovom workout planu."
                        }

                        // javi parent view-u šta se desilo
                        onExerciseAdded(alreadyInPlan)
                    }
                }
        }
}


