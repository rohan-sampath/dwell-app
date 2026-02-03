//
//  LocationManager.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import Foundation
import CoreLocation
import SwiftData

/// Manager for location tracking and visit detection
@MainActor
class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()

    private let locationManager = CLLocationManager()
    private let geographicService = GeographicService.shared
    private let dataService = DataService.shared

    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var currentLocation: CLLocation?
    @Published var currentIdentification: LocationIdentification?
    @Published var isTracking = false

    // Current active visit
    private var activeVisit: Visit?
    private var lastKnownIdentification: LocationIdentification?

    override init() {
        self.authorizationStatus = locationManager.authorizationStatus
        super.init()
        locationManager.delegate = self
        configureLocationManager()
    }

    // MARK: - Configuration

    private func configureLocationManager() {
        // Optimize for battery efficiency
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.distanceFilter = 500 // meters
        locationManager.pausesLocationUpdatesAutomatically = true
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.activityType = .other
    }

    // MARK: - Permission Management

    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    func requestAlwaysAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }

    // MARK: - Tracking Control

    func startTracking() {
        guard authorizationStatus == .authorizedAlways ||
              authorizationStatus == .authorizedWhenInUse else {
            print("Location permission not granted")
            return
        }

        isTracking = true
        locationManager.startMonitoringSignificantLocationChanges()
        locationManager.startUpdatingLocation()
        print("Started location tracking")
    }

    func stopTracking() {
        isTracking = false
        locationManager.stopMonitoringSignificantLocationChanges()
        locationManager.stopUpdatingLocation()

        // Close any active visit
        if let visit = activeVisit {
            closeVisit(visit)
        }

        print("Stopped location tracking")
    }

    // MARK: - Visit Management

    /// Process a new location update
    private func processLocationUpdate(_ location: CLLocation) {
        currentLocation = location

        // Identify the geographic location
        let identification = geographicService.identifyLocation(for: location.coordinate)
        currentIdentification = identification

        guard identification.hasLocation else {
            // Not in a tracked region
            if let visit = activeVisit {
                closeVisit(visit)
            }
            return
        }

        // Check if we've entered a new location
        if hasLocationChanged(from: lastKnownIdentification, to: identification) {
            // Close previous visit if exists
            if let visit = activeVisit {
                closeVisit(visit)
            }

            // Start new visit
            startNewVisit(for: identification)
        }

        lastKnownIdentification = identification
    }

    /// Start a new visit
    private func startNewVisit(for identification: LocationIdentification) {
        let visit = dataService.createVisit(
            state: identification.state,
            county: identification.county,
            londonBorough: identification.londonBorough
        )

        activeVisit = visit
        print("Started new visit: \(identification.description)")
    }

    /// Close an active visit
    private func closeVisit(_ visit: Visit) {
        let settings = dataService.getUserSettings()
        dataService.completeVisit(
            visit,
            exitTime: Date(),
            thresholdMinutes: settings.dwellThresholdMinutes
        )

        print("Closed visit: \(visit.locationName), duration: \(visit.durationFormatted)")
        activeVisit = nil
    }

    /// Check if location has meaningfully changed
    private func hasLocationChanged(
        from previous: LocationIdentification?,
        to current: LocationIdentification
    ) -> Bool {
        // No previous location
        guard let previous = previous else { return true }

        // Check if any of the location components changed
        let stateChanged = previous.state?.id != current.state?.id
        let countyChanged = previous.county?.id != current.county?.id
        let boroughChanged = previous.londonBorough?.id != current.londonBorough?.id

        return stateChanged || countyChanged || boroughChanged
    }

    // MARK: - Manual Entry

    /// Manually add a visit (for historical data)
    func manuallyAddVisit(
        state: USState? = nil,
        county: USCounty? = nil,
        londonBorough: LondonBorough? = nil,
        entryTime: Date,
        exitTime: Date
    ) {
        guard let visit = dataService.createVisit(
            entryTime: entryTime,
            state: state,
            county: county,
            londonBorough: londonBorough
        ) else {
            return
        }

        let settings = dataService.getUserSettings()
        dataService.completeVisit(
            visit,
            exitTime: exitTime,
            thresholdMinutes: settings.dwellThresholdMinutes
        )

        print("Manually added visit: \(visit.locationName)")
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        Task { @MainActor in
            guard let location = locations.last else { return }
            processLocationUpdate(location)
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        Task { @MainActor in
            print("Location manager failed with error: \(error.localizedDescription)")
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            authorizationStatus = manager.authorizationStatus
            print("Authorization status changed: \(authorizationStatus.rawValue)")

            // Auto-start tracking if authorized and settings enabled
            if authorizationStatus == .authorizedAlways ||
               authorizationStatus == .authorizedWhenInUse {
                let settings = dataService.getUserSettings()
                if settings.trackingEnabled && !isTracking {
                    startTracking()
                }
            }
        }
    }
}
