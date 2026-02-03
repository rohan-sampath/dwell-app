//
//  VisitTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
@testable import DwellApp

final class VisitTests: XCTestCase {

    func testVisitDwellDuration() {
        // Test that dwell duration is calculated correctly
        let entryTime = Date()
        let exitTime = entryTime.addingTimeInterval(3600) // 1 hour later

        let visit = Visit(entryTime: entryTime, exitTime: exitTime)

        XCTAssertEqual(visit.dwellDuration, 3600, "Dwell duration should be 1 hour (3600 seconds)")
        XCTAssertEqual(visit.dwellDurationMinutes, 60, "Dwell duration should be 60 minutes")
    }

    func testVisitActiveStatus() {
        // Test that visit is active when exitTime is nil
        let visit = Visit(entryTime: Date(), exitTime: nil)

        XCTAssertTrue(visit.isActive, "Visit should be active when exitTime is nil")

        // Test that visit is not active when exitTime is set
        var completedVisit = Visit(entryTime: Date(), exitTime: Date())
        XCTAssertFalse(completedVisit.isActive, "Visit should not be active when exitTime is set")
    }

    func testVisitMeetsThreshold() {
        // Test 30 minute visit with 60 minute threshold - should NOT meet threshold
        let entryTime = Date()
        let exitTime = entryTime.addingTimeInterval(1800) // 30 minutes

        var visit = Visit(entryTime: entryTime, exitTime: exitTime)

        XCTAssertFalse(visit.meetsThreshold(minimumMinutes: 60),
                       "30 minute visit should not meet 60 minute threshold")

        // Test 90 minute visit with 60 minute threshold - should meet threshold
        let longVisit = Visit(
            entryTime: entryTime,
            exitTime: entryTime.addingTimeInterval(5400) // 90 minutes
        )

        XCTAssertTrue(longVisit.meetsThreshold(minimumMinutes: 60),
                      "90 minute visit should meet 60 minute threshold")
    }

    func testVisitDurationFormatting() {
        // Test formatting of duration strings
        let entryTime = Date()

        // Test hours and minutes
        let visit1 = Visit(
            entryTime: entryTime,
            exitTime: entryTime.addingTimeInterval(7800) // 2h 10m
        )
        XCTAssertEqual(visit1.durationFormatted, "2h 10m")

        // Test minutes only
        let visit2 = Visit(
            entryTime: entryTime,
            exitTime: entryTime.addingTimeInterval(1800) // 30m
        )
        XCTAssertEqual(visit2.durationFormatted, "30m")

        // Test full hours
        let visit3 = Visit(
            entryTime: entryTime,
            exitTime: entryTime.addingTimeInterval(3600) // 1h
        )
        XCTAssertEqual(visit3.durationFormatted, "1h 0m")
    }

    func testVisitLocationName() {
        // This would require setting up SwiftData context
        // For now, test the default case
        let visit = Visit(entryTime: Date())

        XCTAssertEqual(visit.locationName, "Unknown Location",
                       "Visit without associated location should return 'Unknown Location'")
    }

    func testVisitLocationType() {
        // Test without associated location
        let visit = Visit(entryTime: Date())

        XCTAssertEqual(visit.locationType, "Unknown",
                       "Visit without associated location should return 'Unknown' type")
    }
}
