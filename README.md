# NetSpeedMonitor

A lightweight, real-time network speed monitor for macOS that displays download and upload speeds in the menu bar.

## Features

- **Real-time Monitoring**: Live network speed tracking with customizable update intervals
- **Menu Bar Integration**: Clean, unobtrusive display in the macOS menu bar
- **Customizable Display**: 
  - Toggle upload speed visibility
  - Compact and normal display modes
  - Adjustable update intervals (1s, 2s, 5s)
- **Statistics Tracking**:
  - Current download/upload speeds
  - Peak speeds for the session
  - Total data transferred in session
- **Performance Optimized**: Low CPU usage with efficient network monitoring
- **Privacy Focused**: All monitoring happens locally, no data collection

## Installation

1. Build the project in Xcode
2. Copy the built app to `/Applications/`
3. Run the app - it will appear in your menu bar

### Auto-start (Optional)

To automatically start NetSpeedMonitor at login:

1. Copy `com.kamalayman.netspeedmonitor.plist` to `~/Library/LaunchAgents/`
2. Run: `launchctl load ~/Library/LaunchAgents/com.kamalayman.netspeedmonitor.plist`

## Usage

- The app runs as a menu bar utility (no dock icon)
- Click the menu bar icon to access preferences and statistics
- Speeds are displayed as: `⬇ [download] ⬆ [upload]`
- Right-click or click the icon to open the context menu

### Menu Options

- **Current Speed**: Real-time download and upload speeds
- **Peak Speed**: Highest speeds recorded in the current session  
- **Session Stats**: Total data transferred since app started
- **Preferences**: Customize update interval, display options
- **Reset Statistics**: Clear peak speeds and session totals
- **About**: App information and version

## System Requirements

- macOS 12.0 or later
- Network interface access (automatically granted)

## Technical Details

### Architecture
- **AppDelegate**: Main application controller and menu bar management
- **SpeedMonitor**: Core network monitoring engine using BSD sockets
- **SwiftUI ContentView**: Optional window interface (mostly for development)

### Network Monitoring
- Uses `getifaddrs()` system call for low-level network interface statistics
- Monitors all active network interfaces (en*, wl*, Wi-Fi*, awdl*)
- Calculates speeds by comparing byte counters over time intervals
- Handles interface changes and network connectivity gracefully

### Permissions
The app requires network monitoring permissions which are handled through:
- App Sandbox entitlements for network device access
- No additional user permissions required

## Privacy & Security

- **No Data Collection**: All monitoring happens locally
- **Sandboxed**: Runs in macOS App Sandbox for security
- **Network Only**: Only accesses network interface statistics
- **No Internet Access**: Does not require or use internet connectivity

## Building from Source

### Prerequisites
- Xcode 15.0 or later
- macOS 12.0 or later SDK

### Build Steps
1. Clone the repository
2. Open `NetSpeedMonitor.xcodeproj` in Xcode
3. Select your development team in project settings
4. Build and run (⌘R)

### Project Structure
```
NetSpeedMonitor/
├── NetSpeedMonitor/
│   ├── NetSpeedMonitorApp.swift    # Main app logic
│   ├── ContentView.swift           # SwiftUI interface
│   ├── Info.plist                  # App configuration
│   ├── NetSpeedMonitor.entitlements # Security permissions
│   └── Assets.xcassets/            # App icons and assets
├── NetSpeedMonitorTests/           # Unit tests
├── NetSpeedMonitorUITests/         # UI tests
└── com.kamalayman.netspeedmonitor.plist # Launch agent
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source. See LICENSE file for details.

## Author

Created with ❤️ by Kamal Ayman

---

*NetSpeedMonitor - Simple, Fast, Private Network Monitoring for macOS*
