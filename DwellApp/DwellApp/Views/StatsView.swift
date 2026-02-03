//
//  StatsView.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import SwiftUI

struct StatsView: View {
    @State private var viewModel = StatsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Main progress rings
                    HStack(spacing: 20) {
                        ProgressRingView(
                            title: "States",
                            count: viewModel.visitedStatesCount,
                            total: viewModel.totalStatesCount,
                            progress: viewModel.statesProgress,
                            color: .green
                        )

                        ProgressRingView(
                            title: "Counties",
                            count: viewModel.visitedCountiesCount,
                            total: viewModel.totalCountiesCount,
                            progress: viewModel.countiesProgress,
                            color: .blue
                        )

                        ProgressRingView(
                            title: "Boroughs",
                            count: viewModel.visitedBoroughsCount,
                            total: viewModel.totalBoroughsCount,
                            progress: viewModel.boroughsProgress,
                            color: .purple
                        )
                    }
                    .padding()

                    // Statistics cards
                    VStack(spacing: 16) {
                        StatCardView(
                            title: "Total Visits",
                            value: "\(viewModel.totalVisits)",
                            icon: "map.fill"
                        )

                        StatCardView(
                            title: "Total Time",
                            value: viewModel.totalDwellTimeFormatted,
                            icon: "clock.fill"
                        )

                        StatCardView(
                            title: "First Visit",
                            value: viewModel.firstVisitFormatted,
                            icon: "calendar"
                        )

                        StatCardView(
                            title: "Most Visited",
                            value: viewModel.mostVisitedLocation,
                            icon: "star.fill"
                        )
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Statistics")
            .onAppear {
                viewModel.loadStatistics()
            }
            .refreshable {
                viewModel.refresh()
            }
        }
    }
}

struct ProgressRingView: View {
    let title: String
    let count: Int
    let total: Int
    let progress: Double
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 8)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: progress)

                VStack(spacing: 2) {
                    Text("\(count)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("/ \(total)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 100, height: 100)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
            }

            Spacer()
        }
        .padding()
        .background(.thinMaterial)
        .cornerRadius(12)
    }
}

#Preview {
    StatsView()
}
