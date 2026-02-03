//
//  HistoryViewModel.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@MainActor
@Observable
class HistoryViewModel {
    private let dataService = DataService.shared

    var visits: [Visit] = []
    var filteredVisits: [Visit] = []

    var searchText = "" {
        didSet {
            filterVisits()
        }
    }

    var filterOption: FilterOption = .all {
        didSet {
            filterVisits()
        }
    }

    enum FilterOption: String, CaseIterable {
        case all = "All"
        case states = "States"
        case counties = "Counties"
        case boroughs = "London Boroughs"
    }

    init() {
        loadVisits()
    }

    /// Load all visits
    func loadVisits() {
        visits = dataService.fetchAllVisits()
        filterVisits()
    }

    /// Load only valid visits (those meeting threshold)
    func loadValidVisitsOnly() {
        visits = dataService.fetchValidVisits()
        filterVisits()
    }

    /// Filter visits based on search and filter options
    private func filterVisits() {
        var result = visits

        // Apply filter option
        switch filterOption {
        case .all:
            break
        case .states:
            result = result.filter { $0.state != nil }
        case .counties:
            result = result.filter { $0.county != nil }
        case .boroughs:
            result = result.filter { $0.londonBorough != nil }
        }

        // Apply search text
        if !searchText.isEmpty {
            result = result.filter { visit in
                visit.locationName.localizedCaseInsensitiveContains(searchText)
            }
        }

        filteredVisits = result
    }

    /// Delete a visit
    func deleteVisit(_ visit: Visit) {
        dataService.deleteVisit(visit)
        loadVisits()
    }

    /// Get visits grouped by date
    func getGroupedVisits() -> [(String, [Visit])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredVisits) { visit in
            calendar.startOfDay(for: visit.entryTime)
        }

        let sorted = grouped.sorted { $0.key > $1.key }

        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        return sorted.map { (date, visits) in
            let dateString: String
            if calendar.isDateInToday(date) {
                dateString = "Today"
            } else if calendar.isDateInYesterday(date) {
                dateString = "Yesterday"
            } else {
                dateString = formatter.string(from: date)
            }

            return (dateString, visits.sorted { $0.entryTime > $1.entryTime })
        }
    }

    /// Get count summary
    func getCountSummary() -> String {
        "\(filteredVisits.count) visit\(filteredVisits.count == 1 ? "" : "s")"
    }

    /// Refresh visits
    func refresh() {
        loadVisits()
    }
}
