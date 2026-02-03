//
//  SettingsView.swift
//  DwellApp
//
//  Created by Dwell Team on 2026-02-02.
//

import SwiftUI

struct SettingsView: View {
    @State private var locationManager = LocationManager.shared
    @State private var dataService = DataService.shared

    @State private var settings: UserSettings?
    @State private var showingExportSheet = false

    var body: some View {
        NavigationStack {
            Form {
                // Tracking section
                Section("Tracking") {
                    Toggle("Location Tracking", isOn: Binding(
                        get: { locationManager.isTracking },
                        set: { enabled in
                            if enabled {
                                locationManager.startTracking()
                            } else {
                                locationManager.stopTracking()
                            }
                        }
                    ))

                    if let settings = settings {
                        Picker("Dwell Threshold", selection: Binding(
                            get: { settings.dwellThresholdMinutes },
                            set: { newValue in
                                settings.setThreshold(newValue)
                                dataService.updateUserSettings(settings)
                            }
                        )) {
                            ForEach(UserSettings.thresholdOptions, id: \.self) { minutes in
                                Text(formatThreshold(minutes)).tag(minutes)
                            }
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("You must spend \(settings.thresholdLabel) continuously in a location for it to count.")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("Leaving and returning starts a new visit.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Toggle("Show Drive-Throughs", isOn: Binding(
                            get: { settings.showDriveThrough },
                            set: { newValue in
                                settings.showDriveThrough = newValue
                                dataService.updateUserSettings(settings)
                            }
                        ))
                    }
                }

                // Permissions section
                Section("Permissions") {
                    HStack {
                        Text("Location Permission")
                        Spacer()
                        Text(authorizationStatusText)
                            .foregroundStyle(.secondary)
                    }

                    if locationManager.authorizationStatus != .authorizedAlways {
                        Button("Request Always Permission") {
                            locationManager.requestAlwaysAuthorization()
                        }
                    }
                }

                // Data section
                Section("Data") {
                    Button("Export Visit Data") {
                        showingExportSheet = true
                    }

                    Button("Manual Entry", role: .none) {
                        // TODO: Show manual entry sheet
                    }
                }

                // About section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                    Link("Support", destination: URL(string: "https://example.com/support")!)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                settings = dataService.getUserSettings()
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportSheet()
            }
        }
    }

    private var authorizationStatusText: String {
        switch locationManager.authorizationStatus {
        case .notDetermined: return "Not Set"
        case .restricted: return "Restricted"
        case .denied: return "Denied"
        case .authorizedAlways: return "Always"
        case .authorizedWhenInUse: return "When In Use"
        @unknown default: return "Unknown"
        }
    }

    private func formatThreshold(_ minutes: Int) -> String {
        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        if hours > 0 && remainingMinutes == 0 {
            return "\(hours) hour\(hours > 1 ? "s" : "")"
        } else if hours > 0 {
            return "\(hours)h \(remainingMinutes)m"
        } else {
            return "\(minutes) minute\(minutes > 1 ? "s" : "")"
        }
    }
}

struct ExportSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var dataService = DataService.shared
    @State private var exportedData: Data?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("Export Visit Data")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Your visit history will be exported as a JSON file.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)

                Button {
                    exportedData = dataService.exportData()
                } label: {
                    Label("Export Data", systemImage: "arrow.down.doc")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                if exportedData != nil {
                    Text("Data exported successfully!")
                        .foregroundStyle(.green)
                        .font(.caption)
                }
            }
            .padding()
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
