//
//  DataService.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

/// Service for managing SwiftData operations
@MainActor
class DataService: ObservableObject {
    static let shared = DataService()

    private var modelContext: ModelContext?

    private init() {}

    /// Set the model context
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    /// Get the current model context
    func getContext() -> ModelContext? {
        return modelContext
    }

    // MARK: - Visit Operations

    /// Create a new visit
    func createVisit(
        entryTime: Date = Date(),
        state: USState? = nil,
        county: USCounty? = nil,
        londonBorough: LondonBorough? = nil
    ) -> Visit? {
        guard let context = modelContext else { return nil }

        let visit = Visit(entryTime: entryTime)
        visit.state = state
        visit.county = county
        visit.londonBorough = londonBorough

        context.insert(visit)

        do {
            try context.save()
            return visit
        } catch {
            print("Error creating visit: \(error)")
            return nil
        }
    }

    /// Update visit exit time
    func completeVisit(_ visit: Visit, exitTime: Date, thresholdMinutes: Int) {
        guard let context = modelContext else { return }

        visit.exitTime = exitTime
        visit.updateThresholdStatus(minimumMinutes: thresholdMinutes)

        do {
            try context.save()
        } catch {
            print("Error completing visit: \(error)")
        }
    }

    /// Delete a visit
    func deleteVisit(_ visit: Visit) {
        guard let context = modelContext else { return }

        context.delete(visit)

        do {
            try context.save()
        } catch {
            print("Error deleting visit: \(error)")
        }
    }

    /// Fetch all visits
    func fetchAllVisits() -> [Visit] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<Visit>(
            sortBy: [SortDescriptor(\.entryTime, order: .reverse)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("Error fetching visits: \(error)")
            return []
        }
    }

    /// Fetch visits that meet threshold
    func fetchValidVisits() -> [Visit] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<Visit>(
            predicate: #Predicate { $0.meetsThreshold == true },
            sortBy: [SortDescriptor(\.entryTime, order: .reverse)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("Error fetching valid visits: \(error)")
            return []
        }
    }

    // MARK: - User Settings Operations

    /// Get or create user settings
    func getUserSettings() -> UserSettings {
        guard let context = modelContext else {
            return UserSettings() // Return default if no context
        }

        let descriptor = FetchDescriptor<UserSettings>()

        do {
            let settings = try context.fetch(descriptor)
            if let existing = settings.first {
                return existing
            } else {
                // Create default settings
                let newSettings = UserSettings()
                context.insert(newSettings)
                try context.save()
                return newSettings
            }
        } catch {
            print("Error fetching user settings: \(error)")
            return UserSettings()
        }
    }

    /// Update user settings
    func updateUserSettings(_ settings: UserSettings) {
        guard let context = modelContext else { return }

        do {
            try context.save()
        } catch {
            print("Error updating user settings: \(error)")
        }
    }

    // MARK: - Statistics Operations

    /// Get number of visited US states
    func getVisitedStatesCount() -> Int {
        guard let context = modelContext else { return 0 }

        let descriptor = FetchDescriptor<USState>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        do {
            let visitedStates = try context.fetch(descriptor)
            return visitedStates.count
        } catch {
            print("Error counting visited states: \(error)")
            return 0
        }
    }

    /// Get number of visited US counties
    func getVisitedCountiesCount() -> Int {
        guard let context = modelContext else { return 0 }

        let descriptor = FetchDescriptor<USCounty>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        do {
            let visitedCounties = try context.fetch(descriptor)
            return visitedCounties.count
        } catch {
            print("Error counting visited counties: \(error)")
            return 0
        }
    }

    /// Get number of visited London boroughs
    func getVisitedBoroughsCount() -> Int {
        guard let context = modelContext else { return 0 }

        let descriptor = FetchDescriptor<LondonBorough>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        do {
            let visitedBoroughs = try context.fetch(descriptor)
            return visitedBoroughs.count
        } catch {
            print("Error counting visited boroughs: \(error)")
            return 0
        }
    }

    /// Get total states count
    func getTotalStatesCount() -> Int {
        guard let context = modelContext else { return 50 }

        let descriptor = FetchDescriptor<USState>()

        do {
            let states = try context.fetch(descriptor)
            return states.count
        } catch {
            return 50 // Default US states count
        }
    }

    /// Get total counties count
    func getTotalCountiesCount() -> Int {
        guard let context = modelContext else { return 3143 }

        let descriptor = FetchDescriptor<USCounty>()

        do {
            let counties = try context.fetch(descriptor)
            return counties.count
        } catch {
            return 3143 // Default US counties count
        }
    }

    /// Get total London boroughs count
    func getTotalBoroughsCount() -> Int {
        guard let context = modelContext else { return 33 }

        let descriptor = FetchDescriptor<LondonBorough>()

        do {
            let boroughs = try context.fetch(descriptor)
            return boroughs.count
        } catch {
            return 33 // Default London boroughs count
        }
    }

    /// Get total dwell time across all visits
    func getTotalDwellTime() -> TimeInterval {
        let visits = fetchValidVisits()
        return visits.reduce(0) { $0 + $1.dwellDuration }
    }

    // MARK: - Data Management

    /// Export all visit data as JSON
    func exportData() -> Data? {
        let visits = fetchAllVisits()

        let exportData = visits.map { visit in
            [
                "id": visit.id.uuidString,
                "location": visit.locationName,
                "type": visit.locationType,
                "entryTime": ISO8601DateFormatter().string(from: visit.entryTime),
                "exitTime": visit.exitTime.map { ISO8601DateFormatter().string(from: $0) } ?? "",
                "duration": visit.durationFormatted,
                "meetsThreshold": visit.meetsThreshold
            ]
        }

        do {
            return try JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)
        } catch {
            print("Error exporting data: \(error)")
            return nil
        }
    }
}
