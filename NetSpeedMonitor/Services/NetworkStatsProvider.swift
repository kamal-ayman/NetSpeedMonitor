import Foundation

// MARK: - Network Stats Provider

class NetworkStatsProvider {
    
    static func getNetworkStats() throws -> NetworkStats {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        var bytesReceived: UInt64 = 0
        var bytesSent: UInt64 = 0
        
        guard getifaddrs(&ifaddr) == 0 else {
            throw NetworkError.dataRetrievalFailed
        }
        
        defer {
            freeifaddrs(ifaddr)
        }
        
        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            
            guard let interface = ptr?.pointee else { continue }
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_LINK) {
                let name = String(cString: interface.ifa_name)
                
                // Focus on active network interfaces (excluding loopback)
                if shouldIncludeInterface(name: name) {
                    if let data = interface.ifa_data?.assumingMemoryBound(to: NetworkInterfaceData.self) {
                        bytesReceived += UInt64(data.pointee.ifi_ibytes)
                        bytesSent += UInt64(data.pointee.ifi_obytes)
                    }
                }
            }
        }
        
        return NetworkStats(bytesReceived: bytesReceived, bytesSent: bytesSent)
    }
    
    private static func shouldIncludeInterface(name: String) -> Bool {
        // Include Ethernet and WiFi interfaces, exclude loopback and virtual interfaces
        return name.hasPrefix("en") || 
               name.hasPrefix("wl") || 
               name.hasPrefix("Wi-Fi") || 
               name.hasPrefix("awdl")
    }
}

// MARK: - BSD Socket Interface

private func getifaddrs(_ ifap: UnsafeMutablePointer<UnsafeMutablePointer<ifaddrs>?>) -> Int32 {
    return Darwin.getifaddrs(ifap)
}

private func freeifaddrs(_ ifa: UnsafeMutablePointer<ifaddrs>?) {
    Darwin.freeifaddrs(ifa)
}
