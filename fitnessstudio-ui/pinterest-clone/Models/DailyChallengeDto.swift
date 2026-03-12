//
//  DailyChallengeDto.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 28.1.26..
//

import Foundation

struct DailyChallengeDto: Codable, Identifiable {
    let id: Int64
    let title: String
    let description: String
    let imageUrl: String
    let aspectRatio: Float
    let challengeText: String
}

