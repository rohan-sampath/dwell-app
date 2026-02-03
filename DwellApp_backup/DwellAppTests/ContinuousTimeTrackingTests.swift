//
//  ContinuousTimeTrackingTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
import CoreLocation
import SwiftData
@testable import DwellApp

/// Tests to verify continuous time tracking behavior
/// CRITICAL: Time must be CONTINUOUS within a geographic boundary
/// Leaving and returning creates a NEW visit, not a continuation
final class ContinuousTimeTrackingTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUp() async throws {
        let schema = Schema([
            USState.self,
            USCounty.self,
            LondonBorough.self,
            Visit.self,
            UserSettings.self
        ])

        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        modelContext = ModelContext(modelContainer)

        await MainActor.run {
            DataService.shared.setModelContext(modelContext)
        }
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - Continuous Time Tests

    @MainActor
    func testContinuous35MinutesInLocationCounts() async throws {
        // Scenario: User stays in California continuously for 35 minutes
        // Threshold: 30 minutes
        // Expected: COUNTS (meetsThreshold = true)

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create visit that lasts 35 minutes
        let entryTime = Date().addingTimeInterval(-2100) // 35 minutes ago
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        // Complete visit (user left after 35 minutes)
        let exitTime = Date()
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 30)

        // Verify visit counts
        XCTAssertTrue(visit.meetsThreshold, "35 minute visit should meet 30 minute threshold")
        XCTAssertEqual(visit.dwellDurationMinutes, 35, accuracy: 1)
        XCTAssertTrue(state.isVisited, "State should be marked as visited")
    }

    @MainActor
    func testTwoSeparateShortVisitsDoNotCombine() async throws {
        // Scenario: User visits California for 20 minutes, leaves, returns for 15 minutes
        // Threshold: 30 minutes
        // Expected: TWO separate visits, NEITHER counts individually

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // First visit: 20 minutes
        let visit1EntryTime = Date().addingTimeInterval(-3600) // 1 hour ago
        guard let visit1 = dataService.createVisit(entryTime: visit1EntryTime, state: state) else {
            XCTFail("Failed to create first visit")
            return
        }

        let visit1ExitTime = visit1EntryTime.addingTimeInterval(1200) // 20 minutes later
        dataService.completeVisit(visit1, exitTime: visit1ExitTime, thresholdMinutes: 30)

        // Second visit: 15 minutes (after a gap)
        let visit2EntryTime = Date().addingTimeInterval(-900) // 15 minutes ago
        guard let visit2 = dataService.createVisit(entryTime: visit2EntryTime, state: state) else {
            XCTFail("Failed to create second visit")
            return
        }

        let visit2ExitTime = Date()
        dataService.completeVisit(visit2, exitTime: visit2ExitTime, thresholdMinutes: 30)

        // Verify both visits exist separately
        XCTAssertEqual(state.visitCount, 2, "Should have 2 separate visits")

        // Verify NEITHER visit meets threshold individually
        XCTAssertFalse(visit1.meetsThreshold, "20 minute visit should NOT meet 30 minute threshold")
        XCTAssertFalse(visit2.meetsThreshold, "15 minute visit should NOT meet 30 minute threshold")

        // Verify durations are NOT combined
        XCTAssertEqual(visit1.dwellDurationMinutes, 20, accuracy: 1)
        XCTAssertEqual(visit2.dwellDurationMinutes, 15, accuracy: 1)

        // State is still "visited" but no valid visits
        XCTAssertTrue(state.isVisited, "State should show as visited (has visits)")

        // Total dwell time is sum of both visits
        let totalTime = visit1.dwellDuration + visit2.dwellDuration
        XCTAssertEqual(state.totalDwellTime, totalTime, accuracy: 1.0)
    }

    @MainActor
    func testDriveThroughDoesNotCount() async throws {
        // Scenario: User drives through Nevada in 5 minutes
        // Threshold: 30 minutes
        // Expected: DOESN'T COUNT (meetsThreshold = false)

        let state = USState(id: "US-NV", name: "Nevada", code: "NV")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create 5-minute visit
        let entryTime = Date().addingTimeInterval(-300) // 5 minutes ago
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        let exitTime = Date()
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 30)

        // Verify visit doesn't count
        XCTAssertFalse(visit.meetsThreshold, "5 minute drive-through should NOT meet 30 minute threshold")
        XCTAssertEqual(visit.dwellDurationMinutes, 5, accuracy: 1)

        // State shows as visited (has visits) but no VALID visits
        XCTAssertTrue(state.isVisited)

        // Check that fetchValidVisits would NOT include this
        let validVisits = dataService.fetchValidVisits()
        XCTAssertFalse(validVisits.contains(where: { $0.id == visit.id }),
                       "Drive-through should not be in valid visits")
    }

    @MainActor
    func testMultipleLongVisitsAllCount() async throws {
        // Scenario: User visits California three times, each time > 30 minutes
        // Expected: All three visits count individually

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Visit 1: 45 minutes
        let visit1Entry = Date().addingTimeInterval(-10800) // 3 hours ago
        guard let visit1 = dataService.createVisit(entryTime: visit1Entry, state: state) else {
            XCTFail("Failed to create visit 1")
            return
        }
        dataService.completeVisit(visit1, exitTime: visit1Entry.addingTimeInterval(2700), thresholdMinutes: 30)

        // Visit 2: 60 minutes
        let visit2Entry = Date().addingTimeInterval(-7200) // 2 hours ago
        guard let visit2 = dataService.createVisit(entryTime: visit2Entry, state: state) else {
            XCTFail("Failed to create visit 2")
            return
        }
        dataService.completeVisit(visit2, exitTime: visit2Entry.addingTimeInterval(3600), thresholdMinutes: 30)

        // Visit 3: 35 minutes
        let visit3Entry = Date().addingTimeInterval(-2100) // 35 minutes ago
        guard let visit3 = dataService.createVisit(entryTime: visit3Entry, state: state) else {
            XCTFail("Failed to create visit 3")
            return
        }
        dataService.completeVisit(visit3, exitTime: Date(), thresholdMinutes: 30)

        // Verify all three visits count
        XCTAssertTrue(visit1.meetsThreshold, "45 minute visit should count")
        XCTAssertTrue(visit2.meetsThreshold, "60 minute visit should count")
        XCTAssertTrue(visit3.meetsThreshold, "35 minute visit should count")

        XCTAssertEqual(state.visitCount, 3, "Should have 3 visits")

        // All three should be in valid visits
        let validVisits = dataService.fetchValidVisits()
        XCTAssertEqual(validVisits.count, 3, "All 3 visits should be valid")
    }

    @MainActor
    func testExitingAndReEnteringWithinSecondsCreatesNewVisit() async throws {
        // Scenario: User enters CA, stays 5 min, leaves, immediately re-enters, stays 40 min
        // Threshold: 30 minutes
        // Expected: TWO visits - first doesn't count (5 min), second counts (40 min)

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // First visit: 5 minutes
        let visit1Entry = Date().addingTimeInterval(-3000) // 50 minutes ago
        guard let visit1 = dataService.createVisit(entryTime: visit1Entry, state: state) else {
            XCTFail("Failed to create first visit")
            return
        }
        let visit1Exit = visit1Entry.addingTimeInterval(300) // 5 minutes later
        dataService.completeVisit(visit1, exitTime: visit1Exit, thresholdMinutes: 30)

        // Second visit: Starts immediately after first ends, lasts 40 minutes
        let visit2Entry = visit1Exit.addingTimeInterval(1) // 1 second after leaving
        guard let visit2 = dataService.createVisit(entryTime: visit2Entry, state: state) else {
            XCTFail("Failed to create second visit")
            return
        }
        let visit2Exit = visit2Entry.addingTimeInterval(2400) // 40 minutes later
        dataService.completeVisit(visit2, exitTime: visit2Exit, thresholdMinutes: 30)

        // Verify two separate visits
        XCTAssertEqual(state.visitCount, 2, "Should have 2 separate visits")

        // First visit doesn't count, second does
        XCTAssertFalse(visit1.meetsThreshold, "5 minute visit should NOT count")
        XCTAssertTrue(visit2.meetsThreshold, "40 minute visit SHOULD count")

        // Durations are independent
        XCTAssertEqual(visit1.dwellDurationMinutes, 5, accuracy: 1)
        XCTAssertEqual(visit2.dwellDurationMinutes, 40, accuracy: 1)
    }

    // MARK: - Threshold Variation Tests

    @MainActor
    func testSameVisitDifferentThresholds() async throws {
        // Scenario: 15 minute visit tested against different thresholds
        // Expected: Meets some thresholds, not others

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create 15 minute visit
        let entryTime = Date().addingTimeInterval(-900)
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        let exitTime = Date()

        // Test against 1 minute threshold - should count
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 1)
        XCTAssertTrue(visit.meetsThreshold, "15 min visit should meet 1 min threshold")

        // Test against 5 minute threshold - should count
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 5)
        XCTAssertTrue(visit.meetsThreshold, "15 min visit should meet 5 min threshold")

        // Test against 30 minute threshold - should NOT count
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 30)
        XCTAssertFalse(visit.meetsThreshold, "15 min visit should NOT meet 30 min threshold")

        // Test against 60 minute threshold - should NOT count
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 60)
        XCTAssertFalse(visit.meetsThreshold, "15 min visit should NOT meet 60 min threshold")
    }

    @MainActor
    func testExactThresholdDurationCounts() async throws {
        // Scenario: Visit is EXACTLY the threshold duration
        // Expected: Should count (>= not just >)

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create visit that is EXACTLY 30 minutes
        let entryTime = Date().addingTimeInterval(-1800) // Exactly 30 minutes ago
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        let exitTime = Date()
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 30)

        // Should count (>= threshold, not just >)
        XCTAssertTrue(visit.meetsThreshold, "Visit exactly at threshold should count")
        XCTAssertEqual(visit.dwellDurationMinutes, 30, accuracy: 1)
    }

    @MainActor
    func testOneSecondUnderThresholdDoesNotCount() async throws {
        // Scenario: Visit is 29 minutes 59 seconds (1 second under threshold)
        // Expected: Should NOT count

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create visit that is 29 minutes 59 seconds
        let entryTime = Date().addingTimeInterval(-1799) // 29:59
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        let exitTime = Date()
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 30)

        // Should NOT count (< threshold)
        XCTAssertFalse(visit.meetsThreshold, "Visit 1 second under threshold should NOT count")
        XCTAssertEqual(visit.dwellDurationMinutes, 29, accuracy: 1)
    }

    // MARK: - Active Visit Tests

    @MainActor
    func testActiveVisitDurationCalculation() async throws {
        // Scenario: Visit is still active (no exit time)
        // Expected: Duration calculated from entry time to now

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create visit that started 45 minutes ago, still active
        let entryTime = Date().addingTimeInterval(-2700)
        guard let visit = dataService.createVisit(entryTime: entryTime, state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        // No exit time - visit is still active
        XCTAssertTrue(visit.isActive, "Visit without exit time should be active")
        XCTAssertNil(visit.exitTime)

        // Duration should be calculated from entry to now
        XCTAssertEqual(visit.dwellDurationMinutes, 45, accuracy: 2)

        // Now complete the visit
        dataService.completeVisit(visit, exitTime: Date(), thresholdMinutes: 30)

        XCTAssertFalse(visit.isActive, "Completed visit should not be active")
        XCTAssertTrue(visit.meetsThreshold, "45 minute visit should meet 30 minute threshold")
    }
}
