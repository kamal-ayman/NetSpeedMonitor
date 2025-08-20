import Cocoa

// MARK: - Status Bar Controller

class StatusBarController: NSObject {
    
    // MARK: - Properties
    private var statusItem: NSStatusItem!
    private let menuBuilder: MenuBuilderProtocol
    private let preferencesService: PreferencesServiceProtocol
    
    // Services
    private var speedMonitorService: SpeedMonitorServiceProtocol
    private var updateTimer: Timer?
    
    // MARK: - Initialization
    
    init(speedMonitorService: SpeedMonitorServiceProtocol,
         preferencesService: PreferencesServiceProtocol,
         menuBuilder: MenuBuilderProtocol = MenuBuilder()) {
        self.speedMonitorService = speedMonitorService
        self.preferencesService = preferencesService
        self.menuBuilder = menuBuilder
        super.init()
        setupStatusItem()
    }
    
    // MARK: - Public Methods
    
    func startMonitoring() {
        speedMonitorService.startMonitoring()
        startUpdateTimer()
    }
    
    func stopMonitoring() {
        updateTimer?.invalidate()
        updateTimer = nil
        speedMonitorService.stopMonitoring()
    }
    
    func updateUI() {
        updateStatusBarTitle()
        updateMenuItems()
    }
    
    // MARK: - Private Setup Methods
    
    private func setupStatusItem() {
        print("🔧 Setting up status item...")
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        statusItem.button?.title = AppConstants.StatusBar.defaultTitle
        statusItem.button?.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .bold)
        
        print("✅ Status item created with title: \(statusItem.button?.title ?? "nil")")
        
        updateMenu()
    }
    
    private func updateMenu() {
        let preferences = preferencesService.getAppPreferences()
        statusItem.menu = menuBuilder.buildMenu(delegate: self, preferences: preferences)
    }
    
    private func startUpdateTimer() {
        let preferences = preferencesService.getAppPreferences()
        updateTimer = Timer.scheduledTimer(withTimeInterval: preferences.updateInterval, repeats: true) { [weak self] _ in
            self?.updateUI()
        }
    }
    
    // MARK: - UI Update Methods
    
    private func updateStatusBarTitle() {
        let preferences = preferencesService.getAppPreferences()
        let currentStats = speedMonitorService.currentStats
        
        let title = StatusBarTitleFormatter.formatTitle(
            downloadSpeed: currentStats.downloadSpeed,
            uploadSpeed: currentStats.uploadSpeed,
            preferences: preferences
        )
        
        statusItem.button?.title = title
    }
    
    private func updateMenuItems() {
        guard let menu = statusItem.menu else { return }
        
        let currentStats = speedMonitorService.currentStats
        let sessionStats = speedMonitorService.sessionStats
        
        // Update current speed
        if let speedMenuItem = menu.item(withTag: AppConstants.MenuTags.currentSpeed) {
            let downloadString = SpeedFormatter.formatSpeed(currentStats.downloadSpeed)
            let uploadString = SpeedFormatter.formatSpeed(currentStats.uploadSpeed)
            speedMenuItem.title = "Download: \(downloadString) | Upload: \(uploadString)"
        }
        
        // Update peak speed
        if let peakSpeedMenuItem = menu.item(withTag: AppConstants.MenuTags.peakSpeed) {
            let peakDownloadString = SpeedFormatter.formatSpeed(sessionStats.peakDownloadSpeed)
            let peakUploadString = SpeedFormatter.formatSpeed(sessionStats.peakUploadSpeed)
            peakSpeedMenuItem.title = "Peak: ↓\(peakDownloadString) ↑\(peakUploadString)"
        }
        
        // Update session stats
        if let sessionStatsMenuItem = menu.item(withTag: AppConstants.MenuTags.sessionStats) {
            let totalDownloadString = SpeedFormatter.formatBytes(sessionStats.totalDownloaded)
            let totalUploadString = SpeedFormatter.formatBytes(sessionStats.totalUploaded)
            let durationString = SpeedFormatter.formatDuration(sessionStats.sessionDuration)
            sessionStatsMenuItem.title = "Session: ↓\(totalDownloadString) ↑\(totalUploadString) (\(durationString))"
        }
    }
    
    // MARK: - Action Methods
    
    @objc func changeUpdateInterval(_ sender: NSMenuItem) {
        let newInterval = Double(sender.tag)
        preferencesService.setUpdateInterval(newInterval)
        
        // Update menu states
        updateIntervalMenuStates(newInterval: newInterval)
        
        // Restart timer with new interval
        updateTimer?.invalidate()
        startUpdateTimer()
    }
    
    @objc func toggleShowUpload() {
        let preferences = preferencesService.getAppPreferences()
        preferencesService.setShowUpload(!preferences.showUpload)
        
        // Update menu state
        updateShowUploadMenuState()
        updateStatusBarTitle()
    }
    
    @objc func toggleCompactMode() {
        let preferences = preferencesService.getAppPreferences()
        preferencesService.setCompactMode(!preferences.compactMode)
        
        // Update menu state
        updateCompactModeMenuState()
        updateStatusBarTitle()
    }
    
    @objc func resetStats() {
        speedMonitorService.resetStatistics()
        updateUI()
    }
    
    @objc func showAbout() {
        let alert = NSAlert()
        alert.messageText = AppConstants.UIText.aboutTitle
        alert.informativeText = AppConstants.UIText.aboutMessage
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    @objc func quitAction() {
        NSApplication.shared.terminate(nil)
    }
    
    @objc func showWindow() {
        let alert = NSAlert()
        alert.messageText = "NetSpeedMonitor Debug"
        alert.informativeText = AppConstants.UIText.debugMessage
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    // MARK: - Menu State Update Methods
    
    private func updateIntervalMenuStates(newInterval: Double) {
        guard let menu = statusItem.menu,
              let preferencesMenuItem = menu.items.first(where: { $0.title == "Preferences" }),
              let preferencesSubmenu = preferencesMenuItem.submenu,
              let updateIntervalMenuItem = preferencesSubmenu.items.first(where: { $0.title == "Update Interval" }),
              let updateIntervalSubmenu = updateIntervalMenuItem.submenu else { return }
        
        for item in updateIntervalSubmenu.items {
            item.state = (Double(item.tag) == newInterval) ? .on : .off
        }
    }
    
    private func updateShowUploadMenuState() {
        let preferences = preferencesService.getAppPreferences()
        guard let menu = statusItem.menu,
              let preferencesMenuItem = menu.items.first(where: { $0.title == "Preferences" }),
              let preferencesSubmenu = preferencesMenuItem.submenu,
              let showUploadMenuItem = preferencesSubmenu.items.first(where: { $0.title == "Show Upload Speed" }) else { return }
        
        showUploadMenuItem.state = preferences.showUpload ? .on : .off
    }
    
    private func updateCompactModeMenuState() {
        let preferences = preferencesService.getAppPreferences()
        guard let menu = statusItem.menu,
              let preferencesMenuItem = menu.items.first(where: { $0.title == "Preferences" }),
              let preferencesSubmenu = preferencesMenuItem.submenu,
              let compactModeMenuItem = preferencesSubmenu.items.first(where: { $0.title == "Compact Mode" }) else { return }
        
        compactModeMenuItem.state = preferences.compactMode ? .on : .off
    }
    
    func showWelcomeMessage() {
        let alert = NSAlert()
        alert.messageText = AppConstants.UIText.welcomeTitle
        alert.informativeText = AppConstants.UIText.welcomeMessage
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Got it!")
        alert.runModal()
    }
}
