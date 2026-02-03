//
//  DwellApp.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import SwiftUI
import SwiftData

@main
struct DwellApp: App {
    @State private var locationManager = LocationManager.shared
    @State private var dataService = DataService.shared

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            USState.self,
            USCounty.self,
            LondonBorough.self,
            Visit.self,
            UserSettings.self
        ])

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .task {
                    await initializeApp()
                }
        }
        .modelContainer(sharedModelContainer)
    }

    /// Initialize app services and load data
    @MainActor
    private func initializeApp() async {
        // Set model context for data service
        dataService.setModelContext(sharedModelContainer.mainContext)

        // Load geographic data
        GeographicService.shared.loadGeographicData(
            modelContext: sharedModelContainer.mainContext
        )

        // Initialize seed data if needed
        await initializeSeedDataIfNeeded()

        // Request location permissions
        locationManager.requestAlwaysAuthorization()

        // Start tracking if enabled in settings
        let settings = dataService.getUserSettings()
        if settings.trackingEnabled {
            locationManager.startTracking()
        }
    }

    /// Initialize seed data for testing (US States, Counties, London Boroughs)
    @MainActor
    private func initializeSeedDataIfNeeded() async {
        let context = sharedModelContainer.mainContext

        // Check if we already have states
        let stateDescriptor = FetchDescriptor<USState>()
        do {
            let existingStates = try context.fetch(stateDescriptor)
            if !existingStates.isEmpty {
                print("Seed data already exists, skipping initialization")
                return
            }
        } catch {
            print("Error checking for existing data: \(error)")
        }

        print("Initializing seed data...")

        // In a production app, you would load GeoJSON files here
        // For now, create a few sample entries for testing

        // Sample US States
        let sampleStates = [
            USState(id: "US-CA", name: "California", code: "CA"),
            USState(id: "US-NV", name: "Nevada", code: "NV"),
            USState(id: "US-NY", name: "New York", code: "NY"),
            USState(id: "US-TX", name: "Texas", code: "TX"),
            USState(id: "US-FL", name: "Florida", code: "FL")
        ]

        for state in sampleStates {
            context.insert(state)
        }

        // Sample US Counties
        let sampleCounties = [
            USCounty(id: "US-CA-075", name: "San Francisco County", fipsCode: "06075"),
            USCounty(id: "US-CA-001", name: "Alameda County", fipsCode: "06001"),
            USCounty(id: "US-NY-061", name: "New York County", fipsCode: "36061")
        ]

        for county in sampleCounties {
            context.insert(county)
        }

        // Sample London Boroughs
        let sampleBoroughs = [
            LondonBorough(id: "GB-LND-WSM", name: "City of Westminster", code: "WSM"),
            LondonBorough(id: "GB-LND-CMD", name: "Camden", code: "CMD"),
            LondonBorough(id: "GB-LND-ISL", name: "Islington", code: "ISL")
        ]

        for borough in sampleBoroughs {
            context.insert(borough)
        }

        do {
            try context.save()
            print("Seed data initialized successfully")
        } catch {
            print("Error saving seed data: \(error)")
        }
    }
}
