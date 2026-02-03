//
//  Visit.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@Model
final class Visit {
    @Attribute(.unique) var id: UUID
    var entryTime: Date
    var exitTime: Date?

    /// Whether this visit meets the user's dwell time threshold
    var meetsThreshold: Bool

    // Polymorphic relationship - a visit belongs to either a state, county, or London borough
    @Relationship var state: USState?
    @Relationship var county: USCounty?
    @Relationship var londonBorough: LondonBorough?

    init(
        id: UUID = UUID(),
        entryTime: Date,
        exitTime: Date? = nil,
        meetsThreshold: Bool = false
    ) {
        self.id = id
        self.entryTime = entryTime
        self.exitTime = exitTime
        self.meetsThreshold = meetsThreshold
    }

    /// Calculate dwell duration (time spent in this location)
    var dwellDuration: TimeInterval {
        guard let exit = exitTime else {
            // If still in location, calculate duration up to now
            return Date().timeIntervalSince(entryTime)
        }
        return exit.timeIntervalSince(entryTime)
    }

    /// Dwell duration in minutes
    var dwellDurationMinutes: Int {
        Int(dwellDuration / 60)
    }

    /// Check if this visit meets a specific threshold in minutes
    func meetsThreshold(minimumMinutes: Int) -> Bool {
        dwellDurationMinutes >= minimumMinutes
    }

    /// Update whether this visit meets the threshold based on a minimum duration
    mutating func updateThresholdStatus(minimumMinutes: Int) {
        meetsThreshold = meetsThreshold(minimumMinutes: minimumMinutes)
    }

    /// Get the location name for this visit
    var locationName: String {
        if let state = state {
            return state.name
        } else if let county = county {
            return county.fullName
        } else if let borough = londonBorough {
            return borough.name
        }
        return "Unknown Location"
    }

    /// Get the location type (State, County, or Borough)
    var locationType: String {
        if state != nil {
            return "State"
        } else if county != nil {
            return "County"
        } else if londonBorough != nil {
            return "London Borough"
        }
        return "Unknown"
    }

    /// Check if visit is currently active (no exit time)
    var isActive: Bool {
        exitTime == nil
    }

    /// Format entry time as string
    var entryTimeFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: entryTime)
    }

    /// Format duration as readable string
    var durationFormatted: String {
        let minutes = dwellDurationMinutes
        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        if hours > 0 {
            return "\(hours)h \(remainingMinutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
