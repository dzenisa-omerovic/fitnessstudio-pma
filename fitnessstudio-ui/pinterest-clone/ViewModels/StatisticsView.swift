//
//  StatisticsView.swift
//  pinterest-clone
//
//  Created by Elvis Omerovic on 30.1.26..
//

import Foundation

import SwiftUI
struct PieSlice: Identifiable {
    let id = UUID()
    let startAngle: Angle
    let endAngle: Angle
    let color: Color
}

extension Array where Element == StatPoint {
    func toPieSlices() -> [PieSlice] {
        let total = Double(self.map { $0.value }.reduce(0, +))
        guard total > 0 else { return [] }

        var currentAngle = -90.0
        var result: [PieSlice] = []

        for p in self {
            let fraction = Double(p.value) / total
            let start = Angle(degrees: currentAngle)
            currentAngle += fraction * 360.0
            let end = Angle(degrees: currentAngle)

            result.append(
                PieSlice(startAngle: start,
                         endAngle: end,
                         color: p.color)
            )
        }

        return result
    }
}


struct PieChartView: View {
    let points: [StatPoint]

    private var total: Double {
        Double(points.map { $0.value }.reduce(0, +))
    }

    var body: some View {
        VStack(spacing: 12) {
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                let radius = size / 2
                let center = CGPoint(x: geo.size.width / 2,
                                     y: geo.size.height / 2)
                let slices = points.toPieSlices()

                ZStack {
                    ForEach(slices) { slice in
                        Path { path in
                            path.move(to: center)
                            path.addArc(
                                center: center,
                                radius: radius,
                                startAngle: slice.startAngle,
                                endAngle: slice.endAngle,
                                clockwise: false
                            )
                        }
                        .fill(slice.color.opacity(0.9))
                    }
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(height: 220)

            // legenda sa procentima
            VStack(alignment: .leading, spacing: 6) {
                ForEach(points) { p in
                    let fraction = total > 0 ? Double(p.value) / total : 0
                    let percent = fraction * 100

                    HStack {
                        Circle()
                            .fill(p.color)
                            .frame(width: 10, height: 10)

                        Text(p.label)
                        Spacer()
                        Text(String(format: "%.0f%%", percent))
                            .bold()
                    }
                    .font(.caption)
                }
            }
        }
        .padding(.horizontal)
    }
}

struct AnimatedBarChart: View {
    let points: [StatPoint]

    @State private var animate = false
    private let maxHeight: CGFloat = 180

    private var maxValue: CGFloat {
        CGFloat(points.map { $0.value }.max() ?? 1)
    }

    var body: some View {
        VStack(spacing: 24) {
            HStack(alignment: .bottom, spacing: 24) {
                ForEach(points) { p in
                    VStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(p.color)
                            .frame(
                                width: 30,
                                height: animate ? barHeight(p.value) : 0
                            )
                            .animation(.easeOut(duration: 0.5), value: animate)

                        Text("\(p.value)")
                            .font(.caption)
                        Image(systemName: p.icon)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 2)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                animate = true
            }
        }
    }

    private func barHeight(_ value: Int) -> CGFloat {
        guard maxValue > 0 else { return 0 }
        return CGFloat(value) / maxValue * maxHeight
    }
}

struct StatPoint: Identifiable {
    let id = UUID()
    let icon: String
    let label: String
    let value: Int
    let color: Color
    
}

extension WeeklyStatsDto {
    var asPoints: [StatPoint] {
        [
            .init(
                icon: "eye.fill",
                label: "Exercises viewed",
                value: exercisesViewedThisWeek,
                color: .blue
            ),
            .init(
                icon: "plus.square.on.square",
                label: "Added to plans",
                value: exercisesAddedToPlanThisWeek,
                color: .green
            ),
            .init(
                icon: "square.grid.2x2.fill",
                label: "Plans created",
                value: workoutPlansCreatedThisWeek,
                color: .orange
            ),
            .init(
                icon: "iphone",
                label: "App opens",
                value: appOpensThisWeek,
                color: .purple
            )
        ]
    }
}

struct StatisticsView: View {
    @StateObject private var authService = AuthService.shared
    @State private var stats: WeeklyStatsDto?
    @State private var isLoading = false
    @State private var animateChart = false
    @State private var showPieChart = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 22) {
                    
                    StatsHeaderCard()
                        .padding(.top)

                    if isLoading {
                        ProgressView("Loading...")
                            .padding()
                    }

                    if let s = stats {
                        VStack(spacing: 12) {
                            HStack {
                                Text(showPieChart ? "Activity distribution" : "Activity overview")
                                    .font(.headline)

                                Spacer()

                                Button(action: {
                                    withAnimation(.easeInOut) {
                                        showPieChart.toggle()
                                    }
                                }) {
                                    Image(systemName: showPieChart ? "chart.bar.fill" : "chart.pie.fill")
                                        .font(.subheadline)
                                        .padding(8)
                                        .background(Color(.secondarySystemBackground))
                                        .clipShape(Circle())
                                }
                            }
                            .padding(.horizontal)

                            if showPieChart {
                                PieChartView(points: s.asPoints)
                            } else {
                                AnimatedBarChart(points: s.asPoints)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        StatsDetailsCard(stats: s)
                    }

                }
                .padding(.bottom)
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadStats()
            }
            .refreshable {
                loadStats()
            }
        }
    }

    private func loadStats() {
        guard let userId = authService.currentUser?.id else { return }
        isLoading = true

        StatsService.shared.fetchWeeklyStats(userId: Int64(userId)) { result in
            self.stats = result
            self.isLoading = false
            self.animateChart.toggle()
        }
    }
}
struct StatsDetailsCard: View {
    let stats: WeeklyStatsDto

    var body: some View {
        VStack(spacing: 14) {

            HStack {
                Text("Details")
                    .font(.headline)
                Spacer()
                Text("Last 7 days")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }

            detail("Exercises viewed", stats.exercisesViewedThisWeek, "eye")
            detail("Added to plans", stats.exercisesAddedToPlanThisWeek, "plus.square")
            detail("Plans created", stats.workoutPlansCreatedThisWeek, "square.grid.2x2")
            detail("App opens", stats.appOpensThisWeek, "iphone")
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemBackground))
        )
        .padding(.horizontal)
    }

    private func detail(_ title: String, _ value: Int, _ icon: String) -> some View {
        HStack {
            Image(systemName: icon)
            Text(title)
            Spacer()
            Text("\(value)").bold()
        }
        .font(.subheadline)
    }
}
struct StatsHeaderCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your weekly stats")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)

            Text("See how active you've been in the last 7 days – how many exercises si gledala, dodala u planove i koliko si otvarala aplikaciju.")
                .font(.footnote)
                .foregroundColor(Color.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.95),
                    Color.blue.opacity(0.75)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: Color.blue.opacity(0.25), radius: 10, x: 0, y: 6)
        .padding(.horizontal)
    }
}
