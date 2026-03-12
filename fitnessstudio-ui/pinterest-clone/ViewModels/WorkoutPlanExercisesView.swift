//
//  WorkoutPlanExercisesView.swift
//  pinterest-clone
//
//  Created by apple on 20.01.25.
//

import Foundation
import SwiftUI
import SDWebImageSwiftUI

struct WorkoutplanWithExercisesDto: Codable, Identifiable {
    let id: Int64
    let title: String
    let description: String?
    let userId: Int64
    let exercises: [Exercise]
    let url: String?
    let exercisesCount: Int
    let ownerUsername: String
    
    var optimizedUrl: String? {
        guard let url = url else { return nil }
        return url.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/")
    }
}

struct WorkoutPlanDetailView: View {
    let workoutplanId: Int64
    @StateObject private var authService = AuthService.shared
    @State private var workoutplan: WorkoutplanWithExercisesDto? = nil
    @State private var isLoading = true
    @State private var isDeleting = false
    @State private var deleteError: String? = nil
    @State private var showDeleteConfirm = false
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            if isLoading {
                ProgressView("Loading...")
            } else if let workoutplan = workoutplan {
                ScrollView {
                    VStack(alignment: .leading) {
                        Text(workoutplan.title)
                            .font(.largeTitle)
                            .bold()
                            .padding(.bottom, 5)
                        
                        if let description = workoutplan.description {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.gray)
                                .padding(.bottom, 10)
                        }
                        
                        if canDeleteWorkoutPlan(workoutplan) {
                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "trash")
                                    Text("Delete workout plan")
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                            .disabled(isDeleting)
                        }
                        
                        if let deleteError = deleteError {
                            Text(deleteError)
                                .font(.footnote)
                                .foregroundColor(.red)
                        }
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        if workoutplan.exercises.isEmpty {
                            //  ovde nova poruka kad nema vežbi
                            VStack(alignment: .center, spacing: 8) {
                                Text("Nema još uvek vežbi u ovom planu.")
                                    .font(.headline)
                                Text("Dodaj vežbe u ovaj workout plan pa će se pojaviti ovde.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .multilineTextAlignment(.center)
                            .padding(.top, 10)
                        } else {
                            //  stari grid ako postoje vežbe
                            LazyVGrid(
                                columns: [GridItem(.adaptive(minimum: 150), spacing: 10)],
                                spacing: 10
                            ) {
                                ForEach(workoutplan.exercises, id: \.id) { exercise in
                                    NavigationLink(
                                        destination: ExerciseInfoView(
                                            exercise: exercise,
                                            exercises: workoutplan.exercises,
                                            onDelete: nil
                                        )
                                    ) {
                                        ExerciseView(exercise: exercise, width: 150)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            } else {
                Text("Failed to load workoutplan")
                    .foregroundColor(.red)
            }
        }
        .onAppear {
            print("➡️ Opening WorkoutPlanDetailView for id = \(workoutplanId)")
            fetchWorkoutPlanWithExercises(workoutplanId: workoutplanId)
        }
        .alert("Delete workout plan",
               isPresented: $showDeleteConfirm,
               actions: {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteWorkoutPlan()
            }
        },
               message: {
            Text("Ovaj workout plan će biti obrisan. Vežbe neće biti obrisane, samo će prestati da budu deo ovog plana.")
        })
    }
    
    private func fetchWorkoutPlanWithExercises(workoutplanId: Int64) {
        // više nam ne treba userId, endpoint je po ID-u plana
        guard let url = URL(string: "http://127.0.0.1:8080/api/workout-plans/\(workoutplanId)/with-exercises") else {
            print("Invalid URL")
            return
        }
        print("🌐 Fetching workout plan from: \(url.absoluteString)")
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
                
                guard let data = data else {
                    print("No data received")
                    return
                }
                
                do {
                    // sada dekodiramo JEDAN objekat, ne listu
                    let decoded = try JSONDecoder().decode(WorkoutplanWithExercisesDto.self, from: data)
                    
                    DispatchQueue.main.async {
                        self.workoutplan = decoded
                        print("Decoded workout plan id=\(decoded.id), exercises count=\(decoded.exercises.count)")
                        let imageUrls = decoded.exercises.compactMap { URL(string: $0.optimizedImageUrl) }
                        SDWebImagePrefetcher.shared.prefetchURLs(imageUrls)
                    }
                } catch {
                    print("Decoding error: \(error)")
                }
            }.resume()
        } catch {
            isLoading = false
            print("Failed to create authenticated request: \(error)")
        }
    }
    private func deleteWorkoutPlan() {
        guard let url = URL(string: "http://127.0.0.1:8080/api/workout-plans/\(workoutplanId)") else {
            print("Invalid delete URL")
            return
        }
        
        isDeleting = true
        deleteError = nil
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "DELETE")
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    self.isDeleting = false
                }
                
                if let error = error {
                    print("Delete network error:", error)
                    DispatchQueue.main.async {
                        self.deleteError = "Greška pri brisanju plana."
                    }
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    DispatchQueue.main.async {
                        self.deleteError = "Nepoznat odgovor servera."
                    }
                    return
                }
                
                print("Delete status code:", httpResponse.statusCode)
                
                if (200...299).contains(httpResponse.statusCode) {
                    // uspešno obrisan – zatvaramo ekran
                    DispatchQueue.main.async {
                        dismiss()
                    }
                } else {
                    DispatchQueue.main.async {
                        self.deleteError = "Neuspešno brisanje (status \(httpResponse.statusCode))."
                    }
                }
            }.resume()
        } catch {
            isDeleting = false
            print("Failed to create delete request:", error)
            deleteError = "Greška pri kreiranju zahteva za brisanje."
        }
    }
    
    private func canDeleteWorkoutPlan(_ workoutPlan: WorkoutplanWithExercisesDto) -> Bool {
        guard let currentUserId = authService.currentUser?.id else {
            return false
        }
        return workoutPlan.userId == Int64(currentUserId)
    }
}
