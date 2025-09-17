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
    private var currentAppStats = AppNetworkStats(apps: [])

    // MARK: - Initialization

    init(
        speedMonitorService: SpeedMonitorServiceProtocol,
        preferencesService: PreferencesServiceProtocol,
        menuBuilder: MenuBuilderProtocol = MenuBuilder()
    ) {
        self.speedMonitorService = speedMonitorService
        self.preferencesService = preferencesService
        self.menuBuilder = menuBuilder
        super.init()
        setupStatusItem()

        // Set self as delegate to receive network updates
        self.speedMonitorService.delegate = self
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
        updateTimer = Timer.scheduledTimer(
            withTimeInterval: preferences.updateInterval, repeats: true
        ) { [weak self] _ in
            self?.updateUI()
        }
        // Add timer to main run loop with common modes to ensure it runs even when menus are open
        if let timer = updateTimer {
            RunLoop.main.add(timer, forMode: .common)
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
            sessionStatsMenuItem.title =
                "Session: ↓\(totalDownloadString) ↑\(totalUploadString) (\(durationString))"
        }

        // Update per-app usage
        updateAppUsageMenuItems()
    }

    private func updateAppUsageMenuItems() {
        guard let menu = statusItem.menu else { return }

        print("🔄 Updating app usage menu items. Apps count: \(currentAppStats.apps.count)")

        // Remove existing app usage menu items
        let itemsToRemove = menu.items.filter { $0.tag >= 1000 && $0.tag < 2000 }
        itemsToRemove.forEach { menu.removeItem($0) }

        // Add separator for app usage section if apps exist
        if !currentAppStats.apps.isEmpty {
            let separator = NSMenuItem.separator()
            separator.tag = 1000
            menu.insertItem(separator, at: 4)  // Insert after session stats

            // Add app usage header
            let headerItem = NSMenuItem(title: "📱 Per-App Usage", action: nil, keyEquivalent: "")
            headerItem.isEnabled = false
            headerItem.tag = 1001
            menu.insertItem(headerItem, at: 5)

            // Add top 5 apps by network usage
            let topApps = Array(currentAppStats.apps.prefix(5))
            for (index, app) in topApps.enumerated() {
                let downloadStr = SpeedFormatter.formatSpeed(app.downloadSpeed)
                let uploadStr = SpeedFormatter.formatSpeed(app.uploadSpeed)

                let menuItem = NSMenuItem(
                    title: "\(app.appName): ↓\(downloadStr) ↑\(uploadStr)",
                    action: nil,
                    keyEquivalent: ""
                )

                if let icon = app.icon {
                    let resizedIcon = NSImage(size: NSSize(width: 16, height: 16))
                    resizedIcon.lockFocus()
                    icon.draw(in: NSRect(x: 0, y: 0, width: 16, height: 16))
                    resizedIcon.unlockFocus()
                    menuItem.image = resizedIcon
                }

                menuItem.isEnabled = false
                menuItem.tag = 1010 + index
                menu.insertItem(menuItem, at: 6 + index)
            }

            // Add total usage summary
            let totalSeparator = NSMenuItem.separator()
            totalSeparator.tag = 1050
            menu.insertItem(totalSeparator, at: 6 + topApps.count)

            let totalDownloadStr = SpeedFormatter.formatSpeed(currentAppStats.totalDownloadSpeed)
            let totalUploadStr = SpeedFormatter.formatSpeed(currentAppStats.totalUploadSpeed)
            let totalItem = NSMenuItem(
                title: "📊 Total Apps: ↓\(totalDownloadStr) ↑\(totalUploadStr)",
                action: nil,
                keyEquivalent: ""
            )
            totalItem.isEnabled = false
            totalItem.tag = 1051
            menu.insertItem(totalItem, at: 7 + topApps.count)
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
            let updateIntervalMenuItem = preferencesSubmenu.items.first(where: {
                $0.title == "Update Interval"
            }),
            let updateIntervalSubmenu = updateIntervalMenuItem.submenu
        else { return }

        for item in updateIntervalSubmenu.items {
            item.state = (Double(item.tag) == newInterval) ? .on : .off
        }
    }

    private func updateShowUploadMenuState() {
        let preferences = preferencesService.getAppPreferences()
        guard let menu = statusItem.menu,
            let preferencesMenuItem = menu.items.first(where: { $0.title == "Preferences" }),
            let preferencesSubmenu = preferencesMenuItem.submenu,
            let showUploadMenuItem = preferencesSubmenu.items.first(where: {
                $0.title == "Show Upload Speed"
            })
        else { return }

        showUploadMenuItem.state = preferences.showUpload ? .on : .off
    }

    private func updateCompactModeMenuState() {
        let preferences = preferencesService.getAppPreferences()
        guard let menu = statusItem.menu,
            let preferencesMenuItem = menu.items.first(where: { $0.title == "Preferences" }),
            let preferencesSubmenu = preferencesMenuItem.submenu,
            let compactModeMenuItem = preferencesSubmenu.items.first(where: {
                $0.title == "Compact Mode"
            })
        else { return }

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

// MARK: - SpeedMonitorDelegate

extension StatusBarController: SpeedMonitorDelegate {
    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didUpdateSpeed stats: SpeedStats) {
        // This is handled by the updateUI method called from the timer
    }

    func speedMonitor(
        _ monitor: SpeedMonitorServiceProtocol, didUpdateAppUsage stats: AppNetworkStats
    ) {
        print("📱 StatusBarController received app usage data: \(stats.apps.count) apps")
        for app in stats.apps {
            print("  - \(app.appName): ↓\(app.downloadSpeed) ↑\(app.uploadSpeed)")
        }
        currentAppStats = stats
        DispatchQueue.main.async {
            self.updateAppUsageMenuItems()
        }
    }

    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didEncounterError error: Error) {
        print("🚨 Network monitoring error: \(error.localizedDescription)")
    }
}
