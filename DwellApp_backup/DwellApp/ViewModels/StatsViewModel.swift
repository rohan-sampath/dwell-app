//
//  StatsViewModel.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@MainActor
@Observable
class StatsViewModel {
    private let dataService = DataService.shared

    var visitedStatesCount = 0
    var visitedCountiesCount = 0
    var visitedBoroughsCount = 0

    var totalStatesCount = 50
    var totalCountiesCount = 3143
    var totalBoroughsCount = 33

    var totalDwellTime: TimeInterval = 0
    var firstVisitDate: Date?
    var mostVisitedLocation: String = "None"
    var totalVisits = 0

    init() {
        loadStatistics()
    }

    /// Load all statistics
    func loadStatistics() {
        visitedStatesCount = dataService.getVisitedStatesCount()
        visitedCountiesCount = dataService.getVisitedCountiesCount()
        visitedBoroughsCount = dataService.getVisitedBoroughsCount()

        totalStatesCount = dataService.getTotalStatesCount()
        totalCountiesCount = dataService.getTotalCountiesCount()
        totalBoroughsCount = dataService.getTotalBoroughsCount()

        totalDwellTime = dataService.getTotalDwellTime()

        loadFirstVisit()
        loadMostVisited()
        totalVisits = dataService.fetchValidVisits().count
    }

    /// Load first visit date
    private func loadFirstVisit() {
        let visits = dataService.fetchAllVisits()
        firstVisitDate = visits.last?.entryTime // Last in reverse order = earliest
    }

    /// Load most visited location
    private func loadMostVisited() {
        guard let context = dataService.getContext() else { return }

        // Find state with most visits
        let stateDescriptor = FetchDescriptor<USState>(
            sortBy: [SortDescriptor(\.visits.count, order: .reverse)]
        )

        do {
            let states = try context.fetch(stateDescriptor)
            if let topState = states.first, topState.visitCount > 0 {
                mostVisitedLocation = topState.name
            }
        } catch {
            print("Error finding most visited location: \(error)")
        }
    }

    // MARK: - Progress Calculations

    /// Get states progress percentage (0-1)
    var statesProgress: Double {
        guard totalStatesCount > 0 else { return 0 }
        return Double(visitedStatesCount) / Double(totalStatesCount)
    }

    /// Get counties progress percentage (0-1)
    var countiesProgress: Double {
        guard totalCountiesCount > 0 else { return 0 }
        return Double(visitedCountiesCount) / Double(totalCountiesCount)
    }

    /// Get boroughs progress percentage (0-1)
    var boroughsProgress: Double {
        guard totalBoroughsCount > 0 else { return 0 }
        return Double(visitedBoroughsCount) / Double(totalBoroughsCount)
    }

    // MARK: - Formatted Strings

    /// Format total dwell time as readable string
    var totalDwellTimeFormatted: String {
        let hours = Int(totalDwellTime) / 3600
        let days = hours / 24
        let remainingHours = hours % 24

        if days > 0 {
            return "\(days)d \(remainingHours)h"
        } else {
            return "\(hours)h"
        }
    }

    /// Format first visit date
    var firstVisitFormatted: String {
        guard let date = firstVisitDate else { return "No visits yet" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    /// Get states progress as percentage string
    var statesProgressFormatted: String {
        "\(Int(statesProgress * 100))%"
    }

    /// Get counties progress as percentage string
    var countiesProgressFormatted: String {
        "\(Int(countiesProgress * 100))%"
    }

    /// Get boroughs progress as percentage string
    var boroughsProgressFormatted: String {
        "\(Int(boroughsProgress * 100))%"
    }

    /// Reload all statistics (call after data changes)
    func refresh() {
        loadStatistics()
    }
}
