# Quick Start Guide

## Opening the Project in XCode

Since this project was generated as source files, follow these steps:

### Method 1: Create New XCode Project (Recommended)

1. **Open XCode**

2. **Create New Project**:
   - File → New → Project
   - Choose "iOS" → "App"
   - Click "Next"

3. **Project Settings**:
   - Product Name: `DwellApp`
   - Team: (Select your team)
   - Organization Identifier: `com.yourcompany` (or your own)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None** (leave unchecked)
   - Click "Next"

4. **Save Location**:
   - Navigate to: `/Users/rohansampath/Dropbox/all_documents/code_projects/dwell-app`
   - Click "Create"
   - ⚠️ This will create a subfolder - you'll need to merge files

5. **Add Source Files**:
   - In XCode Navigator, **delete** the auto-generated files (ContentView.swift, etc.)
   - Right-click on "DwellApp" folder → "Add Files to DwellApp"
   - Navigate to the existing `DwellApp/DwellApp` directory
   - Select all folders: `Models`, `Services`, `ViewModels`, `Views`
   - Check ✅ "Copy items if needed"
   - Check ✅ "Create groups"
   - Target: ✅ DwellApp
   - Click "Add"

6. **Add Main App File**:
   - Add `DwellApp.swift` to the project root
   - Make sure it's in target "DwellApp"

7. **Add Info.plist**:
   - Right-click DwellApp folder → "Add Files to DwellApp"
   - Add the `Info.plist` file
   - In Project Settings → Build Settings → search "Info.plist"
   - Set Info.plist File path to: `DwellApp/Info.plist`

8. **Add Test Files**:
   - Right-click "DwellAppTests" folder → "Add Files"
   - Add all `.swift` files from `DwellAppTests/` directory
   - Target: ✅ DwellAppTests

9. **Build the Project**:
   - Press `Cmd+B` to build
   - Fix any build errors (should compile successfully)

10. **Run the App**:
    - Select iPhone simulator (iPhone 15 recommended)
    - Press `Cmd+R` to run

---

## Method 2: Quick Command-Line Setup

If you're comfortable with command line:

```bash
cd /Users/rohansampath/Dropbox/all_documents/code_projects/dwell-app

# Create XCode project (you'll still need to open XCode for this)
# Then add files as described in Method 1
```

---

## After Opening in XCode

### 1. Grant Location Permissions

When the app first runs:
- Tap "Allow" when prompted for location access
- Later: Settings → DwellApp → Location → "Always"

### 2. Check Settings

- Open Settings tab in app
- Verify "Location Tracking" is ON
- Set "Dwell Threshold" to your preference (default: 1 hour)

### 3. Test with Sample Data

The app includes sample data:
- 5 sample US states (California, Nevada, New York, Texas, Florida)
- 3 sample US counties
- 3 sample London boroughs

### 4. Run Tests

- Press `Cmd+U` to run all tests
- Verify all tests pass (you should see green checkmarks)

---

## Troubleshooting

### "No such module SwiftData"
- Make sure you're targeting iOS 17.0+
- Check Deployment Target in Project Settings

### Location not updating
- Check permissions: Settings → Privacy → Location Services → Dwell → Always
- Check "Location Tracking" is enabled in app Settings
- Try moving to a new location (or simulate location in simulator)

### Build errors
- Make sure all files are added to the correct target
- Clean build folder: Product → Clean Build Folder (`Cmd+Shift+K`)
- Restart XCode

### Tests failing
- Make sure test files are in DwellAppTests target
- Clean and rebuild
- Check that SwiftData models are accessible to tests

---

## Next Steps

1. ✅ **Open in XCode** (follow steps above)
2. ✅ **Run tests** (`Cmd+U`) - should all pass
3. ✅ **Run app** (`Cmd+R`) - should launch on simulator
4. 📝 **Read CLAUDE.md** for full design documentation
5. 🗺️ **Add GeoJSON data** (see DwellApp/Resources/README.md) for production
6. 🧪 **Test on real device** for accurate location tracking

---

## File Structure Verification

Make sure your XCode project shows this structure:

```
DwellApp (project)
├── DwellApp (folder/group)
│   ├── DwellApp.swift ⭐ (main app file)
│   ├── Models
│   │   ├── GeographicLocation.swift
│   │   ├── USState.swift
│   │   ├── USCounty.swift
│   │   ├── LondonBorough.swift
│   │   ├── Visit.swift
│   │   └── UserSettings.swift
│   ├── Services
│   │   ├── LocationManager.swift
│   │   ├── GeographicService.swift
│   │   └── DataService.swift
│   ├── ViewModels
│   │   ├── MapViewModel.swift
│   │   ├── StatsViewModel.swift
│   │   └── HistoryViewModel.swift
│   ├── Views
│   │   ├── MainTabView.swift
│   │   ├── MapView.swift
│   │   ├── StatsView.swift
│   │   ├── HistoryView.swift
│   │   └── SettingsView.swift
│   ├── Resources
│   │   └── README.md
│   └── Info.plist
├── DwellAppTests
│   ├── VisitTests.swift
│   ├── GeographicServiceTests.swift
│   ├── UserSettingsTests.swift
│   ├── LocationManagerTests.swift
│   ├── ModelTests.swift
│   └── IntegrationTests.swift
└── DwellAppUITests (empty for now)
```

---

## Need Help?

- Check README.md for full documentation
- Check CLAUDE.md for design decisions and architecture
- All code is well-commented with inline documentation

---

**Ready to build?** Open XCode and follow Method 1 above! 🚀
