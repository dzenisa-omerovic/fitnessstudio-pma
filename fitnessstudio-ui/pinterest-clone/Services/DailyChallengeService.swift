//
//  DailyChallengeService.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 28.1.26..
//

import Foundation

class DailyChallengeService {
    private let baseURL = "http://127.0.0.1:8080/api/exercises/daily-challenge"

    func fetchDailyChallenge(completion: @escaping (DailyChallengeDto?) -> Void) {
        guard let url = URL(string: baseURL) else {
            print("Invalid URL")
            completion(nil)
            return
        }

        do {
            let request = try AuthService.shared.createAuthenticatedRequest(url: url, method: "GET")

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Error fetching daily challenge: \(error)")
                    completion(nil)
                    return
                }

                guard let data = data else {
                    completion(nil)
                    return
                }

                do {
                    let dto = try JSONDecoder().decode(DailyChallengeDto.self, from: data)
                    DispatchQueue.main.async {
                        completion(dto)
                    }
                } catch {
                    print("Decoding error:", error)
                    completion(nil)
                }
            }.resume()

        } catch {
            print("Auth request error:", error)
            completion(nil)
        }
    }
}

