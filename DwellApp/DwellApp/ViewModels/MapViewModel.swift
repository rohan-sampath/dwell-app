//
//  MapViewModel.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import MapKit
import SwiftData

@MainActor
@Observable
class MapViewModel {
    private let dataService = DataService.shared

    var visitedStates: [USState] = []
    var visitedCounties: [USCounty] = []
    var visitedBoroughs: [LondonBorough] = []

    var selectedState: USState?
    var mapRegion: MKCoordinateRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.8283, longitude: -98.5795), // Center of US
        span: MKCoordinateSpan(latitudeDelta: 50, longitudeDelta: 50)
    )

    var showingCountyDetail = false
    var showingBoroughDetail = false

    init() {
        loadVisitedLocations()
    }

    /// Load all visited locations
    func loadVisitedLocations() {
        guard let context = dataService.getContext() else { return }

        // Fetch visited states
        let stateDescriptor = FetchDescriptor<USState>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        // Fetch visited counties
        let countyDescriptor = FetchDescriptor<USCounty>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        // Fetch visited boroughs
        let boroughDescriptor = FetchDescriptor<LondonBorough>(
            predicate: #Predicate { !$0.visits.isEmpty }
        )

        do {
            visitedStates = try context.fetch(stateDescriptor)
            visitedCounties = try context.fetch(countyDescriptor)
            visitedBoroughs = try context.fetch(boroughDescriptor)
        } catch {
            print("Error loading visited locations: \(error)")
        }
    }

    /// Check if a state has been visited
    func isVisited(state: USState) -> Bool {
        visitedStates.contains { $0.id == state.id }
    }

    /// Check if a county has been visited
    func isVisited(county: USCounty) -> Bool {
        visitedCounties.contains { $0.id == county.id }
    }

    /// Check if a borough has been visited
    func isVisited(borough: LondonBorough) -> Bool {
        visitedBoroughs.contains { $0.id == borough.id }
    }

    /// Select a state and show its counties
    func selectState(_ state: USState) {
        selectedState = state
        showingCountyDetail = true

        // Zoom to state (approximate center)
        // In real implementation, calculate from state boundaries
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.0, longitude: -95.0),
            span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
        )
    }

    /// Zoom to London to show boroughs
    func showLondonBoroughs() {
        showingBoroughDetail = true
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278), // London center
            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
    }

    /// Reset to main US map view
    func resetToMainView() {
        selectedState = nil
        showingCountyDetail = false
        showingBoroughDetail = false
        mapRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.8283, longitude: -98.5795),
            span: MKCoordinateSpan(latitudeDelta: 50, longitudeDelta: 50)
        )
    }

    /// Get statistics summary
    func getStatsSummary() -> String {
        let statesCount = visitedStates.count
        let countiesCount = visitedCounties.count
        let boroughsCount = visitedBoroughs.count

        return "\(statesCount)/50 states • \(countiesCount)/3,143 counties • \(boroughsCount)/33 London boroughs"
    }
}
