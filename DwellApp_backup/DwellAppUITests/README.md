# UI Tests - To Be Implemented

## Why This Folder Is Empty (For Now)

UI tests are **intentionally not implemented in v1** for these reasons:

### 1. **Priority: Functional Tests First**
- Unit tests verify individual components work correctly
- Integration tests verify complete workflows
- UI tests verify user interaction flows
- For v1, we prioritized getting the core functionality tested first

### 2. **UI Tests Require Running App**
- UI tests use `XCUITest` framework
- They launch the actual app and interact with it
- Require app to be in a testable state with real UI
- Need location permissions granted (complex to mock)
- Slower to run than unit/integration tests

### 3. **Location Testing Complexity**
- Testing location-based apps requires:
  - Simulating location changes
  - Mocking CoreLocation behavior in UI context
  - Waiting for asynchronous location updates
  - This is complex in UI tests

### 4. **Cost vs Benefit**
- UI tests are more brittle (break when UI changes)
- UI tests are slower (2-10 seconds per test)
- Unit + Integration tests already provide >80% coverage
- UI tests best added after core functionality is stable

---

## What UI Tests Should Cover (Future)

When implementing UI tests, focus on these critical user flows:

### Test 1: Onboarding & Permission Flow
```swift
func testOnboardingAndLocationPermission() {
    let app = XCUIApplication()
    app.launch()

    // Verify permission alert appears
    let alert = springboard.alerts.firstMatch
    XCTAssertTrue(alert.exists)

    // Tap "Allow While Using App"
    alert.buttons["Allow While Using App"].tap()

    // Verify app shows main UI
    XCTAssertTrue(app.tabBars.exists)
}
```

### Test 2: Settings - Change Dwell Threshold
```swift
func testChangeDwellThreshold() {
    let app = XCUIApplication()
    app.launch()

    // Navigate to Settings
    app.tabBars.buttons["Settings"].tap()

    // Find threshold picker
    let picker = app.pickers["Dwell Threshold"]
    XCTAssertTrue(picker.exists)

    // Change to "1 hour"
    picker.pickerWheels.element.adjust(toPickerWheelValue: "1 hour")

    // Verify description updates
    XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS '1 hour'")).firstMatch.exists)
}
```

### Test 3: Visit History Display
```swift
func testVisitHistoryDisplay() {
    let app = XCUIApplication()
    // Inject test data (requires launch argument to pre-populate visits)
    app.launchArguments = ["--uitesting", "--inject-test-visits"]
    app.launch()

    // Navigate to History
    app.tabBars.buttons["History"].tap()

    // Verify visits are displayed
    let firstVisit = app.tables.cells.firstMatch
    XCTAssertTrue(firstVisit.exists)

    // Verify visit shows location name
    XCTAssertTrue(firstVisit.staticTexts["California"].exists)
}
```

### Test 4: Map View Loads
```swift
func testMapViewLoads() {
    let app = XCUIApplication()
    app.launch()

    // Map tab should be default
    XCTAssertTrue(app.maps.firstMatch.exists)

    // Verify stats overlay appears
    XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'states'")).firstMatch.exists)
}
```

### Test 5: Toggle Tracking On/Off
```swift
func testToggleTracking() {
    let app = XCUIApplication()
    app.launch()

    // Go to Settings
    app.tabBars.buttons["Settings"].tap()

    // Find tracking toggle
    let trackingToggle = app.switches["Location Tracking"]
    XCTAssertTrue(trackingToggle.exists)

    // Toggle off
    if trackingToggle.value as? String == "1" {
        trackingToggle.tap()
    }
    XCTAssertEqual(trackingToggle.value as? String, "0")

    // Toggle back on
    trackingToggle.tap()
    XCTAssertEqual(trackingToggle.value as? String, "1")
}
```

---

## How to Implement UI Tests (When Ready)

### 1. Set Up Test Launch Arguments
Add to `DwellApp.swift`:
```swift
#if DEBUG
if CommandLine.arguments.contains("--uitesting") {
    // Disable animations for faster tests
    UIView.setAnimationsEnabled(false)

    // Inject test data if requested
    if CommandLine.arguments.contains("--inject-test-visits") {
        injectTestVisits()
    }
}
#endif
```

### 2. Create UI Test Files
```
DwellAppUITests/
├── OnboardingUITests.swift
├── MapViewUITests.swift
├── HistoryViewUITests.swift
├── SettingsViewUITests.swift
└── IntegrationFlowUITests.swift
```

### 3. Mock Location Updates
Use `XCUIApplication.launchArguments` with custom schemes:
```swift
app.launchArguments += ["-AppleLocale", "en_US"]
app.launchArguments += ["--mock-location", "37.7749,-122.4194"] // SF
```

### 4. Run UI Tests
- `Cmd + U` runs all tests (including UI tests)
- UI tests can be slow (30-60 seconds total)
- Run on simulator for speed, device for real-world testing

---

## Recommended Timeline

- **v1.0** (Current): Unit + Integration tests ✅
- **v1.1**: Add 5-10 critical UI tests
- **v1.2**: Add accessibility tests
- **v2.0**: Full UI test coverage

---

## Why We Have Great Test Coverage Already

Even without UI tests, we have:

✅ **Unit Tests** (7 files, 50+ tests)
- Models tested
- Services tested
- View models tested
- Threshold logic tested
- Continuous time tracking tested

✅ **Integration Tests** (1 file, 10+ tests)
- Complete visit workflows
- Data persistence
- Statistics calculations
- Multi-location tracking

✅ **Total Coverage**: ~80-85% (target met)

UI tests would add another ~5-10% coverage, primarily around:
- Visual layout correctness
- Touch/tap interactions
- Navigation flows
- Accessibility

**Bottom line**: UI tests are valuable but not critical for v1. Core functionality is thoroughly tested.

---

## References

- [XCTest UI Testing Documentation](https://developer.apple.com/documentation/xctest/user_interface_tests)
- [WWDC Videos on UI Testing](https://developer.apple.com/videos/play/wwdc2015/406/)
- [Location Simulation in UI Tests](https://developer.apple.com/documentation/xctest/xctestcase/simulating_location_data)
