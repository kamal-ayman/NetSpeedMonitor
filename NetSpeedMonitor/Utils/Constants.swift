import Foundation

// MARK: - App Constants

enum AppConstants {
    // App Information
    static let appName = "NetSpeedMonitor"
    static let appVersion = "1.0"
    static let developerName = "Kamal Ayman"
    
    // Menu Item Tags
    enum MenuTags {
        static let currentSpeed = 100
        static let peakSpeed = 101
        static let sessionStats = 102
    }
    
    // Status Bar
    enum StatusBar {
        static let defaultTitle = "🌐 NetSpeed"
        static let errorTitle = "❌ Error"
        static let calculatingTitle = "📊 Calculating..."
    }
    
    // Update Intervals
    enum Intervals {
        static let defaultUpdateInterval: TimeInterval = 2.0
        static let networkStatsUpdateInterval: TimeInterval = 1.0
    }
    
    // UI Text
    enum UIText {
        static let aboutTitle = "NetSpeedMonitor v\(appVersion)"
        static let aboutMessage = """
        A lightweight network speed monitor for macOS.
        
        Features:
        • Real-time network speed monitoring
        • Customizable update intervals
        • Session statistics tracking
        • Peak speed tracking
        • Compact and normal display modes
        
        Created with ❤️ by \(developerName)
        """
        
        static let welcomeTitle = "🎉 NetSpeedMonitor is Running!"
        static let welcomeMessage = """
        NetSpeedMonitor is now active in your menu bar.
        
        Look for the "🌐 NetSpeed" icon in the top-right corner of your screen (near WiFi, battery, etc.)
        
        Click the icon to:
        • View current network speeds
        • Access preferences and settings
        • View session statistics
        
        The icon will show real-time download/upload speeds once monitoring begins.
        """
        
        static let debugMessage = "The app is running in the menu bar. Look for the '🌐 NetSpeed' icon in the top-right corner of your screen."
    }
}
