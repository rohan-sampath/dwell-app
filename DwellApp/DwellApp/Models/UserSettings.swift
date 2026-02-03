//
//  UserSettings.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import SwiftData

@Model
final class UserSettings {
    /// Minimum time (in minutes) user must spend in a location for it to count
    var dwellThresholdMinutes: Int

    /// Whether location tracking is enabled
    var trackingEnabled: Bool

    /// Whether to show "drive-through" visits that don't meet the threshold
    var showDriveThrough: Bool

    init(
        dwellThresholdMinutes: Int = 30, // Default: 30 minutes
        trackingEnabled: Bool = true,
        showDriveThrough: Bool = false
    ) {
        self.dwellThresholdMinutes = dwellThresholdMinutes
        self.trackingEnabled = trackingEnabled
        self.showDriveThrough = showDriveThrough
    }

    /// Dwell threshold in seconds (continuous time required in location)
    var dwellThresholdSeconds: TimeInterval {
        TimeInterval(dwellThresholdMinutes * 60)
    }

    /// Available threshold options (in minutes)
    /// Note: Time must be CONTINUOUS - leaving and returning starts a new visit
    static let thresholdOptions: [Int] = [1, 5, 30, 60, 120, 360]

    /// Get human-readable threshold label
    var thresholdLabel: String {
        let hours = dwellThresholdMinutes / 60
        let minutes = dwellThresholdMinutes % 60

        if hours > 0 && minutes == 0 {
            return "\(hours) hour\(hours > 1 ? "s" : "")"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes) minute\(minutes > 1 ? "s" : "")"
        }
    }

    /// Get description of how continuous time works
    var continuousTimeDescription: String {
        "You must spend \(thresholdLabel) continuously in a location. Leaving and returning starts a new visit."
    }

    /// Validate and set new threshold
    func setThreshold(_ minutes: Int) {
        guard minutes > 0 else { return }
        dwellThresholdMinutes = minutes
    }
}
