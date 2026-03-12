//
//  StatsService.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 29.1.26..
//

import Foundation

class StatsService {
    static let shared = StatsService()
    private init() {}

    private let baseURL = "http://127.0.0.1:8080/api"

    private func addAuth(_ request: inout URLRequest) {
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }

    func fetchWeeklyStats(userId: Int64, completion: @escaping (WeeklyStatsDto?) -> Void) {
        guard let url = URL(string: "\(baseURL)/stats/weekly?userId=\(userId)") else {
            completion(nil); return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        addAuth(&request)

        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                guard
                    error == nil,
                    let data = data,
                    let stats = try? JSONDecoder().decode(WeeklyStatsDto.self, from: data)
                else {
                    completion(nil)
                    return
                }
                completion(stats)
            }
        }.resume()
    }

    func recordAppOpen(userId: Int64) {
        sendEvent(path: "app-open", userId: userId)
    }

    func recordExerciseView(userId: Int64) {
        sendEvent(path: "exercise-view", userId: userId)
    }

    private func sendEvent(path: String, userId: Int64) {
        guard let url = URL(string: "\(baseURL)/stats/\(path)?userId=\(userId)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        addAuth(&request)

        URLSession.shared.dataTask(with: request).resume()
    }
}

