import Foundation

// MARK: - Preferences Service Protocol

protocol PreferencesServiceProtocol {
    func getAppPreferences() -> AppPreferences
    func setUpdateInterval(_ interval: Double)
    func setShowUpload(_ show: Bool)
    func setCompactMode(_ compact: Bool)
}

// MARK: - Preferences Service Implementation

class PreferencesService: PreferencesServiceProtocol {
    private let userDefaults: UserDefaults
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        setupDefaultPreferences()
    }
    
    // MARK: - Public Methods
    
    func getAppPreferences() -> AppPreferences {
        return AppPreferences(
            updateInterval: userDefaults.double(forKey: PreferencesKeys.updateInterval),
            showUpload: userDefaults.bool(forKey: PreferencesKeys.showUpload),
            compactMode: userDefaults.bool(forKey: PreferencesKeys.compactMode)
        )
    }
    
    func setUpdateInterval(_ interval: Double) {
        userDefaults.set(interval, forKey: PreferencesKeys.updateInterval)
    }
    
    func setShowUpload(_ show: Bool) {
        userDefaults.set(show, forKey: PreferencesKeys.showUpload)
    }
    
    func setCompactMode(_ compact: Bool) {
        userDefaults.set(compact, forKey: PreferencesKeys.compactMode)
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultPreferences() {
        if userDefaults.object(forKey: PreferencesKeys.updateInterval) == nil {
            userDefaults.set(2.0, forKey: PreferencesKeys.updateInterval)
        }
        if userDefaults.object(forKey: PreferencesKeys.showUpload) == nil {
            userDefaults.set(true, forKey: PreferencesKeys.showUpload)
        }
        if userDefaults.object(forKey: PreferencesKeys.compactMode) == nil {
            userDefaults.set(false, forKey: PreferencesKeys.compactMode)
        }
    }
}
