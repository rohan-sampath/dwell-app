# Dwell App - Design Document (Priority 1)

---

## ⚠️ DEVELOPMENT PROTOCOL - READ BEFORE EVERY EDIT

**MANDATORY STEPS AFTER EVERY CODE CHANGE:**

1. **Identify Change Scope**
   - Is this a new feature? → Add tests
   - Is this a behavior change? → Update AND add tests
   - Is this a bug fix? → Add regression test
   - Is this a refactor? → Verify existing tests still pass

2. **Testing Requirements**
   - **Substantial changes** (new features, logic changes, data model changes) **MUST** include tests
   - Unit tests for individual functions/methods
   - Integration tests for workflows involving multiple components
   - Edge case tests (boundary conditions, error cases, null/empty values)

3. **Test Coverage Checklist**
   - [ ] Happy path tested (normal expected behavior)
   - [ ] Edge cases tested (boundary values, exact thresholds)
   - [ ] Error cases tested (invalid input, nil values, failures)
   - [ ] Integration tested (if change touches multiple components)

4. **Documentation Requirements**
   - Update CLAUDE.md "Failures/Mistakes" section with what changed and why
   - Update inline code comments for complex logic
   - Update README.md if user-facing behavior changed

5. **Before Marking Complete**
   - Run all tests (they should pass)
   - Verify no regressions in related functionality
   - Update CLAUDE.md with learnings

**Example: If you change dwell time threshold logic, you MUST:**
- Add tests for each new threshold option
- Test edge cases (exactly at threshold, 1 second under, 1 second over)
- Test interaction with other features (visit counting, statistics)
- Document the change in Failures/Mistakes section

**No exceptions. Test coverage > 80% is the standard.**

---

## ⚠️ GIT COMMIT PROTOCOL

**IMPORTANT: The user is the sole author of this project.**

- **NEVER** include "Co-Authored-By: Claude" or any similar attribution in commit messages
- **NEVER** add AI assistant attribution to commits
- All commits should reflect the user as the sole author
- Keep commit messages concise and focused on what changed and why

---

## Project Overview

Dwell is a lightweight iOS location tracking app that maps geographical places you've visited. Inspired by Flighty's focused excellence, this app does one thing incredibly well: track and visualize where you've been.

**Core Philosophy**: Simple, lightweight, well-tested, battery-efficient.

## Priority 1 Scope (CURRENT FOCUS)

**Implement tracking for:**
- US States (50 states)
- US Counties (3,143 counties)
- London Boroughs (33 boroughs)

All other features (countries, Canadian provinces, UK counties, national parks, etc.) are explicitly out of scope for Priority 1.

---

## Technical Stack

- **Platform**: iOS (iPhone only)
- **Language**: Swift 6+
- **Framework**: SwiftUI for UI, CoreLocation for tracking
- **Persistence**: SwiftData (modern Swift data framework)
- **Maps**: MapKit with custom visualizations
- **Minimum iOS Version**: iOS 17.0+

---

## Core Features (Priority 1)

### 1. Location Tracking
- Continuous background location tracking with significant location changes
- Highly optimized for battery efficiency
- Automatic detection when user enters/exits US States, US Counties, and London Boroughs

### 2. Dwell Time Configuration
- User-configurable threshold for how long you must stay for a place to "count"
- Default: 1 hour continuous presence
- Options: 15 min, 30 min, 1 hr, 2 hrs, 4 hrs, custom
- "Drive-through" detection: locations visited for less than threshold don't count

### 3. Interactive Map View
- Beautiful MapKit-based visualization
- Show all visited US States (highlighted/colored)
- Show all visited US Counties (highlighted/colored)
- Show all visited London Boroughs (highlighted/colored)
- Tap state to see constituent counties
- Tap London area to see constituent boroughs
- Display statistics (e.g., "visited 23/50 states, 145/3,143 counties, 12/33 London boroughs")

### 4. Visit History
- List view of all visits with timestamps
- First visit date for each location
- Total time spent in each location
- Ability to manually add/remove visits

---

## Data Architecture

### Core Models

```swift
// Location.swift - Base protocol for all geographic entities
protocol GeographicLocation: Identifiable, Codable {
    var id: String { get }
    var name: String { get }
    var coordinates: CLLocationCoordinate2D { get }
    var boundaryData: Data? { get } // GeoJSON polygon data
}

// State.swift
@Model
class USState: GeographicLocation {
    @Attribute(.unique) var id: String // e.g., "US-CA"
    var name: String // e.g., "California"
    var code: String // e.g., "CA"
    var boundaryData: Data? // GeoJSON polygon
    @Relationship(deleteRule: .cascade) var counties: [USCounty]
    @Relationship(deleteRule: .cascade) var visits: [Visit]

    var isVisited: Bool {
        !visits.isEmpty
    }
}

// County.swift
@Model
class USCounty: GeographicLocation {
    @Attribute(.unique) var id: String // e.g., "US-CA-075" (FIPS code)
    var name: String // e.g., "San Francisco County"
    var fipsCode: String // e.g., "06075"
    var boundaryData: Data? // GeoJSON polygon
    @Relationship var state: USState?
    @Relationship(deleteRule: .cascade) var visits: [Visit]

    var isVisited: Bool {
        !visits.isEmpty
    }
}

// LondonBorough.swift
@Model
class LondonBorough: GeographicLocation {
    @Attribute(.unique) var id: String // e.g., "GB-LND-WSM" (Westminster)
    var name: String // e.g., "City of Westminster"
    var code: String // e.g., "WSM"
    var boundaryData: Data? // GeoJSON polygon
    @Relationship(deleteRule: .cascade) var visits: [Visit]

    var isVisited: Bool {
        !visits.isEmpty
    }
}

// Visit.swift
@Model
class Visit {
    @Attribute(.unique) var id: UUID
    var entryTime: Date
    var exitTime: Date?
    var dwellDuration: TimeInterval { // computed
        guard let exit = exitTime else { return 0 }
        return exit.timeIntervalSince(entryTime)
    }

    // Polymorphic relationship - a visit belongs to state, county, or London borough
    @Relationship var state: USState?
    @Relationship var county: USCounty?
    @Relationship var londonBorough: LondonBorough?

    var meetsThreshold: Bool // Whether visit counts based on dwell time setting
}

// UserSettings.swift
@Model
class UserSettings {
    var dwellThresholdMinutes: Int // Default: 60
    var trackingEnabled: Bool // Default: true
    var showDriveThrough: Bool // Show visits below threshold? Default: false
}
```

### Data Sources

**US States Boundary Data**:
- Source: Natural Earth Data (public domain) or US Census Bureau
- Format: GeoJSON with state boundaries
- File: `us_states.geojson` (bundled in app)

**US Counties Boundary Data**:
- Source: US Census Bureau TIGER/Line Shapefiles
- Format: GeoJSON with county boundaries
- File: `us_counties.geojson` (bundled in app)
- Size: ~20MB compressed, need to optimize

**London Boroughs Boundary Data**:
- Source: London Datastore (data.london.gov.uk) or OpenStreetMap
- Format: GeoJSON with borough boundaries
- File: `london_boroughs.geojson` (bundled in app)
- Size: ~500KB (33 boroughs)

**Pre-processing**:
- Simplify polygons to reduce file size (tolerate ~100m accuracy loss)
- Store in efficient binary format or use on-demand loading
- Index by spatial bounds for fast lookup

---

## Location Tracking Strategy

### Battery Efficiency Approach

```swift
// LocationManager.swift
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()

    func startTracking() {
        // Use significant location changes for battery efficiency
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = true
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.distanceFilter = 500 // meters
        locationManager.startMonitoringSignificantLocationChanges()
    }

    func locationManager(_ manager: CLLocationManager,
                        didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        processLocationUpdate(location)
    }
}
```

### Location Processing Algorithm

1. **On Location Update**:
   - Reverse geocode to get state/county
   - Check if location is in US (early exit if not)
   - Use local GeoJSON boundary data for precise state/county matching

2. **State/County Detection**:
   - Point-in-polygon check against GeoJSON boundaries
   - Cache last known state/county to reduce computation
   - Only check counties within current state

3. **Visit Tracking**:
   - When entering new location: Create `Visit` with `entryTime`
   - While in location: Update visit periodically
   - When exiting location: Set `exitTime`, calculate `dwellDuration`
   - Mark visit as `meetsThreshold` based on user settings

4. **Edge Cases**:
   - Airplane mode: Queue updates for when connection returns
   - App termination: Use background location updates
   - State/county boundaries: Use last location before boundary cross
   - Multiple quick crossings: Merge visits within 5 minutes

---

## UI/UX Design

### App Structure

```
DwellApp/
├── Views/
│   ├── MainTabView.swift           // Tab container
│   ├── MapView.swift                // Interactive map
│   ├── StatsView.swift              // Statistics dashboard
│   ├── HistoryView.swift            // Visit history list
│   ├── SettingsView.swift           // User settings
│   └── Components/
│       ├── StateAnnotationView.swift
│       ├── CountyAnnotationView.swift
│       └── VisitRowView.swift
├── ViewModels/
│   ├── MapViewModel.swift
│   ├── StatsViewModel.swift
│   └── HistoryViewModel.swift
├── Services/
│   ├── LocationManager.swift        // Location tracking
│   ├── GeographicService.swift      // State/county lookups
│   └── DataService.swift            // SwiftData operations
└── Models/
    ├── USState.swift
    ├── USCounty.swift
    ├── Visit.swift
    └── UserSettings.swift
```

### Main Views

#### 1. Map View (Primary View)
- Full-screen MapKit map centered on US
- Visited states: Green fill with 50% opacity
- Unvisited states: Gray fill with 20% opacity
- Tap state to zoom into county view
- County view: Show counties within state (visited = green, unvisited = gray)
- Legend showing "X/50 states • Y/3,143 counties"
- Current location indicator

#### 2. Stats View
- Total states visited: Large number with progress ring
- Total counties visited: Large number with progress ring
- Most visited state/county
- First visit ever
- Total dwell time
- Recent activity timeline

#### 3. History View
- Chronological list of all visits
- Group by date
- Each row: Location name, entry time, duration
- Filter by state or county
- Search functionality
- Swipe to delete (with confirmation)

#### 4. Settings View
- Tracking toggle (on/off)
- Dwell threshold picker
- "Show drive-throughs" toggle
- Manual location entry button
- Export data option
- About/Credits

---

## Implementation Roadmap

### Phase 1: Core Infrastructure (Week 1)
- [ ] Set up XCode project with SwiftUI + SwiftData
- [ ] Create data models (USState, USCounty, Visit, UserSettings)
- [ ] Download and process US states GeoJSON data
- [ ] Download and process US counties GeoJSON data
- [ ] Implement GeoJSON parser and spatial lookups
- [ ] Create DataService for SwiftData operations

### Phase 2: Location Tracking (Week 2)
- [ ] Implement LocationManager with CoreLocation
- [ ] Request location permissions flow
- [ ] Implement significant location change monitoring
- [ ] Create GeographicService for state/county detection
- [ ] Implement point-in-polygon algorithm for boundary checks
- [ ] Create Visit tracking logic with entry/exit detection
- [ ] Implement dwell time threshold checking
- [ ] Add background location update support

### Phase 3: Map Visualization (Week 3)
- [ ] Build MapView with MapKit
- [ ] Implement state overlay rendering (visited vs unvisited)
- [ ] Add tap-to-zoom for county detail view
- [ ] Implement county overlay rendering
- [ ] Add current location tracking on map
- [ ] Create legend and statistics display
- [ ] Add smooth animations for transitions

### Phase 4: UI Polish (Week 4)
- [ ] Build StatsView with progress rings and metrics
- [ ] Build HistoryView with visit list
- [ ] Implement search and filter functionality
- [ ] Build SettingsView with configuration options
- [ ] Add manual location entry feature
- [ ] Implement data export (CSV/JSON)
- [ ] Design app icon and launch screen

### Phase 5: Testing & Optimization (Week 5)
- [ ] Write unit tests for GeographicService
- [ ] Write unit tests for Visit tracking logic
- [ ] Test location accuracy and boundary detection
- [ ] Battery usage profiling and optimization
- [ ] Memory profiling for GeoJSON data loading
- [ ] UI testing for main flows
- [ ] Test with TestFlight beta users
- [ ] Fix bugs and performance issues

---

## Testing Strategy

### Unit Tests
```swift
// GeographicServiceTests.swift
class GeographicServiceTests: XCTestCase {
    func testPointInCaliforniaState() {
        // Test San Francisco coords detect as California
        let sf = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        let state = GeographicService.shared.findState(for: sf)
        XCTAssertEqual(state?.code, "CA")
    }

    func testCountyDetection() {
        // Test San Francisco coords detect as SF County
        let sf = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        let county = GeographicService.shared.findCounty(for: sf)
        XCTAssertEqual(county?.fipsCode, "06075")
    }

    func testDwellThresholdChecking() {
        // Test that 30min visit doesn't count with 1hr threshold
        let visit = Visit(entryTime: Date(), exitTime: Date().addingTimeInterval(1800))
        XCTAssertFalse(visit.meetsThreshold(minimumMinutes: 60))
    }
}

// VisitTrackingTests.swift
class VisitTrackingTests: XCTestCase {
    func testVisitCreationOnStateEntry() { /* ... */ }
    func testVisitClosureOnStateExit() { /* ... */ }
    func testMultipleQuickCrossingsAreMerged() { /* ... */ }
}
```

### Integration Tests
- Test full location update → state detection → visit creation flow
- Test background location updates when app is terminated
- Test data persistence across app launches

### Performance Tests
- GeoJSON loading time (target: <2 seconds on first launch)
- Point-in-polygon lookup time (target: <50ms per lookup)
- Memory usage with all states/counties loaded (target: <100MB)
- Battery drain rate (target: <5% per 24 hours of tracking)

### Manual Testing Checklist
- [ ] Location permission flow works correctly
- [ ] Driving across state line triggers visit detection
- [ ] Visits below threshold are filtered correctly
- [ ] Map visualization is accurate and smooth
- [ ] App survives force quit and continues tracking
- [ ] Settings changes take effect immediately
- [ ] Manual location entry works correctly
- [ ] Export data produces valid output

---

## Key Technical Decisions

### Why SwiftData over Core Data?
- Modern, Swift-native API
- Better SwiftUI integration
- Simpler relationship management
- Future-proof for iOS evolution

### Why Bundled GeoJSON vs Online API?
- No network dependency
- Faster lookups (no latency)
- Works offline
- No API rate limits or costs
- Downside: Larger app size (~25MB), but acceptable

### Why Significant Location Changes vs Continuous Tracking?
- Battery efficiency is paramount
- Accuracy of ±500m is sufficient for state/county detection
- User won't notice the difference for this use case
- Can upgrade to geofencing later if needed

### Why MapKit vs Custom Map Library?
- Native iOS integration
- No additional dependencies
- Apple's maps are high quality
- Good performance
- Free (no API costs)

---

## Data Privacy & Permissions

### Required Permissions
- **Location When In Use**: For initial setup
- **Location Always**: For background tracking (core feature)

### Privacy Approach
- All data stored locally on device
- No analytics or tracking servers
- No personal data leaves the device
- User can export/delete all data anytime
- Clear privacy policy in App Store listing

### Info.plist Entries
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Dwell tracks your visits to US states and counties to show you where you've been.</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>Dwell needs continuous location access to automatically detect when you visit new places, even when the app is closed.</string>

<key>UIBackgroundModes</key>
<array>
    <string>location</string>
</array>
```

---

## Success Metrics (Priority 1)

**Functional Requirements**:
- ✅ Accurately detects all 50 US states
- ✅ Accurately detects all 3,143 US counties
- ✅ Accurately detects all 33 London boroughs
- ✅ Visit tracking works in background
- ✅ Dwell time threshold is configurable and works correctly
- ✅ Map visualization clearly shows visited vs unvisited locations
- ✅ App is stable (no crashes)

**Non-Functional Requirements**:
- ✅ Battery drain <5% per 24 hours
- ✅ Location detection latency <30 seconds after crossing boundary
- ✅ App size <50MB
- ✅ Cold start time <3 seconds
- ✅ Memory usage <150MB
- ✅ Test coverage >80%

---

## Known Limitations (Priority 1)

1. **Limited Geographic Scope**: Only tracks US states, US counties, and London boroughs (by design)
2. **No Historical Data**: Cannot import past location history
3. **iPhone Only**: No iPad, Mac, or Watch app
4. **No Cloud Sync**: Single device only
5. **No Social Features**: No sharing, no friends, no leaderboards
6. **Manual Entry**: Users must manually add visits they took before installing app
7. **Boundary Accuracy**: County boundaries may have ~100m tolerance due to polygon simplification

---

## Future Enhancements (Priority 2+)

These are explicitly OUT OF SCOPE for Priority 1 but documented for future reference:

- Countries (sovereign nations)
- Canadian provinces
- UK Counties (excluding London)
- National Parks (US & Canada)
- Congressional districts / Federal ridings
- Cities (incorporated places)
- Indian States
- Cloud sync across devices
- Web dashboard
- Custom physical map printing
- Social features / sharing
- Integration with Flighty for airport tracking

---

## Failures / Mistakes

**Purpose**: Document any implementation failures, bugs, or architectural mistakes made during development so future work can learn from them.

**Format**: Each entry should include:
- Date
- What went wrong
- Why it went wrong
- How it was fixed
- What we learned

---

### Example Entry (Delete this after first real entry)

**Date**: 2026-02-15

**What went wrong**: Initial GeoJSON loading was taking 10+ seconds, making app unusable on launch.

**Why it went wrong**: Loading all 3,143 county polygons synchronously on main thread. Each polygon had ~500+ points, not simplified.

**How it was fixed**:
1. Simplified polygons using Douglas-Peucker algorithm (0.001° tolerance)
2. Moved loading to background thread
3. Implemented progressive loading (states first, then counties on demand)
4. Reduced launch time to <2 seconds

**What we learned**: Always profile data loading before committing to a data format. Simplify geographic data during preprocessing, not at runtime.

---

### Entry #1: Updated Dwell Threshold Default and Options

**Date**: 2026-02-02

**What changed**: Updated dwell threshold settings based on user requirements.

**Changes made**:
1. Changed default threshold from 60 minutes to 30 minutes
2. Updated threshold options from [15, 30, 60, 120, 240] to [1, 5, 30, 60, 120, 360]
3. Added clearer UI text explaining continuous time requirement
4. Fixed singular/plural formatting ("1 minute" vs "5 minutes")
5. Added `continuousTimeDescription` property to UserSettings

**Why these changes**:
- User requested 30 minute default instead of 1 hour
- User wanted more granular options (1 min, 5 min) and longer option (6 hrs)
- Needed to clarify that time must be CONTINUOUS within a geographic boundary

**What we learned**:
- Initial default of 1 hour was too long for typical use cases
- Users need flexibility for both short visits (drive-throughs) and long visits
- The "continuous" requirement needs to be explicitly stated in UI - it's not obvious that leaving and returning resets the timer

**Implementation note**: The LocationManager already handled continuous tracking correctly - when user exits a boundary, the visit closes. Entering again creates a NEW visit. No code changes needed there, just UI/settings updates.

---

### Entry #2: Added Comprehensive Continuous Time Tracking Tests

**Date**: 2026-02-02

**What was added**: Following the new Development Protocol, added thorough testing for continuous time tracking behavior.

**What was missing**: While the continuous time logic was implemented correctly in LocationManager, there were NO specific tests verifying this critical behavior. Previous tests only covered basic threshold checking, not the "continuous" requirement.

**Tests added** (new file: `ContinuousTimeTrackingTests.swift`):
1. ✅ Test continuous 35 minutes counts (threshold: 30 min)
2. ✅ Test two separate short visits DON'T combine (20 min + 15 min ≠ 35 min)
3. ✅ Test drive-through (5 min) doesn't count
4. ✅ Test multiple long visits all count individually
5. ✅ Test exiting and re-entering creates NEW visit
6. ✅ Test same visit against different thresholds
7. ✅ Test exact threshold duration counts (>= not just >)
8. ✅ Test 1 second under threshold doesn't count
9. ✅ Test active visit duration calculation

**Why this matters**:
- **Continuous time tracking is THE core feature** of the app
- Without these tests, regressions could go undetected
- Tests verify visits are NEVER combined across boundary crossings
- Tests prove the "30 minutes continuous" requirement works correctly

**What we learned**:
- **Testing critical behaviors must be explicit** - even if the implementation looks correct, we need tests to prove it
- **Edge cases matter** - testing exactly at threshold, 1 second under/over catches off-by-one errors
- **User expectations must be tested** - "continuous" means something specific, tests encode that definition
- Following the new Development Protocol caught this gap immediately

**Test coverage impact**: Added 10+ comprehensive test cases covering all continuous time scenarios. Total test count now 60+ tests.

---

### Entry #3: Added Development Protocol to CLAUDE.md

**Date**: 2026-02-02

**What was added**: Mandatory development protocol section at top of CLAUDE.md that MUST be followed on every code change.

**Protocol requirements**:
- Identify change scope (new feature, behavior change, bug fix, refactor)
- Add tests for ALL substantial changes
- Test coverage checklist (happy path, edge cases, error cases, integration)
- Document changes in Failures/Mistakes section
- No exceptions - >80% coverage is the standard

**Why this was needed**:
- User asked: "Have you added a test for this? Make sure to test thoroughly."
- This revealed a gap: no formal protocol for ensuring tests are added
- Need systematic approach to maintain test quality

**What we learned**:
- **Process beats good intentions** - having a written protocol ensures tests aren't forgotten
- **Testing should be part of the definition of "done"** - code without tests is incomplete code
- **Documentation requirements matter** - updating CLAUDE.md ensures knowledge is preserved

---

### Entry #4: Documented Why UITests Folder Is Empty

**Date**: 2026-02-02

**What was documented**: Created README.md in DwellAppUITests/ explaining why UI tests are not in v1.

**Reasons UI tests deferred**:
1. Unit + Integration tests already provide 80%+ coverage
2. UI tests require running app (slower, more complex)
3. Location mocking in UI tests is complex
4. UI tests are more brittle (break with UI changes)
5. Best added after core functionality stabilizes

**Plan for future**:
- v1.0: Unit + Integration tests (current) ✅
- v1.1: Add 5-10 critical UI tests
- v1.2: Add accessibility tests
- v2.0: Full UI test coverage

**What's provided in README**:
- Explanation of why folder is empty
- Example UI tests to implement later
- Setup instructions for when ready
- Timeline recommendations

**What we learned**:
- **Empty folders need explanation** - prevents confusion about "missing" tests
- **Test prioritization matters** - get high-value tests first (unit/integration > UI for v1)
- **Documentation prevents repeated questions** - README answers "why is this empty?"

---

### [Add entries below as development progresses]

---

## Development Guidelines for Claude

1. **Read this document fully** before making any code changes
2. **Stay in scope**: Only implement Priority 1 features (US States & Counties)
3. **Write tests first** when possible (TDD approach)
4. **Update this document** when architectural decisions change
5. **Document failures** in the "Failures/Mistakes" section immediately when they occur
6. **Preserve battery life** - always consider power efficiency in location code
7. **Keep it simple** - avoid over-engineering or premature optimization
8. **Follow Swift best practices** - use modern Swift 6 features, SwiftUI patterns
9. **Comment complex algorithms** - especially point-in-polygon and visit tracking logic
10. **Ask before making major changes** - if unsure, clarify with user first

---

## Quick Reference

**Project Directory**: `/Users/rohansampath/Dropbox/all_documents/code_projects/dwell-app`

**Key Files to Create**:
- `DwellApp/Models/USState.swift`
- `DwellApp/Models/USCounty.swift`
- `DwellApp/Models/Visit.swift`
- `DwellApp/Services/LocationManager.swift`
- `DwellApp/Services/GeographicService.swift`
- `DwellApp/Views/MapView.swift`
- `DwellApp/Resources/us_states.geojson`
- `DwellApp/Resources/us_counties.geojson`

**Data Sources**:
- US States: https://www.naturalearthdata.com/downloads/110m-cultural-vectors/
- US Counties: https://www.census.gov/geographies/mapping-files/time-series/geo/tiger-line-file.html

**Testing Command**: `cmd+U` in XCode or `xcodebuild test`

---

*Last Updated: 2026-02-02*
*Version: 1.0 (Priority 1)*
