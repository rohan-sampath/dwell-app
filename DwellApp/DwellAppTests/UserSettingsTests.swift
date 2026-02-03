//
//  UserSettingsTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
@testable import DwellApp

final class UserSettingsTests: XCTestCase {

    func testUserSettingsDefaults() {
        // Test default values
        let settings = UserSettings()

        XCTAssertEqual(settings.dwellThresholdMinutes, 30,
                       "Default threshold should be 30 minutes")
        XCTAssertTrue(settings.trackingEnabled,
                      "Tracking should be enabled by default")
        XCTAssertFalse(settings.showDriveThrough,
                       "Show drive-through should be false by default")
    }

    func testThresholdInSeconds() {
        let settings = UserSettings(dwellThresholdMinutes: 60)

        XCTAssertEqual(settings.dwellThresholdSeconds, 3600,
                       "60 minutes should convert to 3600 seconds")
    }

    func testThresholdLabel() {
        // Test 1 minute (singular)
        let settings0 = UserSettings(dwellThresholdMinutes: 1)
        XCTAssertEqual(settings0.thresholdLabel, "1 minute")

        // Test 5 minutes (plural)
        let settings1 = UserSettings(dwellThresholdMinutes: 5)
        XCTAssertEqual(settings1.thresholdLabel, "5 minutes")

        // Test 30 minutes
        let settings2 = UserSettings(dwellThresholdMinutes: 30)
        XCTAssertEqual(settings2.thresholdLabel, "30 minutes")

        // Test 1 hour
        let settings3 = UserSettings(dwellThresholdMinutes: 60)
        XCTAssertEqual(settings3.thresholdLabel, "1 hour")

        // Test 2 hours
        let settings4 = UserSettings(dwellThresholdMinutes: 120)
        XCTAssertEqual(settings4.thresholdLabel, "2 hours")

        // Test 6 hours
        let settings5 = UserSettings(dwellThresholdMinutes: 360)
        XCTAssertEqual(settings5.thresholdLabel, "6 hours")

        // Test mixed (1h 30m)
        let settings6 = UserSettings(dwellThresholdMinutes: 90)
        XCTAssertEqual(settings6.thresholdLabel, "1h 30m")
    }

    func testSetThreshold() {
        var settings = UserSettings(dwellThresholdMinutes: 60)

        // Test valid threshold
        settings.setThreshold(120)
        XCTAssertEqual(settings.dwellThresholdMinutes, 120)

        // Test invalid threshold (0 or negative)
        settings.setThreshold(0)
        XCTAssertEqual(settings.dwellThresholdMinutes, 120,
                       "Threshold should not change for invalid value")

        settings.setThreshold(-10)
        XCTAssertEqual(settings.dwellThresholdMinutes, 120,
                       "Threshold should not change for negative value")
    }

    func testThresholdOptions() {
        let options = UserSettings.thresholdOptions

        XCTAssertEqual(options.count, 6, "Should have 6 preset options")
        XCTAssertTrue(options.contains(1), "Should include 1 minute")
        XCTAssertTrue(options.contains(5), "Should include 5 minutes")
        XCTAssertTrue(options.contains(30), "Should include 30 minutes")
        XCTAssertTrue(options.contains(60), "Should include 60 minutes (1 hour)")
        XCTAssertTrue(options.contains(120), "Should include 120 minutes (2 hours)")
        XCTAssertTrue(options.contains(360), "Should include 360 minutes (6 hours)")
    }

    func testCustomThreshold() {
        // Test setting a custom threshold not in the preset options
        var settings = UserSettings()
        settings.setThreshold(45) // 45 minutes

        XCTAssertEqual(settings.dwellThresholdMinutes, 45)
        XCTAssertEqual(settings.thresholdLabel, "45 minutes")
    }

    func testContinuousTimeDescription() {
        // Test that the continuous time description is clear
        let settings = UserSettings(dwellThresholdMinutes: 30)

        let description = settings.continuousTimeDescription
        XCTAssertTrue(description.contains("30 minutes"), "Should mention the threshold")
        XCTAssertTrue(description.contains("continuously"), "Should mention continuous requirement")
        XCTAssertTrue(description.contains("Leaving and returning"), "Should explain what breaks continuity")
    }
}
