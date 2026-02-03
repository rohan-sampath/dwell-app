//
//  ModelTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
@testable import DwellApp

final class ModelTests: XCTestCase {

    // MARK: - US State Tests

    func testUSStateInitialization() {
        let state = USState(
            id: "US-CA",
            name: "California",
            code: "CA"
        )

        XCTAssertEqual(state.id, "US-CA")
        XCTAssertEqual(state.name, "California")
        XCTAssertEqual(state.code, "CA")
        XCTAssertTrue(state.counties.isEmpty, "New state should have no counties")
        XCTAssertTrue(state.visits.isEmpty, "New state should have no visits")
    }

    func testUSStateIsVisited() {
        let state = USState(id: "US-CA", name: "California", code: "CA")

        XCTAssertFalse(state.isVisited, "State with no visits should not be visited")

        // Would need SwiftData context to actually add visits and test
    }

    // MARK: - US County Tests

    func testUSCountyInitialization() {
        let county = USCounty(
            id: "US-CA-075",
            name: "San Francisco County",
            fipsCode: "06075"
        )

        XCTAssertEqual(county.id, "US-CA-075")
        XCTAssertEqual(county.name, "San Francisco County")
        XCTAssertEqual(county.fipsCode, "06075")
        XCTAssertNil(county.state, "New county should have no state assigned")
    }

    func testUSCountyFullName() {
        let county = USCounty(
            id: "US-CA-075",
            name: "San Francisco County",
            fipsCode: "06075"
        )

        XCTAssertEqual(county.fullName, "San Francisco County",
                       "County without state should return just name")

        // Would need SwiftData context to set state relationship and test full name
    }

    func testUSCountyIsVisited() {
        let county = USCounty(
            id: "US-CA-075",
            name: "San Francisco County",
            fipsCode: "06075"
        )

        XCTAssertFalse(county.isVisited, "County with no visits should not be visited")
    }

    // MARK: - London Borough Tests

    func testLondonBoroughInitialization() {
        let borough = LondonBorough(
            id: "GB-LND-WSM",
            name: "City of Westminster",
            code: "WSM"
        )

        XCTAssertEqual(borough.id, "GB-LND-WSM")
        XCTAssertEqual(borough.name, "City of Westminster")
        XCTAssertEqual(borough.code, "WSM")
        XCTAssertTrue(borough.visits.isEmpty, "New borough should have no visits")
    }

    func testLondonBoroughIsVisited() {
        let borough = LondonBorough(
            id: "GB-LND-WSM",
            name: "City of Westminster",
            code: "WSM"
        )

        XCTAssertFalse(borough.isVisited, "Borough with no visits should not be visited")
    }

    // MARK: - Visit Count Tests

    func testStateVisitCount() {
        let state = USState(id: "US-CA", name: "California", code: "CA")

        XCTAssertEqual(state.visitCount, 0, "New state should have 0 visits")
        // Would need SwiftData context to add visits and verify count
    }

    func testCountyVisitCount() {
        let county = USCounty(
            id: "US-CA-075",
            name: "San Francisco County",
            fipsCode: "06075"
        )

        XCTAssertEqual(county.visitCount, 0, "New county should have 0 visits")
    }

    func testBoroughVisitCount() {
        let borough = LondonBorough(
            id: "GB-LND-WSM",
            name: "City of Westminster",
            code: "WSM"
        )

        XCTAssertEqual(borough.visitCount, 0, "New borough should have 0 visits")
    }

    // MARK: - Dwell Time Tests

    func testStateTotalDwellTime() {
        let state = USState(id: "US-CA", name: "California", code: "CA")

        XCTAssertEqual(state.totalDwellTime, 0, "New state should have 0 dwell time")
        // Would need to add visits to test total dwell time calculation
    }

    func testCountyTotalDwellTime() {
        let county = USCounty(
            id: "US-CA-075",
            name: "San Francisco County",
            fipsCode: "06075"
        )

        XCTAssertEqual(county.totalDwellTime, 0, "New county should have 0 dwell time")
    }

    func testBoroughTotalDwellTime() {
        let borough = LondonBorough(
            id: "GB-LND-WSM",
            name: "City of Westminster",
            code: "WSM"
        )

        XCTAssertEqual(borough.totalDwellTime, 0, "New borough should have 0 dwell time")
    }

    // MARK: - First Visit Tests

    func testStateFirstVisit() {
        let state = USState(id: "US-CA", name: "California", code: "CA")

        XCTAssertNil(state.firstVisit, "New state should have no first visit")
        // Would need to add multiple visits and verify earliest is returned
    }
}
