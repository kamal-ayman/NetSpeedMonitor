import Cocoa
import Foundation

// MARK: - Per-App Network Usage Model

struct AppNetworkUsage {
    let appName: String
    let bundleIdentifier: String?
    let processId: Int
    let bytesReceived: UInt64
    let bytesSent: UInt64
    let downloadSpeed: Double
    let uploadSpeed: Double
    let icon: NSImage?
    let timestamp: Date

    init(
        appName: String, bundleIdentifier: String?, processId: Int, bytesReceived: UInt64,
        bytesSent: UInt64, downloadSpeed: Double, uploadSpeed: Double, icon: NSImage? = nil,
        timestamp: Date = Date()
    ) {
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
        self.processId = processId
        self.bytesReceived = bytesReceived
        self.bytesSent = bytesSent
        self.downloadSpeed = downloadSpeed
        self.uploadSpeed = uploadSpeed
        self.icon = icon
        self.timestamp = timestamp
    }
}

// MARK: - App Network Statistics Container

struct AppNetworkStats {
    let apps: [AppNetworkUsage]
    let totalDownloadSpeed: Double
    let totalUploadSpeed: Double
    let timestamp: Date

    init(apps: [AppNetworkUsage], timestamp: Date = Date()) {
        self.apps = apps
        self.totalDownloadSpeed = apps.reduce(0) { $0 + $1.downloadSpeed }
        self.totalUploadSpeed = apps.reduce(0) { $0 + $1.uploadSpeed }
        self.timestamp = timestamp
    }
}
