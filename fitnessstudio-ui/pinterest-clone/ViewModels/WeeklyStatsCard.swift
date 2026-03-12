//
//  WeeklyStatsCard.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 29.1.26..
//

import SwiftUI

struct WeeklyStatsCard: View {
    let stats: WeeklyStatsDto?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Weekly stats")
                    .font(.headline)
                Spacer()
                Text("Last 7 days")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if let stats = stats {
                StatRow(icon: "eye.fill",
                        title: "Exercises viewed",
                        value: stats.exercisesViewedThisWeek)

                StatRow(icon: "plus.square.on.square",
                        title: "Added to plans",
                        value: stats.exercisesAddedToPlanThisWeek)

                StatRow(icon: "square.grid.2x2.fill",
                        title: "Workout plans created",
                        value: stats.workoutPlansCreatedThisWeek)

                StatRow(icon: "app.badge.fill",
                        title: "App opens",
                        value: stats.appOpensThisWeek)
            } else {
                ForEach(0..<4) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.secondarySystemBackground))
                        .frame(height: 18)
                        .redacted(reason: .placeholder)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
        )
        .padding(.horizontal)
    }
}

private struct StatRow: View {
    let icon: String
    let title: String
    let value: Int

    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 24, height: 24)
            Text(title)
                .font(.subheadline)
            Spacer()
            Text("\(value)")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

