//
//  GeographicServiceTests.swift
//  DwellAppTests
//
//  Created by Dwell Team on 2026-02-02.
//

import XCTest
import CoreLocation
@testable import DwellApp

final class GeographicServiceTests: XCTestCase {

    func testGeoJSONPolygonPointInside() {
        // Test point-in-polygon algorithm with a simple square
        // Square: (0,0), (0,10), (10,10), (10,0)
        let squarePolygon = GeoJSONPolygon(
            type: "Polygon",
            coordinates: [
                [
                    [0.0, 0.0],
                    [0.0, 10.0],
                    [10.0, 10.0],
                    [10.0, 0.0],
                    [0.0, 0.0] // Close the polygon
                ]
            ]
        )

        // Test point inside
        let pointInside = CLLocationCoordinate2D(latitude: 5.0, longitude: 5.0)
        XCTAssertTrue(squarePolygon.contains(point: pointInside),
                      "Point (5,5) should be inside square (0,0)-(10,10)")

        // Test point outside
        let pointOutside = CLLocationCoordinate2D(latitude: 15.0, longitude: 15.0)
        XCTAssertFalse(squarePolygon.contains(point: pointOutside),
                       "Point (15,15) should be outside square (0,0)-(10,10)")

        // Test point on edge (boundary case)
        let pointOnEdge = CLLocationCoordinate2D(latitude: 0.0, longitude: 5.0)
        // Note: Edge cases may vary by implementation
    }

    func testGeoJSONPolygonWithComplexShape() {
        // Test with triangle: (0,0), (10,0), (5,10)
        let trianglePolygon = GeoJSONPolygon(
            type: "Polygon",
            coordinates: [
                [
                    [0.0, 0.0],
                    [10.0, 0.0],
                    [5.0, 10.0],
                    [0.0, 0.0]
                ]
            ]
        )

        // Test point inside triangle
        let pointInside = CLLocationCoordinate2D(latitude: 3.0, longitude: 5.0)
        XCTAssertTrue(trianglePolygon.contains(point: pointInside),
                      "Point should be inside triangle")

        // Test point outside triangle
        let pointOutside = CLLocationCoordinate2D(latitude: 12.0, longitude: 5.0)
        XCTAssertFalse(trianglePolygon.contains(point: pointOutside),
                       "Point should be outside triangle")
    }

    func testLocationIdentificationHasLocation() {
        // Test empty identification
        var identification = LocationIdentification()
        XCTAssertFalse(identification.hasLocation,
                       "Empty identification should not have location")

        // Test with state (would need mock data)
        // This would require setting up SwiftData context with test data
    }

    func testLocationIdentificationDescription() {
        // Test default description
        let emptyIdentification = LocationIdentification()
        XCTAssertEqual(emptyIdentification.description, "Unknown Location",
                       "Empty identification should return 'Unknown Location'")
    }

    func testLondonBoundsCheck() {
        // Test coordinates in London
        let londonCenter = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)

        // Test coordinates outside London
        let newYork = CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)

        // Would need access to private isInLondon method
        // This demonstrates the test structure
    }

    func testEmptyBoundaryData() {
        // Test that locations without boundary data don't match
        // Would require mock USState/USCounty objects with nil boundaryData
    }

    func testInvalidGeoJSONBoundaryData() {
        // Test handling of corrupted/invalid GeoJSON data
        let invalidData = Data("invalid json".utf8)

        // Test that invalid data doesn't crash and returns false
        // Would require exposing checkBoundary method or testing through public API
    }
}
