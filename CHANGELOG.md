# Changelog

All notable changes to NetSpeedMonitor will be documented in this file.

## [1.0.0] - 2025-08-20

### Added
- Initial release of NetSpeedMonitor
- Real-time network speed monitoring in menu bar
- Customizable update intervals (1s, 2s, 5s)
- Toggle upload speed display
- Compact and normal display modes
- Peak speed tracking for current session
- Session statistics (total downloaded/uploaded)
- Statistics reset functionality
- About dialog with app information
- Menu bar integration with comprehensive preferences
- App Sandbox support with proper entitlements
- Launch agent for auto-start capability
- Error handling for network connectivity issues
- Support for multiple network interfaces (en*, wl*, Wi-Fi*, awdl*)
- Low CPU usage optimization
- SwiftUI interface for potential future features

### Technical Details
- Built with Swift and AppKit for macOS 12.0+
- Uses BSD sockets (getifaddrs) for network interface monitoring
- Implements proper memory management and error handling
- Menu bar utility app (LSUIElement) - no dock icon
- Sandboxed with network device access entitlements

### Files Added
- `NetSpeedMonitorApp.swift` - Main application logic
- `ContentView.swift` - SwiftUI interface
- `Info.plist` - Application configuration
- `NetSpeedMonitor.entitlements` - Security permissions
- `com.kamalayman.netspeedmonitor.plist` - Launch agent configuration
- `README.md` - Comprehensive documentation
- `build.sh` - Build script for distribution
- `CHANGELOG.md` - This changelog

## Future Planned Features
- [ ] Network interface selection
- [ ] Data usage graphs/charts
- [ ] Export statistics functionality
- [ ] Custom notification thresholds
- [ ] Dark/Light mode theme support
- [ ] Keyboard shortcuts for quick actions
- [ ] Widget support for macOS Sonoma+
