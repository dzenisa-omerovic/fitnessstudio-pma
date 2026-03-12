//
//  WorkoutPlanService.swift
//  pinterest-clone
//
//  Created by apple on 17.01.25.
//

import Foundation
import Foundation

struct WorkoutPlanDto: Codable {
    let title: String
    let description: String?
    let userId: Int64
}

struct WorkoutPlanResponseDto: Codable, Identifiable {
    let id: Int64
    let title: String
    let url: String?
    let exercisesCount: Int
    
    var optimizedUrl: String {
        return url?.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/") ?? ""
        }
}

struct WorkoutPlan: Codable, Identifiable {
    let id: Int64
    let title: String
    let description: String?
    let userId: Int
    let createdAt: String
    let updatedAt: String
}

class WorkoutPlanService: ObservableObject {
    @Published var workoutplans: [WorkoutPlan] = []
    @Published var smallworkoutplans: [WorkoutPlanResponseDto] = []
    private let baseURL = "http://127.0.0.1:8080/api/workout-plans"  // Adjust this URL
    
    // Fetch workoutplans for a specific user
    func fetchWorkoutPlans(for userId: Int) {
        guard let url = URL(string: "\(baseURL)/user/\(userId)") else {
            print("Invalid URL")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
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
                        let fetchedworkoutplans = try JSONDecoder().decode([WorkoutPlan].self, from: data)
                        DispatchQueue.main.async {
                            self?.workoutplans = fetchedworkoutplans
                        }
                    } catch {
                        print("Failed to decode workoutplans: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }
    
    func fetchSmallWorkoutPlans(for userId: Int64, completion: @escaping () -> Void) {
        guard let url = URL(string: "\(baseURL)/user/small/\(userId)") else {
            print("Invalid URL")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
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
                        let fetchedworkoutplans = try JSONDecoder().decode([WorkoutPlanResponseDto].self, from: data)
                        DispatchQueue.main.async {
                            self?.smallworkoutplans = fetchedworkoutplans
                            completion() // Notify the UI that data is ready
                        }
                    } catch {
                        print("Failed to decode workoutplans: \(error)")
                    }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    // Create a new workoutplan
    func createWorkoutPlan(title: String, description: String?, userId: Int64, completion: @escaping () -> Void) {
        guard let url = URL(string: baseURL) else {
            print("Invalid URL")
            return
        }
        
        let workoutplandto = WorkoutPlanDto(title: title, description: description, userId: userId)
        guard let body = try? JSONEncoder().encode(workoutplandto) else {
            print("Failed to encode workoutplan data")
            return
        }
        
        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "POST", body: body)
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Network error: \(error)")
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("Invalid response or status code")
                        return
                    }
                    print("Create workoutplan status = \(httpResponse.statusCode)")

                                // Ako je uspeh (201 ili bilo koji 2xx), pokreni completion
                                if (200...299).contains(httpResponse.statusCode) {
                                    DispatchQueue.main.async {
                                        completion()
                                    }
                                } else {
                                    print("Invalid status code for create workoutplan")
                                }
                }
            }.resume()
        } catch {
            print("Failed to create request: \(error)")
        }
    }

    
    // Add a exercise to a workoutplan
    func addExerciseToWorkoutPlan(exerciseId: Int64, workoutPlanId: Int64, completion: @escaping (_ alreadyInPlan: Bool) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(exerciseId)/\(workoutPlanId)") else {
            print("Invalid URL")
            return
        }

        do {
                let request = try AuthService.shared.createAuthenticatedRequest(
                    url: url,
                    method: "POST"
                )

                URLSession.shared.dataTask(with: request) { data, response, error in

                    if let error = error {
                        print("Network error: \(error)")
                        DispatchQueue.main.async {
                            completion(false)   // neka UI zna da je puklo
                        }
                        return
                    }

                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("No HTTP response")
                        DispatchQueue.main.async {
                            completion(false)
                        }
                        return
                    }

                    print("addExerciseToWorkoutPlan status = \(httpResponse.statusCode)")

                    DispatchQueue.main.async {
                        switch httpResponse.statusCode {
                        case 200...299:
                            // uspešno dodato
                            print("Exercise successfully added to workoutplan")
                            completion(false)          // nije bilo ranije u planu

                        case 409:
                            // backend: "already in plan"
                            print("Exercise already in this workoutplan (409)")
                            completion(true)           // već je u planu

                        default:
                            print("Unexpected status code: \(httpResponse.statusCode)")
                            completion(false)
                        }
                    }
                }.resume()
            } catch {
            print("Failed to create request: \(error)")
            completion(false)
        }
    }

}
