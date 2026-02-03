//
//  GeographicService.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import CoreLocation
import SwiftData

/// Service for geographic boundary detection and location lookups
@MainActor
class GeographicService: ObservableObject {
    static let shared = GeographicService()

    private var states: [USState] = []
    private var counties: [USCounty] = []
    private var londonBoroughs: [LondonBorough] = []

    private var statesLoaded = false
    private var countiesLoaded = false
    private var boroughsLoaded = false

    /// London's approximate bounding box for quick filtering
    private let londonBounds = (
        minLat: 51.28, maxLat: 51.69,
        minLon: -0.51, maxLon: 0.33
    )

    private init() {}

    /// Load all geographic data from SwiftData
    func loadGeographicData(modelContext: ModelContext) {
        loadStates(modelContext: modelContext)
        loadCounties(modelContext: modelContext)
        loadLondonBoroughs(modelContext: modelContext)
    }

    /// Load US States from SwiftData
    private func loadStates(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<USState>()
        do {
            states = try modelContext.fetch(descriptor)
            statesLoaded = true
            print("Loaded \(states.count) US states")
        } catch {
            print("Error loading states: \(error)")
        }
    }

    /// Load US Counties from SwiftData
    private func loadCounties(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<USCounty>()
        do {
            counties = try modelContext.fetch(descriptor)
            countiesLoaded = true
            print("Loaded \(counties.count) US counties")
        } catch {
            print("Error loading counties: \(error)")
        }
    }

    /// Load London Boroughs from SwiftData
    private func loadLondonBoroughs(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<LondonBorough>()
        do {
            londonBoroughs = try modelContext.fetch(descriptor)
            boroughsLoaded = true
            print("Loaded \(londonBoroughs.count) London boroughs")
        } catch {
            print("Error loading London boroughs: \(error)")
        }
    }

    /// Find which US State contains the given coordinate
    func findState(for coordinate: CLLocationCoordinate2D) -> USState? {
        guard statesLoaded else { return nil }

        for state in states {
            if contains(state: state, coordinate: coordinate) {
                return state
            }
        }
        return nil
    }

    /// Find which US County contains the given coordinate
    func findCounty(for coordinate: CLLocationCoordinate2D, in state: USState? = nil) -> USCounty? {
        guard countiesLoaded else { return nil }

        // If state is provided, only search counties in that state
        let searchCounties = if let state = state {
            state.counties
        } else {
            counties
        }

        for county in searchCounties {
            if contains(county: county, coordinate: coordinate) {
                return county
            }
        }
        return nil
    }

    /// Find which London Borough contains the given coordinate
    func findLondonBorough(for coordinate: CLLocationCoordinate2D) -> LondonBorough? {
        guard boroughsLoaded else { return nil }

        // Quick bounds check for London
        guard isInLondon(coordinate: coordinate) else { return nil }

        for borough in londonBoroughs {
            if contains(borough: borough, coordinate: coordinate) {
                return borough
            }
        }
        return nil
    }

    /// Determine all geographic locations for a coordinate
    func identifyLocation(for coordinate: CLLocationCoordinate2D) -> LocationIdentification {
        var identification = LocationIdentification()

        // Check if in London first (more specific)
        identification.londonBorough = findLondonBorough(for: coordinate)

        // If not in London, check US locations
        if identification.londonBorough == nil {
            identification.state = findState(for: coordinate)
            if let state = identification.state {
                identification.county = findCounty(for: coordinate, in: state)
            }
        }

        return identification
    }

    // MARK: - Private Helper Methods

    /// Check if coordinate is within London's approximate bounds (fast pre-filter)
    private func isInLondon(coordinate: CLLocationCoordinate2D) -> Bool {
        coordinate.latitude >= londonBounds.minLat &&
        coordinate.latitude <= londonBounds.maxLat &&
        coordinate.longitude >= londonBounds.minLon &&
        coordinate.longitude <= londonBounds.maxLon
    }

    /// Check if a coordinate is inside a state's boundary
    private func contains(state: USState, coordinate: CLLocationCoordinate2D) -> Bool {
        guard let boundaryData = state.boundaryData else { return false }
        return checkBoundary(data: boundaryData, coordinate: coordinate)
    }

    /// Check if a coordinate is inside a county's boundary
    private func contains(county: USCounty, coordinate: CLLocationCoordinate2D) -> Bool {
        guard let boundaryData = county.boundaryData else { return false }
        return checkBoundary(data: boundaryData, coordinate: coordinate)
    }

    /// Check if a coordinate is inside a London borough's boundary
    private func contains(borough: LondonBorough, coordinate: CLLocationCoordinate2D) -> Bool {
        guard let boundaryData = borough.boundaryData else { return false }
        return checkBoundary(data: boundaryData, coordinate: coordinate)
    }

    /// Parse GeoJSON boundary data and check if coordinate is inside
    private func checkBoundary(data: Data, coordinate: CLLocationCoordinate2D) -> Bool {
        do {
            let polygon = try JSONDecoder().decode(GeoJSONPolygon.self, from: data)
            return polygon.contains(point: coordinate)
        } catch {
            print("Error decoding boundary data: \(error)")
            return false
        }
    }
}

/// Result of location identification
struct LocationIdentification {
    var state: USState?
    var county: USCounty?
    var londonBorough: LondonBorough?

    /// Check if any location was identified
    var hasLocation: Bool {
        state != nil || county != nil || londonBorough != nil
    }

    /// Get a human-readable description
    var description: String {
        if let borough = londonBorough {
            return borough.name
        } else if let county = county {
            return county.fullName
        } else if let state = state {
            return state.name
        }
        return "Unknown Location"
    }
}
