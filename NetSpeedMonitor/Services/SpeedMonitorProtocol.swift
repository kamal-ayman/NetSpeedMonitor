import Foundation

// MARK: - Speed Monitor Protocol
protocol SpeedMonitorDelegate: AnyObject {
    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didUpdateSpeed stats: SpeedStats)
    func speedMonitor(
        _ monitor: SpeedMonitorServiceProtocol, didUpdateAppUsage stats: AppNetworkStats)
    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didEncounterError error: Error)
}

protocol SpeedMonitorServiceProtocol {
    var delegate: SpeedMonitorDelegate? { get set }
    var currentStats: SpeedStats { get }
    var sessionStats: SessionStats { get }
    var currentAppStats: AppNetworkStats { get }

    func startMonitoring()
    func stopMonitoring()
    func resetStatistics()
}
