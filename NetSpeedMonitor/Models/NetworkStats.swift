import Foundation

// MARK: - Network Statistics Models

struct NetworkStats {
    let bytesReceived: UInt64
    let bytesSent: UInt64
    let timestamp: Date
    
    init(bytesReceived: UInt64, bytesSent: UInt64, timestamp: Date = Date()) {
        self.bytesReceived = bytesReceived
        self.bytesSent = bytesSent
        self.timestamp = timestamp
    }
}

struct SpeedStats {
    let downloadSpeed: Double
    let uploadSpeed: Double
    let timestamp: Date
    
    init(downloadSpeed: Double, uploadSpeed: Double, timestamp: Date = Date()) {
        self.downloadSpeed = downloadSpeed
        self.uploadSpeed = uploadSpeed
        self.timestamp = timestamp
    }
}

struct SessionStats {
    let totalDownloaded: UInt64
    let totalUploaded: UInt64
    let peakDownloadSpeed: Double
    let peakUploadSpeed: Double
    let sessionDuration: TimeInterval
    let sessionStartTime: Date
    
    init(totalDownloaded: UInt64 = 0, 
         totalUploaded: UInt64 = 0, 
         peakDownloadSpeed: Double = 0.0, 
         peakUploadSpeed: Double = 0.0, 
         sessionDuration: TimeInterval = 0, 
         sessionStartTime: Date = Date()) {
        self.totalDownloaded = totalDownloaded
        self.totalUploaded = totalUploaded
        self.peakDownloadSpeed = peakDownloadSpeed
        self.peakUploadSpeed = peakUploadSpeed
        self.sessionDuration = sessionDuration
        self.sessionStartTime = sessionStartTime
    }
}

// MARK: - Network Interface Data Structure
struct NetworkInterfaceData {
    var ifi_type: UInt8
    var ifi_typelen: UInt8
    var ifi_physical: UInt8
    var ifi_addrlen: UInt8
    var ifi_hdrlen: UInt8
    var ifi_recvquota: UInt8
    var ifi_xmitquota: UInt8
    var ifi_unused1: UInt8
    var ifi_mtu: UInt32
    var ifi_metric: UInt32
    var ifi_baudrate: UInt32
    var ifi_ipackets: UInt32
    var ifi_ierrors: UInt32
    var ifi_opackets: UInt32
    var ifi_oerrors: UInt32
    var ifi_collisions: UInt32
    var ifi_ibytes: UInt32
    var ifi_obytes: UInt32
    var ifi_imcasts: UInt32
    var ifi_omcasts: UInt32
    var ifi_iqdrops: UInt32
    var ifi_noproto: UInt32
    var ifi_recvtiming: UInt32
    var ifi_xmittiming: UInt32
    var ifi_lastchange: timeval
    var ifi_unused2: UInt32
    var ifi_hwassist: UInt32
    var ifi_reserved1: UInt32
    var ifi_reserved2: UInt32
}
