import Foundation

// MARK: - Speed Formatter Utility

class SpeedFormatter {
    
    static func formatSpeed(_ bytesPerSecond: Double) -> String {
        if bytesPerSecond < 1024 {
            return String(format: "%.0f B/s", bytesPerSecond)
        } else if bytesPerSecond < 1024 * 1024 {
            return String(format: "%.1f KB/s", bytesPerSecond / 1024)
        } else if bytesPerSecond < 1024 * 1024 * 1024 {
            return String(format: "%.1f MB/s", bytesPerSecond / (1024 * 1024))
        } else {
            return String(format: "%.2f GB/s", bytesPerSecond / (1024 * 1024 * 1024))
        }
    }
    
    static func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB, .useTB]
        formatter.countStyle = .binary
        return formatter.string(fromByteCount: Int64(bytes))
    }
    
    static func formatDuration(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        let seconds = Int(timeInterval) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

// MARK: - Status Bar Title Formatter

class StatusBarTitleFormatter {
    
    static func formatTitle(downloadSpeed: Double, uploadSpeed: Double, preferences: AppPreferences) -> String {
        let downloadString = SpeedFormatter.formatSpeed(downloadSpeed)
        let uploadString = SpeedFormatter.formatSpeed(uploadSpeed)
        
        if preferences.compactMode {
            if preferences.showUpload {
                return "↓\(downloadString) ↑\(uploadString)"
            } else {
                return "↓\(downloadString)"
            }
        } else {
            if preferences.showUpload {
                return "⬇ \(downloadString) ⬆ \(uploadString)"
            } else {
                return "⬇ \(downloadString)"
            }
        }
    }
}
