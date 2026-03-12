//
//  WeeklyStatsDto.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 29.1.26..
//

import Foundation

struct WeeklyStatsDto: Codable {
    let exercisesViewedThisWeek: Int
    let exercisesAddedToPlanThisWeek: Int
    let workoutPlansCreatedThisWeek: Int
    let appOpensThisWeek: Int
}
