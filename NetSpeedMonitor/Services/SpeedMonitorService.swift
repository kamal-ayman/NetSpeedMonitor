import Foundation
import Network

// MARK: - Speed Monitor Service Implementation

class SpeedMonitorService: SpeedMonitorServiceProtocol {
    weak var delegate: SpeedMonitorDelegate?

    private var pathMonitor: NWPathMonitor?
    private var queue = DispatchQueue(label: "SpeedMonitorService", qos: .utility)
    private var updateTimer: Timer?
    private var appNetworkProvider = AppNetworkUsageProvider()

    // Tracking variables
    private var lastTimestamp: Date = Date(timeIntervalSince1970: 0)
    private var lastBytesReceived: UInt64 = 0
    private var lastBytesSent: UInt64 = 0

    // Current state
    private var _currentStats = SpeedStats(downloadSpeed: 0.0, uploadSpeed: 0.0)
    private var _sessionStats = SessionStats()
    private var _currentAppStats = AppNetworkStats(apps: [])

    // Public accessors
    var currentStats: SpeedStats {
        return _currentStats
    }

    var sessionStats: SessionStats {
        return _sessionStats
    }

    var currentAppStats: AppNetworkStats {
        return _currentAppStats
    }

    // MARK: - Public Methods

    func startMonitoring() {
        resetStatistics()
        setupPathMonitor()
        startUpdateTimer()
    }

    func stopMonitoring() {
        updateTimer?.invalidate()
        updateTimer = nil
        pathMonitor?.cancel()
        pathMonitor = nil
    }

    func resetStatistics() {
        _sessionStats = SessionStats(sessionStartTime: Date())
        _currentStats = SpeedStats(downloadSpeed: 0.0, uploadSpeed: 0.0)
        _currentAppStats = AppNetworkStats(apps: [])
        lastTimestamp = Date(timeIntervalSince1970: 0)
        lastBytesReceived = 0
        lastBytesSent = 0
    }

    // MARK: - Private Methods

    private func setupPathMonitor() {
        pathMonitor = NWPathMonitor()

        pathMonitor?.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                if path.status != .satisfied {
                    self?.delegate?.speedMonitor(
                        self!, didEncounterError: NetworkError.connectionUnavailable)
                }
            }
        }

        pathMonitor?.start(queue: queue)
    }

    private func startUpdateTimer() {
        // Use a background queue timer to ensure it continues even when UI is busy
        updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            // Run on background queue to avoid UI blocking
            DispatchQueue.global(qos: .utility).async {
                self?.updateNetworkStats()
            }
        }
        // Add timer to main run loop with common modes to ensure it runs even when menus are open
        if let timer = updateTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func updateNetworkStats() {
        do {
            let networkStats = try NetworkStatsProvider.getNetworkStats()
            let currentTime = Date()

            if lastTimestamp.timeIntervalSince1970 > 0 {
                let timeDiff = currentTime.timeIntervalSince(lastTimestamp)

                if timeDiff > 0 {
                    let bytesReceivedDiff =
                        networkStats.bytesReceived > lastBytesReceived
                        ? networkStats.bytesReceived - lastBytesReceived : 0
                    let bytesSentDiff =
                        networkStats.bytesSent > lastBytesSent
                        ? networkStats.bytesSent - lastBytesSent : 0

                    let downloadSpeed = Double(bytesReceivedDiff) / timeDiff
                    let uploadSpeed = Double(bytesSentDiff) / timeDiff

                    // Update current stats
                    _currentStats = SpeedStats(
                        downloadSpeed: downloadSpeed, uploadSpeed: uploadSpeed,
                        timestamp: currentTime)

                    // Update per-app stats
                    _currentAppStats = appNetworkProvider.getAppNetworkUsage()
                    print(
                        "🔄 SpeedMonitorService: Updated app stats, found \(_currentAppStats.apps.count) apps"
                    )

                    // Update session stats
                    updateSessionStats(
                        downloadSpeed: downloadSpeed, uploadSpeed: uploadSpeed,
                        bytesReceived: bytesReceivedDiff, bytesSent: bytesSentDiff,
                        currentTime: currentTime)

                    // Notify delegate on main queue but don't block data collection
                    DispatchQueue.main.async {
                        print("🔔 SpeedMonitorService: Calling delegate with speed and app data")
                        print("🔍 Delegate exists: \(self.delegate != nil)")
                        if let delegate = self.delegate {
                            print("🔍 Delegate type: \(type(of: delegate))")
                        }
                        print(
                            "📊 About to send \(self._currentAppStats.apps.count) apps to delegate")
                        self.delegate?.speedMonitor(self, didUpdateSpeed: self._currentStats)
                        self.delegate?.speedMonitor(self, didUpdateAppUsage: self._currentAppStats)
                        print("✅ Both delegate calls completed")
                    }
                }
            }

            lastTimestamp = currentTime
            lastBytesReceived = networkStats.bytesReceived
            lastBytesSent = networkStats.bytesSent

        } catch {
            DispatchQueue.main.async {
                self.delegate?.speedMonitor(self, didEncounterError: error)
            }
        }
    }

    private func updateSessionStats(
        downloadSpeed: Double, uploadSpeed: Double, bytesReceived: UInt64, bytesSent: UInt64,
        currentTime: Date
    ) {
        let newPeakDownload = max(_sessionStats.peakDownloadSpeed, downloadSpeed)
        let newPeakUpload = max(_sessionStats.peakUploadSpeed, uploadSpeed)
        let newTotalDownloaded = _sessionStats.totalDownloaded + bytesReceived
        let newTotalUploaded = _sessionStats.totalUploaded + bytesSent
        let sessionDuration = currentTime.timeIntervalSince(_sessionStats.sessionStartTime)

        _sessionStats = SessionStats(
            totalDownloaded: newTotalDownloaded,
            totalUploaded: newTotalUploaded,
            peakDownloadSpeed: newPeakDownload,
            peakUploadSpeed: newPeakUpload,
            sessionDuration: sessionDuration,
            sessionStartTime: _sessionStats.sessionStartTime
        )
    }
}
