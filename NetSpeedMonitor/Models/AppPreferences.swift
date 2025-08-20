import Foundation

// MARK: - Application Preferences Model

struct AppPreferences {
    let updateInterval: Double
    let showUpload: Bool
    let compactMode: Bool
    
    init(updateInterval: Double = 2.0, showUpload: Bool = true, compactMode: Bool = false) {
        self.updateInterval = updateInterval
        self.showUpload = showUpload
        self.compactMode = compactMode
    }
}

// MARK: - Preferences Keys
enum PreferencesKeys {
    static let updateInterval = "updateInterval"
    static let showUpload = "showUpload"
    static let compactMode = "compactMode"
}

// MARK: - Update Intervals
enum UpdateInterval: Double, CaseIterable {
    case oneSecond = 1.0
    case twoSeconds = 2.0
    case fiveSeconds = 5.0
    
    var displayName: String {
        return "\(Int(self.rawValue))s"
    }
}
