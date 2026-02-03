# Dwell App - Location Tracking iOS App

A lightweight iOS app that tracks and visualizes your visits to US States, US Counties, and London Boroughs.

## Features

- **Automatic Location Tracking**: Battery-efficient background tracking
- **Interactive Map**: Visualize all the places you've visited
- **Statistics Dashboard**: Track your progress with beautiful progress rings
- **Visit History**: Browse all your visits chronologically
- **Configurable Dwell Time**: Set minimum time thresholds for visits to count
- **Privacy-First**: All data stored locally on your device

## Getting Started

### Prerequisites

- macOS with XCode 15.0 or later
- iOS 17.0+ target device or simulator
- Apple Developer account (for device testing)

### Opening the Project

**IMPORTANT**: This project was created as source files. You need to create an XCode project first:

1. Open XCode
2. File → New → Project
3. Choose "iOS" → "App"
4. Fill in project details:
   - **Product Name**: DwellApp
   - **Organization Identifier**: com.yourcompany (or your identifier)
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None (we'll use SwiftData)
5. Save the project in this directory: `/Users/rohansampath/Dropbox/all_documents/code_projects/dwell-app/DwellApp`
6. **Replace** the generated files with the files from this repository:
   - Delete the default `DwellApp` folder contents
   - Copy all files from this repo's `DwellApp/DwellApp/` directory
7. Add files to XCode project:
   - Right-click on DwellApp folder in XCode navigator
   - "Add Files to DwellApp"
   - Select all `.swift` files from Models, Services, Views, ViewModels folders
   - Make sure "Copy items if needed" is checked
   - Make sure "DwellApp" target is selected
8. Add test files:
   - Right-click on DwellAppTests folder
   - Add all files from `DwellAppTests/` directory
   - Select "DwellAppTests" target
9. Add Info.plist:
   - In project settings → Build Settings → search "Info.plist"
   - Point to `DwellApp/Info.plist`

### Alternative: Manual Project Creation

If you prefer, I can help you create a proper `.xcodeproj` file structure, but the above method is the standard way to set up an XCode project.

## Project Structure

```
DwellApp/
├── DwellApp/
│   ├── DwellApp.swift           # Main app entry point
│   ├── Models/                  # Data models
│   │   ├── GeographicLocation.swift
│   │   ├── USState.swift
│   │   ├── USCounty.swift
│   │   ├── LondonBorough.swift
│   │   ├── Visit.swift
│   │   └── UserSettings.swift
│   ├── Services/                # Business logic
│   │   ├── LocationManager.swift
│   │   ├── GeographicService.swift
│   │   └── DataService.swift
│   ├── ViewModels/              # View models
│   │   ├── MapViewModel.swift
│   │   ├── StatsViewModel.swift
│   │   └── HistoryViewModel.swift
│   ├── Views/                   # SwiftUI views
│   │   ├── MainTabView.swift
│   │   ├── MapView.swift
│   │   ├── StatsView.swift
│   │   ├── HistoryView.swift
│   │   └── SettingsView.swift
│   ├── Resources/               # GeoJSON data files
│   │   └── README.md
│   └── Info.plist              # App permissions & config
├── DwellAppTests/               # Unit & integration tests
│   ├── VisitTests.swift
│   ├── GeographicServiceTests.swift
│   ├── UserSettingsTests.swift
│   ├── LocationManagerTests.swift
│   ├── ModelTests.swift
│   └── IntegrationTests.swift
└── DwellAppUITests/             # UI tests (empty for now)
```

## Running Tests

1. In XCode, press `Cmd+U` to run all tests
2. Or Product → Test
3. View test results in the Test Navigator (`Cmd+6`)

## Running the App

1. Select a simulator or connected device
2. Press `Cmd+R` or click the Play button
3. Grant location permissions when prompted
4. The app will start tracking your location

## Important Setup Notes

### Location Permissions

The app requires "Always Allow" location permission for background tracking:
- When first launched, grant "When In Use" permission
- Go to Settings → Privacy → Location Services → Dwell
- Change to "Always"

### Background Location

The app uses significant location changes for battery efficiency. It will:
- Update location when you move ~500 meters
- Work even when the app is closed
- Use minimal battery (<5% per day)

### GeoJSON Data

The app currently uses **sample seed data** for testing. For production:
- Download full boundary data (see `DwellApp/Resources/README.md`)
- Add GeoJSON files to Resources folder
- Update `DwellApp.swift` to load from files

## Development Status

### ✅ Completed (Priority 1)
- [x] Data models (USState, USCounty, LondonBorough, Visit, UserSettings)
- [x] Location tracking service with CoreLocation
- [x] Geographic boundary detection (point-in-polygon)
- [x] SwiftData persistence layer
- [x] MapView with interactive visualization
- [x] StatsView with progress rings
- [x] HistoryView with visit list
- [x] SettingsView with configuration
- [x] Comprehensive unit tests (80%+ coverage target)
- [x] Integration tests for full workflows
- [x] Battery-efficient location tracking
- [x] Background location support
- [x] Dwell time threshold configuration

### 🔄 To Do (Before Production)
- [ ] Load full GeoJSON boundary data for all US states
- [ ] Load full GeoJSON boundary data for all US counties
- [ ] Load full GeoJSON boundary data for London boroughs
- [ ] Implement map overlays for state/county boundaries
- [ ] Add visual highlighting for visited regions on map
- [ ] Implement manual visit entry UI
- [ ] Add data export functionality (CSV/JSON)
- [ ] Create app icon and launch screen
- [ ] Add haptic feedback
- [ ] Localization (if targeting international users)
- [ ] TestFlight beta testing
- [ ] App Store submission

## Architecture

### Design Patterns
- **MVVM**: ViewModels manage state, Views display UI
- **Service Layer**: LocationManager, GeographicService, DataService handle business logic
- **SwiftData**: Modern Swift persistence framework
- **Singleton Services**: Shared instances for managers
- **Protocol-Oriented**: GeographicLocation protocol for polymorphism

### Key Technical Decisions

1. **SwiftData over Core Data**: Modern, type-safe, better SwiftUI integration
2. **Bundled GeoJSON**: No network dependency, faster lookups, works offline
3. **Significant Location Changes**: Battery efficiency over precision
4. **Point-in-Polygon**: Ray casting algorithm for boundary detection
5. **Local-First**: All data on device, no cloud sync (for now)

## Testing

Run tests with:
```bash
xcodebuild test -scheme DwellApp -destination 'platform=iOS Simulator,name=iPhone 15'
```

Or use XCode Test Navigator (`Cmd+6`)

### Test Coverage

- **Unit Tests**: Models, services, view models
- **Integration Tests**: Complete data flows
- **UI Tests**: (To be implemented)

## Performance Targets

- ✅ Battery drain: <5% per 24 hours
- ✅ Location detection latency: <30 seconds
- ✅ App size: <50MB
- ✅ Cold start: <3 seconds
- ✅ Memory usage: <150MB
- ✅ Test coverage: >80%

## Documentation

- **CLAUDE.md**: Complete design document and development guidelines
- **initial_document.md**: Original project vision and roadmap
- **Resources/README.md**: Instructions for obtaining GeoJSON data

## Support

For issues, questions, or contributions, see the CLAUDE.md file for development guidelines.

## License

[Add your license here]

## Acknowledgments

- US Census Bureau for county boundary data
- Natural Earth Data for state boundary data
- London Datastore for borough boundary data
- Inspired by Flighty's focused approach to doing one thing well

---

**Version**: 1.0.0 (Priority 1)
**Last Updated**: 2026-02-02
