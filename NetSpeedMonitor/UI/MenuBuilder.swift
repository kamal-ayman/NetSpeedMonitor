import Cocoa

// MARK: - Menu Builder Protocol

protocol MenuBuilderProtocol {
    func buildMenu(delegate: AnyObject, preferences: AppPreferences) -> NSMenu
}

// MARK: - Menu Builder Implementation

class MenuBuilder: MenuBuilderProtocol {
    
    func buildMenu(delegate: AnyObject, preferences: AppPreferences) -> NSMenu {
        let menu = NSMenu()
        
        // Dynamic status items
        addStatusMenuItems(to: menu)
        menu.addItem(NSMenuItem.separator())
        
        // Debug item
        addDebugMenuItem(to: menu, delegate: delegate)
        menu.addItem(NSMenuItem.separator())
        
        // Preferences
        addPreferencesMenuItem(to: menu, delegate: delegate, preferences: preferences)
        menu.addItem(NSMenuItem.separator())
        
        // Actions
        addActionMenuItems(to: menu, delegate: delegate)
        menu.addItem(NSMenuItem.separator())
        
        // About and Quit
        addAboutAndQuitMenuItems(to: menu, delegate: delegate)
        
        return menu
    }
    
    // MARK: - Private Menu Building Methods
    
    private func addStatusMenuItems(to menu: NSMenu) {
        // Current Speed Menu Item
        let speedMenuItem = NSMenuItem(title: "Current Speed: Calculating...", action: nil, keyEquivalent: "")
        speedMenuItem.tag = AppConstants.MenuTags.currentSpeed
        menu.addItem(speedMenuItem)
        
        // Peak Speed Menu Item
        let peakSpeedMenuItem = NSMenuItem(title: "Peak Speed: N/A", action: nil, keyEquivalent: "")
        peakSpeedMenuItem.tag = AppConstants.MenuTags.peakSpeed
        menu.addItem(peakSpeedMenuItem)
        
        // Session Stats Menu Item
        let sessionStatsMenuItem = NSMenuItem(title: "Session Stats: N/A", action: nil, keyEquivalent: "")
        sessionStatsMenuItem.tag = AppConstants.MenuTags.sessionStats
        menu.addItem(sessionStatsMenuItem)
    }
    
    private func addDebugMenuItem(to menu: NSMenu, delegate: AnyObject) {
        let showWindowMenuItem = NSMenuItem(title: "Show Window", action: #selector(StatusBarController.showWindow), keyEquivalent: "")
        showWindowMenuItem.target = delegate
        menu.addItem(showWindowMenuItem)
    }
    
    private func addPreferencesMenuItem(to menu: NSMenu, delegate: AnyObject, preferences: AppPreferences) {
        let preferencesMenuItem = NSMenuItem(title: "Preferences", action: nil, keyEquivalent: "")
        preferencesMenuItem.submenu = buildPreferencesSubmenu(delegate: delegate, preferences: preferences)
        menu.addItem(preferencesMenuItem)
    }
    
    private func addActionMenuItems(to menu: NSMenu, delegate: AnyObject) {
        let resetStatsMenuItem = NSMenuItem(title: "Reset Statistics", action: #selector(StatusBarController.resetStats), keyEquivalent: "")
        resetStatsMenuItem.target = delegate
        menu.addItem(resetStatsMenuItem)
    }
    
    private func addAboutAndQuitMenuItems(to menu: NSMenu, delegate: AnyObject) {
        let aboutMenuItem = NSMenuItem(title: "About NetSpeedMonitor", action: #selector(StatusBarController.showAbout), keyEquivalent: "")
        aboutMenuItem.target = delegate
        menu.addItem(aboutMenuItem)
        
        let quitMenuItem = NSMenuItem(title: "Quit", action: #selector(StatusBarController.quitAction), keyEquivalent: "q")
        quitMenuItem.target = delegate
        menu.addItem(quitMenuItem)
    }
    
    private func buildPreferencesSubmenu(delegate: AnyObject, preferences: AppPreferences) -> NSMenu {
        let preferencesSubmenu = NSMenu()
        
        // Update interval submenu
        let updateIntervalMenuItem = NSMenuItem(title: "Update Interval", action: nil, keyEquivalent: "")
        updateIntervalMenuItem.submenu = buildUpdateIntervalSubmenu(delegate: delegate, currentInterval: preferences.updateInterval)
        preferencesSubmenu.addItem(updateIntervalMenuItem)
        
        // Show upload toggle
        let showUploadMenuItem = NSMenuItem(title: "Show Upload Speed", action: #selector(StatusBarController.toggleShowUpload), keyEquivalent: "")
        showUploadMenuItem.target = delegate
        showUploadMenuItem.state = preferences.showUpload ? .on : .off
        preferencesSubmenu.addItem(showUploadMenuItem)
        
        // Compact mode toggle
        let compactModeMenuItem = NSMenuItem(title: "Compact Mode", action: #selector(StatusBarController.toggleCompactMode), keyEquivalent: "")
        compactModeMenuItem.target = delegate
        compactModeMenuItem.state = preferences.compactMode ? .on : .off
        preferencesSubmenu.addItem(compactModeMenuItem)
        
        return preferencesSubmenu
    }
    
    private func buildUpdateIntervalSubmenu(delegate: AnyObject, currentInterval: Double) -> NSMenu {
        let updateIntervalSubmenu = NSMenu()
        
        for interval in UpdateInterval.allCases {
            let item = NSMenuItem(title: interval.displayName, action: #selector(StatusBarController.changeUpdateInterval(_:)), keyEquivalent: "")
            item.target = delegate
            item.tag = Int(interval.rawValue)
            item.state = (currentInterval == interval.rawValue) ? .on : .off
            updateIntervalSubmenu.addItem(item)
        }
        
        return updateIntervalSubmenu
    }
}
