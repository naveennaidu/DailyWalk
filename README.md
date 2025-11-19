# DailyWalk - iOS Health & Fitness App

A beautiful iOS app that tracks your daily walking activity with a GitHub-style contribution grid visualization.

## Features

- **HealthKit Integration**: Seamlessly reads your step count data from Apple Health
- **GitHub-Style Visualization**: View your walking activity in a beautiful grid layout showing the last 90 days
- **Color-Coded Activity**: Step counts are visualized with color intensity:
  - 🟢 Dark Green: 10,000+ steps
  - 🟢 Medium Green: 7,500-10,000 steps
  - 🟢 Light Green: 5,000-7,500 steps
  - 🟢 Very Light Green: 2,500-5,000 steps
  - 🟢 Pale Green: 1-2,500 steps
  - ⚪ Gray: 0 steps
- **Statistics Dashboard**: Track your:
  - Total steps
  - Daily average
  - Best day
  - Active days count
- **Onboarding Flow**: First-time users are prompted to connect their HealthKit data
- **Persistent State**: Once authorized, you go straight to the home screen

## Architecture

### Core Components

1. **DailyWalkApp.swift**: Main app entry point with conditional navigation
2. **AppState.swift**: Manages onboarding completion state
3. **HealthKitManager.swift**: Handles HealthKit authorization and data fetching
4. **OnboardingView.swift**: Beautiful gradient onboarding screen with connect button
5. **HomeView.swift**: Main dashboard with contribution grid and statistics
6. **ContentView.swift**: Original placeholder (not used in current flow)

### Key Technologies

- **SwiftUI**: Modern declarative UI framework
- **HealthKit**: Access to user's health and fitness data
- **Combine**: Reactive state management
- **UserDefaults**: Persistent onboarding state

## Setup Requirements

### HealthKit Entitlements

The app includes `DailyWalk.entitlements` with HealthKit capabilities enabled.

### Privacy Permissions

The app declares these usage descriptions in the Info.plist:
- `NSHealthShareUsageDescription`: Explains why the app needs to read step data
- `NSHealthUpdateUsageDescription`: Clarifies the app is read-only

## How to Run

1. Open `DailyWalk.xcodeproj` in Xcode
2. Select a simulator or physical iOS device
3. Build and run (⌘+R)
4. On first launch, tap "Connect My Health Kit Data"
5. Authorize step count access in the HealthKit permission dialog
6. View your walking activity on the home screen

## Design Highlights

- **Green Theme**: Uses a calming green color palette (#4CAF50 and shades)
- **Modern UI**: Rounded corners, subtle shadows, and smooth animations
- **Responsive Grid**: 7x13 grid showing 90 days of activity
- **Interactive**: Tap any day to see detailed step count
- **Clean Typography**: System font with appropriate weights and sizes

## Data Privacy

- The app ONLY reads step count data
- No data is stored or transmitted outside the device
- All data remains in Apple's HealthKit ecosystem
- Users can revoke access anytime in Settings → Privacy & Security → Health

## Future Enhancements

Potential features for future versions:
- Weekly/monthly goal setting
- Streak tracking
- Achievements and badges
- Export data functionality
- Widget support
- Apple Watch companion app

---

Built with ❤️ using SwiftUI and HealthKit
