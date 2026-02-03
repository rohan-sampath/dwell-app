//
//  IntegrationTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
import CoreLocation
import SwiftData
@testable import DwellApp

final class IntegrationTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUp() async throws {
        // Set up in-memory model container for testing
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

        // Set model context for services
        await MainActor.run {
            DataService.shared.setModelContext(modelContext)
        }
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - End-to-End Visit Flow Tests

    @MainActor
    func testCompleteVisitFlow() async throws {
        // Test: Create state → Create visit → Complete visit → Verify data persistence

        // 1. Create a test state
        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        // 2. Create a visit
        let dataService = DataService.shared
        guard let visit = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-3600),
            state: state
        ) else {
            XCTFail("Failed to create visit")
            return
        }

        XCTAssertNotNil(visit, "Visit should be created")
        XCTAssertEqual(visit.state?.id, state.id, "Visit should be associated with state")

        // 3. Complete the visit
        let exitTime = Date()
        dataService.completeVisit(visit, exitTime: exitTime, thresholdMinutes: 60)

        XCTAssertNotNil(visit.exitTime, "Visit should have exit time")
        XCTAssertTrue(visit.meetsThreshold, "1 hour visit should meet 60 minute threshold")

        // 4. Verify state shows as visited
        XCTAssertTrue(state.isVisited, "State should be marked as visited")
        XCTAssertEqual(state.visitCount, 1, "State should have 1 visit")
    }

    @MainActor
    func testMultipleVisitsToSameLocation() async throws {
        // Test: Multiple visits to same state are tracked separately

        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create first visit
        guard let visit1 = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-7200),
            state: state
        ) else {
            XCTFail("Failed to create first visit")
            return
        }

        dataService.completeVisit(
            visit1,
            exitTime: Date().addingTimeInterval(-3600),
            thresholdMinutes: 60
        )

        // Create second visit
        guard let visit2 = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-1800),
            state: state
        ) else {
            XCTFail("Failed to create second visit")
            return
        }

        dataService.completeVisit(
            visit2,
            exitTime: Date(),
            thresholdMinutes: 60
        )

        // Verify two visits exist
        XCTAssertEqual(state.visitCount, 2, "State should have 2 visits")

        // Verify total dwell time is sum of both visits
        let totalTime = visit1.dwellDuration + visit2.dwellDuration
        XCTAssertEqual(state.totalDwellTime, totalTime, accuracy: 1.0)
    }

    @MainActor
    func testVisitBelowThreshold() async throws {
        // Test: Short visit that doesn't meet threshold

        let state = USState(id: "US-NV", name: "Nevada", code: "NV")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Create 30 minute visit
        guard let visit = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-1800),
            state: state
        ) else {
            XCTFail("Failed to create visit")
            return
        }

        // Complete with 60 minute threshold
        dataService.completeVisit(visit, exitTime: Date(), thresholdMinutes: 60)

        XCTAssertFalse(visit.meetsThreshold,
                       "30 minute visit should not meet 60 minute threshold")
        XCTAssertTrue(state.isVisited, "State should still show as visited")
    }

    // MARK: - Data Service Integration Tests

    @MainActor
    func testFetchAllVisits() async throws {
        // Create multiple visits
        let state1 = USState(id: "US-CA", name: "California", code: "CA")
        let state2 = USState(id: "US-NV", name: "Nevada", code: "NV")
        modelContext.insert(state1)
        modelContext.insert(state2)
        try modelContext.save()

        let dataService = DataService.shared

        _ = dataService.createVisit(entryTime: Date().addingTimeInterval(-7200), state: state1)
        _ = dataService.createVisit(entryTime: Date().addingTimeInterval(-3600), state: state2)

        let visits = dataService.fetchAllVisits()

        XCTAssertEqual(visits.count, 2, "Should fetch both visits")
        // Verify they're sorted by entry time (newest first)
        XCTAssertTrue(visits[0].entryTime > visits[1].entryTime)
    }

    @MainActor
    func testFetchValidVisitsOnly() async throws {
        // Create mix of valid and invalid visits
        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        // Valid visit (2 hours)
        guard let validVisit = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-7200),
            state: state
        ) else {
            XCTFail("Failed to create valid visit")
            return
        }
        dataService.completeVisit(
            validVisit,
            exitTime: Date().addingTimeInterval(-0),
            thresholdMinutes: 60
        )

        // Invalid visit (30 minutes)
        guard let invalidVisit = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-1800),
            state: state
        ) else {
            XCTFail("Failed to create invalid visit")
            return
        }
        dataService.completeVisit(
            invalidVisit,
            exitTime: Date(),
            thresholdMinutes: 60
        )

        let validVisits = dataService.fetchValidVisits()

        XCTAssertEqual(validVisits.count, 1, "Should only fetch valid visits")
        XCTAssertTrue(validVisits[0].meetsThreshold)
    }

    @MainActor
    func testStatisticsCounts() async throws {
        // Create test data
        let state1 = USState(id: "US-CA", name: "California", code: "CA")
        let state2 = USState(id: "US-NV", name: "Nevada", code: "NV")
        let county = USCounty(id: "US-CA-075", name: "SF County", fipsCode: "06075")
        let borough = LondonBorough(id: "GB-LND-WSM", name: "Westminster", code: "WSM")

        modelContext.insert(state1)
        modelContext.insert(state2)
        modelContext.insert(county)
        modelContext.insert(borough)
        try modelContext.save()

        let dataService = DataService.shared

        // Create visits
        _ = dataService.createVisit(state: state1)
        _ = dataService.createVisit(state: state2)
        _ = dataService.createVisit(county: county)
        _ = dataService.createVisit(londonBorough: borough)

        // Test counts
        XCTAssertEqual(dataService.getVisitedStatesCount(), 2, "Should have 2 visited states")
        XCTAssertEqual(dataService.getVisitedCountiesCount(), 1, "Should have 1 visited county")
        XCTAssertEqual(dataService.getVisitedBoroughsCount(), 1, "Should have 1 visited borough")
    }

    // MARK: - User Settings Integration Tests

    @MainActor
    func testUserSettingsPersistence() async throws {
        let dataService = DataService.shared

        // Get or create settings
        let settings = dataService.getUserSettings()

        XCTAssertEqual(settings.dwellThresholdMinutes, 60, "Default threshold should be 60")

        // Update settings
        settings.dwellThresholdMinutes = 120
        settings.trackingEnabled = false
        dataService.updateUserSettings(settings)

        // Fetch again and verify persistence
        let fetchedSettings = dataService.getUserSettings()
        XCTAssertEqual(fetchedSettings.dwellThresholdMinutes, 120, "Threshold should persist")
        XCTAssertFalse(fetchedSettings.trackingEnabled, "Tracking setting should persist")
    }

    // MARK: - Visit Deletion Tests

    @MainActor
    func testDeleteVisit() async throws {
        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        guard let visit = dataService.createVisit(state: state) else {
            XCTFail("Failed to create visit")
            return
        }

        XCTAssertEqual(state.visitCount, 1, "State should have 1 visit")

        // Delete visit
        dataService.deleteVisit(visit)

        XCTAssertEqual(state.visitCount, 0, "State should have 0 visits after deletion")
        XCTAssertFalse(state.isVisited, "State should not be marked as visited")
    }

    // MARK: - Data Export Tests

    @MainActor
    func testDataExport() async throws {
        let state = USState(id: "US-CA", name: "California", code: "CA")
        modelContext.insert(state)
        try modelContext.save()

        let dataService = DataService.shared

        guard let visit = dataService.createVisit(
            entryTime: Date().addingTimeInterval(-3600),
            state: state
        ) else {
            XCTFail("Failed to create visit")
            return
        }

        dataService.completeVisit(visit, exitTime: Date(), thresholdMinutes: 60)

        // Export data
        guard let exportData = dataService.exportData() else {
            XCTFail("Failed to export data")
            return
        }

        // Verify export is valid JSON
        let json = try JSONSerialization.jsonObject(with: exportData) as? [[String: Any]]
        XCTAssertNotNil(json, "Export should be valid JSON")
        XCTAssertEqual(json?.count, 1, "Export should contain 1 visit")

        // Verify visit data in export
        if let visitData = json?.first {
            XCTAssertEqual(visitData["location"] as? String, "California")
            XCTAssertEqual(visitData["type"] as? String, "State")
        }
    }
}
